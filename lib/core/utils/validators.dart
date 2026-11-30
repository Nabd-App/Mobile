/// فحص المدخلات برسائل عربية
class Validators {
  static String? required(String? v, [String field = 'هذا الحقل']) =>
      (v == null || v.trim().isEmpty) ? '$field مطلوب' : null;

  static String? email(String? v) {
    if (v == null || v.trim().isEmpty) return 'البريد الإلكتروني مطلوب';
    final ok = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v.trim());
    return ok ? null : 'اكتبي بريدًا إلكترونيًا صحيحًا';
  }

  static String? password(String? v) {
    if (v == null || v.isEmpty) return 'كلمة المرور مطلوبة';
    if (v.length < 8) return 'كلمة المرور ثمانية أحرف على الأقل';
    return null;
  }

  static String? phone(String? v) {
    if (v == null || v.trim().isEmpty) return 'رقم الهاتف مطلوب';
    final digits = v.replaceAll(RegExp(r'[^0-9]'), '');
    // أرقام جوال وأوريدو بفلسطين: 059 أو 056، عشر خانات
    return RegExp(r'^05\d{8}$').hasMatch(digits) ? null : 'اكتبي رقمًا صحيحًا مثل 0591234567';
  }

  static String? Function(String?) match(String Function() other) =>
      (v) => v != other() ? 'كلمتا المرور غير متطابقتين' : null;
}
