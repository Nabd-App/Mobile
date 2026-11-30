import 'package:flutter/material.dart';

import '../../../core/data/pregnancy_data.dart';

/// الكرت الوردي الكبير: "أنتِ الآن في الأسبوع 27"
class WeekHeroCard extends StatelessWidget {
  const WeekHeroCard({super.key, required this.info, this.onTap});

  final WeekInfo info;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final pct = (info.progress * 100).round();
    return Semantics(
      button: onTap != null,
      label: 'أنتِ في الأسبوع ${info.week}، متبقي ${info.weeksLeft} أسبوعاً',
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          // ارتفاع أدنى بس، فالكرت بيطوّل إذا الخط أكبر أو الشاشة أضيق (بدل ما يطلع overflow)
          constraints: const BoxConstraints(minHeight: 172),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: const LinearGradient(
              colors: [Color(0xFFF08AA3), Color(0xFFD4537A), Color(0xFFB8406A)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: [BoxShadow(color: const Color(0xFFD4537A).withAlpha(64), blurRadius: 18, offset: const Offset(0, 8))],
          ),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            children: [
              // صورة الجنين على اليسار
              PositionedDirectional(
                end: 0,
                top: 0,
                bottom: 0,
                width: 150,
                child: ShaderMask(
                  shaderCallback: (r) => const LinearGradient(
                    colors: [Colors.white, Colors.transparent],
                    begin: AlignmentDirectional.centerEnd,
                    end: AlignmentDirectional.centerStart,
                    stops: [.55, 1],
                  ).createShader(r, textDirection: Directionality.of(context)),
                  blendMode: BlendMode.dstIn,
                  // الصورة بتتغير حسب شهر الحمل، مع انتقال ناعم لما يتغير الشهر
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 450),
                    child: Image.asset(
                      info.fetusImage,
                      key: ValueKey(info.fetusImage),
                      fit: BoxFit.cover,
                      width: 150,
                      height: double.infinity,
                      excludeFromSemantics: true,
                      // إذا صورة الشهر مش موجودة لأي سبب، بنرجع للصورة القديمة
                      errorBuilder: (_, __, ___) =>
                          Image.asset('assets/images/fetus.png', fit: BoxFit.cover, excludeFromSemantics: true),
                    ),
                  ),
                ),
              ),
              // دائرة النسبة
              PositionedDirectional(
                end: 14,
                bottom: 14,
                child: SizedBox(
                  width: 56,
                  height: 56,
                  child: Stack(alignment: Alignment.center, children: [
                    Container(decoration: const BoxDecoration(color: Color(0x33FFFFFF), shape: BoxShape.circle)),
                    CircularProgressIndicator(
                      value: info.progress,
                      strokeWidth: 4,
                      backgroundColor: Colors.white24,
                      valueColor: const AlwaysStoppedAnimation(Colors.white),
                    ),
                    Text('$pct%', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 14)),
                  ]),
                ),
              ),
              // النصوص
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(18, 16, 150, 16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                      decoration: BoxDecoration(color: Colors.white.withAlpha(230), borderRadius: BorderRadius.circular(20)),
                      child: Text(info.monthLabel,
                          style: const TextStyle(color: Color(0xFFC85372), fontSize: 12, fontWeight: FontWeight.w700)),
                    ),
                    const SizedBox(height: 6),
                    const Text('أنتِ الآن في', style: TextStyle(color: Colors.white, fontSize: 14)),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: AlignmentDirectional.centerStart,
                      child: Text('الأسبوع ${info.week}',
                          style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w800, height: 1.15)),
                    ),
                    Text('متبقي ${info.weeksLeft} أسبوعاً من رحلة حملكِ',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: Colors.white, fontSize: 13, height: 1.35)),
                    const SizedBox(height: 12),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: info.progress,
                        minHeight: 8,
                        backgroundColor: Colors.white30,
                        valueColor: const AlwaysStoppedAnimation(Colors.white),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
