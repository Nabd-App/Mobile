import 'dart:async';
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/booking_models.dart';
import 'profile_store.dart';

/// واجهة الحجوزات اللي بتستخدمها الشاشات.
/// هلأ الشغل كله "تجريبي" على الجوال (LocalBookingService).
/// دانا أبو العيش بتعمل نسخة حقيقية بنفس الدوال (مثلاً ApiBookingService)
/// وبنغيّر سطر واحد: `BookingService.instance = ApiBookingService();`
abstract class BookingService extends ChangeNotifier {
    static BookingService instance = FirestoreBookingService();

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


/// النسخة الحقيقية: المختصات من درج doctors، والحجوزات بدرج bookings.
/// منع الحجز المكرر: لكل موعد محجوز ورقة بدرج slot_locks اسمها (المختصة_الوقت).
class FirestoreBookingService extends BookingService {
  static const _kPhone = 'nabd_contact_phone';
  final _db = FirebaseFirestore.instance;
  final Map<String, Map<String, dynamic>> _doctorData = {};
  bool _sample = true;

  /// نسخة تجريبية إذا كل المختصات نموذج
  @override
  bool get isSample => _sample;

  String? get _uid => FirebaseAuth.instance.currentUser?.uid;

  /// مفتاح اليوم للمختصة، مثلاً obgyn1_2026-12-17
  static String _dayKey(String doctorId, DateTime d) =>
      '${doctorId}_${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  /// اسم ورقة القفل لموعد معيّن
  static String _lockId(String doctorId, DateTime at) => '${doctorId}_${at.millisecondsSinceEpoch}';

  Doctor _doctorFrom(String id, Map<String, dynamic> m) => Doctor(
        id: id,
        name: m['name'] as String? ?? '',
        specialty: m['specialty'] as String? ?? '',
        area: m['area'] as String? ?? '',
        clinic: m['clinic'] as String? ?? '',
        about: m['about'] as String? ?? '',
        types: {for (final t in (m['types'] as List? ?? const [])) SessionTypeX.parse(t as String?)},
        verified: m['verified'] as bool? ?? false,
        sample: m['sample'] as bool? ?? false,
        phone: m['phone'] as String?,
        hours: m['hours'] as String?,
        lat: (m['lat'] as num?)?.toDouble(),
        lng: (m['lng'] as num?)?.toDouble(),
      );

