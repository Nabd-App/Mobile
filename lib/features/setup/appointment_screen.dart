import 'package:flutter/material.dart';

import '../../core/data/pregnancy_calc.dart';
import '../../core/services/profile_store.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/primary_button.dart';
import 'setup_done_screen.dart';
import 'setup_widgets.dart';

/// "عندكِ موعد متابعة قريب؟" — الخطوة 3 من 3 (اختيارية)
class AppointmentScreen extends StatefulWidget {
  const AppointmentScreen({super.key});

  @override
  State<AppointmentScreen> createState() => _AppointmentScreenState();
}

class _AppointmentScreenState extends State<AppointmentScreen> {
  DateTime? _date;
  TimeOfDay? _time;

  Future<void> _pickDate() async {
    final today = PregnancyCalc.today;
    final d = await showDatePicker(
      context: context,
      initialDate: _date ?? today,
      firstDate: today,
      lastDate: today.add(const Duration(days: 300)),
      helpText: 'تاريخ الموعد',
      cancelText: 'إلغاء',
      confirmText: 'تم',
    );
    if (d != null) setState(() => _date = d);
  }

  Future<void> _pickTime() async {
    final t = await showTimePicker(
      context: context,
      initialTime: _time ?? const TimeOfDay(hour: 9, minute: 0),
      helpText: 'وقت الموعد',
      cancelText: 'إلغاء',
      confirmText: 'تم',
    );
    if (t != null) setState(() => _time = t);
  }

  Future<void> _finish({required bool save}) async {
    if (save && _date != null) {
      final t = _time ?? const TimeOfDay(hour: 9, minute: 0);
      await ProfileStore.instance.setNextAppointment(DateTime(_date!.year, _date!.month, _date!.day, t.hour, t.minute));
    }
    await ProfileStore.instance.markSetupDone();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (_) => const SetupDoneScreen()), (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    return SetupScaffold(
      title: 'موعد المتابعة',
      step: 3,
      child: ListView(children: [
        const SizedBox(height: 8),
        Center(
          child: Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(color: AppColors.roseSoft, borderRadius: BorderRadius.circular(18)),
            child: const Icon(Icons.calendar_month_outlined, color: AppColors.roseDeep, size: 30),
          ),
        ),
        const SizedBox(height: 16),
        const Text('عندكِ موعد متابعة قريب؟', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
        const SizedBox(height: 6),
        const Text('اختياري تماماً، وبنذكّركِ فيه إذا حبيتي.', style: TextStyle(fontSize: 14.5, color: AppColors.textMuted)),
        const SizedBox(height: 20),
        DateField(label: 'تاريخ الموعد', value: _date == null ? null : PregnancyCalc.formatDate(_date!), onTap: _pickDate),
        const SizedBox(height: 16),
        _TimeField(value: _time?.format(context), onTap: _pickTime),
        const SizedBox(height: 24),
        PrimaryButton(label: 'متابعة', onPressed: _date == null ? null : () => _finish(save: true)),
        const SizedBox(height: 4),
        SetupTextButton(label: 'تخطي الآن', onPressed: () => _finish(save: false)),
      ]),
    );
  }
}

class _TimeField extends StatelessWidget {
  const _TimeField({required this.value, required this.onTap});
  final String? value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('الوقت (اختياري)', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
      const SizedBox(height: 8),
      Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Container(
            height: 54,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.fieldBorder)),
            child: Row(children: [
              const Icon(Icons.schedule_rounded, color: AppColors.rose, size: 22),
              const SizedBox(width: 10),
              Text(value ?? 'اختاري الوقت',
                  style: TextStyle(fontSize: 15, color: value == null ? AppColors.textHint : AppColors.text, fontWeight: value == null ? FontWeight.w400 : FontWeight.w700)),
            ]),
          ),
        ),
      ),
    ]);
  }
}
