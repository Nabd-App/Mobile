import 'package:flutter/material.dart';

import '../../core/routes.dart';
import '../../core/services/notification_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/primary_button.dart';
import 'setup_widgets.dart';

/// "جاهزين نبلّش رحلتكِ 🎀"
class SetupDoneScreen extends StatelessWidget {
  const SetupDoneScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SetupScaffold(
      child: Column(children: [
        const Spacer(),
        Container(
          width: 170,
          height: 170,
          decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xFFFBE3EA)),
          alignment: Alignment.center,
          child: Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: AppColors.buttonGradient,
              boxShadow: [BoxShadow(color: AppColors.rose.withAlpha(90), blurRadius: 24, offset: const Offset(0, 10))],
            ),
            child: const Icon(Icons.check_rounded, color: Colors.white, size: 70),
          ),
        ),
        const SizedBox(height: 30),
        const Text('جاهزين نبلّش رحلتكِ 🎀', textAlign: TextAlign.center, style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
        const SizedBox(height: 10),
        const Text('ملف الحمل صار جاهز، وبتقدري تعدّليه بأي وقت من حسابكِ.\nورح توصلك كل أسبوع نصيحة وتمرين بيناسبوا أسبوع حملكِ 🔔',
            textAlign: TextAlign.center, style: TextStyle(fontSize: 15, color: AppColors.textMuted, height: 1.55)),
        const Spacer(flex: 2),
        PrimaryButton(
          label: 'ابدئي رحلتكِ',
          onPressed: () async {
            // هون منطلب إذن الإشعارات، بعد ما فهمت شو رح يوصلها
            await NotificationService.instance.requestPermission();
            await NotificationService.instance.reschedule();
            if (!context.mounted) return;
            Navigator.of(context).pushNamedAndRemoveUntil(Routes.home, (_) => false);
          },
        ),
      ]),
    );
  }
}