  Booking _bookingFrom(String id, Map<String, dynamic> m) => Booking(
        id: id,
        specialty: m['specialty'] as String? ?? '',
        type: SessionTypeX.parse(m['type'] as String?),
        phone: m['phone'] as String? ?? '',
        createdAt: (m['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
        doctorId: m['doctorId'] as String?,
        doctorName: m['doctorName'] as String?,
        clinic: m['clinic'] as String?,
        at: (m['at'] as Timestamp?)?.toDate(),
        preferredDay: (m['preferredDay'] as Timestamp?)?.toDate(),
        preferredPart: m['preferredPart'] == null ? null : DayPartX.parse(m['preferredPart'] as String?),
        note: m['note'] as String? ?? '',
        status: BookingStatusX.parse(m['status'] as String?),
        cancelReason: m['cancelReason'] as String?,
      );

  Future<Map<String, dynamic>?> _doctorMap(String id) async {
    if (_doctorData.containsKey(id)) return _doctorData[id];
    final m = (await _db.collection('doctors').doc(id).get()).data();
    if (m != null) _doctorData[id] = m;
    return m;
  }

  @override
  Future<List<Doctor>> doctors({required String specialty, String? area, SessionType? type, String query = ''}) async {
    final snap = await _db.collection('doctors').where('specialty', isEqualTo: specialty).get();
    final list = <Doctor>[];
    for (final d in snap.docs) {
      _doctorData[d.id] = d.data();
      list.add(_doctorFrom(d.id, d.data()));
    }
    _sample = list.every((d) => d.sample || !d.verified);
    return list
        .where((d) => area == null || area == areas.first || d.area == area)
        .where((d) => type == null || d.types.contains(type))
        .where((d) => query.isEmpty || d.name.contains(query) || d.clinic.contains(query))
        .toList();
  }

  @override
  Future<Doctor?> doctor(String id) async {
    final m = await _doctorMap(id);
    return m == null ? null : _doctorFrom(id, m);
  }

  /// المواعيد الفاضية = ساعات الدوام ناقص المواعيد المقفولة
  @override
  Future<List<DateTime>> freeSlots(String doctorId, DateTime day) async {
    final m = await _doctorMap(doctorId);
    if (m == null) return [];
    final workDays = [for (final w in (m['workDays'] as List? ?? const [6, 7, 1, 2, 3, 4])) (w as num).toInt()];
    if (!workDays.contains(day.weekday)) return [];
    final start = (m['startHour'] as num?)?.toInt() ?? 9;
    final end = (m['endHour'] as num?)?.toInt() ?? 14;
    var step = (m['slotMinutes'] as num?)?.toInt() ?? 30;
    if (step <= 0) step = 30;
    final locks = await _db.collection('slot_locks').where('dayKey', isEqualTo: _dayKey(doctorId, day)).get();
    final taken = {for (final l in locks.docs) (l.data()['at'] as Timestamp).toDate()};
    final now = DateTime.now();
    final last = DateTime(day.year, day.month, day.day, end);
    return [
      for (var t = DateTime(day.year, day.month, day.day, start); t.isBefore(last); t = t.add(Duration(minutes: step)))
        if (t.isAfter(now) && !taken.contains(t)) t,
    ];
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
    final uid = _uid;
    if (uid == null) throw StateError('لازم تسجّلي دخول أول');
    final ref = _db.collection('bookings').doc();
    final clinicId = doctor == null ? null : (await _doctorMap(doctor.id))?['clinicId'] as String?;
    final lockId = doctor != null && at != null ? _lockId(doctor.id, at) : null;
    final data = <String, dynamic>{
      'userId': uid,
      'specialty': specialty,
      'type': type.id,
      'phone': phone,
      'createdAt': Timestamp.fromDate(DateTime.now()),
      'doctorId': doctor?.id,
      'doctorName': doctor?.name,
      'clinic': doctor?.clinic,
      'clinicId': clinicId,
      'at': at == null ? null : Timestamp.fromDate(at),
      'preferredDay': preferredDay == null ? null : Timestamp.fromDate(preferredDay),
      'preferredPart': preferredPart?.name,
      'note': note,
      'status': 'pending',
      'lockId': lockId,
    };
    if (lockId != null) {
      // موعد محدد: بنقفله ونحجز بخطوة وحدة، وإذا مقفول بنرفض
      final lock = _db.collection('slot_locks').doc(lockId);
      await _db.runTransaction((tx) async {
        if ((await tx.get(lock)).exists) throw StateError('هالموعد انحجز، اختاري وقت تاني');
        tx.set(lock, {'doctorId': doctor!.id, 'at': Timestamp.fromDate(at!), 'dayKey': _dayKey(doctor.id, at), 'userId': uid});
        tx.set(ref, data);
      });
    } else {
      // «أول متاحة»: ما في موعد نقفله، فبيتسجّل حتى بدون نت وبيوصل لما يرجع
      unawaited(ref.set(data));
    }
    final p = await SharedPreferences.getInstance();
    await p.setString(_kPhone, phone);
    notifyListeners();
    return _bookingFrom(ref.id, data);
  }

  @override
  Future<List<Booking>> myBookings() async {
    final uid = _uid;
    if (uid == null) return [];
    final snap = await _db.collection('bookings').where('userId', isEqualTo: uid).get();
    final list = [for (final d in snap.docs) _bookingFrom(d.id, d.data())]..sort((a, b) => a.when.compareTo(b.when));
    // أقرب موعد مؤكد بيظهر بالرئيسية
    final now = DateTime.now();
    DateTime? next;
    for (final b in list) {
      if (b.status == BookingStatus.confirmed && b.at != null && b.at!.isAfter(now)) {
        if (next == null || b.at!.isBefore(next)) next = b.at;
      }
    }
    if (next != null) {
      final cur = ProfileStore.instance.nextAppointment;
      if (cur == null || cur.isBefore(now) || next.isBefore(cur)) {
        await ProfileStore.instance.setNextAppointment(next);
      }
    }
    return list;
  }

  @override
  Future<void> cancel(String bookingId, String reason) async {
    final ref = _db.collection('bookings').doc(bookingId);
    final m = (await ref.get()).data();
    final batch = _db.batch();
    batch.update(ref, {'status': 'cancelled', 'cancelReason': reason});
    final lockId = m?['lockId'] as String?;
    if (lockId != null) batch.delete(_db.collection('slot_locks').doc(lockId));
    // بدون نت: الإلغاء بينحفظ على الجوال وبيوصل لحاله لما يرجع النت
    unawaited(batch.commit());
    notifyListeners();
  }

  @override
  Future<Booking> reschedule(String bookingId, {DateTime? at, DateTime? preferredDay, DayPart? preferredPart}) async {
    final uid = _uid;
    if (uid == null) throw StateError('لازم تسجّلي دخول أول');
    final ref = _db.collection('bookings').doc(bookingId);
    final old = (await ref.get()).data();
    if (old == null) throw StateError('الحجز مش موجود');
    final doctorId = old['doctorId'] as String?;
    final oldLock = old['lockId'] as String?;
    final newLock = doctorId != null && at != null ? _lockId(doctorId, at) : null;
    // تغيير الموعد بيرجّع الحجز «بانتظار التأكيد»
    final changes = <String, dynamic>{
      'status': 'pending',
      'at': at == null ? old['at'] : Timestamp.fromDate(at),
      'preferredDay': preferredDay == null ? old['preferredDay'] : Timestamp.fromDate(preferredDay),
      'preferredPart': preferredPart?.name ?? old['preferredPart'],
      'lockId': newLock ?? oldLock,
    };
    await _db.runTransaction((tx) async {
      if (newLock != null && newLock != oldLock) {
        final lock = _db.collection('slot_locks').doc(newLock);
        if ((await tx.get(lock)).exists) throw StateError('هالموعد انحجز، اختاري وقت تاني');
        tx.set(lock, {'doctorId': doctorId, 'at': Timestamp.fromDate(at!), 'dayKey': _dayKey(doctorId!, at), 'userId': uid});
        if (oldLock != null) tx.delete(_db.collection('slot_locks').doc(oldLock));
      }
      tx.update(ref, changes);
    });
    notifyListeners();
    return _bookingFrom(bookingId, {...old, ...changes});
  }

  @override
  Future<String?> savedPhone() async => (await SharedPreferences.getInstance()).getString(_kPhone);
}