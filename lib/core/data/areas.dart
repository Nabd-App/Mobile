/// مناطق قطاع غزة: المحافظات والمناطق جوّاها.
/// بنستخدمها عشان:
///  1) نعرف وين الأمهات موجودات (إحصائيات مجمّعة للمؤسسات، بدون أسماء)
///  2) نعرض للأم الفعاليات وأماكن الرعاية القريبة منها أول
///
/// لو بدكم تضيفوا منطقة، ضيفوها هون بس، وكل الشاشات بتتحدّث لحالها.
class Governorate {
  const Governorate(this.id, this.name, this.localities);
  final String id;
  final String name;
  final List<String> localities;
}

class Areas {
  static const all = <Governorate>[
    Governorate('north', 'شمال غزة', ['جباليا', 'بيت لاهيا', 'بيت حانون']),
    Governorate('gaza', 'غزة', ['مدينة غزة', 'الشاطئ', 'الشجاعية', 'الزيتون', 'تل الهوى', 'الرمال', 'الشيخ رضوان']),
    Governorate('middle', 'الوسطى', ['دير البلح', 'النصيرات', 'البريج', 'المغازي', 'الزوايدة']),
    Governorate('khanyounis', 'خانيونس', ['خانيونس', 'المواصي', 'بني سهيلا', 'عبسان', 'القرارة', 'خزاعة']),
    Governorate('rafah', 'رفح', ['رفح']),
  ];

  static Governorate? byId(String? id) {
    for (final g in all) {
      if (g.id == id) return g;
    }
    return null;
  }

  /// "دير البلح، الوسطى"
  static String label(String? govId, String? locality) {
    final g = byId(govId);
    if (g == null) return 'ما حدّدتِ منطقتك';
    if (locality == null || locality == g.name) return g.name;
    return '$locality، ${g.name}';
  }
}
