import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/booking_models.dart';
import 'profile_store.dart';

/// واجهة الحجوزات اللي بتستخدمها الشاشات.
/// هلأ الشغل كله "تجريبي" على الجوال (LocalBookingService).
/// دانا أبو العيش بتعمل نسخة حقيقية بنفس الدوال (مثلاً ApiBookingService)
/// وبنغيّر سطر واحد: `BookingService.instance = ApiBookingService();`
abstract class BookingService extends ChangeNotifier {
  static BookingService instance = LocalBookingService();

  /// true طول ما البيانات تجريبية (بنبيّن "نموذج" بالواجهات)
  bool get isSample;

  Future<List<Doctor>> doctors({required String specialty, String? area, SessionType? type, String query = ''});
  Future<Doctor?> doctor(String id);

  /// المواعيد الفاضية لدكتورة بيوم معيّن
  Future<List<DateTime>> freeSlots(String doctorId, DateTime day);

  Future<Booking> create({
    required String specialty,
    required SessionType type,
    required String phone,
    Doctor? doctor,
    DateTime? at,
    DateTime? preferredDay,
    DayPart? preferredPart,
    String note = '',
  });

  Future<List<Booking>> myBookings();
  Future<void> cancel(String bookingId, String reason);
  Future<Booking> reschedule(String bookingId, {DateTime? at, DateTime? preferredDay, DayPart? preferredPart});

  /// آخر رقم استخدمته للتواصل (عشان ما تكتبه كل مرة)
  Future<String?> savedPhone();
}

/// نسخة تجريبية: دكاترة "نموذج"، والحجوزات بتنحفظ على الجوال.
class LocalBookingService extends BookingService {
  static const _kBookings = 'nabd_bookings_v1';
  static const _kPhone = 'nabd_contact_phone';

  @override
  bool get isSample => true;

  static const _doctors = <Doctor>[
    Doctor(
      id: 'd1',
      hours: 'السبت – الخميس · 9 الصبح – 2 الظهر',
      name: 'د. ريم الشريف',
      specialty: 'obgyn',
      area: 'خانيونس',
      clinic: 'عيادة الأمل للنساء والتوليد',
      about: 'متابعة الحمل والسونار، وخبرة بمتابعة الحمل بالظروف الصعبة.',
      types: {SessionType.voice, SessionType.visit},
      sample: true,
    ),
    Doctor(
      id: 'd2',
      hours: 'السبت – الأربعاء · 8 الصبح – 1 الظهر',
      name: 'د. سماح عودة',
      specialty: 'obgyn',
      area: 'دير البلح',
      clinic: 'مركز الرعاية الأولية',
      about: 'رعاية الحمل والاستشارات النسائية.',
      types: {SessionType.visit},
      sample: true,
    ),
    Doctor(
      id: 'd3',
      hours: 'الأحد – الخميس · 10 الصبح – 3 الظهر',
      name: 'د. هبة النجار',
      specialty: 'obgyn',
      area: 'مدينة غزة',
      clinic: 'نقطة طبية متنقلة',
      about: 'متابعة الحمل والكشف المبكر عن المضاعفات.',
      types: {SessionType.voice},
      sample: true,
    ),
    Doctor(
      id: 'm1',
      hours: 'كل يوم ما عدا الجمعة · 9 الصبح – 5 المسا',
      name: 'آمنة حمدان',
      specialty: 'midwife',
      area: 'المواصي',
      clinic: 'نقطة رعاية الأمومة',
      about: 'قابلة قانونية، بتساعد بأسئلة الحمل والتحضير للولادة والرضاعة.',
      types: {SessionType.voice, SessionType.visit},
      sample: true,
    ),
    Doctor(
      id: 'm2',
      hours: 'السبت – الخميس · 8 الصبح – 2 الظهر',
      name: 'نور أبو شمالة',
      specialty: 'midwife',
      area: 'النصيرات',
      clinic: 'مركز صحي',
      about: 'متابعة الحمل والتثقيف قبل الولادة.',
      types: {SessionType.visit},
      sample: true,
    ),
    Doctor(
      id: 'p1',
      hours: 'السبت – الخميس · 10 الصبح – 6 المسا',
      name: 'لينا مصلح',
      specialty: 'psych',
      area: 'خانيونس',
      clinic: 'مؤسسة دعم نفسي',
      about: 'أخصائية نفسية، بتدعم الحوامل بالقلق والخوف والضغط. الجلسات سرّية.',
      types: {SessionType.voice},
      sample: true,
    ),
    Doctor(
      id: 'p2',
      hours: 'الأحد – الخميس · 9 الصبح – 4 العصر',
      name: 'رنا قديح',
      specialty: 'psych',
      area: 'دير البلح',
      clinic: 'مؤسسة دعم نفسي',
      about: 'دعم نفسي فردي، وتمارين للتعامل مع التوتر وقلة النوم.',
      types: {SessionType.voice, SessionType.visit},
      sample: true,
    ),
  ];

  List<Booking>? _cache;

  Future<List<Booking>> _load() async {
    if (_cache != null) return _cache!;
    final p = await SharedPreferences.getInstance();
    final raw = p.getStringList(_kBookings) ?? [];
    _cache = raw.map((e) => Booking.fromJson(jsonDecode(e) as Map<String, dynamic>)).toList();
    return _cache!;
  }

