import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../booking/booking_widgets.dart';
import '../home/danger_sheet.dart';
import '../home/services_tab.dart' show AidLinksScreen;
import '../rafq/rafq_screen.dart';
import '../tools/psych_support_screen.dart';

/// التوعية الصحية: مواضيع، بعضها شاشات بالتطبيق وبعضها بيفتح رفق (كلهم بدون نت)
class AwarenessScreen extends StatelessWidget {
  const AwarenessScreen({super.key});

  static Future<void> open(BuildContext context) =>
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => const AwarenessScreen()));

  @override
  Widget build(BuildContext context) {
    final topics = [
      (Icons.favorite_border_rounded, 'التوعية بسرطان الثدي', 'تغيّرات الثدي بالحمل، والفحص الذاتي، وإمتى تراجعي',
          () => BreastAwarenessScreen.open(context)),
      (Icons.restaurant_outlined, 'وصفات من طرد المساعدات', 'أفكار سهلة من البسكويت والسيريال والبقوليات', () => RecipesScreen.open(context)),
      (Icons.child_care_outlined, 'صحة الجنين', 'شو بيساعد البيبي ينمو صحي', () => RafqScreen.open(context, start: 'node:fetal')),
      (Icons.warning_amber_rounded, 'علامات الخطر', 'إمتى لازم تروحي على الطوارئ فوراً', () => showDangerSheet(context)),
      (Icons.spa_outlined, 'صحتكِ النفسية', 'القلق والخوف بالحمل، وكيف تطلبي دعم', () => PsychSupportScreen.open(context)),
    ];
    return BookingScaffold(
      title: 'التوعية الصحية',
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 30),
        children: [
          for (final t in topics)
            CardBox(
              onTap: t.$4,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(children: [
                IconSquare(t.$1),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(t.$2, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                    Text(t.$3, style: const TextStyle(fontSize: 13.5, color: AppColors.textMuted)),
                  ]),
                ),
                const Icon(Icons.chevron_left_rounded),
              ]),
            ),
          const SizedBox(height: 4),
          const _Disclaimer(),
        ],
      ),
    );
  }
}

/// التوعية بسرطان الثدي (أكتوبر الوردي)
class BreastAwarenessScreen extends StatelessWidget {
  const BreastAwarenessScreen({super.key});

  static Future<void> open(BuildContext context) =>
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => const BreastAwarenessScreen()));

  @override
  Widget build(BuildContext context) {
    return BookingScaffold(
      title: 'التوعية بسرطان الثدي',
      bottom: GradientButton(
        label: 'اسألي رفق',
        icon: Icons.chat_bubble_outline_rounded,
        onPressed: () => RafqScreen.open(context, start: 'node:breast_aw'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              gradient: const LinearGradient(colors: [Color(0xFFF6A3B6), Color(0xFFDC6884)]),
            ),
            child: const Row(children: [
              Icon(Icons.favorite_rounded, color: Colors.white, size: 40),
              SizedBox(width: 12),
              Expanded(
                child: Text('بالحمل الثدي بيتغيّر كتير، وأغلب التغيّرات طبيعية. بس معرفة الفرق بتطمّنك.',
                    style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700, height: 1.5)),
              ),
            ]),
          ),
          const SizedBox(height: 16),
          const _ListCard(
            icon: Icons.check_circle_outline_rounded,
            color: Color(0xFF2E7D4F),
            title: 'تغيّرات طبيعية بالحمل',
            items: [
              'بيكبر وبيصير حساس أو بيوجع شوي',
              'الهالة حوالين الحلمة بتغمق',
              'العروق بتبيّن أكتر',
              'بآخر الحمل ممكن ينزل سائل أصفر خفيف (اللبأ)',
            ],
          ),
          const _ListCard(
            icon: Icons.medical_services_outlined,
            color: Color(0xFFB03030),
            title: 'احكي للدكتورة وما تستني لبعد الولادة',
            warn: true,
            items: [
              'كتلة أو قساوة ما بتروح',
              'تغيّر بجلد الثدي: تجعّد، احمرار، أو شكل قشر البرتقال',
              'حلمة صارت لجوا فجأة',
              'إفرازات فيها دم',
              'وجع بمكان واحد ما بيروح',
            ],
          ),
          const _ListCard(
            icon: Icons.touch_app_outlined,
            color: AppColors.roseDeep,
            title: 'الفحص الذاتي',
            items: [
              'مرة بالشهر، وانتِ تحت الدوش أو مستلقية',
              'بأطراف أصابعك، بحركات دائرية لطيفة على كل الثدي وتحت الإبط',
              'معظم الكتل بتطلع إشي بسيط، بس الفحص المبكر هو اللي بيطمّن',
              'السونار على الثدي آمن بالحمل',
            ],
          ),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: AppColors.roseSoft, borderRadius: BorderRadius.circular(16)),
            child: const Text('🎀 بشهر أكتوبر الوردي بنذكّر كل الستات بهالفحص. ذكّري حدا بتحبيه كمان.',
                style: TextStyle(fontSize: 14.5, height: 1.5, fontWeight: FontWeight.w600)),
          ),
          const SizedBox(height: 12),
          const _Disclaimer(),
        ],
      ),
    );
  }
}

