import 'package:flutter/material.dart';

/// ألوان نبض مأخوذة من تصاميم Figma مباشرة
class AppColors {
  // الوردي
  static const rose = Color(0xFFE1738D); // الأساسي: الروابط، المؤقت، أيقونات
  static const roseDeep = Color(0xFFC85372); // "أهلاً بكِ في نبض"، النجمة، أيقونة القفل
  static const roseSoft = Color(0xFFFCEFF2); // خلفية مربع الأيقونة
  static const roseDigit = Color(0xFFEEB5C2); // أرقام رمز التحقق
  static const peachText = Color(0xFFE09E92); // "أعد إرسال رمز التحقق"
  static const buttonTop = Color(0xFFE67D95);
  static const buttonBottom = Color(0xFFDC6884);

  // النصوص
  static const text = Color(0xFF252532); // العناوين والتسميات
  static const textMuted = Color(0xFF858590); // الوصف تحت العنوان
  static const textHint = Color(0xFF9E9DA5); // النص داخل الحقول
  static const textSoft = Color(0xFF94939D); // "ليس لديكِ حساب؟" و"تذكّريني"

  // الحقول
  static const field = Color(0xFFFBF9F9);
  static const fieldBorder = Color(0xFFEDE7E9);

  // ألوان تانية من التصميم
  static const link = Color(0xFF4080BF); // "نسيتِ كلمة المرور؟"
  static const checkbox = Color(0xFF289AFF); // مربع الموافقة
  static const background = Colors.white;
  static const backgroundEnd = Color(0xFFFCF2F4);
  static const error = Color(0xFFD64545);

  static const primary = rose;

  static const buttonGradient = LinearGradient(
    colors: [buttonTop, buttonBottom],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const pageGradient = LinearGradient(
    colors: [background, backgroundEnd],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
}
