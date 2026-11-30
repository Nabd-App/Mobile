import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/data/pregnancy_data.dart';
import '../../core/theme/app_colors.dart';
import '../care/care_places_screen.dart';
import '../care/content_screens.dart';
import '../emergency/emergency_screen.dart';
import '../events/events_screen.dart';
import '../rafq/rafq_screen.dart';
import '../tools/birth_bag_screen.dart';
import '../tools/booking_screen.dart';
import '../tools/contraction_timer_screen.dart';
import '../tools/exercises_screen.dart';
import '../tools/psych_support_screen.dart';
import 'danger_sheet.dart';

/// تبويب الخدمات
class ServicesTab extends StatelessWidget {
  const ServicesTab({super.key});

  @override
  Widget build(BuildContext context) {
    final items = [
      (Icons.emergency_rounded, 'الطوارئ', 'اتصال بالإسعاف، ورسالة لشخص قريب بضغطة', () => EmergencyScreen.open(Navigator.of(context))),
      (Icons.local_hospital_outlined, 'أماكن الرعاية القريبة', 'مراكز ونقاط طبية قريبة منكِ', () => CarePlacesScreen.open(context)),
      (Icons.chat_bubble_outline_rounded, 'رفق', 'مساعدك الذكي، بيحكي معك بلهجتك', () => RafqScreen.open(context)),
      (Icons.spa_outlined, 'الدعم النفسي', 'فحص مزاج، تمارين تهدئة، وأخصائية نفسية', () => PsychSupportScreen.open(context)),
      (Icons.calendar_month_outlined, 'احجزي جلسة', 'طبيبة، قابلة، أو أخصائية نفسية', () => BookingScreen.open(context)),
      (Icons.event_outlined, 'الندوات والفعاليات', 'ندوات وأيام طبية وجلسات دعم قريبة منكِ', () => EventsScreen.open(context)),
      (Icons.self_improvement_rounded, 'تمارين الحمل', 'تمارين آمنة بالصوت حسب أسبوعك', () => ExercisesScreen.open(context)),
      (Icons.timer_outlined, 'مؤقّت الطلق', 'بيحكيلك إمتى تطلعي على المستشفى', () => ContractionTimerScreen.open(context)),
      (Icons.luggage_outlined, 'شنطة الولادة', 'شو لازم تجهّزي', () => BirthBagScreen.open(context)),
      (Icons.menu_book_outlined, 'التوعية الصحية', 'سرطان الثدي، وصفات المساعدات، صحة الجنين', () => AwarenessScreen.open(context)),
      (Icons.card_giftcard_rounded, 'روابط المساعدات', 'كوبونات، مساعدات مالية، نظافة، فيتامينات', () => AidLinksScreen.open(context)),
      (Icons.warning_amber_rounded, 'علامات الخطر', 'إمتى تروحي فوراً', () => showDangerSheet(context)),
    ];
    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 110),
        children: [
          const Text('الخدمات', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
          const SizedBox(height: 16),
          for (final it in items) ...[
            Material(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                leading: CircleAvatar(backgroundColor: AppColors.roseSoft, child: Icon(it.$1, color: AppColors.roseDeep)),
                title: Text(it.$2, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
                subtitle: Text(it.$3, style: const TextStyle(fontSize: 14, color: AppColors.textMuted)),
                trailing: const Icon(Icons.chevron_left_rounded),
                onTap: it.$4,
              ),
            ),
            const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }
}

/// روابط المساعدات الرسمية مع تحذير من الاحتيال
class AidLinksScreen extends StatelessWidget {
  const AidLinksScreen({super.key});

  static Future<void> open(BuildContext context) =>
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => const AidLinksScreen()));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('روابط المساعدات', style: TextStyle(fontWeight: FontWeight.w800))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: const Color(0xFFFFF4E5), borderRadius: BorderRadius.circular(16)),
            child: const Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Icon(Icons.shield_outlined, color: Color(0xFFB26A00)),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'هاي روابط رسمية بس. التسجيل بالمساعدات مجاني، وما حدا رسمي بيطلب منك مصاري أو كلمة سر أو رمز تحقق.',
                  style: TextStyle(fontSize: 14.5, height: 1.5),
                ),
              ),
            ]),
          ),
          const SizedBox(height: 14),
          for (final a in aidLinks) ...[
            Material(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                title: Text(a.$1, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                subtitle: Text(a.$2, style: const TextStyle(fontSize: 14, color: AppColors.textMuted, height: 1.4)),
                trailing: const Icon(Icons.open_in_new_rounded, color: AppColors.rose),
                onTap: () => launchUrl(Uri.parse(a.$3), mode: LaunchMode.externalApplication),
              ),
            ),
            const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }
}
