import 'package:flutter/material.dart';

import '../../core/data/pregnancy_calc.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/primary_button.dart';
import 'appointment_screen.dart';
import 'review_screen.dart';
import 'setup_widgets.dart';

enum _Known { lmp, week, due, unknown }

/// "شو المعلومة اللي بتعرفيها؟" — الخطوة 1 من 3
/// [editing]: لما تفتحها من حسابي عشان تعدّل (بترجع بعد الحفظ بدل ما تكمل الإعداد)
class PregnancyInfoScreen extends StatefulWidget {
  const PregnancyInfoScreen({super.key, this.editing = false});
  final bool editing;

  @override
  State<PregnancyInfoScreen> createState() => _PregnancyInfoScreenState();
}

class _PregnancyInfoScreenState extends State<PregnancyInfoScreen> {
  _Known _known = _Known.lmp;
  DateTime? _lmp;
  DateTime? _due;
  int _week = 12;
  int _days = 0;
  String? _error;

  static const _labels = {
    _Known.lmp: 'آخر دورة شهرية',
    _Known.week: 'أسبوع الحمل',
    _Known.due: 'موعد الولادة',
    _Known.unknown: 'مش عارفة',
  };

  Future<void> _pickLmp() async {
    final today = PregnancyCalc.today;
    final d = await showDatePicker(
      context: context,
      initialDate: _lmp ?? today.subtract(const Duration(days: 60)),
      firstDate: today.subtract(const Duration(days: 300)),
      lastDate: today,
      helpText: 'أول يوم من آخر دورة',
      cancelText: 'إلغاء',
      confirmText: 'تم',
    );
    if (d != null) setState(() => (_lmp = d, _error = null));
  }

  Future<void> _pickDue() async {
    final today = PregnancyCalc.today;
    final d = await showDatePicker(
      context: context,
      initialDate: _due ?? today.add(const Duration(days: 120)),
      firstDate: today,
      lastDate: today.add(const Duration(days: 290)),
      helpText: 'موعد الولادة المتوقع',
      cancelText: 'إلغاء',
      confirmText: 'تم',
    );
    if (d != null) setState(() => (_due = d, _error = null));
  }

  void _next() {
    if (_known == _Known.unknown) {
      if (widget.editing) {
        Navigator.of(context).pop();
        return;
      }
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => const AppointmentScreen()));
      return;
    }
    DateTime? lmp;
    switch (_known) {
      case _Known.lmp:
        lmp = _lmp;
      case _Known.due:
        lmp = _due == null ? null : PregnancyCalc.fromDueDate(_due!);
      case _Known.week:
        lmp = PregnancyCalc.fromWeek(_week, _days);
      case _Known.unknown:
        break;
    }
    if (lmp == null) {
      setState(() => _error = 'اختاري التاريخ أول');
      return;
    }
    final err = PregnancyCalc.validate(lmp);
    if (err != null) {
      setState(() => _error = err);
      return;
    }
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => ReviewScreen(lmp: lmp!, editing: widget.editing)));
  }

  @override
  Widget build(BuildContext context) {
    return SetupScaffold(
      title: 'معلومات الحمل',
      step: widget.editing ? null : 1,
      child: ListView(children: [
        const Text('اختاري الطريقة الأنسب إلكِ', style: TextStyle(color: AppColors.roseDeep, fontSize: 13, fontWeight: FontWeight.w700)),
        const SizedBox(height: 6),
        const Text('شو المعلومة اللي بتعرفيها؟', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
        const SizedBox(height: 8),
        const Text('استخدمي معلومة وحدة بس، وبنحسب باقي التواريخ بشكل تقديري.',
            style: TextStyle(fontSize: 14.5, color: AppColors.textMuted, height: 1.55)),
        const SizedBox(height: 18),
        Wrap(spacing: 8, runSpacing: 10, children: [
          for (final k in _Known.values)
            ChoiceChip(
              label: Text(_labels[k]!),
              selected: _known == k,
              showCheckmark: false,
              onSelected: (_) => setState(() => (_known = k, _error = null)),
              labelStyle: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: _known == k ? Colors.white : AppColors.text,
              ),
              selectedColor: AppColors.rose,
              backgroundColor: Colors.white,
              side: BorderSide(color: _known == k ? AppColors.rose : AppColors.fieldBorder),
              shape: const StadiumBorder(),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            ),
        ]),
        const SizedBox(height: 22),
        ..._fields(),
        if (_error != null) ...[
          const SizedBox(height: 10),
          Text(_error!, style: const TextStyle(color: AppColors.error, fontSize: 14, fontWeight: FontWeight.w600)),
        ],
        const SizedBox(height: 22),
        PrimaryButton(label: _known == _Known.unknown ? 'متابعة' : 'مراجعة المعلومات', onPressed: _next),
      ]),
    );
  }

  List<Widget> _fields() {
    switch (_known) {
      case _Known.lmp:
        return [
          DateField(
            label: 'أول يوم من آخر دورة شهرية إلكِ؟',
            value: _lmp == null ? null : PregnancyCalc.formatDate(_lmp!),
            onTap: _pickLmp,
          ),
        ];
      case _Known.due:
        return [
          DateField(
            label: 'موعد الولادة المتوقع',
            value: _due == null ? null : PregnancyCalc.formatDate(_due!),
            onTap: _pickDue,
          ),
        ];
      case _Known.week:
        return [
          _Stepper(label: 'أسبوع الحمل الحالي', value: _week, min: 4, max: 42, onChanged: (v) => setState(() => _week = v)),
          const SizedBox(height: 16),
          _Stepper(label: 'عدد الأيام الإضافية (اختياري)', value: _days, min: 0, max: 6, onChanged: (v) => setState(() => _days = v)),
        ];
      case _Known.unknown:
        return [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.roseSoft,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFF6D5DE)),
            ),
            child: const Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Icon(Icons.info_outline_rounded, color: AppColors.roseDeep, size: 20),
              SizedBox(width: 8),
              Expanded(
                child: Text('ولا يهمكِ. بتقدري تكملي هلأ وتطلبي من القابلة أو الطبيبة تأكيد أسبوع الحمل، وبتضيفيه بعدين من حسابكِ.',
                    style: TextStyle(fontSize: 14, height: 1.55)),
              ),
            ]),
          ),
        ];
    }
  }
}

/// اختيار رقم بأزرار + و − (أسهل من الكتابة)
class _Stepper extends StatelessWidget {
  const _Stepper({required this.label, required this.value, required this.min, required this.max, required this.onChanged});
  final String label;
  final int value;
  final int min;
  final int max;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
      const SizedBox(height: 8),
      Container(
        height: 56,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.fieldBorder),
        ),
        child: Row(children: [
          IconButton(
            tooltip: 'زيادة',
            onPressed: value < max ? () => onChanged(value + 1) : null,
            icon: const Icon(Icons.add_rounded, color: AppColors.roseDeep),
          ),
          Expanded(
            child: Text('$value',
                textAlign: TextAlign.center, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.text)),
          ),
          IconButton(
            tooltip: 'نقصان',
            onPressed: value > min ? () => onChanged(value - 1) : null,
            icon: const Icon(Icons.remove_rounded, color: AppColors.roseDeep),
          ),
        ]),
      ),
    ]);
  }
}
