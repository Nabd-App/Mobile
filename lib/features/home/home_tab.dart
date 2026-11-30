import 'package:flutter/material.dart';

import '../../core/data/areas.dart';
import '../../core/data/pregnancy_calc.dart';
import '../../core/data/pregnancy_data.dart';
import '../../core/services/auth_service.dart';
import '../../core/services/profile_store.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/area_picker.dart';
import '../events/events_screen.dart';
import '../journey/journey_screen.dart';
import '../notifications/notifications_screen.dart';
import '../setup/pregnancy_info_screen.dart';
import '../tools/birth_bag_screen.dart';
import '../tools/booking_screen.dart';
import '../tools/contraction_timer_screen.dart';
import '../tools/exercises_screen.dart';
import '../tools/psych_support_screen.dart';
import 'danger_sheet.dart';
import 'services_tab.dart';
import 'week_picker.dart';
import 'widgets/week_hero_card.dart';

Future<void> _editPregnancy(BuildContext context) =>
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => const PregnancyInfoScreen(editing: true)));

/// الرئيسية: الترحيب، كرت الأسبوع، الأسابيع، علامات الخطر، اختصارات، موعد، نصيحة اليوم
class HomeTab extends StatelessWidget {
  const HomeTab({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: ProfileStore.instance,
      builder: (context, _) {
        final store = ProfileStore.instance;
        final week = store.week;
        final name = AuthService.instance.currentUserName;
        return SafeArea(
          bottom: false,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 110),
            children: [
              _Header(name: name),
              const SizedBox(height: 18),
              if (week == null)
                _SetWeekCard(onTap: () => _editPregnancy(context))
              else ...[
                WeekHeroCard(info: PregnancyData.of(week), onTap: () => JourneyScreen.open(context, week)),
                if (store.calc != null) ...[
                  const SizedBox(height: 10),
                  Row(children: [
                    const Icon(Icons.child_friendly_outlined, size: 18, color: AppColors.roseDeep),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        '${store.calc!.weekLabel} · موعد الولادة المتوقع ${PregnancyCalc.formatDate(store.calc!.dueDate)}',
                        style: const TextStyle(fontSize: 13.5, color: AppColors.textMuted),
                      ),
                    ),
                  ]),
                ],
                const SizedBox(height: 22),
                const Text('رحلة أسبوعاً بأسبوع',
                    style: TextStyle(color: AppColors.rose, fontSize: 13, fontWeight: FontWeight.w700)),
                const SizedBox(height: 2),
                const Text('استكشفي مراحل الحمل', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                const SizedBox(height: 12),
                _WeekStrip(current: week),
              ],
              const SizedBox(height: 20),
              const _DangerCard(),
              const SizedBox(height: 20),
              const Text('اختصارات', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
              const SizedBox(height: 10),
              const _QuickActions(),
              const SizedBox(height: 20),
              _AppointmentCard(date: store.nextAppointment),
              const SizedBox(height: 14),
              _EventsCard(store: store),
              const SizedBox(height: 14),
              const _TipCard(),
            ],
          ),
        );
      },
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({this.name});
  final String? name;

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(name == null ? 'مرحباً بكِ 👋' : 'مرحباً بكِ، $name 👋',
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
          const SizedBox(height: 2),
          const Text('نتمنى لكِ ولصغيركِ يوماً هادئاً', style: TextStyle(color: AppColors.textMuted, fontSize: 14)),
        ]),
      ),
      Container(
        width: 46,
        height: 46,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.fieldBorder),
        ),
        child: IconButton(
          tooltip: 'التنبيهات',
          icon: const Icon(Icons.notifications_none_rounded, color: AppColors.text),
          onPressed: () => NotificationsScreen.open(context),
        ),
      ),
    ]);
  }
}

class _SetWeekCard extends StatelessWidget {
  const _SetWeekCard({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.roseSoft,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: const Padding(
          padding: EdgeInsets.all(20),
          child: Row(children: [
            Icon(Icons.pregnant_woman_rounded, color: AppColors.roseDeep, size: 40),
            SizedBox(width: 14),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('بأي أسبوع إنتِ؟', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                SizedBox(height: 4),
                Text('حطي أسبوع حملك عشان نتابع معك أسبوع بأسبوع', style: TextStyle(color: AppColors.textMuted, fontSize: 14)),
              ]),
            ),
            Icon(Icons.chevron_left_rounded, color: AppColors.roseDeep),
          ]),
        ),
      ),
    );
  }
}

