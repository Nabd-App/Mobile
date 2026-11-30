import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../data/weekly_tips.dart';
import 'events_service.dart';
import 'profile_store.dart';

/// إشعارات محلية على الجوال: بتنجدول مسبقاً حسب أسبوع الحمل، فبتوصل بدون نت وبدون سيرفر.
///
/// بكل أسبوع 3 إشعارات:
///   أول يوم بالأسبوع: نصيحة الأسبوع
///   اليوم الثالث: تمرين الأسبوع
///   اليوم السادس: نصيحة أكل أو عناية بالنفس
/// وتذكير بموعد المتابعة: مسا اليوم اللي قبله، والصبح بنفس اليوم.
///
/// بنجدول 8 أسابيع لقدّام بس (أقل من حد آيفون 64 إشعار)، وبنعيد الجدولة
/// كل ما تفتح التطبيق أو يتغيّر ملف الحمل أو الموعد.
class NotificationService extends ChangeNotifier {
  NotificationService._();
  static final instance = NotificationService._();

  /// عشان نفتح شاشة الإشعارات لما تضغط على إشعار
  static final navigatorKey = GlobalKey<NavigatorState>();

  /// الشاشة اللي بتنفتح عند الضغط حسب نوع الإشعار (بنعبّيها من main عشان ما يصير import دائري)
  /// الأنواع: tips، exercise، checkin
  static Widget Function(String? payload)? onTapScreen;

  static const _kTips = 'nabd_notif_tips';
  static const _kExercise = 'nabd_notif_exercise';
  static const _kAppt = 'nabd_notif_appt';
  static const _kHour = 'nabd_notif_hour';
  static const _kCheckin = 'nabd_notif_checkin';

  /// "وينك؟" بيوصل إذا ما فتحت التطبيق هالقد أيام
  static const checkinDays = 3;
  static const _checkinId = 9100;

  static const weeksAhead = 8;

  final _plugin = FlutterLocalNotificationsPlugin();
  bool _ready = false;
  String? _launchPayload;

  // الإعدادات
  bool tipsOn = true;
  bool exerciseOn = true;
  bool apptOn = true;
  bool checkinOn = true;
  int hour = 10; // ساعة وصول النصايح (10 الصبح)

  /// تفاصيل الإشعار: النص الطويل بيبيّن كامل لما تفتحه
  static NotificationDetails _detailsFor(String body, {bool appt = false}) => NotificationDetails(
        android: AndroidNotificationDetails(
          appt ? 'nabd_appointments' : 'nabd_weekly',
          appt ? 'تذكير بالمواعيد' : 'نصائح الحمل الأسبوعية',
          channelDescription: appt ? 'تذكير بموعد المتابعة' : 'نصيحة وتمرين كل أسبوع حسب أسبوع حملك',
          importance: appt ? Importance.high : Importance.defaultImportance,
          priority: appt ? Priority.high : Priority.defaultPriority,
          styleInformation: BigTextStyleInformation(body),
          color: const Color(0xFFE5607F),
        ),
        iOS: const DarwinNotificationDetails(),
      );

  Future<void> init() async {
    if (_ready) return;
    final p = await SharedPreferences.getInstance();
    tipsOn = p.getBool(_kTips) ?? true;
    exerciseOn = p.getBool(_kExercise) ?? true;
    apptOn = p.getBool(_kAppt) ?? true;
    hour = p.getInt(_kHour) ?? 10;
    checkinOn = p.getBool(_kCheckin) ?? true;

    try {
      tzdata.initializeTimeZones();
      await _plugin.initialize(
        const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
          // الإذن بنطلبه بعد الإعداد، مش أول ما يفتح التطبيق
          iOS: DarwinInitializationSettings(
            requestAlertPermission: false,
            requestBadgePermission: false,
            requestSoundPermission: false,
          ),
        ),
        onDidReceiveNotificationResponse: (r) => _openScreen(r.payload),
      );
      final launch = await _plugin.getNotificationAppLaunchDetails();
      if (launch?.didNotificationLaunchApp ?? false) {
        _launchPayload = launch?.notificationResponse?.payload ?? 'tips';
      }
      _ready = true;
    } catch (e) {
      debugPrint('notifications init failed: $e');
      return;
    }