  Future<void> _save() async {
    final p = await SharedPreferences.getInstance();
    await p.setStringList(_kBookings, _cache!.map((b) => jsonEncode(b.toJson())).toList());
    notifyListeners();
  }

  @override
  Future<List<Doctor>> doctors({required String specialty, String? area, SessionType? type, String query = ''}) async {
    await Future.delayed(const Duration(milliseconds: 250)); // كأنه سيرفر
    return _doctors
        .where((d) => d.specialty == specialty)
        .where((d) => area == null || area == areas.first || d.area == area)
        .where((d) => type == null || d.types.contains(type))
        .where((d) => query.isEmpty || d.name.contains(query) || d.clinic.contains(query))
        .toList();
  }

  @override
  Future<Doctor?> doctor(String id) async {
    for (final d in _doctors) {
      if (d.id == id) return d;
    }
    return null;
  }

  @override
  Future<List<DateTime>> freeSlots(String doctorId, DateTime day) async {
    await Future.delayed(const Duration(milliseconds: 150));
    // جدول تجريبي: الجمعة ما في دوام، وكل دكتورة إلها ساعات مختلفة شوي
    if (day.weekday == DateTime.friday) return [];
    final seed = doctorId.codeUnits.fold<int>(0, (a, b) => a + b) + day.day;
    final hours = [9, 10, 11, 12, 13, 14, 16, 17];
    final taken = (await _load())
        .where((b) => b.doctorId == doctorId && b.at != null && b.status != BookingStatus.cancelled)
        .map((b) => b.at!)
        .toSet();
    final now = DateTime.now();
    return [
      for (var i = 0; i < hours.length; i++)
        if ((seed + i) % 3 != 0) DateTime(day.year, day.month, day.day, hours[i], (seed + i).isEven ? 0 : 30),
    ].where((t) => t.isAfter(now) && !taken.contains(t)).toList();
  }

  @override
  Future<Booking> create({
    required String specialty,
    required SessionType type,
    required String phone,
    Doctor? doctor,
    DateTime? at,
    DateTime? preferredDay,
    DayPart? preferredPart,
    String note = '',
  }) async {
    await Future.delayed(const Duration(milliseconds: 400));
    final list = await _load();
    // ما في حجزين بنفس الموعد عند نفس الدكتورة
    if (doctor != null && at != null) {
      final clash = list.any((b) => b.doctorId == doctor.id && b.at == at && b.status != BookingStatus.cancelled);
      if (clash) throw StateError('هالموعد انحجز، اختاري وقت تاني');
    }
    final b = Booking(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      specialty: specialty,
      type: type,
      phone: phone,
      createdAt: DateTime.now(),
      doctorId: doctor?.id,
      doctorName: doctor?.name,
      clinic: doctor?.clinic,
      at: at,
      preferredDay: preferredDay,
      preferredPart: preferredPart,
      note: note,
    );
    list.add(b);
    final p = await SharedPreferences.getInstance();
    await p.setString(_kPhone, phone);
    await _save();
    _simulateConfirm(b);
    return b;
  }

  /// تجريبي بس: العيادة "بتأكد" الحجز بعد كم ثانية، عشان العرض
  void _simulateConfirm(Booking b) {
    Future.delayed(const Duration(seconds: 8), () async {
      if (b.status != BookingStatus.pending) return;
      b.status = BookingStatus.confirmed;
      await _save();
      final at = b.at;
      if (at != null) {
        final cur = ProfileStore.instance.nextAppointment;
        if (cur == null || cur.isBefore(DateTime.now()) || at.isBefore(cur)) {
          await ProfileStore.instance.setNextAppointment(at);
        }
      }
    });
  }

  @override
  Future<List<Booking>> myBookings() async {
    final list = List<Booking>.from(await _load());
    list.sort((a, b) => a.when.compareTo(b.when));
    return list;
  }

  @override
  Future<void> cancel(String bookingId, String reason) async {
    final list = await _load();
    final b = list.firstWhere((x) => x.id == bookingId);
    b.status = BookingStatus.cancelled;
    b.cancelReason = reason;
    await _save();
  }

  @override
  Future<Booking> reschedule(String bookingId, {DateTime? at, DateTime? preferredDay, DayPart? preferredPart}) async {
    final list = await _load();
    final i = list.indexWhere((x) => x.id == bookingId);
    final old = list[i];
    final b = Booking(
      id: old.id,
      specialty: old.specialty,
      type: old.type,
      phone: old.phone,
      createdAt: old.createdAt,
      doctorId: old.doctorId,
      doctorName: old.doctorName,
      clinic: old.clinic,
      at: at ?? old.at,
      preferredDay: preferredDay ?? old.preferredDay,
      preferredPart: preferredPart ?? old.preferredPart,
      note: old.note,
    ); // تغيير الموعد بيرجّع الحجز "بانتظار التأكيد"
    list[i] = b;
    await _save();
    _simulateConfirm(b);
    return b;
  }

  @override
  Future<String?> savedPhone() async => (await SharedPreferences.getInstance()).getString(_kPhone);
}
