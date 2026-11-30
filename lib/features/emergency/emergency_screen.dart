import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/services/profile_store.dart';
import '../care/care_places_screen.dart';
import 'emergency_contact_sheet.dart';

/// شاشة الطوارئ: بتنفتح لما تهز الجوال، أو من زر الطوارئ.
/// كل اللي فيها بيشتغل بدون نت (الاتصال والرسائل بتمشي على شبكة الجوال).
///
/// ليش ما بنتصل لحالنا بالإسعاف؟ لأنه الجوال ممكن ينهز بالغلط (بالشنطة، بالمشي، بالسيارة)،
/// والاتصال الغلط بيضيّع وقت الإسعاف. فالشاشة بتنفتح فوراً، وضغطة وحدة بتتصل.
class EmergencyScreen extends StatelessWidget {
  const EmergencyScreen({super.key, this.fromShake = false});
  final bool fromShake;

  static bool _isOpen = false;
  static bool get isOpen => _isOpen;

  static Future<void> open(NavigatorState nav, {bool fromShake = false}) async {
    if (_isOpen) return;
    _isOpen = true;
    HapticFeedback.heavyImpact();
    try {
      await nav.push(MaterialPageRoute(builder: (_) => EmergencyScreen(fromShake: fromShake), fullscreenDialog: true));
    } finally {
      _isOpen = false;
    }
  }

  static const _red = Color(0xFFC62828);

  static Future<void> smsContact(BuildContext context) async {
    final s = ProfileStore.instance;
    const msg = 'أنا حامل وتعبانة ومحتاجة مساعدة هلّق. تعال/تعالي بسرعة أو اتصل/ي فيّ. (من تطبيق نبض)';
    if (s.emergencyPhone == null) {
      final ok = await showEmergencyContactSheet(context);
      if (ok != true || s.emergencyPhone == null) return;
    }
    await launchUrl(Uri.parse('sms:${s.emergencyPhone}?body=${Uri.encodeComponent(msg)}'));
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: ProfileStore.instance,
      builder: (context, _) {
        final s = ProfileStore.instance;
        final who = s.emergencyName ?? 'شخص قريب';
        return Scaffold(
          backgroundColor: const Color(0xFFFFF5F5),
          appBar: AppBar(
            backgroundColor: const Color(0xFFFFF5F5),
            leading: IconButton(icon: const Icon(Icons.close_rounded), onPressed: () => Navigator.of(context).pop()),
            title: const Text('طوارئ', style: TextStyle(fontWeight: FontWeight.w800, color: _red)),
          ),
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
              children: [
                const Text('إنتِ مش لحالك 💕',
                    textAlign: TextAlign.center, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
                const SizedBox(height: 6),
                const Text('إذا في نزيف، أو نزول مية، أو وجع قوي، أو قلّت حركة البيبي، أو صداع قوي مع زغللة، روحي فوراً على أقرب طوارئ أو قسم ولادة.',
                    textAlign: TextAlign.center, style: TextStyle(fontSize: 15.5, height: 1.55)),
                const SizedBox(height: 20),
                _BigButton(
                  color: _red,
                  icon: Icons.call_rounded,
                  label: 'اتصلي بالإسعاف 101',
                  onTap: () => launchUrl(Uri.parse('tel:101')),
                ),
                const SizedBox(height: 12),
                _BigButton(
                  color: const Color(0xFFE5607F),
                  icon: Icons.sms_rounded,
                  label: s.emergencyPhone == null ? 'ابعتي رسالة لشخص قريب' : 'ابعتي رسالة لـ $who',
                  onTap: () => smsContact(context),
                ),
                if (s.emergencyPhone != null) ...[
                  const SizedBox(height: 12),
                  _BigButton(
                    color: const Color(0xFF8E5B9E),
                    icon: Icons.phone_in_talk_rounded,
                    label: 'اتصلي بـ $who',
                    onTap: () => launchUrl(Uri.parse('tel:${s.emergencyPhone}')),
                  ),
                ],
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: _red,
                    backgroundColor: Colors.white,
                    side: const BorderSide(color: Color(0xFFF1DCDC)),
                    minimumSize: const Size.fromHeight(56),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  ),
                  onPressed: () => CarePlacesScreen.open(context),
                  icon: const Icon(Icons.location_on_outlined),
                  label: const Text('أماكن الرعاية القريبة', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
                ),
                const SizedBox(height: 22),
                TextButton.icon(
                  onPressed: () => showEmergencyContactSheet(context),
                  icon: const Icon(Icons.person_add_alt_1_rounded),
                  label: Text(s.emergencyPhone == null ? 'ضيفي شخص للطوارئ' : 'غيّري شخص الطوارئ'),
                ),
                if (fromShake)
                  OutlinedButton(
                    style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('انفتحت بالغلط، رجّعيني', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _BigButton extends StatelessWidget {
  const _BigButton({required this.color, required this.icon, required this.label, required this.onTap});
  final Color color;
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => FilledButton.icon(
        style: FilledButton.styleFrom(
          backgroundColor: color,
          minimumSize: const Size.fromHeight(66),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        ),
        onPressed: onTap,
        icon: Icon(icon, size: 28),
        label: Text(label, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
      );
}
