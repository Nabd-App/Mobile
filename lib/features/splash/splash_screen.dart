import 'dart:async';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/routes.dart';
import '../../core/services/auth_service.dart';
import '../../core/widgets/nabd_logo.dart';

/// الشاشة الافتتاحية: الشعار أول، بعدين الاسم والجملة (زي إطارين Figma)
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1600))..forward();
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(milliseconds: 2800), _next);
  }

  Future<void> _next() async {
    bool seen = false;
    try {
      final prefs = await SharedPreferences.getInstance();
      seen = prefs.getBool('onboarding_seen') ?? false;
    } catch (_) {}
    if (!mounted) return;
    // إذا مسجلة دخول من قبل، بنوديها مباشرة (الرئيسية أو إكمال الإعداد)
    final next = AuthService.instance.signedIn ? Routes.afterAuth : (seen ? Routes.login : Routes.onboarding);
    Navigator.of(context).pushReplacementNamed(next);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final logoIn = CurvedAnimation(parent: _c, curve: const Interval(0, 0.5, curve: Curves.easeOut));
    final textIn = CurvedAnimation(parent: _c, curve: const Interval(0.45, 1, curve: Curves.easeOut));
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFFFF8F7), Color(0xFFFDEFF1), Color(0xFFEFB8C5)],
            stops: [0, 0.45, 1],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            FadeTransition(opacity: logoIn, child: const NabdLogo(size: 180)),
            FadeTransition(
              opacity: textIn,
              child: const Column(
                children: [
                  Text('نَبض', style: TextStyle(fontSize: 42, fontWeight: FontWeight.w500, color: Color(0xFFD9708B))),
                  SizedBox(height: 4),
                  Text('رعاية للنساء الحوامل في غزة',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: Color(0xFFD9708B))),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
