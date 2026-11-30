/// أماكن الرعاية القريبة.
/// ⚠️ هلأ بيانات "نموذج" بس. الأماكن الحقيقية بتنضاف من مصدر رسمي
/// (وزارة الصحة، الأونروا، OCHA، الشركاء) بعد التحقق، وبتوصل من السيرفر.
class CarePlace {
  const CarePlace({
    required this.name,
    required this.kind,
    required this.services,
    this.address,
    this.phone,
    this.lat,
    this.lng,
    this.updatedAt,
    this.verified = false,
  });

  final String name;
  final String kind; // مركز رعاية، نقطة طبية، مستشفى
  final List<String> services;
  final String? address;
  final String? phone;
  final double? lat;
  final double? lng;
  final DateTime? updatedAt;

  /// false = نموذج غير منشور، بنخفي الاتصال والاتجاهات
  final bool verified;

  String get servicesLine => services.join(' و');
}

const carePlacesSample = <CarePlace>[
  CarePlace(name: 'مركز رعاية موثّق – نموذج', kind: 'مركز رعاية', services: ['متابعة حمل', 'استشارات عامة']),
  CarePlace(name: 'نقطة طبية معتمدة – نموذج', kind: 'نقطة طبية', services: ['رعاية أمومة أولية']),
  CarePlace(name: 'نقطة طبية معتمدة – نموذج', kind: 'نقطة طبية', services: ['رعاية أمومة أولية', 'استشارة قابلة']),
  CarePlace(name: 'مستشفى ميداني – نموذج', kind: 'مستشفى', services: ['طوارئ', 'قسم ولادة']),
  CarePlace(name: 'نقطة طبية معتمدة – نموذج', kind: 'نقطة طبية', services: ['رعاية أمومة أولية']),
];
