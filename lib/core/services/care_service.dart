import 'package:cloud_firestore/cloud_firestore.dart';

import '../data/care_places.dart';

/// أماكن الرعاية.
/// النسخة الحقيقية بتقرأ من درج care_places بـ Firestore.
/// النسخة التجريبية (LocalCareService) ضلّت موجودة للتجربة بدون سيرفر.
abstract class CareService {
  static CareService instance = FirestoreCareService();

  bool get isSample;

  /// الأماكن (الأقرب أول إذا في موقع)، مع بحث بالاسم أو الخدمة
  Future<List<CarePlace>> places({String query = '', double? lat, double? lng});
}

class FirestoreCareService implements CareService {
  final _db = FirebaseFirestore.instance;
  bool _sample = true;

  /// نسخة تجريبية إذا ولا مكان موثّق لسا
  @override
  bool get isSample => _sample;

  @override
  Future<List<CarePlace>> places({String query = '', double? lat, double? lng}) async {
    // بدون نت، Firestore بيرجّع آخر نسخة محفوظة على الجوال
    final snap = await _db.collection('care_places').get();
    final list = snap.docs.map((d) => _fromDoc(d.data())).toList();
    _sample = list.every((p) => !p.verified);
    final q = query.trim();
    // TODO: ترتيب حسب الأقرب لما يكون في lat و lng
    return list
        .where((p) => q.isEmpty || p.name.contains(q) || p.services.any((s) => s.contains(q)))
        .toList();
  }

  /// بنحوّل ورقة Firestore لـ CarePlace اللي بتفهمه شاشات ملك
  CarePlace _fromDoc(Map<String, dynamic> m) => CarePlace(
        name: m['name'] as String? ?? '',
        kind: m['kind'] as String? ?? '',
        services: List<String>.from(m['services'] as List? ?? const []),
        address: m['address'] as String?,
        phone: m['phone'] as String?,
        lat: (m['lat'] as num?)?.toDouble(),
        lng: (m['lng'] as num?)?.toDouble(),
        updatedAt: (m['updatedAt'] as Timestamp?)?.toDate(),
        verified: m['verified'] as bool? ?? false,
      );
}

/// النسخة التجريبية القديمة (بيانات على الجوال)
class LocalCareService implements CareService {
  @override
  bool get isSample => true;

  @override
  Future<List<CarePlace>> places({String query = '', double? lat, double? lng}) async {
    await Future.delayed(const Duration(milliseconds: 200));
    return carePlacesSample
        .where((p) => query.isEmpty || p.name.contains(query) || p.services.any((s) => s.contains(query)))
        .toList();
  }
}