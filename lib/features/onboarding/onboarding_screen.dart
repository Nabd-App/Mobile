import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/primary_button.dart';

class _Page {
  const _Page(this.image, this.title, this.body, this.button);
  final String image, title, body, button;
}

const _pages = [
  _Page(
    'assets/images/onboarding_1.jpg',
    'رحلتكِ نحو الأمومة\nتبدأ من هنا',
    'تابعي رحلة حملكِ أسبوعًا بأسبوع، واكتشفي تطورات صغيركِ وتغيرات جسمكِ بكل سهولة واطمئنان.',
    'التالي',
  ),
  _Page(
    'assets/images/onboarding_2.jpg',
    'لأنكِ تستحقين رعاية\nتطمئن قلبكِ',
    'مع نبض، تجدين إجابات لأسئلتكِ، ومعلومات موثوقة، ومصادر دعم تساعدكِ في كل خطوة من رحلتكِ.',
    'ابدئي الآن',
  ),
];

/// شاشات الترحيب بالصور
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _controller = PageController();
  int _index = 0;

  Future<void> _finish() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('onboarding_seen', true);
    } catch (_) {}
    if (!mounted) return;
    Navigator.of(context).pushReplacementNamed(Routes.login);
  }

  void _onButton() {
    if (_index < _pages.length - 1) {
      _controller.nextPage(duration: const Duration(milliseconds: 350), curve: Curves.easeOut);
    } else {
      _finish();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          PageView.builder(
            controller: _controller,
            itemCount: _pages.length,
            onPageChanged: (i) => setState(() => _index = i),
            itemBuilder: (_, i) => _OnboardingPage(page: _pages[i]),
          ),
          Positioned(
            left: 20,
            right: 20,
            bottom: 0,
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 40),
                child: LightButton(label: _pages[_index].button, onPressed: _onButton),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OnboardingPage extends StatelessWidget {
  const _OnboardingPage({required this.page});
  final _Page page;

  // لون الوردي اللي بتندمج فيه الصورة من تحت (من تصميم Figma)
  static const _blend = Color(0xFFD28E9B);

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        // الصورة بتعبي الشاشة كاملة
        Image.asset(
          page.image,
          fit: BoxFit.cover,
          alignment: Alignment.topCenter,
          errorBuilder: (_, __, ___) => const ColoredBox(color: AppColors.roseSoft),
        ),
        // تدرج وردي من تحت عشان يبين النص الأبيض
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0x00D28E9B), Color(0xB3D28E9B), _blend],
              stops: [0.42, 0.66, 0.86],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
        ),
        Positioned(
          left: 28,
          right: 28,
          bottom: 130,
          child: Column(
            children: [
              Text(
                page.title,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white, fontSize: 23, fontWeight: FontWeight.w700, height: 1.55),
              ),
              const SizedBox(height: 14),
              Text(
                page.body,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white, fontSize: 12.5, height: 1.75),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
