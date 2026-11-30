/// نماذج الحجوزات. نفس الحقول اللي لازم يرجّعها الباك إند (انظري SETUP.md ← الحجوزات).

enum SessionType { voice, visit }

extension SessionTypeX on SessionType {
  String get label => this == SessionType.voice ? 'مكالمة صوتية' : 'زيارة بالعيادة';
  String get id => name;
  static SessionType parse(String? s) => s == 'visit' ? SessionType.visit : SessionType.voice;
}

enum BookingStatus { pending, confirmed, cancelled, done }

extension BookingStatusX on BookingStatus {
  String get label => switch (this) {
        BookingStatus.pending => 'بانتظار التأكيد',
        BookingStatus.confirmed => 'مؤكد',
        BookingStatus.cancelled => 'ملغي',
        BookingStatus.done => 'تمّ',
      };
  static BookingStatus parse(String? s) =>
      BookingStatus.values.firstWhere((v) => v.name == s, orElse: () => BookingStatus.pending);
}

/// الفترة لما تختار "أول أخصائية متاحة"
enum DayPart { morning, noon, evening }

extension DayPartX on DayPart {
  String get label => const ['الصبح', 'الظهر', 'المسا'][index];
  static DayPart parse(String? s) => DayPart.values.firstWhere((v) => v.name == s, orElse: () => DayPart.morning);
}

class Specialty {
  const Specialty(this.id, this.name, this.desc);
  final String id;
  final String name;
  final String desc;
}

const specialtiesList = [
  Specialty('obgyn', 'طبيبة نسائية وتوليد', 'متابعة الحمل وأي إشي مقلقك'),
  Specialty('midwife', 'قابلة', 'أسئلة الحمل والولادة والرضاعة'),
  Specialty('psych', 'أخصائية نفسية', 'دعم نفسي: قلق، حزن، خوف، أو ضغط'),
];

Specialty specialtyOf(String id) => specialtiesList.firstWhere((s) => s.id == id, orElse: () => specialtiesList.first);

const areas = ['كل المناطق', 'مدينة غزة', 'النصيرات', 'دير البلح', 'خانيونس', 'المواصي'];

class Doctor {
  const Doctor({
    required this.id,
    required this.name,
    required this.specialty,
    required this.area,
    required this.clinic,
    required this.about,
    required this.types,
    this.verified = true,
    this.sample = false,
    this.phone,
    this.hours,
    this.lat,
    this.lng,
  });

  final String id;
  final String name;
  final String specialty; // obgyn | midwife | psych
  final String area;
  final String clinic; // العيادة أو المؤسسة
  final String about;
  final Set<SessionType> types;
  final bool verified;

  /// بيانات تجريبية للعرض
  final bool sample;
  final String? phone;

  /// أيام وساعات الدوام، مثلاً "السبت – الخميس · 9 الصبح – 2 الظهر"
  final String? hours;

  /// موقع العيادة (للاتجاهات)
  final double? lat;
  final double? lng;

  String get initials {
    final parts = name.replaceAll('د. ', '').trim().split(' ');
    return parts.first.isEmpty ? '؟' : parts.first.substring(0, 1);
  }
}

class Booking {
  Booking({
    required this.id,
    required this.specialty,
    required this.type,
    required this.phone,
    required this.createdAt,
    this.doctorId,
    this.doctorName,
    this.clinic,
    this.at,
    this.preferredDay,
    this.preferredPart,
    this.note = '',
    this.status = BookingStatus.pending,
    this.cancelReason,
  });

  final String id;
  final String specialty;
  final SessionType type;
  final String phone;
  final DateTime createdAt;

  /// null = "أول أخصائية متاحة" (الجهة بتعيّن الأخصائية والوقت)
  final String? doctorId;
  final String? doctorName;
  final String? clinic;

  /// الموعد المحدد (لما تختار دكتورة ووقت)
  final DateTime? at;

  /// لما تختار "أول متاحة": اليوم والفترة المفضلين
  final DateTime? preferredDay;
  final DayPart? preferredPart;

  final String note;
  BookingStatus status;
  String? cancelReason;

  bool get isFirstAvailable => doctorId == null;

  /// تاريخ للترتيب (الموعد أو اليوم المفضل)
  DateTime get when => at ?? preferredDay ?? createdAt;

  bool get isUpcoming {
    if (status == BookingStatus.cancelled || status == BookingStatus.done) return false;
    final now = DateTime.now();
    final day = DateTime(now.year, now.month, now.day);
    return !when.isBefore(day);
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'specialty': specialty,
        'type': type.id,
        'phone': phone,
        'createdAt': createdAt.toIso8601String(),
        'doctorId': doctorId,
        'doctorName': doctorName,
        'clinic': clinic,
        'at': at?.toIso8601String(),
        'preferredDay': preferredDay?.toIso8601String(),
        'preferredPart': preferredPart?.name,
        'note': note,
        'status': status.name,
        'cancelReason': cancelReason,
      };

  factory Booking.fromJson(Map<String, dynamic> j) => Booking(
        id: j['id'] as String,
        specialty: j['specialty'] as String,
        type: SessionTypeX.parse(j['type'] as String?),
        phone: (j['phone'] ?? '') as String,
        createdAt: DateTime.parse(j['createdAt'] as String),
        doctorId: j['doctorId'] as String?,
        doctorName: j['doctorName'] as String?,
        clinic: j['clinic'] as String?,
        at: j['at'] == null ? null : DateTime.parse(j['at'] as String),
        preferredDay: j['preferredDay'] == null ? null : DateTime.parse(j['preferredDay'] as String),
        preferredPart: j['preferredPart'] == null ? null : DayPartX.parse(j['preferredPart'] as String?),
        note: (j['note'] ?? '') as String,
        status: BookingStatusX.parse(j['status'] as String?),
        cancelReason: j['cancelReason'] as String?,
      );
}

/// نصوص التواريخ بالعربي
class BookingFmt {
  static const _days = ['الإثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة', 'السبت', 'الأحد'];
  static const _months = [
    'كانون الثاني', 'شباط', 'آذار', 'نيسان', 'أيار', 'حزيران',
    'تموز', 'آب', 'أيلول', 'تشرين الأول', 'تشرين الثاني', 'كانون الأول',
  ];

  static String weekday(DateTime d) => _days[d.weekday - 1];
  static String date(DateTime d) => '${weekday(d)} ${d.day} ${_months[d.month - 1]}';
  static String time(DateTime d) {
    final h = d.hour % 12 == 0 ? 12 : d.hour % 12;
    final part = d.hour < 12 ? 'الصبح' : (d.hour < 17 ? 'الظهر' : 'المسا');
    final m = d.minute.toString().padLeft(2, '0');
    return '$h:$m $part';
  }

  static String when(Booking b) {
    if (b.at != null) return '${date(b.at!)} · ${time(b.at!)}';
    if (b.preferredDay != null) return '${date(b.preferredDay!)} · ${b.preferredPart?.label ?? ''} (وقت مفضّل)';
    return 'بانتظار تحديد الموعد';
  }
}
