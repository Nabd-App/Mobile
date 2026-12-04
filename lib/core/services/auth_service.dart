import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'profile_store.dart';

/// خطأ بالحساب، برسالة عربية جاهزة تنعرض للأم.
class AuthError implements Exception {
  const AuthError(this.message);
  final String message;
  @override
  String toString() => message;
}

/// خدمة الحساب، موصولة بـ Firebase.
/// الاسم والرقم بينحفظوا كمان على الجوال، فبيظهروا حتى بدون نت.
/// تاريخ الحمل وشخص الطوارئ ومحادثات رفق ما بيطلعوا على السيرفر أبداً.
class AuthService extends ChangeNotifier {
  AuthService._();
  static final instance = AuthService._();

  final _auth = FirebaseAuth.instance;
  final _db = FirebaseFirestore.instance;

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

  /// ورقة الأم بدرج users
  DocumentReference<Map<String, dynamic>> _userDoc(String uid) =>
      _db.collection('users').doc(uid);

  Future<void> load() async {
    final p = await SharedPreferences.getInstance();
    fullName = p.getString(_kName);
    phone = p.getString(_kPhone);
    email = p.getString(_kEmail);
    // Firebase بيتذكر الجلسة على الجوال، فبتضل داخلة حتى بدون نت
    signedIn = _auth.currentUser != null;
  }

  Future<void> _persist() async {
    final p = await SharedPreferences.getInstance();
    for (final (k, v) in [(_kName, fullName), (_kPhone, phone), (_kEmail, email)]) {
      v == null ? await p.remove(k) : await p.setString(k, v);
    }
    notifyListeners();
  }

  Future<void> signIn({required String email, required String password}) async {
    try {
      final cred = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      this.email = email.trim();
      fullName = null;
      phone = null;
      // نجيب الاسم والرقم من السيرفر
      try {
        final data = (await _userDoc(cred.user!.uid).get()).data();
        fullName = data?['name'] as String?;
        phone = data?['phone'] as String?;
      } catch (_) {
        // لو صار خطأ بنكمّل، الدخول نفسه نجح
      }
      fullName ??= cred.user!.displayName ?? this.email!.split('@').first;
      signedIn = true;
      await _persist();
    } on FirebaseAuthException catch (e) {
      throw AuthError(_message(e));
    }
  }

  Future<void> signUp({
    required String name,
    required String phone,
    required String email,
    required String password,
  }) async {
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      await cred.user!.updateDisplayName(name.trim());
      await _userDoc(cred.user!.uid).set({
        'name': name.trim(),
        'phone': phone.trim(),
        'email': email.trim(),
        'createdAt': FieldValue.serverTimestamp(),
      });
      fullName = name.trim();
      this.phone = phone.trim();
      this.email = email.trim();
      signedIn = true;
      await _persist();
    } on FirebaseAuthException catch (e) {
      throw AuthError(_message(e));
    }
  }

  /// بيبعت رابط تغيير كلمة المرور على الإيميل.
  Future<void> sendResetCode(String email) async {
    try {
      await _auth.setLanguageCode('ar');
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (e) {
      throw AuthError(_message(e));
    }
  }

  /// TODO(ملك + دانا): Firebase بيبعت رابط مش رمز من 4 أرقام،
  /// فشاشتي الرمز وكلمة المرور الجديدة لازم يتغيّروا لشاشة «افحصي إيميلك».
  Future<bool> verifyCode(String code) async => RegExp(r'^\d{4}$').hasMatch(code);

  /// TODO(ملك + دانا): زي اللي فوق.
  Future<void> setNewPassword(String password) async {}

  /// تعديل الاسم والرقم: على الجوال فوراً، وعلى السيرفر لما يكون في نت
  Future<void> updateProfile({required String name, required String phone}) async {
    fullName = name.trim();
    this.phone = phone.trim();
    await _persist();
    final user = _auth.currentUser;
    if (user != null) {
      // Firestore بيحفظ التعديل وبيبعته لحاله لما يرجع النت
      unawaited(_userDoc(user.uid)
          .set({'name': fullName, 'phone': this.phone}, SetOptions(merge: true)));
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
    signedIn = false;
    fullName = phone = email = null;
    await _persist();
  }

  /// حذف الحساب: من السيرفر ومن الجوال.
  Future<void> deleteAccount() async {
    final user = _auth.currentUser;
    if (user != null) {
      try {
        await ProfileStore.instance.removeFromStats();
        await _userDoc(user.uid).delete();
        await user.delete();
      } on FirebaseAuthException catch (e) {
        throw AuthError(_message(e));
      }
    }
    final p = await SharedPreferences.getInstance();
    final seenOnboarding = p.getBool('onboarding_seen') ?? false;
    await p.clear();
    // التعريف بالتطبيق مش بيانات شخصية، فبنخليه ما يرجع يطلع
    if (seenOnboarding) await p.setBool('onboarding_seen', true);
    signedIn = false;
    fullName = phone = email = null;
    notifyListeners();
  }

  /// بنحوّل أخطاء Firebase لكلام مفهوم للأم
  String _message(FirebaseAuthException e) => switch (e.code) {
        'invalid-credential' || 'wrong-password' || 'user-not-found' =>
          'الإيميل أو كلمة المرور مش صح',
        'invalid-email' => 'الإيميل مكتوب غلط، تأكدي منه',
        'email-already-in-use' => 'في حساب بهاد الإيميل. جرّبي تسجّلي دخول',
        'weak-password' => 'كلمة المرور ضعيفة، خليها 6 أحرف أو أكتر',
        'network-request-failed' => 'ما في إنترنت هلأ. جرّبي كمان شوي',
        'too-many-requests' => 'محاولات كتير. استني شوي وجرّبي',
        'requires-recent-login' =>
          'لأمانك، اطلعي من الحساب وادخلي من جديد، وبعدين احذفيه',
        _ => 'صار خطأ، جرّبي كمان مرة',
      };
}