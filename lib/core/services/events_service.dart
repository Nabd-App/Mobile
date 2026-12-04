import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
/// الندوات والفعاليات اللي بتعملها العيادات والمؤسسات للحوامل.
/// العيادة أو المؤسسة بتضيف الفعالية من لوحتها، وبتوصل للأمهات بالتطبيق.

enum EventKind { talk, workshop, medicalDay, support }

extension EventKindX on EventKind {
  String get label => switch (this) {
        EventKind.talk => 'ندوة توعوية',
        EventKind.workshop => 'ورشة عملية',
        EventKind.medicalDay => 'يوم طبي',
        EventKind.support => 'جلسة دعم',
      };
}

enum OrganizerType { clinic, institution }

class NabdEvent {
  const NabdEvent({
    required this.id,
    required this.title,
    required this.kind,
    required this.organizer,
    required this.organizerType,
    required this.governorateId,
    required this.locality,
    required this.place,
    required this.start,
    required this.durationMin,
    required this.about,
    this.online = false,
    this.seats,
    this.taken = 0,
    this.forWeeks,
    this.bring = const [],
    this.verified = true,
  });

  final String id;
  final String title;
  final EventKind kind;
  final String organizer;
  final OrganizerType organizerType;
  final String governorateId;
  final String locality;
  final String place;
  final DateTime start;
  final int durationMin;
  final String about;
  final bool online;

  /// عدد الأماكن (null = مفتوح)
  final int? seats;
  final int taken;

  /// مناسبة لأسابيع معيّنة (مثلاً تحضير للولادة من 28 لـ 42)
  final (int, int)? forWeeks;

  /// شو تجيب معها
  final List<String> bring;
  final bool verified;

  int? get left => seats == null ? null : (seats! - taken).clamp(0, seats!).toInt();
  bool get full => left == 0;
  DateTime get end => start.add(Duration(minutes: durationMin));
}

/// واجهة الفعاليات. نفس فكرة BookingService:
/// دانا بتعمل ApiEventsService بنفس الدوال، وبنغيّر سطر واحد.
abstract class EventsService extends ChangeNotifier {
    static EventsService instance = FirestoreEventsService();

  bool get isSample;

  /// الفعاليات الجاية. إذا في منطقة، بترجع اللي بمنطقتها أول.
  Future<List<NabdEvent>> upcoming({String? governorateId});
  Future<NabdEvent?> byId(String id);

  /// التسجيل بالحضور (بيرجع رقم تسجيل بتبرزه بالفعالية)
  Future<String> register(String eventId);
  Future<void> unregister(String eventId);

  /// الفعاليات اللي سجّلت فيها (id ← رقم التسجيل)
  Map<String, String> get myRegistrations;
  Future<void> load();

  /// الفعاليات اللي سجّلت فيها، من الذاكرة (للإشعارات)
  List<NabdEvent> registeredCached();
}

class LocalEventsService extends EventsService {
  static const _kRegs = 'nabd_event_regs_v1';
  final Map<String, String> _regs = {};
  bool _loaded = false;

  @override
  bool get isSample => true;

  @override
  Map<String, String> get myRegistrations => Map.unmodifiable(_regs);

  static DateTime _at(int days, int hour) {
    final n = DateTime.now();
    return DateTime(n.year, n.month, n.day + days, hour);
  }

