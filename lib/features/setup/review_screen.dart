import 'package:flutter/material.dart';

import '../../core/data/pregnancy_calc.dart';
import '../../core/services/profile_store.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/primary_button.dart';
import 'appointment_screen.dart';
import 'setup_widgets.dart';

/// "خلينا نتأكد من معلوماتكِ" — الخطوة 2 من 3
class ReviewScreen extends StatelessWidget {
  const ReviewScreen({super.key, required this.lmp, this.editing = false});
  final DateTime lmp;
  final bool editing;

  @override
  Widget build(BuildContext context) {
    final c = PregnancyCalc(lmp);
    return SetupScaffold(
      title: 'مراجعة المعلومات',
      step: editing ? null : 2,
      child: ListView(children: [
        const SizedBox(height: 20),
        const Text('خلينا نتأكد من معلوماتكِ 🎀',
            textAlign: TextAlign.center, style: TextStyle(color: AppColors.roseDeep, fontSize: 14, fontWeight: FontWeight.w700)),
        const SizedBox(height: 10),
        Text('إنتِ تقريباً ب${c.weekLabel}',
            textAlign: TextAlign.center, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, height: 1.4)),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: AppColors.fieldBorder)),
          child: Column(children: [
            _Row(label: 'موعد الولادة المتوقع', value: PregnancyCalc.formatDate(c.dueDate)),
            const Divider(height: 22, color: AppColors.fieldBorder),
            _Row(label: 'أول يوم من آخر دورة', value: PregnancyCalc.formatDate(lmp)),
          ]),
        ),
        if (c.week < 4) ...[
          const SizedBox(height: 12),
          const Text('لسا بكير شوي، رح نبلّش نتابع معكِ أسبوع بأسبوع من الأسبوع 4.',
              textAlign: TextAlign.center, style: TextStyle(fontSize: 14, color: AppColors.textMuted)),
        ],
        const SizedBox(height: 12),
        const Text('هاد تقدير مبني على المعلومة اللي أدخلتيها، مش تأكيد طبي.',
            textAlign: TextAlign.center, style: TextStyle(fontSize: 13.5, color: AppColors.textMuted, height: 1.5)),
        const SizedBox(height: 28),
        PrimaryButton(
          label: 'أيوه، صحيحة',
          onPressed: () async {
            await ProfileStore.instance.setLmp(lmp);
            if (!context.mounted) return;
            if (editing) {
              Navigator.of(context)
                ..pop()
                ..pop();
              return;
            }
            Navigator.of(context).push(MaterialPageRoute(builder: (_) => const AppointmentScreen()));
          },
        ),
        const SizedBox(height: 10),
        OutlinedButton(
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(52),
            foregroundColor: AppColors.roseDeep,
            side: const BorderSide(color: AppColors.fieldBorder),
            backgroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('لا، بدي أعدّل', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
        ),
      ]),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      Expanded(child: Text(label, style: const TextStyle(fontSize: 14, color: AppColors.textMuted))),
      Text(value, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
    ]);
  }
}
