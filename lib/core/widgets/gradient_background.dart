import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// خلفية الصفحات: أبيض من فوق ووردي فاتح من تحت
class GradientBackground extends StatelessWidget {
  const GradientBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(gradient: AppColors.pageGradient),
      child: child,
    );
  }
}