  static final List<NabdEvent> _events = [
    NabdEvent(
      id: 'e1',
      title: 'التغذية بالحمل بالمتوفّر',
      kind: EventKind.talk,
      organizer: 'مؤسسة صحية شريكة – نموذج',
      organizerType: OrganizerType.institution,
      governorateId: 'middle',
      locality: 'دير البلح',
      place: 'مركز الإيواء – القاعة الرئيسية',
      start: _at(3, 10),
      durationMin: 90,
      about: 'كيف تاخدي الحديد والبروتين من الأكل المتوفّر بالمساعدات، ومتى لازم مكمّلات. في وقت للأسئلة.',
      seats: 40,
      taken: 26,
      bring: ['بطاقة المتابعة إذا معك'],
    ),
    NabdEvent(
      id: 'e2',
      title: 'يوم فحص للحوامل: ضغط وسكر ودم',
      kind: EventKind.medicalDay,
      organizer: 'عيادة شريكة – نموذج',
      organizerType: OrganizerType.clinic,
      governorateId: 'khanyounis',
      locality: 'المواصي',
      place: 'النقطة الطبية – بجانب نقطة توزيع المياه',
      start: _at(5, 9),
      durationMin: 240,
      about: 'فحص ضغط وسكر ونسبة دم، ومتابعة سريعة مع قابلة. الأولوية للي ما عملت متابعة من شهر.',
      seats: 60,
      taken: 41,
      bring: ['الهوية', 'بطاقة المتابعة', 'أي تحاليل قديمة'],
    ),
    NabdEvent(
      id: 'e3',
      title: 'التحضير للولادة: علامات الطلق وشنطة الولادة',
      kind: EventKind.workshop,
      organizer: 'قابلات شريكات – نموذج',
      organizerType: OrganizerType.clinic,
      governorateId: 'middle',
      locality: 'النصيرات',
      place: 'عيادة الحي – الطابق الأرضي',
      start: _at(8, 11),
      durationMin: 120,
      about: 'كيف تفرقي بين الطلق الحقيقي والكاذب، وإمتى تطلعي، وشو تجهّزي بالشنطة. مناسبة من الشهر السابع.',
      seats: 25,
      taken: 25,
      forWeeks: (28, 42),
    ),
    NabdEvent(
      id: 'e4',
      title: 'جلسة دعم نفسي للحوامل',
      kind: EventKind.support,
      organizer: 'مؤسسة دعم نفسي شريكة – نموذج',
      organizerType: OrganizerType.institution,
      governorateId: 'gaza',
      locality: 'مدينة غزة',
      place: 'أونلاين (رابط المكالمة بيوصلك بعد التسجيل)',
      start: _at(2, 17),
      durationMin: 60,
      about: 'جلسة جماعية صغيرة مع أخصائية نفسية: الخوف والقلق بالحمل بظروف الحرب، وتمارين تهدئة بسيطة. خصوصيتك محفوظة.',
      online: true,
      seats: 12,
      taken: 7,
    ),
    NabdEvent(
      id: 'e5',
      title: 'الرضاعة الطبيعية: التحضير من وقت الحمل',
      kind: EventKind.talk,
      organizer: 'مؤسسة صحية شريكة – نموذج',
      organizerType: OrganizerType.institution,
      governorateId: 'rafah',
      locality: 'رفح',
      place: 'مركز صحي – قاعة التوعية',
      start: _at(10, 10),
      durationMin: 90,
      about: 'شو بتحتاجي تعرفي قبل الولادة عشان أول أيام الرضاعة تكون أسهل.',
      forWeeks: (24, 42),
    ),
    NabdEvent(
      id: 'e6',
      title: 'النظافة والوقاية من الالتهابات بالخيام',
      kind: EventKind.workshop,
      organizer: 'مؤسسة إغاثية شريكة – نموذج',
      organizerType: OrganizerType.institution,
      governorateId: 'north',
      locality: 'جباليا',
      place: 'مدرسة إيواء – الساحة',
      start: _at(6, 12),
      durationMin: 60,
      about: 'كيف تحمي حالك من التهابات البول والجلد بقلة المية، مع توزيع حقائب نظافة للحاضرات حسب المتوفّر.',
      seats: 50,
      taken: 12,
    ),
  ];

  @override
  Future<void> load() async {
    if (_loaded) return;
    final p = await SharedPreferences.getInstance();
    for (final s in p.getStringList(_kRegs) ?? const <String>[]) {
      final i = s.indexOf('|');
      if (i > 0) _regs[s.substring(0, i)] = s.substring(i + 1);
    }
    _loaded = true;
  }