class _WeekStrip extends StatefulWidget {
  const _WeekStrip({required this.current});
  final int current;

  @override
  State<_WeekStrip> createState() => _WeekStripState();
}

class _WeekStripState extends State<_WeekStrip> {
  static const _itemW = 62.0;
  late final ScrollController _c;

  @override
  void initState() {
    super.initState();
    final i = widget.current - PregnancyData.minWeek;
    _c = ScrollController(initialScrollOffset: ((i - 3) * _itemW).clamp(0.0, double.infinity).toDouble());
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final weeks = [for (var w = PregnancyData.minWeek; w <= PregnancyData.maxWeek; w++) w];
    return SizedBox(
      height: 96,
      child: ListView.builder(
        controller: _c,
        scrollDirection: Axis.horizontal,
        itemCount: weeks.length,
        itemBuilder: (context, i) {
          final w = weeks[i];
          final on = w == widget.current;
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Semantics(
              button: true,
              selected: on,
              label: 'الأسبوع $w',
              child: GestureDetector(
                onTap: () => JourneyScreen.open(context, w),
                child: Container(
                  width: _itemW - 8,
                  margin: EdgeInsets.symmetric(vertical: on ? 0 : 8),
                  decoration: BoxDecoration(
                    gradient: on ? AppColors.buttonGradient : null,
                    color: on ? null : Colors.white,
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: [BoxShadow(color: Colors.black.withAlpha(12), blurRadius: 8, offset: const Offset(0, 3))],
                  ),
                  child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Text('أسبوع', style: TextStyle(fontSize: 12, color: on ? Colors.white : AppColors.textMuted)),
                    const SizedBox(height: 4),
                    on
                        ? Container(
                            width: 38,
                            height: 38,
                            alignment: Alignment.center,
                            decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                            child: Text('$w',
                                style: const TextStyle(color: AppColors.roseDeep, fontSize: 18, fontWeight: FontWeight.w800)),
                          )
                        : Text('$w', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
                  ]),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _DangerCard extends StatelessWidget {
  const _DangerCard();

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFFFDECEC),
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => showDangerSheet(context),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(children: [
            Container(
              width: 46,
              height: 46,
              decoration: const BoxDecoration(color: Color(0xFFD64545), shape: BoxShape.circle),
              child: const Icon(Icons.emergency_outlined, color: Colors.white),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('علامات الخطر', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: Color(0xFFB03030))),
                SizedBox(height: 2),
                Text('اعرفي إمتى لازم تروحي على الطوارئ فوراً', style: TextStyle(fontSize: 14, color: AppColors.text)),
              ]),
            ),
            const Icon(Icons.chevron_left_rounded, color: Color(0xFFB03030)),
          ]),
        ),
      ),
    );
  }
}

class _QuickActions extends StatelessWidget {
  const _QuickActions();

  @override
  Widget build(BuildContext context) {
    final w = ProfileStore.instance.week ?? 0;
    final actions = [
      // رفق إله زر عائم تحت، فهون بنفتح تفاصيل الجنين بأسبوعها
      (Icons.child_care_outlined, 'تفاصيل الجنين',
          () => w == 0 ? _editPregnancy(context) : JourneyScreen.open(context, w)),
      (Icons.self_improvement_rounded, 'تماريني', () => ExercisesScreen.open(context)),
      (Icons.spa_outlined, 'الدعم النفسي', () => PsychSupportScreen.open(context)),
      (Icons.card_giftcard_rounded, 'المساعدات', () => AidLinksScreen.open(context)),
      (Icons.event_outlined, 'موعدي الجاي', () => pickAppointment(context)),
      (Icons.pregnant_woman_rounded, 'ملف حملي', () => _editPregnancy(context)),
      // أدوات بتتغيّر حسب الأسبوع
      (Icons.calendar_month_outlined, 'احجزي جلسة', () => BookingScreen.open(context)),
      w >= 37
          ? (Icons.timer_outlined, 'مؤقّت الطلق', () => ContractionTimerScreen.open(context))
          : (Icons.luggage_outlined, 'شنطة الولادة', () => BirthBagScreen.open(context)),
    ];
    return GridView.count(
      crossAxisCount: 4,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      childAspectRatio: .68,
      children: [
        for (final a in actions)
          Material(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            child: InkWell(
              borderRadius: BorderRadius.circular(18),
              onTap: a.$3,
              // الأيقونة دايماً بنفس المكان من فوق، فكل الأيقونات بتطلع على خط واحد
              // حتى لو اسم نزل على سطرين، والمربع طويل كفاية للسطرين
              child: Padding(
                padding: const EdgeInsets.fromLTRB(4, 14, 4, 0),
                child: Column(mainAxisAlignment: MainAxisAlignment.start, children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: const BoxDecoration(color: AppColors.roseSoft, shape: BoxShape.circle),
                    child: Icon(a.$1, color: AppColors.roseDeep, size: 23),
                  ),
                  const SizedBox(height: 8),
                  Text(a.$2,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, height: 1.25)),
                ]),
              ),
            ),
          ),
      ],
    );
  }
}

