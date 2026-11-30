import 'package:flutter/material.dart';

import '../../core/data/booking_models.dart';
import '../../core/theme/app_colors.dart';

/// قطع مشتركة لواجهات الحجوزات (بنفس ستايل نبض)

const kLine = Color(0xFFF3E6EA);

class BookingScaffold extends StatelessWidget {
  const BookingScaffold({super.key, required this.title, required this.body, this.bottom, this.actions});
  final String title;
  final Widget body;
  final Widget? bottom;
  final List<Widget>? actions;

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
          shape: const Border(bottom: BorderSide(color: kLine)),
          actions: actions,
        ),
        body: DecoratedBox(decoration: const BoxDecoration(gradient: AppColors.pageGradient), child: body),
        bottomNavigationBar: bottom == null
            ? null
            : SafeArea(
                child: Container(
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 12),
                  decoration: const BoxDecoration(color: Colors.white, border: Border(top: BorderSide(color: kLine))),
                  child: bottom,
                ),
              ),
      );
}

class Label extends StatelessWidget {
  const Label(this.text, {super.key, this.top = 18});
  final String text;
  final double top;
  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.only(top: top, bottom: 10),
        child: Text(text, style: const TextStyle(fontSize: 16.5, fontWeight: FontWeight.w800)),
      );
}

class CardBox extends StatelessWidget {
  const CardBox({super.key, required this.child, this.onTap, this.selected = false, this.padding = const EdgeInsets.all(16)});
  final Widget child;
  final VoidCallback? onTap;
  final bool selected;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: selected ? AppColors.roseSoft : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: selected ? AppColors.rose : kLine, width: selected ? 2 : 1),
          boxShadow: [BoxShadow(color: Colors.black.withAlpha(8), blurRadius: 10, offset: const Offset(0, 3))],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: onTap,
            child: Padding(padding: padding, child: child),
          ),
        ),
      );
}

IconData specialtyIcon(String id) => switch (id) {
      'psych' => Icons.psychology_alt_outlined,
      'midwife' => Icons.pregnant_woman_rounded,
      _ => Icons.medical_services_outlined,
    };

class IconSquare extends StatelessWidget {
  const IconSquare(this.icon, {super.key, this.size = 44});
  final IconData icon;
  final double size;
  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: AppColors.roseSoft, borderRadius: BorderRadius.circular(size * .32)),
        child: Icon(icon, color: AppColors.roseDeep, size: size * .52),
      );
}

class DoctorAvatar extends StatelessWidget {
  const DoctorAvatar(this.d, {super.key, this.size = 56});
  final Doctor d;
  final double size;
  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: const BoxDecoration(shape: BoxShape.circle, gradient: AppColors.buttonGradient),
        alignment: Alignment.center,
        child: Text(d.initials, style: TextStyle(color: Colors.white, fontSize: size * .42, fontWeight: FontWeight.w800)),
      );
}

class VerifiedTag extends StatelessWidget {
  const VerifiedTag({super.key});
  @override
  Widget build(BuildContext context) => const Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(Icons.verified_rounded, size: 16, color: Color(0xFF4CA37A)),
        SizedBox(width: 3),
        Text('موثّقة', style: TextStyle(fontSize: 12, color: Color(0xFF4CA37A), fontWeight: FontWeight.w700)),
      ]);
}

class StatusChip extends StatelessWidget {
  const StatusChip(this.s, {super.key});
  final BookingStatus s;
  @override
  Widget build(BuildContext context) {
    final (bg, fg) = switch (s) {
      BookingStatus.pending => (const Color(0xFFFFF4E5), const Color(0xFFB26A00)),
      BookingStatus.confirmed => (const Color(0xFFE5F4EC), const Color(0xFF2E7D4F)),
      BookingStatus.cancelled => (const Color(0xFFF1F1F3), AppColors.textMuted),
      BookingStatus.done => (AppColors.roseSoft, AppColors.roseDeep),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
      child: Text(s.label, style: TextStyle(color: fg, fontSize: 12, fontWeight: FontWeight.w800)),
    );
  }
}

class GradientButton extends StatelessWidget {
  const GradientButton({super.key, required this.label, this.onPressed, this.icon, this.loading = false});
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !loading;
    return Opacity(
      opacity: enabled ? 1 : .5,
      child: DecoratedBox(
        decoration: BoxDecoration(gradient: AppColors.buttonGradient, borderRadius: BorderRadius.circular(14)),
        child: TextButton(
          style: TextButton.styleFrom(foregroundColor: Colors.white, minimumSize: const Size.fromHeight(54)),
          onPressed: enabled ? onPressed : null,
          child: loading
              ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
              : Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  if (icon != null) ...[Icon(icon, color: Colors.white), const SizedBox(width: 8)],
                  Text(label, style: const TextStyle(color: Colors.white, fontSize: 16.5, fontWeight: FontWeight.w800)),
                ]),
        ),
      ),
    );
  }
}