  Future<void> _save() async {
    final p = await SharedPreferences.getInstance();
    await p.setStringList(_kRegs, [for (final e in _regs.entries) '${e.key}|${e.value}']);
    notifyListeners();
  }

  @override
  Future<List<NabdEvent>> upcoming({String? governorateId}) async {
    await load();
    await Future.delayed(const Duration(milliseconds: 350));
    final now = DateTime.now();
    final list = _events.where((e) => e.end.isAfter(now)).toList()
      ..sort((a, b) {
        if (governorateId != null) {
          final am = a.governorateId == governorateId, bm = b.governorateId == governorateId;
          if (am != bm) return am ? -1 : 1;
        }
        return a.start.compareTo(b.start);
      });
    return list;
  }

  @override
  Future<NabdEvent?> byId(String id) async {
    for (final e in _events) {
      if (e.id == id) return e;
    }
    return null;
  }

  @override
  Future<String> register(String eventId) async {
    await load();
    await Future.delayed(const Duration(milliseconds: 500));
    final code = 'EV-${(DateTime.now().millisecondsSinceEpoch % 9000 + 1000)}';
    _regs[eventId] = code;
    await _save();
    return code;
  }

  @override
  Future<void> unregister(String eventId) async {
    await load();
    _regs.remove(eventId);
    await _save();
  }

  @override
  List<NabdEvent> registeredCached() => [for (final e in _events) if (_regs.containsKey(e.id)) e];
}


/// النسخة الحقيقية: الفعاليات من درج events بـ Firestore،
/// والتسجيل بورقة events/{id}/registrations/{رقم الأم}.
class FirestoreEventsService extends EventsService {
  static const _kRegs = 'nabd_event_regs_v1';
  final _db = FirebaseFirestore.instance;
  final Map<String, String> _regs = {};
  final Map<String, NabdEvent> _cache = {};
  bool _loaded = false;
  bool _sample = true;

  /// نسخة تجريبية إذا ولا فعالية موثّقة لسا
  @override
  bool get isSample => _sample;

  @override
  Map<String, String> get myRegistrations => Map.unmodifiable(_regs);

  @override
  Future<void> load() async {
    if (_loaded) return;
    final p = await SharedPreferences.getInstance();
    for (final s in p.getStringList(_kRegs) ?? const <String>[]) {
      final i = s.indexOf('|');
      if (i > 0) _regs[s.substring(0, i)] = s.substring(i + 1);
    }
    // تفاصيل الفعاليات اللي سجّلت فيها من ذاكرة الجوال (بدون نت)، عشان التذكيرات
    for (final id in _regs.keys) {
      try {
        final d = await _db.collection('events').doc(id).get(const GetOptions(source: Source.cache));
        final m = d.data();
        if (m != null) _cache[id] = _fromDoc(id, m);
      } catch (_) {}
    }
    _loaded = true;
  }

  Future<void> _save() async {
    final p = await SharedPreferences.getInstance();
    await p.setStringList(_kRegs, [for (final e in _regs.entries) '${e.key}|${e.value}']);
    notifyListeners();
  }

  @override
  Future<List<NabdEvent>> upcoming({String? governorateId}) async {
    await load();
    final now = DateTime.now();
    // الفعاليات من مبارح وطالع (بدون نت بيرجّع آخر نسخة محفوظة)
    final snap = await _db
        .collection('events')
        .where('start', isGreaterThan: Timestamp.fromDate(now.subtract(const Duration(days: 1))))
        .orderBy('start')
        .get();
    final list = [for (final d in snap.docs) _fromDoc(d.id, d.data())]
        .where((e) => e.end.isAfter(now))
        .toList();
    for (final e in list) {
      _cache[e.id] = e;
    }
    _sample = list.every((e) => !e.verified);
    // فعاليات منطقتها أول
    if (governorateId != null) {
      list.sort((a, b) {
        final am = a.governorateId == governorateId, bm = b.governorateId == governorateId;
        if (am != bm) return am ? -1 : 1;
        return a.start.compareTo(b.start);
      });
    }
    return list;
  }

