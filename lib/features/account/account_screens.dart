import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../core/routes.dart';
import '../../core/services/auth_service.dart';
import '../../core/services/booking_service.dart';
import '../../core/services/notification_service.dart';
import '../../core/services/profile_store.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/area_picker.dart';
import '../booking/booking_widgets.dart';

/// رقم النسخة اللي بيطلع بـ "عن نبض" (نفس pubspec.yaml)
const appVersion = '0.14.0';

// ============================================================================
// تعديل الحساب: الاسم والرقم
// ============================================================================
class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  static Future<void> open(BuildContext context) =>
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => const EditProfileScreen()));

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _name = TextEditingController(text: AuthService.instance.fullName ?? '');
  final _phone = TextEditingController(text: AuthService.instance.phone ?? '');
  bool _busy = false;
  AreaChoice? _area = ProfileStore.instance.hasArea
      ? AreaChoice(ProfileStore.instance.governorateId!, ProfileStore.instance.locality, ProfileStore.instance.displaced)
      : null;

  InputDecoration _dec(String label, IconData icon) => InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: AppColors.textHint),
        filled: true,
        fillColor: Colors.white,
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: kLine)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AppColors.rose)),
      );

  Future<void> _save() async {
    if (_name.text.trim().length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('اكتبي اسمك')));
      return;
    }
    if (_phone.text.trim().isNotEmpty && _phone.text.replaceAll(RegExp(r'[^0-9]'), '').length < 9) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('رقم الجوال مش صحيح')));
      return;
    }
    setState(() => _busy = true);
    await AuthService.instance.updateProfile(name: _name.text, phone: _phone.text);
    final a = _area;
    if (a != null) {
      await ProfileStore.instance.setArea(governorateId: a.governorateId, locality: a.locality, displaced: a.displaced);
    }
    if (!mounted) return;
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('انحفظت التعديلات 💕')));
  }

  @override
  Widget build(BuildContext context) {
    final email = AuthService.instance.email;
    return BookingScaffold(
      title: 'تعديل الحساب',
      bottom: GradientButton(label: 'حفظ', loading: _busy, onPressed: _save),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
        children: [
          const Center(
            child: CircleAvatar(
              radius: 44,
              backgroundColor: AppColors.roseSoft,
              child: Icon(Icons.person_rounded, color: AppColors.roseDeep, size: 48),
            ),
          ),
          const SizedBox(height: 24),
          TextField(controller: _name, decoration: _dec('الاسم', Icons.person_outline_rounded)),
          const SizedBox(height: 14),
          TextField(
            controller: _phone,
            keyboardType: TextInputType.phone,
            textDirection: TextDirection.ltr,
            textAlign: TextAlign.right,
            decoration: _dec('رقم الجوال', Icons.phone_outlined),
          ),
          const SizedBox(height: 14),
          AreaField(initialValue: _area, required: false, onChanged: (a) => _area = a),
          if (email != null && email.isNotEmpty) ...[
            const SizedBox(height: 14),
            TextField(
              controller: TextEditingController(text: email),
              enabled: false,
              textDirection: TextDirection.ltr,
              textAlign: TextAlign.right,
              decoration: _dec('الإيميل', Icons.alternate_email_rounded),
            ),
            const Padding(
              padding: EdgeInsets.only(top: 6, right: 4),
              child: Text('الإيميل هو اللي بتدخلي فيه، وما بيتغيّر من هون.',
                  style: TextStyle(fontSize: 12.5, color: AppColors.textMuted)),
            ),
          ],
        ],
      ),
    );
  }
}

