import 'package:flutter/material.dart';

import '../../core/data/pregnancy_calc.dart';
import '../../core/routes.dart';
import '../../core/services/auth_service.dart';
import '../../core/services/profile_store.dart';
import '../../core/theme/app_colors.dart';
import '../account/account_screens.dart';
import '../booking/my_bookings_screen.dart';
import '../emergency/emergency_contact_sheet.dart';
import '../notifications/notifications_screen.dart';
import '../setup/pregnancy_info_screen.dart';
import 'week_picker.dart';

/// تبويب حسابي
class AccountTab extends StatelessWidget {
  const AccountTab({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([ProfileStore.instance, AuthService.instance]),
      builder: (context, _) {
        final store = ProfileStore.instance;
        final name = AuthService.instance.currentUserName ?? 'حسابي';
        final appt = store.nextAppointment;
        return SafeArea(
          bottom: false,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 110),
            children: [
              // الاسم والرقم: بتضغطي عليهم عشان تعدّليهم
              Material(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                child: InkWell(
                  borderRadius: BorderRadius.circular(20),
                  onTap: () => EditProfileScreen.open(context),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(children: [
                      const CircleAvatar(
                        radius: 30,
                        backgroundColor: AppColors.roseSoft,
                        child: Icon(Icons.person_rounded, color: AppColors.roseDeep, size: 32),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(AuthService.instance.fullName ?? name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                          if ((AuthService.instance.phone ?? '').isNotEmpty)
                            Text(AuthService.instance.phone!,
                                textDirection: TextDirection.ltr,
                                style: const TextStyle(fontSize: 14, color: AppColors.textMuted)),
                        ]),
                      ),
                      const Icon(Icons.edit_outlined, color: AppColors.roseDeep),
                    ]),
                  ),
                ),
              ),
              const _Section('حملي'),
              _Tile(
                icon: Icons.pregnant_woman_rounded,
                title: 'ملف الحمل',
                value: store.calc == null
                    ? 'غير محدد، اضغطي عشان تضيفيه'
                    : '${store.calc!.weekLabel} · الولادة المتوقعة ${PregnancyCalc.formatDate(store.calc!.dueDate)}',
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const PregnancyInfoScreen(editing: true)),
                ),
              ),
              _Tile(
                icon: Icons.event_outlined,
                title: 'موعدي الجاي',
                value: appt == null ? 'غير محدد' : '${appt.day}/${appt.month}/${appt.year}',
                onTap: () => pickAppointment(context),
              ),
              _Tile(
                icon: Icons.event_note_outlined,
                title: 'حجوزاتي',
                value: 'جلساتك مع الطبيبة أو القابلة أو الأخصائية',
                onTap: () => MyBookingsScreen.open(context),
              ),
              const _Section('الأمان'),
              _Tile(
                icon: Icons.contact_emergency_outlined,
                title: 'شخص للطوارئ',
                value: store.emergencyPhone == null
                    ? 'غير محدد، اضغطي عشان تضيفيه'
                    : '${store.emergencyName ?? ''} · ${store.emergencyPhone}',
                onTap: () => showEmergencyContactSheet(context),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Material(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  child: SwitchListTile(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                    secondary: const Icon(Icons.vibration_rounded, color: AppColors.rose),
                    activeColor: AppColors.roseDeep,
                    title: const Text('هزّي الجوال للطوارئ', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                    subtitle: const Text('3 هزّات قوية بتفتح شاشة الطوارئ والتطبيق مفتوح',
                        style: TextStyle(fontSize: 14, color: AppColors.textMuted)),
                    value: store.shakeOn,
                    onChanged: store.setShakeOn,
                  ),
                ),
              ),
              const _Section('التطبيق'),
              _Tile(
                icon: Icons.notifications_none_rounded,
                title: 'الإشعارات',
                value: 'نصيحة وتمرين كل أسبوع، وتذكير بالموعد',
                onTap: () => NotificationSettingsScreen.open(context),
              ),
              _Tile(
                icon: Icons.lock_outline_rounded,
                title: 'الخصوصية',
                value: 'شو بنحفظ ووين',
                onTap: () => PrivacyScreen.open(context),
              ),
              _Tile(
                icon: Icons.help_outline_rounded,
                title: 'عن نبض والمساعدة',
                value: 'أسئلة بتتكرر، وفريق نبض',
                onTap: () => AboutScreen.open(context),
              ),
              const SizedBox(height: 20),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(50), foregroundColor: AppColors.roseDeep),
                icon: const Icon(Icons.logout_rounded),
                label: const Text('تسجيل الخروج', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                onPressed: () async {
                  await AuthService.instance.signOut();
                  if (!context.mounted) return;
                  Navigator.of(context).pushNamedAndRemoveUntil(Routes.login, (_) => false);
                },
              ),
              const SizedBox(height: 6),
              TextButton(
                onPressed: () => DeleteAccountScreen.open(context),
                child: const Text('حذف الحساب', style: TextStyle(color: Color(0xFFD64545), fontWeight: FontWeight.w700)),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _Section extends StatelessWidget {
  const _Section(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(4, 18, 4, 8),
        child: Text(text, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AppColors.textMuted)),
      );
}

class _Tile extends StatelessWidget {
  const _Tile({required this.icon, required this.title, required this.value, this.onTap});
  final IconData icon;
  final String title;
  final String value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        child: ListTile(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          leading: Icon(icon, color: AppColors.rose),
          title: Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          subtitle: Text(value, style: const TextStyle(fontSize: 14, color: AppColors.textMuted)),
          trailing: onTap == null ? null : const Icon(Icons.chevron_left_rounded),
          onTap: onTap,
        ),
      ),
    );
  }
}