  @override
  Future<NabdEvent?> byId(String id) async {
    if (_cache.containsKey(id)) return _cache[id];
    final d = await _db.collection('events').doc(id).get();
    final m = d.data();
    return m == null ? null : _fromDoc(id, m);
  }

  @override
  Future<String> register(String eventId) async {
    await load();
    if (_regs.containsKey(eventId)) return _regs[eventId]!;
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) throw StateError('لازم تسجّلي دخول أول');
    final ev = _db.collection('events').doc(eventId);
    final reg = ev.collection('registrations').doc(uid);
    final code = 'EV-${Random().nextInt(9000) + 1000}';
    // Transaction: بنتأكد من المقاعد ونحجز بخطوة وحدة، عشان ما تنحجز نفس المقعد مرتين
    await _db.runTransaction((tx) async {
      final data = (await tx.get(ev)).data();
      if (data == null) throw StateError('الفعالية مش موجودة');
      final seats = (data['seats'] as num?)?.toInt();
      final taken = (data['taken'] as num?)?.toInt() ?? 0;
      if (seats != null && taken >= seats) throw StateError('اكتمل العدد');
      tx.update(ev, {'taken': taken + 1});
      tx.set(reg, {'code': code, 'createdAt': FieldValue.serverTimestamp()});
    });
    _regs[eventId] = code;
    await _save();
    return code;
  }

  @override
  Future<void> unregister(String eventId) async {
    await load();
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid != null) {
      final ev = _db.collection('events').doc(eventId);
      final reg = ev.collection('registrations').doc(uid);
      // نرجّع المقعد ونمسح التسجيل بخطوة وحدة
      await _db.runTransaction((tx) async {
        final evData = (await tx.get(ev)).data();
        final regSnap = await tx.get(reg);
        if (!regSnap.exists) return;
        final taken = (evData?['taken'] as num?)?.toInt() ?? 0;
        tx.update(ev, {'taken': taken > 0 ? taken - 1 : 0});
        tx.delete(reg);
      });
    }
    _regs.remove(eventId);
    await _save();
  }

  @override
  List<NabdEvent> registeredCached() =>
      [for (final id in _regs.keys) if (_cache.containsKey(id)) _cache[id]!];

  /// بنحوّل ورقة Firestore لـ NabdEvent اللي بتفهمه شاشات ملك
  NabdEvent _fromDoc(String id, Map<String, dynamic> m) {
    final from = (m['forWeeksFrom'] as num?)?.toInt();
    final to = (m['forWeeksTo'] as num?)?.toInt();
    return NabdEvent(
      id: id,
      title: m['title'] as String? ?? '',
      kind: EventKind.values.firstWhere((k) => k.name == m['kind'], orElse: () => EventKind.talk),
      organizer: m['organizer'] as String? ?? '',
      organizerType: OrganizerType.values
          .firstWhere((t) => t.name == m['organizerType'], orElse: () => OrganizerType.institution),
      governorateId: m['governorateId'] as String? ?? '',
      locality: m['locality'] as String? ?? '',
      place: m['place'] as String? ?? '',
      start: (m['start'] as Timestamp?)?.toDate() ?? DateTime.now(),
      durationMin: (m['durationMin'] as num?)?.toInt() ?? 60,
      about: m['about'] as String? ?? '',
      online: m['online'] as bool? ?? false,
      seats: (m['seats'] as num?)?.toInt(),
      taken: (m['taken'] as num?)?.toInt() ?? 0,
      forWeeks: from != null && to != null ? (from, to) : null,
      bring: List<String>.from(m['bring'] as List? ?? const []),
      verified: m['verified'] as bool? ?? false,
    );
  }
}