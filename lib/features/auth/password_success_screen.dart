import 'package:flutter/material.dart';

import '../../core/routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/auth_scaffold.dart';
import '../../core/widgets/primary_button.dart';

class PasswordSuccessScreen extends StatelessWidget {
  const PasswordSuccessScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      title: 'استعادة كلمة المرور بنجاح',
      children: [
        const SizedBox(height: 40),
        const Center(child: IconBadge(icon: Icons.check_circle_outline, size: 60)),
        const SizedBox(height: 24),
        const Text('تم تغيير كلمة المرور بنجاح! 🌸',
            textAlign: TextAlign.center, style: TextStyle(fontSize: 21, fontWeight: FontWeight.w400, color: AppColors.text)),
        const SizedBox(height: 12),
        const Text(
          'يمكنكِ الآن تسجيل الدخول إلى حسابكِ باستخدام كلمة المرور الجديدة ومتابعة رحلتكِ مع نبض.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 12.5, color: AppColors.textMuted, height: 1.8),
        ),
        const SizedBox(height: 40),
        PrimaryButton(
          label: 'العودة لتسجيل الدخول',
          trailingArrow: true,
          onPressed: () => Navigator.of(context).pushNamedAndRemoveUntil(Routes.login, (_) => false),
        ),
      ],
    );
  }
}