// ============================================================================
// الخصوصية
// ============================================================================
class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  static Future<void> open(BuildContext context) =>
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => const PrivacyScreen()));

  @override
  Widget build(BuildContext context) {
    const items = [
      (Icons.phone_android_rounded, 'على جوالكِ بس',
          'ملف الحمل، ومحادثاتك مع رفق، وشخص الطوارئ، وإعدادات الإشعارات، كلهم محفوظين على جوالك، وما بنرفعهم على أي سيرفر.'),
      (Icons.auto_awesome_outlined, 'رفق الذكي',
          'إذا شغّلتي الردود الذكية لرفق، سؤالك بيوصل لخدمة ذكاء اصطناعي (Google Gemini) عشان تجاوبك. ما تكتبي فيه اسمك الكامل أو رقمك أو عنوانك. الردود الأساسية والطوارئ بتشتغل بدون ما يطلع إشي من جوالك.'),
      (Icons.event_note_outlined, 'الحجوزات',
          'لما تحجزي جلسة، اسمك ورقمك وملاحظتك بيوصلوا للعيادة أو المؤسسة اللي اخترتيها بس، عشان يتواصلوا معكِ. جلسات الدعم النفسي ما بيشوفها إلا الأخصائية.'),
      (Icons.block_rounded, 'ما بنبيع بياناتك',
          'ما بنبيع ولا بنشارك معلوماتك مع أي جهة للإعلانات أو لأي هدف تاني.'),
      (Icons.delete_outline_rounded, 'إنتِ بتتحكمي',
          'بتقدري تعدّلي معلوماتك أو تحذفي حسابك وكل بياناتك بأي وقت من حسابي.'),
    ];
    return BookingScaffold(
      title: 'الخصوصية',
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 30),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: AppColors.roseSoft, borderRadius: BorderRadius.circular(20)),
            child: const Row(children: [
              Icon(Icons.lock_outline_rounded, color: AppColors.roseDeep, size: 30),
              SizedBox(width: 12),
              Expanded(
                child: Text('معلوماتك أمانة عنّا. هاد ملخص بسيط عن شو بنحفظ ووين.',
                    style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700, height: 1.5)),
              ),
            ]),
          ),
          const SizedBox(height: 16),
          for (final it in items)
            CardBox(
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                IconSquare(it.$1, size: 40),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(it.$2, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 4),
                    Text(it.$3, style: const TextStyle(fontSize: 14, height: 1.6)),
                  ]),
                ),
              ]),
            ),
          const Text('هاد ملخص. سياسة الخصوصية الكاملة بتنضاف قبل النشر.',
              textAlign: TextAlign.center, style: TextStyle(fontSize: 12.5, color: AppColors.textMuted)),
        ],
      ),
    );
  }
}

// ============================================================================
// عن نبض والمساعدة
// ============================================================================
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  static Future<void> open(BuildContext context) =>
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => const AboutScreen()));

  @override
  Widget build(BuildContext context) {
    const faq = [
      ('بيشتغل التطبيق بدون نت؟',
          'آه. ملف الحمل، والنصايح، ورفق بالردود الأساسية، والطوارئ، والإشعارات بيشتغلوا بدون نت. الحجوزات والردود الذكية لرفق بيحتاجوا نت.'),
      ('رفق بيغني عن الدكتورة؟',
          'لأ. رفق بيعطيكِ معلومات توعوية وبيطمّنك، بس ما بيشخّص وما بيوصف أدوية. لأي إشي مقلق، راجعي الطبيبة أو القابلة.'),
      ('كيف بغيّر أسبوع حملي؟', 'من حسابي ← ملف الحمل، أو من الرئيسية ← ملف حملي.'),
      ('ليش ما وصلني إشعار؟',
          'تأكدي إنه الإشعارات مسموحة لنبض من إعدادات الجوال. وبعض الجوالات بتوقف الإشعارات لتوفير البطارية: الإعدادات ← التطبيقات ← نبض ← البطارية ← بلا قيود.'),
      ('كيف بستخدم الطوارئ بسرعة؟',
          'من الزر بالخدمات، أو هزّي الجوال 3 مرات والتطبيق مفتوح. وإذا الجوال مقفول، أغلب الجوالات فيها طوارئ: اضغطي زر التشغيل 5 مرات بسرعة.'),
    ];
    return BookingScaffold(
      title: 'عن نبض والمساعدة',
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 30),
        children: [
          CardBox(
            padding: const EdgeInsets.fromLTRB(16, 22, 16, 18),
            child: Column(children: [
              Container(
                width: 74,
                height: 74,
                decoration: const BoxDecoration(shape: BoxShape.circle, gradient: AppColors.buttonGradient),
                child: const Icon(Icons.favorite_rounded, color: Colors.white, size: 38),
              ),
              const SizedBox(height: 12),
              const Text('نبض', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
              const SizedBox(height: 4),
              const Text(
                'رفيقة الحامل بغزة: متابعة الحمل أسبوع بأسبوع، ورفق اللي بيحكي بلهجتك، وتوصلك بالمساعدة والمختصين، حتى بدون نت.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14.5, color: AppColors.textMuted, height: 1.6),
              ),
              const SizedBox(height: 10),
              const Text('النسخة $appVersion', style: TextStyle(fontSize: 12.5, color: AppColors.textMuted)),
            ]),
          ),
          const Label('أسئلة بتتكرر', top: 6),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: kLine),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(children: [
              for (var i = 0; i < faq.length; i++)
                Theme(
                  data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                  child: ExpansionTile(
                    shape: i == faq.length - 1 ? null : const Border(bottom: BorderSide(color: kLine)),
                    collapsedShape: i == faq.length - 1 ? null : const Border(bottom: BorderSide(color: kLine)),
                    iconColor: AppColors.roseDeep,
                    collapsedIconColor: AppColors.textMuted,
                    title: Text(faq[i].$1, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                    childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                    expandedCrossAxisAlignment: CrossAxisAlignment.start,
                    children: [Text(faq[i].$2, style: const TextStyle(fontSize: 14, height: 1.6, color: AppColors.textMuted))],
                  ),
                ),
            ]),
          ),
          const Label('فريق نبض'),
          CardBox(
            child: Column(children: const [
              _Member('ملك نشوان', 'تطوير التطبيق ورفق'),
              _Member('دانا حمادة', 'تصميم الواجهات'),
              _Member('دانا أبو العيش', 'الباك إند'),
            ]),
          ),
          const SizedBox(height: 6),
          const Text('المعلومات بالتطبيق للتوعية العامة، ولا تغني عن متابعة الطبيبة أو القابلة.',
              textAlign: TextAlign.center, style: TextStyle(fontSize: 12.5, color: AppColors.textMuted, height: 1.5)),
        ],
      ),
    );
  }
}