    // أي تغيير بملف الحمل أو الموعد بيعيد الجدولة
    ProfileStore.instance.addListener(_onProfileChanged);
    await reschedule();
  }

  /// إذا التطبيق انفتح من إشعار، بترجع نوعه مرة وحدة (وإلا null)
  String? consumeLaunchPayload() {
    final v = _launchPayload;
    _launchPayload = null;
    return v;
  }

  void _openScreen(String? payload) {
    final b = onTapScreen;
    final nav = navigatorKey.currentState;
    if (b == null || nav == null) return;
    nav.push(MaterialPageRoute(builder: (_) => b(payload)));
  }

  /// طلب الإذن (أندرويد 13+ وآيفون)
  Future<bool> requestPermission() async {
    if (!_ready) return false;
    try {
      final android = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
      if (android != null) return await android.requestNotificationsPermission() ?? false;
      final ios = _plugin.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>();
      if (ios != null) return await ios.requestPermissions(alert: true, badge: true, sound: true) ?? false;
    } catch (_) {}
    return false;
  }

  // ---------------- الإعدادات ----------------
  Future<void> setTips(bool v) => _save(() => tipsOn = v, (p) => p.setBool(_kTips, v));
  Future<void> setExercise(bool v) => _save(() => exerciseOn = v, (p) => p.setBool(_kExercise, v));
  Future<void> setAppt(bool v) => _save(() => apptOn = v, (p) => p.setBool(_kAppt, v));
  Future<void> setCheckin(bool v) => _save(() => checkinOn = v, (p) => p.setBool(_kCheckin, v));
  Future<void> setHour(int h) => _save(() => hour = h.clamp(6, 22).toInt(), (p) => p.setInt(_kHour, hour));

  Future<void> _save(VoidCallback apply, Future<bool> Function(SharedPreferences) write) async {
    apply();
    notifyListeners();
    final p = await SharedPreferences.getInstance();
    await write(p);
    if (tipsOn || exerciseOn || apptOn || checkinOn) await requestPermission();
    await reschedule();
  }

  // ---------------- الجدولة ----------------
  bool _pending = false;
  void _onProfileChanged() {
    // تأجيل بسيط عشان لو تغيّر الأسبوع والموعد مع بعض نجدول مرة وحدة
    if (_pending) return;
    _pending = true;
    Future.delayed(const Duration(milliseconds: 400), () {
      _pending = false;
      reschedule();
    });
  }

  Future<void> reschedule() async {
    if (!_ready) return;
    try {
      await _plugin.cancelAll();
      final store = ProfileStore.instance;
      final now = DateTime.now();

      final lmp = store.lmp;
      if (lmp != null && (tipsOn || exerciseOn)) {
        final current = store.week ?? 4;
        for (var w = current; w <= 42 && w < current + weeksAhead; w++) {
          final tips = WeeklyTips.forWeek(w);
          final start = DateTime(lmp.year, lmp.month, lmp.day + w * 7, hour);
          // [اليوم داخل الأسبوع، النصيحة، مفعّلة؟]
          final plan = [
            (0, tips[0], tipsOn),
            (2, tips[1], exerciseOn),
            (5, tips[2], tipsOn),
          ];
          for (final (i, (day, tip, on)) in plan.indexed) {
            if (!on) continue;
            final at = DateTime(start.year, start.month, start.day + day, hour);
            if (!at.isAfter(now)) continue;
            await _schedule(w * 10 + i, tip.title, tip.body, at,
                payload: tip.kind == TipKind.exercise ? 'exercise' : 'tips');
          }
        }
      }

      final appt = store.nextAppointment;
      if (appt != null && apptOn) {
        final eve = DateTime(appt.year, appt.month, appt.day - 1, 19);
        final morning = DateTime(appt.year, appt.month, appt.day, 8);
        if (eve.isAfter(now)) {
          await _schedule(9001, 'بكرا موعد المتابعة 🗓️',
              'جهّزي أوراق المتابعة وهويتك، واكتبي أسئلتك للقابلة على ورقة.', eve,
              appt: true);
        }
        if (morning.isAfter(now)) {
          await _schedule(9002, 'اليوم موعد المتابعة 💕', 'لا تنسي موعدك اليوم. الله يطمّنك عليكِ وعلى البيبي.', morning,
              appt: true);
        }
      }
      // تذكير بالفعاليات اللي سجّلت فيها: ليلة قبل، وقبل بساعتين
      if (apptOn) {
        await EventsService.instance.load();
        for (final (i, e) in EventsService.instance.registeredCached().indexed) {
          final eve = DateTime(e.start.year, e.start.month, e.start.day - 1, 19);
          final soon = e.start.subtract(const Duration(hours: 2));
          if (eve.isAfter(now)) {
            await _schedule(9200 + i * 2, 'بكرا: ${e.title} 🗓️', '${e.place}. لا تنسي تبرزي رقم التسجيل.', eve,
                appt: true, payload: 'events');
          }
          if (soon.isAfter(now)) {
            await _schedule(9201 + i * 2, 'بعد ساعتين: ${e.title}', e.place, soon, appt: true, payload: 'events');
          }
        }
      }
      await _scheduleCheckin();
    } catch (e) {
      debugPrint('notifications reschedule failed: $e');
    }
  }

  /// كل ما تفتح التطبيق، بنأجّل إشعار "وينك؟" كمان $checkinDays أيام
  Future<void> touch() async {
    if (!_ready) return;
    try {
      await _scheduleCheckin();
    } catch (_) {}
  }

  static const _checkins = [
    ('وينك هالغيبة؟ 💕', 'اشتقنالك! إن شاء الله تكوني بخير، طمنينا عليكِ وعلى البيبي.'),
    ('طمنيني عليكِ 🌸', 'صارلنا كم يوم ما حكينا. كيفك اليوم؟ رفق هون إذا بدك تحكي.'),
    ('كيفك يا غالية؟ 💗', 'إن شاء الله إنتِ والبيبي بخير. افتحي نبض وطمنينا عليكِ.'),
  ];

  Future<void> _scheduleCheckin() async {
    await _plugin.cancel(_checkinId);
    if (!checkinOn || ProfileStore.instance.lmp == null) return;
    final now = DateTime.now();
    final at = DateTime(now.year, now.month, now.day + checkinDays, hour + 1);
    final c = _checkins[now.day % _checkins.length];
    await _schedule(_checkinId, c.$1, c.$2, at, payload: 'checkin');
  }

  Future<void> _schedule(int id, String title, String body, DateTime at, {bool appt = false, String payload = 'tips'}) =>
      _plugin.zonedSchedule(
        id,
        title,
        body,
        // الوقت المحلي بنحوّله للحظة مطلقة، فما بنحتاج نعرف المنطقة الزمنية
        tz.TZDateTime.from(at, tz.UTC),
        _detailsFor(body, appt: appt),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
        payload: payload,
      );
}
