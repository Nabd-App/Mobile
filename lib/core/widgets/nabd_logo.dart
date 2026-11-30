import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// شعار نبض. بيستخدم assets/images/logo.png، وإذا مش موجود بيرسم بديل مؤقت
class NabdLogo extends StatelessWidget {
  const NabdLogo({super.key, this.size = 170});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/images/logo.png',
      width: size,
      height: size,
      errorBuilder: (_, __, ___) => Icon(Icons.favorite_rounded, size: size * 0.8, color: AppColors.primary),
    );
  }
}