class _Member extends StatelessWidget {
  const _Member(this.name, this.role);
  final String name;
  final String role;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(children: [
          const IconSquare(Icons.person_outline_rounded, size: 36),
          const SizedBox(width: 10),
          Expanded(child: Text(name, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700))),
          Text(role, style: const TextStyle(fontSize: 13, color: AppColors.textMuted)),
        ]),
      );
}

// ============================================================================
// حذف الحساب
// ============================================================================
class DeleteAccountScreen extends StatefulWidget {
  const DeleteAccountScreen({super.key});

  static Future<void> open(BuildContext context) =>
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => const DeleteAccountScreen()));

  @override
  State<DeleteAccountScreen> createState() => _DeleteAccountScreenState();
}

class _DeleteAccountScreenState extends State<DeleteAccountScreen> {
  bool _sure = false;
  bool _busy = false;
  static const _red = Color(0xFFD64545);

  Future<void> _delete() async {
        setState(() => _busy = true);
    try {
      await AuthService.instance.deleteAccount();
    } on AuthError catch (e) {
      // مثلاً ما في نت، أو لازم تدخل من جديد قبل الحذف
      if (!mounted) return;
      setState(() => _busy = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
      return;
    }
    // محادثات رفق محفوظة جوا صفحة رفق (localStorage)، فبنمسحها كمان
    try {
      await WebViewController().clearLocalStorage();
    } catch (_) {}
    // نفضّي كل الإشي المحفوظ بالذاكرة كمان
    BookingService.instance = LocalBookingService();
    await ProfileStore.instance.load();
    await NotificationService.instance.reschedule();
    if (!mounted) return;
    Navigator.of(context).pushNamedAndRemoveUntil(Routes.login, (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    const gone = [
      'حسابك ومعلوماتك (الاسم، الرقم، الإيميل)',
      'ملف الحمل وموعد المتابعة',
      'محادثاتك مع رفق',
      'حجوزاتك (والجاية منها بتنلغي)',
      'شخص الطوارئ وإعدادات الإشعارات',
    ];
    return BookingScaffold(
      title: 'حذف الحساب',
      bottom: FilledButton(
        style: FilledButton.styleFrom(
          backgroundColor: _red,
          minimumSize: const Size.fromHeight(54),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
        onPressed: _sure && !_busy ? _delete : null,
        child: _busy
            ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
            : const Text('احذفي حسابي', style: TextStyle(fontSize: 16.5, fontWeight: FontWeight.w800)),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
        children: [
          Center(
            child: Container(
              width: 76,
              height: 76,
              decoration: const BoxDecoration(color: Color(0xFFFDECEC), shape: BoxShape.circle),
              child: const Icon(Icons.delete_outline_rounded, color: _red, size: 38),
            ),
          ),
          const SizedBox(height: 16),
          const Text('متأكدة إنك بدك تحذفي حسابك؟',
              textAlign: TextAlign.center, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
          const SizedBox(height: 6),
          const Text('هالخطوة ما بترجع. رح ينحذف:',
              textAlign: TextAlign.center, style: TextStyle(fontSize: 14.5, color: AppColors.textMuted)),
          const SizedBox(height: 14),
          CardBox(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              for (final g in gone)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 5),
                  child: Row(children: [
                    const Icon(Icons.remove_circle_outline_rounded, size: 20, color: _red),
                    const SizedBox(width: 10),
                    Expanded(child: Text(g, style: const TextStyle(fontSize: 14.5))),
                  ]),
                ),
            ]),
          ),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: AppColors.roseSoft, borderRadius: BorderRadius.circular(14)),
            child: const Text('إذا بس بدك ترتاحي من الإشعارات، بتقدري تطفيها من حسابي ← الإشعارات بدل ما تحذفي الحساب 💕',
                style: TextStyle(fontSize: 13.5, height: 1.5)),
          ),
          const SizedBox(height: 10),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            activeColor: _red,
            value: _sure,
            onChanged: (v) => setState(() => _sure = v ?? false),
            title: const Text('فهمت إنه كل بياناتي رح تنحذف', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }
}
