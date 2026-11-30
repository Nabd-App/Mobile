import 'package:flutter/material.dart';

import '../../core/data/weekly_tips.dart';
import '../../core/services/notification_service.dart';
import '../../core/services/profile_store.dart';
import '../../core/theme/app_colors.dart';
import '../setup/pregnancy_info_screen.dart';

/// شاشة الإشعارات: نصايح هالأسبوع والأسبوع اللي قبله، حتى لو فاتها الإشعار
class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  static Future<void> open(BuildContext context) =>
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => const NotificationsScreen()));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        title: const Text('الإشعارات', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 20)),
        actions: [
          IconButton(
            tooltip: 'إعدادات الإشعارات',
            icon: const Icon(Icons.tune_rounded),
            onPressed: () => NotificationSettingsScreen.open(context),
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: ProfileStore.instance,
        builder: (context, _) {
          final w = ProfileStore.instance.week;
          if (w == null) return const _NoWeek();
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 30),
            children: [
              _Header('هالأسبوع · الأسبوع $w'),
              for (final t in WeeklyTips.forWeek(w)) _TipCard(t),
              if (w > 4) ...[
                const SizedBox(height: 14),
                _Header('الأسبوع اللي فات · ${w - 1}'),
                for (final t in WeeklyTips.forWeek(w - 1)) _TipCard(t, faded: true),
              ],
              const SizedBox(height: 12),
              const Text(
                'هاي نصايح توعوية عامة، مش بديل عن القابلة أو الطبيبة. إذا في نزيف، أو وجع قوي، أو قلّت حركة البيبي، روحي على الطوارئ.',
                style: TextStyle(fontSize: 13, color: AppColors.textMuted, height: 1.5),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 10, top: 4),
        child: Text(text, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.roseDeep)),
      );
}

class _TipCard extends StatelessWidget {
  const _TipCard(this.tip, {this.faded = false});
  final WeeklyTip tip;
  final bool faded;

  @override
  Widget build(BuildContext context) {
    final icon = switch (tip.kind) {
      TipKind.week => Icons.favorite_rounded,
      TipKind.exercise => Icons.self_improvement_rounded,
      TipKind.care => Icons.restaurant_rounded,
    };
    return Opacity(
      opacity: faded ? 0.75 : 1,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.fieldBorder),
        ),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: AppColors.roseSoft,
            child: Icon(icon, color: AppColors.roseDeep, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(tip.title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
              const SizedBox(height: 4),
              Text(tip.body, style: const TextStyle(fontSize: 14.5, height: 1.55, color: AppColors.text)),
            ]),
          ),
        ]),
      ),
    );
  }
}

class _NoWeek extends StatelessWidget {
  const _NoWeek();

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(30),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.notifications_none_rounded, size: 56, color: AppColors.rose),
            const SizedBox(height: 12),
            const Text('ضيفي أسبوع حملك عشان توصلك نصايح وتمارين بتناسبكِ كل أسبوع.',
                textAlign: TextAlign.center, style: TextStyle(fontSize: 16, height: 1.5)),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () => Navigator.of(context)
                  .push(MaterialPageRoute(builder: (_) => const PregnancyInfoScreen(editing: true))),
              child: const Text('ضيفي ملف الحمل'),
            ),
          ]),
        ),
      );
}

/// إعدادات الإشعارات: تشغيل وإطفاء كل نوع، ووقت وصول النصايح
class NotificationSettingsScreen extends StatelessWidget {
  const NotificationSettingsScreen({super.key});

  static Future<void> open(BuildContext context) =>
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => const NotificationSettingsScreen()));

  static String hourLabel(int h) {
    final part = h < 12 ? 'الصبح' : (h < 17 ? 'الظهر' : 'المسا');
    final h12 = h % 12 == 0 ? 12 : h % 12;
    return '$h12 $part';
  }

  @override
  Widget build(BuildContext context) {
    final n = NotificationService.instance;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        title: const Text('إعدادات الإشعارات', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 20)),
      ),
      body: ListenableBuilder(
        listenable: n,
        builder: (context, _) => ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 30),
          children: [
            _Switch('نصيحة الأسبوع', 'نصيحة عن مرحلتكِ، وأكل وعناية بالنفس', n.tipsOn, n.setTips),
            _Switch('تمرين الأسبوع', 'تمرين خفيف وآمن بيناسب أسبوعكِ', n.exerciseOn, n.setExercise),
            _Switch('تذكير بالموعد', 'مسا اليوم اللي قبله، والصبح بنفس اليوم', n.apptOn, n.setAppt),
            _Switch('وينك؟ طمنينا عليكِ', 'إذا ما فتحتي التطبيق ${NotificationService.checkinDays} أيام، بنطمّن عليكِ', n.checkinOn,
                n.setCheckin),
            const SizedBox(height: 8),
            Material(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              child: ListTile(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                leading: const Icon(Icons.schedule_rounded, color: AppColors.rose),
                title: const Text('وقت وصول النصايح', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                subtitle: Text(hourLabel(n.hour), style: const TextStyle(color: AppColors.textMuted)),
                trailing: const Icon(Icons.chevron_left_rounded),
                onTap: () async {
                  final t = await showTimePicker(
                    context: context,
                    initialTime: TimeOfDay(hour: n.hour, minute: 0),
                    helpText: 'اختاري الساعة',
                  );
                  if (t != null) await n.setHour(t.hour);
                },
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'الإشعارات بتنحفظ على جوالكِ وبتوصل حتى بدون نت. إذا ما وصلتك، تأكدي إنه الإشعارات مسموحة لتطبيق نبض من إعدادات الجوال.',
              style: TextStyle(fontSize: 13, color: AppColors.textMuted, height: 1.5),
            ),
          ],
        ),
      ),
    );
  }
}

class _Switch extends StatelessWidget {
  const _Switch(this.title, this.subtitle, this.value, this.onChanged);
  final String title;
  final String subtitle;
  final bool value;
  final Future<void> Function(bool) onChanged;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          child: SwitchListTile(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
            activeColor: AppColors.roseDeep,
            title: Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
            subtitle: Text(subtitle, style: const TextStyle(fontSize: 13.5, color: AppColors.textMuted)),
            value: value,
            onChanged: onChanged,
          ),
        ),
      );
}