/// وصفات من طرد المساعدات
class RecipesScreen extends StatelessWidget {
  const RecipesScreen({super.key});

  static Future<void> open(BuildContext context) =>
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => const RecipesScreen()));

  static const _recipes = [
    ('🥣', 'عصيدة سيريال', 'اخلطي السيريال مع مي مغلية ومبردة شوي (أو حليب بودرة بمي مغلية)، وزيدي تمر مهروس أو شوية سكر.'),
    ('🍪', 'كرات بسكويت وتمر', 'افركي البسكويت واعجنيه مع تمر مهروس، أو شوية طحينة إذا متوفرة، واعمليه كرات صغيرة لسناك بين الوجبات.'),
    ('🥛', 'بسكويت مع حليب', 'نقّعي البسكويت بحليب بودرة دافي إذا معدتك تعبانة، بيصير طري وسهل على المعدة.'),
    ('🍲', 'مع العدس والرز', 'وجبة فيها عدس أو فول أو حمص من الطرد بتكمّل البروتين والحديد إلك وللبيبي.'),
  ];

  @override
  Widget build(BuildContext context) {
    return BookingScaffold(
      title: 'وصفات من المساعدات',
      bottom: GradientButton(
        label: 'اسألي رفق عن وصفات تانية',
        icon: Icons.chat_bubble_outline_rounded,
        onPressed: () => RafqScreen.open(context, start: 'node:recipes'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        children: [
          const Text(
            'الطرد والبسكويت والسيريال اللي بتوصلك معمولين إلك وللبيبي، وفيهم حديد وفيتامينات وطاقة. هاي أفكار بسيطة تخليهم أطيب:',
            style: TextStyle(fontSize: 15, height: 1.6),
          ),
          const SizedBox(height: 14),
          for (final r in _recipes)
            CardBox(
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(color: AppColors.roseSoft, borderRadius: BorderRadius.circular(16)),
                  alignment: Alignment.center,
                  child: Text(r.$1, style: const TextStyle(fontSize: 28)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(r.$2, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 4),
                    Text(r.$3, style: const TextStyle(fontSize: 14, height: 1.6)),
                  ]),
                ),
              ]),
            ),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: const Color(0xFFE5F4EC), borderRadius: BorderRadius.circular(16)),
            child: const Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Icon(Icons.clean_hands_outlined, color: Color(0xFF2E7D4F)),
              SizedBox(width: 10),
              Expanded(
                child: Text('اغسلي إيديكِ قبل التحضير، واستعملي مي مغلية، وما تخلي العصيدة المحضّرة لوقت طويل لأنها بتخرب بسرعة.',
                    style: TextStyle(fontSize: 14, height: 1.5)),
              ),
            ]),
          ),
          const SizedBox(height: 12),
          CardBox(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Row(children: [
                Icon(Icons.medication_outlined, color: AppColors.roseDeep),
                SizedBox(width: 8),
                Text('الحبوب والمكملات', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
              ]),
              const SizedBox(height: 6),
              const Text(
                'الحديد وحمض الفوليك والفيتامينات ما بتنطبخ. خديها زي ما بتحكيلك العيادة، وما تزيدي الجرعة من حالك. الحديد بيمتص أحسن مع البرتقال أو البندورة، وأقل مع الشاي.',
                style: TextStyle(fontSize: 14, height: 1.6),
              ),
              const SizedBox(height: 10),
              const Text('محتاجة مصاري؟ في جهات بتعطي مساعدات نقدية للحوامل، فبتقدري تخلي المكملات إلك.',
                  style: TextStyle(fontSize: 14, height: 1.6, color: AppColors.textMuted)),
              TextButton.icon(
                onPressed: () => AidLinksScreen.open(context),
                icon: const Icon(Icons.card_giftcard_rounded),
                label: const Text('روابط المساعدات الرسمية', style: TextStyle(fontWeight: FontWeight.w800)),
              ),
            ]),
          ),
          const _Disclaimer(),
        ],
      ),
    );
  }
}

class _ListCard extends StatelessWidget {
  const _ListCard({required this.icon, required this.color, required this.title, required this.items, this.warn = false});
  final IconData icon;
  final Color color;
  final String title;
  final List<String> items;
  final bool warn;

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: warn ? const Color(0xFFFDECEC) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: warn ? const Color(0xFFF4C7C7) : kLine),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Icon(icon, color: color),
            const SizedBox(width: 8),
            Expanded(child: Text(title, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: color))),
          ]),
          const SizedBox(height: 8),
          for (final s in items)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Padding(padding: const EdgeInsets.only(top: 8), child: Icon(Icons.circle, size: 6, color: color)),
                const SizedBox(width: 10),
                Expanded(child: Text(s, style: const TextStyle(fontSize: 14.5, height: 1.55))),
              ]),
            ),
        ]),
      );
}

class _Disclaimer extends StatelessWidget {
  const _Disclaimer();
  @override
  Widget build(BuildContext context) => const Padding(
        padding: EdgeInsets.only(top: 8),
        child: Text('المعلومات للتوعية العامة ولا تُغني عن متابعة الطبيبة أو القابلة.',
            textAlign: TextAlign.center, style: TextStyle(fontSize: 12.5, color: AppColors.textMuted)),
      );
}
