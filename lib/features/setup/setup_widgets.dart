import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// هيكل شاشات إعداد ملف الحمل: عنوان فوق، شريط الخطوات، والمحتوى
class SetupScaffold extends StatelessWidget {
  const SetupScaffold({
    super.key,
    required this.child,
    this.title,
    this.step,
    this.showBack = true,
  });

  final Widget child;
  final String? title;

  /// رقم الخطوة من 3 (null = بدون شريط)
  final int? step;
  final bool showBack;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: title == null
          ? null
          : AppBar(
              backgroundColor: Colors.white,
              automaticallyImplyLeading: showBack,
              centerTitle: true,
              title: Text(title!, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: AppColors.text)),
              bottom: const PreferredSize(
                preferredSize: Size.fromHeight(1),
                child: Divider(height: 1, color: AppColors.fieldBorder),
              ),
            ),
      body: DecoratedBox(
        decoration: const BoxDecoration(gradient: AppColors.pageGradient),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              if (step != null) ...[StepBar(step: step!), const SizedBox(height: 24)],
              Expanded(child: child),
            ]),
          ),
        ),
      ),
    );
  }
}

/// شريط الخطوات: بيتعبّى من اليمين لليسار (الاتجاه العربي بيعملها لحاله)
class StepBar extends StatelessWidget {
  const StepBar({super.key, required this.step, this.total = 3});

  final int step;
  final int total;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'الخطوة $step من $total',
      child: Row(children: [
        for (var i = 1; i <= total; i++) ...[
          Expanded(
            child: Container(
              height: 4,
              decoration: BoxDecoration(
                color: i <= step ? AppColors.rose : const Color(0xFFF1E3E7),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
          if (i < total) const SizedBox(width: 6),
        ],
      ]),
    );
  }
}

/// حقل تاريخ بيفتح التقويم
class DateField extends StatelessWidget {
  const DateField({super.key, required this.label, required this.value, required this.onTap, this.hint = 'اختاري التاريخ'});

  final String label;
  final String? value;
  final String hint;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.text)),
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
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.fieldBorder),
            ),
            child: Row(children: [
              const Icon(Icons.calendar_month_outlined, color: AppColors.rose, size: 22),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  value ?? hint,
                  style: TextStyle(fontSize: 15, color: value == null ? AppColors.textHint : AppColors.text, fontWeight: value == null ? FontWeight.w400 : FontWeight.w700),
                ),
              ),
            ]),
          ),
        ),
      ),
    ]);
  }
}

/// رابط نصي وردي ("تخطي الآن"، "بعدين")
class SetupTextButton extends StatelessWidget {
  const SetupTextButton({super.key, required this.label, required this.onPressed});
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(foregroundColor: AppColors.roseDeep, minimumSize: const Size.fromHeight(46)),
      child: Text(label, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
    );
  }
}
