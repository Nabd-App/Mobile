import '../data/care_places.dart';

/// أماكن الرعاية. هلأ نموذج (LocalCareService).
/// الباك إند بيعمل نسخة حقيقية بنفس الدوال، وبنغيّر سطر واحد:
/// `CareService.instance = ApiCareService();`
abstract class CareService {
  static CareService instance = LocalCareService();

  bool get isSample;

  /// الأماكن (الأقرب أول إذا في موقع)، مع بحث بالاسم أو الخدمة
  Future<List<CarePlace>> places({String query = '', double? lat, double? lng});
}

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
