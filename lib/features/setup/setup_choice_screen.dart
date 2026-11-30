import 'package:flutter/material.dart';

import '../../core/routes.dart';
import '../../core/services/profile_store.dart';
import '../../core/theme/app_colors.dart';
import '../rafq/rafq_screen.dart';
import 'pregnancy_info_screen.dart';
import 'setup_widgets.dart';

/// "خلينا نتعرف على رحلتكِ مع الحمل": بتطلع مرة وحدة بعد إنشاء الحساب
class SetupChoiceScreen extends StatelessWidget {
  const SetupChoiceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SetupScaffold(
      child: ListView(children: [
        const SizedBox(height: 24),
        const Text('خلينا نتعرف على رحلتكِ مع الحمل 🌷',
            style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800, height: 1.4)),
        const SizedBox(height: 10),
        const Text('رح نسألكِ كم سؤال بسيط عشان نجهّز ملف حملكِ ونعرض لكِ المعلومات المناسبة لمرحلتكِ.',
            style: TextStyle(fontSize: 15, color: AppColors.textMuted, height: 1.6)),
        const SizedBox(height: 26),
        _ChoiceCard(
          icon: Icons.chat_bubble_outline_rounded,
          title: 'احكي مع رفق',
          subtitle: 'جاوبي عن الأسئلة بالمحادثة، ورفق بيساعدكِ بإدخال المعلومات.',
          onTap: () => RafqScreen.open(context, onboarding: true),
        ),
        const SizedBox(height: 14),
        _ChoiceCard(
          icon: Icons.edit_note_rounded,
          title: 'إدخال المعلومات يدوياً',
          subtitle: 'عبّي بيانات حملكِ بنفسكِ.',
          onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const PregnancyInfoScreen())),
        ),
        const SizedBox(height: 20),
        const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(Icons.lock_outline_rounded, size: 16, color: AppColors.textMuted),
          SizedBox(width: 6),
          Text('معلوماتكِ بتنحفظ على جوالكِ بس', style: TextStyle(fontSize: 13, color: AppColors.textMuted)),
        ]),
        const SizedBox(height: 8),
        SetupTextButton(
          label: 'بعدين',
          onPressed: () async {
            await ProfileStore.instance.markSetupDone();
            if (!context.mounted) return;
            Navigator.of(context).pushNamedAndRemoveUntil(Routes.home, (_) => false);
          },
        ),
      ]),
    );
  }
}

class _ChoiceCard extends StatelessWidget {
  const _ChoiceCard({required this.icon, required this.title, required this.subtitle, required this.onTap});
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      elevation: 0,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.fieldBorder),
            boxShadow: [BoxShadow(color: AppColors.rose.withAlpha(20), blurRadius: 14, offset: const Offset(0, 6))],
          ),
          child: Row(children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(color: AppColors.roseSoft, borderRadius: BorderRadius.circular(14)),
              child: Icon(icon, color: AppColors.roseDeep, size: 26),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
                const SizedBox(height: 4),
                Text(subtitle, style: const TextStyle(fontSize: 13.5, color: AppColors.textMuted, height: 1.45)),
              ]),
            ),
            const Icon(Icons.chevron_left_rounded, color: AppColors.text),
          ]),
        ),
      ),
    );
  }
}
