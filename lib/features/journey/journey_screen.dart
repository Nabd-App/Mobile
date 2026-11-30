import 'package:flutter/material.dart';

import '../../core/data/pregnancy_data.dart';
import '../../core/theme/app_colors.dart';
import '../home/home_screen.dart' show RafqFab;
import '../home/widgets/week_hero_card.dart';

/// رحلة حملي: تفاصيل أسبوع معيّن
class JourneyScreen extends StatelessWidget {
  const JourneyScreen({super.key, required this.week});

  final int week;

  static Future<void> open(BuildContext context, int week) =>
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => JourneyScreen(week: week)));

  @override
  Widget build(BuildContext context) {
    final info = PregnancyData.of(week);
    return Scaffold(
      appBar: AppBar(title: const Text('رحلة حملي', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 20))),
      floatingActionButton: const RafqFab(),
      body: DecoratedBox(
        decoration: const BoxDecoration(gradient: AppColors.pageGradient),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 100),
          children: [
            WeekHeroCard(info: info),
            const SizedBox(height: 14),
            Row(children: [
              _Stat(label: 'الوزن', value: info.weightLabel),
              const SizedBox(width: 10),
              _Stat(label: 'الطول', value: '${info.lengthCm} سم'),
              const SizedBox(width: 10),
              _Stat(label: 'الثلث', value: info.trimesterLabel),
            ]),
            const SizedBox(height: 20),
            const Text('صغيركِ هذا الأسبوع', style: TextStyle(color: AppColors.rose, fontSize: 13, fontWeight: FontWeight.w700)),
            const Text('يكبر معكِ كل يوم', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
            const SizedBox(height: 12),
            _SizeCard(info: info),
            const SizedBox(height: 16),
            _Section(title: 'تطوّر الجنين هذا الأسبوع', items: info.babyChanges),
            _Section(title: 'ما يحدث معكِ', items: info.motherChanges),
            const _Section(title: 'أطعمة تجنّبيها للسلامة', items: foodsAvoidForSafety, warn: true),
            const _Section(title: 'أطعمة ممكن تزعجك', items: foodsMayBother),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: const Color(0xFFDFF3E4), borderRadius: BorderRadius.circular(16)),
              child: const Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Icon(Icons.verified_user_outlined, color: Color(0xFF2E7D4F)),
                SizedBox(width: 10),
                Expanded(
                  child: Text('ملاحظة مهمة: المعلومات والمقاسات تقديرية، ولا تغني عن المتابعة الطبية.',
                      style: TextStyle(fontSize: 14, height: 1.5)),
                ),
              ]),
            ),
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
        child: Column(children: [
          Text(label, style: const TextStyle(fontSize: 13, color: AppColors.textMuted)),
          const SizedBox(height: 4),
          Text(value, textAlign: TextAlign.center, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
        ]),
      ),
    );
  }
}

class _SizeCard extends StatelessWidget {
  const _SizeCard({required this.info});
  final WeekInfo info;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
      child: Row(children: [
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('الأسبوع ${info.week}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.roseDeep)),
            const SizedBox(height: 4),
            Text(info.sizeLabel, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            Text('الطول التقريبي: ${info.lengthCm} سم', style: const TextStyle(fontSize: 14, color: AppColors.textMuted)),
            Text('الوزن التقريبي: ${info.weightLabel}', style: const TextStyle(fontSize: 14, color: AppColors.textMuted)),
          ]),
        ),
        const SizedBox(width: 12),
        Container(
          width: 112,
          height: 112,
          decoration: BoxDecoration(color: const Color(0xFFF9CFE0), borderRadius: BorderRadius.circular(18)),
          clipBehavior: Clip.antiAlias,
          alignment: Alignment.center,
          child: info.image != null
              ? Image.asset(info.image!, fit: BoxFit.cover, width: 112, height: 112, semanticLabel: info.sizeLabel)
              : Text(info.emoji, style: const TextStyle(fontSize: 56)),
        ),
      ]),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.items, this.warn = false});
  final String title;
  final List<String> items;
  final bool warn;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
      clipBehavior: Clip.antiAlias,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Container(
          color: warn ? const Color(0xFFFDECEC) : AppColors.roseSoft,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Text(title,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: warn ? const Color(0xFFB03030) : AppColors.text)),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            for (final s in items)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Padding(padding: EdgeInsets.only(top: 9), child: Icon(Icons.circle, size: 6, color: AppColors.rose)),
                  const SizedBox(width: 10),
                  Expanded(child: Text(s, style: const TextStyle(fontSize: 16, height: 1.5))),
                ]),
              ),
          ]),
        ),
      ]),
    );
  }
}
