import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// خدمة الحساب.
/// هلأ هي تجريبية (بتقبل أي بيانات صحيحة الشكل) عشان نجرب الشاشات،
/// بس بتحفظ الجلسة والمعلومات على الجوال، فما بترجع على صفحة الدخول كل مرة.
/// لما يجهز الباك إند (دانا أبو العيش) بنغيّر هالملف بس، والشاشات بتضل زي ما هي.
class AuthService extends ChangeNotifier {
  AuthService._();
  static final instance = AuthService._();

  static const _kSigned = 'nabd_signed_in';
  static const _kName = 'nabd_user_name';
  static const _kPhone = 'nabd_user_phone';
  static const _kEmail = 'nabd_user_email';

  bool signedIn = false;
  String? fullName;
  String? phone;
  String? email;

  /// الاسم الأول (للترحيب)
  String? get currentUserName {
    final n = (fullName ?? '').trim();
    return n.isEmpty ? null : n.split(' ').first;
  }

  Future<void> load() async {
    final p = await SharedPreferences.getInstance();
    signedIn = p.getBool(_kSigned) ?? false;
    fullName = p.getString(_kName);
    phone = p.getString(_kPhone);
    email = p.getString(_kEmail);
  }

  Future<void> _fakeDelay() => Future.delayed(const Duration(milliseconds: 800));

  Future<void> _persist() async {
    final p = await SharedPreferences.getInstance();
    await p.setBool(_kSigned, signedIn);
    for (final (k, v) in [(_kName, fullName), (_kPhone, phone), (_kEmail, email)]) {
      v == null ? await p.remove(k) : await p.setString(k, v);
    }
    notifyListeners();
  }

  Future<void> signIn({required String email, required String password}) async {
    await _fakeDelay();
    this.email = email.trim();
    fullName ??= email.split('@').first;
    signedIn = true;
    await _persist();
  }

  Future<void> signUp({
    required String name,
    required String phone,
    required String email,
    required String password,
  }) async {
    await _fakeDelay();
    fullName = name.trim();
    this.phone = phone.trim();
    this.email = email.trim();
    signedIn = true;
    await _persist();
  }

  Future<void> sendResetCode(String email) => _fakeDelay();

  /// بالنسخة التجريبية أي رمز من 4 أرقام مقبول
  Future<bool> verifyCode(String code) async {
    await _fakeDelay();
    return RegExp(r'^\d{4}$').hasMatch(code);
  }

  Future<void> setNewPassword(String password) => _fakeDelay();

  /// تعديل الاسم والرقم
  Future<void> updateProfile({required String name, required String phone}) async {
    await Future.delayed(const Duration(milliseconds: 300));
    fullName = name.trim();
    this.phone = phone.trim();
    await _persist();
  }

  Future<void> signOut() async {
    signedIn = false;
    await _persist();
  }

  /// حذف الحساب: بيمسح كل بياناتها عن الجوال.
  /// TODO(backend): كمان لازم ينحذف الحساب وكل بياناته وحجوزاته من السيرفر.
  Future<void> deleteAccount() async {
    await _fakeDelay();
    final p = await SharedPreferences.getInstance();
    final seenOnboarding = p.getBool('onboarding_seen') ?? false;
    await p.clear();
    // التعريف بالتطبيق مش بيانات شخصية، فبنخليه ما يرجع يطلع
    if (seenOnboarding) await p.setBool('onboarding_seen', true);
    signedIn = false;
    fullName = phone = email = null;
    notifyListeners();
  }
}
