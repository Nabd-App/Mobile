import 'package:flutter/material.dart';

import '../features/splash/splash_screen.dart';
import '../features/onboarding/onboarding_screen.dart';
import '../features/auth/login_screen.dart';
import '../features/auth/signup_screen.dart';
import '../features/auth/forgot_password_screen.dart';
import '../features/auth/otp_screen.dart';
import '../features/auth/new_password_screen.dart';
import '../features/auth/password_success_screen.dart';
import '../features/home/home_screen.dart';
import '../features/setup/setup_choice_screen.dart';
import 'services/profile_store.dart';

/// أسماء كل الشاشات بمكان واحد
class Routes {
  static const splash = '/';
  static const onboarding = '/onboarding';
  static const login = '/login';
  static const signup = '/signup';
  static const forgotPassword = '/forgot-password';
  static const otp = '/otp';
  static const newPassword = '/new-password';
  static const passwordSuccess = '/password-success';
  static const home = '/home';
  static const setup = '/setup';

  /// بعد الدخول: إذا ملف الحمل لسا ما انعمل بنفتح الإعداد، وإلا الرئيسية
  static String get afterAuth => ProfileStore.instance.setupDone ? home : setup;

  static final Map<String, WidgetBuilder> table = {
    splash: (_) => const SplashScreen(),
    onboarding: (_) => const OnboardingScreen(),
    login: (_) => const LoginScreen(),
    signup: (_) => const SignUpScreen(),
    forgotPassword: (_) => const ForgotPasswordScreen(),
    otp: (_) => const OtpScreen(),
    newPassword: (_) => const NewPasswordScreen(),
    passwordSuccess: (_) => const PasswordSuccessScreen(),
    home: (_) => const HomeScreen(),
    setup: (_) => const SetupChoiceScreen(),
  };
}