/// تنبيه إنه البيانات تجريبية (بيختفي لما يجهز السيرفر)
class SampleNote extends StatelessWidget {
  const SampleNote({super.key, this.text = 'نسخة تجريبية: الأسماء نموذج، والحجز ما بيوصل لعيادة حقيقية.'});
  final String text;
  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(color: const Color(0xFFFFF4E5), borderRadius: BorderRadius.circular(12)),
        child: Row(children: [
          const Icon(Icons.info_outline_rounded, size: 18, color: Color(0xFFB26A00)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(text, style: const TextStyle(fontSize: 12.5, color: Color(0xFF8A5300))),
          ),
        ]),
      );
}

class PrivacyNote extends StatelessWidget {
  const PrivacyNote({super.key});
  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(top: 4, bottom: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: AppColors.roseSoft, borderRadius: BorderRadius.circular(14)),
        child: const Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(Icons.lock_outline_rounded, size: 18, color: AppColors.roseDeep),
          SizedBox(width: 8),
          Expanded(
            child: Text('الجلسة سرّية، وما حدا بيعرف عنها غير الأخصائية. الحكي مع أخصائية مش عيب ولا ضعف 💕',
                style: TextStyle(fontSize: 13.5, height: 1.5)),
          ),
        ]),
      );
}

class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.icon, required this.title, required this.body, this.action});
  final IconData icon;
  final String title;
  final String body;
  final Widget? action;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
        child: Column(children: [
          Icon(icon, size: 60, color: AppColors.rose),
          const SizedBox(height: 12),
          Text(title, textAlign: TextAlign.center, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          const SizedBox(height: 6),
          Text(body, textAlign: TextAlign.center, style: const TextStyle(fontSize: 14.5, color: AppColors.textMuted, height: 1.5)),
          if (action != null) ...[const SizedBox(height: 16), action!],
        ]),
      );
}

/// شريط الأيام (7 أيام لقدّام)
class DayStrip extends StatelessWidget {
  const DayStrip({super.key, required this.selected, required this.onSelect, this.days = 7});
  final DateTime selected;
  final ValueChanged<DateTime> onSelect;
  final int days;

  static DateTime dayOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  @override
  Widget build(BuildContext context) {
    final today = dayOnly(DateTime.now());
    return SizedBox(
      height: 78,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: days,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final d = today.add(Duration(days: i));
          final on = dayOnly(selected) == d;
          return GestureDetector(
            onTap: () => onSelect(d),
            child: Container(
              width: 62,
              decoration: BoxDecoration(
                gradient: on ? AppColors.buttonGradient : null,
                color: on ? null : Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: on ? Colors.transparent : kLine),
              ),
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Text(i == 0 ? 'اليوم' : (i == 1 ? 'بكرا' : BookingFmt.weekday(d)),
                    style: TextStyle(fontSize: 12, color: on ? Colors.white : AppColors.textMuted)),
                const SizedBox(height: 4),
                Text('${d.day}',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: on ? Colors.white : AppColors.text)),
              ]),
            ),
          );
        },
      ),
    );
  }
}

/// زر اختيار صغير (نوع الجلسة، الفترة، الوقت)
class Pill extends StatelessWidget {
  const Pill({super.key, required this.label, required this.on, required this.onTap, this.icon, this.enabled = true});
  final String label;
  final bool on;
  final VoidCallback onTap;
  final IconData? icon;
  final bool enabled;

  @override
  Widget build(BuildContext context) => Opacity(
        opacity: enabled ? 1 : .4,
        child: Material(
          color: on ? AppColors.roseSoft : Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(color: on ? AppColors.rose : kLine, width: on ? 1.6 : 1),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: enabled ? onTap : null,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                if (icon != null) ...[Icon(icon, size: 18, color: on ? AppColors.roseDeep : AppColors.textMuted), const SizedBox(width: 6)],
                Text(label,
                    style: TextStyle(
                        fontSize: 14.5, fontWeight: on ? FontWeight.w800 : FontWeight.w500, color: on ? AppColors.roseDeep : AppColors.text)),
              ]),
            ),
          ),
        ),
      );
}

/// حالة "ما في نت" أو "صار خطأ" مع زر إعادة المحاولة
class ErrorState extends StatelessWidget {
  const ErrorState({super.key, required this.onRetry, this.offline = true});
  final VoidCallback onRetry;
  final bool offline;

  @override
  Widget build(BuildContext context) => EmptyState(
        icon: offline ? Icons.wifi_off_rounded : Icons.error_outline_rounded,
        title: offline ? 'ما في نت هلأ' : 'صار خطأ',
        body: offline
            ? 'تأكدي من النت وجربي كمان مرة. رفق والطوارئ ونصايح الحمل بيشتغلوا بدون نت.'
            : 'ما زبطت المرة هاي. جربي كمان مرة بعد شوي.',
        action: OutlinedButton.icon(
          style: OutlinedButton.styleFrom(foregroundColor: AppColors.roseDeep, side: const BorderSide(color: kLine)),
          onPressed: onRetry,
          icon: const Icon(Icons.refresh_rounded),
          label: const Text('جربي كمان مرة', style: TextStyle(fontWeight: FontWeight.w800)),
        ),
      );
}