class _AppointmentCard extends StatelessWidget {
  const _AppointmentCard({this.date});
  final DateTime? date;

  @override
  Widget build(BuildContext context) {
    final d = date;
    final text = d == null
        ? 'ما في موعد محفوظ. اضغطي عشان تضيفي موعدك الجاي.'
        : '${_weekday(d)} ${d.day}/${d.month}/${d.year}${_inDays(d)}';
    return _InfoCard(
      icon: Icons.event_available_outlined,
      title: 'موعدي الجاي',
      body: text,
      onTap: () => pickAppointment(context),
    );
  }

  static String _weekday(DateTime d) =>
      const ['الإثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة', 'السبت', 'الأحد'][d.weekday - 1];

  static String _inDays(DateTime d) {
    final today = DateTime.now();
    final n = DateTime(d.year, d.month, d.day).difference(DateTime(today.year, today.month, today.day)).inDays;
    if (n == 0) return ' · اليوم';
    if (n == 1) return ' · بكرة';
    if (n > 1) return ' · بعد $n أيام';
    return ' · فات الموعد، حدّثيه';
  }
}

class _TipCard extends StatelessWidget {
  const _TipCard();

  @override
  Widget build(BuildContext context) {
    final i = DateTime.now().difference(DateTime(2026)).inDays % dailyTips.length;
    return _InfoCard(icon: Icons.lightbulb_outline_rounded, title: 'نصيحة اليوم', body: dailyTips[i]);
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.icon, required this.title, required this.body, this.onTap});
  final IconData icon;
  final String title;
  final String body;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Icon(icon, color: AppColors.rose, size: 26),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                const SizedBox(height: 4),
                Text(body, style: const TextStyle(fontSize: 14.5, color: AppColors.text, height: 1.5)),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}



/// كرت الفعاليات بالرئيسية. إذا ما حدّدت منطقتها بنطلب منها هون.
class _EventsCard extends StatelessWidget {
  const _EventsCard({required this.store});
  final ProfileStore store;

  Future<void> _pickArea(BuildContext context) async {
    final r = await showAreaSheet(context);
    if (r == null) return;
    await store.setArea(governorateId: r.governorateId, locality: r.locality, displaced: r.displaced);
  }

  @override
  Widget build(BuildContext context) {
    final noArea = !store.hasArea;
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: () => noArea ? _pickArea(context) : EventsScreen.open(context),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(children: [
            CircleAvatar(
              radius: 24,
              backgroundColor: AppColors.roseSoft,
              child: Icon(noArea ? Icons.location_on_outlined : Icons.event_outlined, color: AppColors.roseDeep),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(noArea ? 'وين إنتِ هلّق؟' : 'ندوات وفعاليات قريبة منك',
                    style: const TextStyle(fontSize: 16.5, fontWeight: FontWeight.w800)),
                const SizedBox(height: 2),
                Text(
                  noArea
                      ? 'حدّدي منطقتك عشان نوريكِ الفعاليات وأماكن الرعاية الأقرب'
                      : Areas.label(store.governorateId, store.locality),
                  style: const TextStyle(fontSize: 13.5, color: AppColors.textMuted),
                ),
              ]),
            ),
            const Icon(Icons.chevron_left_rounded, color: AppColors.textHint),
          ]),
        ),
      ),
    );
  }
}
