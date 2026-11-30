import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import 'gradient_background.dart';

/// هيكل شاشات الحساب: عنوان فوق مع زر رجوع، ومحتوى قابل للتمرير
class AuthScaffold extends StatelessWidget {
  const AuthScaffold({
    super.key,
    required this.title,
    required this.children,
    this.showBack = true,
    this.largeTitle = false,
    this.titleSize,
  });

  final String title;
  final List<Widget> children;
  final bool showBack;

  /// عنوان كبير بدون بولد (زي شاشة تسجيل الدخول بـFigma)
  final bool largeTitle;

  /// حجم مخصص للعنوان البولد (مثلاً 21 لشاشة إنشاء حساب)
  final double? titleSize;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GradientBackground(
        child: SafeArea(
          child: Column(
            children: [
              SizedBox(
                height: 64,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Text(
                      title,
                      style: largeTitle
                          ? const TextStyle(fontSize: 24, fontWeight: FontWeight.w400, color: AppColors.text)
                          : TextStyle(fontSize: titleSize ?? 17, fontWeight: FontWeight.w700, color: AppColors.text),
                    ),
                    if (showBack)
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: Padding(
                          padding: const EdgeInsetsDirectional.only(start: 16),
                          child: _BackButton(onTap: () => Navigator.of(context).maybePop()),
                        ),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: children,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// زر الرجوع: دائرة بيضا فيها سهم (بيأشّر لليمين بالعربي)
class _BackButton extends StatelessWidget {
  const _BackButton({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: const SizedBox(
          width: 40,
          height: 40,
          child: Icon(Icons.arrow_back, color: AppColors.text, size: 20, semanticLabel: 'رجوع'),
        ),
      ),
    );
  }
}

/// المربع الوردي الفاتح اللي فيه أيقونة (قفل، صح...)
class IconBadge extends StatelessWidget {
  const IconBadge({super.key, required this.icon, this.size = 52});

  final IconData icon;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.roseSoft,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, color: AppColors.roseDeep, size: size * 0.46),
    );
  }
}

/// عنوان كبير ونص تحته
class AuthHeading extends StatelessWidget {
  const AuthHeading({super.key, this.eyebrow, required this.title, required this.subtitle});

  final String? eyebrow;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (eyebrow != null) ...[
          Text(eyebrow!, style: const TextStyle(color: AppColors.roseDeep, fontSize: 14, fontWeight: FontWeight.w500)),
          const SizedBox(height: 4),
        ],
        Text(title, style: const TextStyle(fontSize: 29, fontWeight: FontWeight.w400, height: 1.35, color: AppColors.text)),
        const SizedBox(height: 10),
        Text(subtitle, style: const TextStyle(fontSize: 14, color: AppColors.textMuted, height: 1.7)),
      ],
    );
  }
}
