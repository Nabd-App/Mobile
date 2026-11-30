import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/data/support_data.dart';
import '../../core/theme/app_colors.dart';
import '../rafq/rafq_screen.dart';
import 'booking_screen.dart';

/// الدعم النفسي: احكي مع رفق، احجزي جلسة مع أخصائية، أو اتصلي بخط دعم.
class PsychSupportScreen extends StatelessWidget {
  const PsychSupportScreen({super.key});

  static Future<void> open(BuildContext context) =>
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => const PsychSupportScreen()));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        title: const Text('الدعم النفسي', style: TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 30),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: AppColors.roseSoft, borderRadius: BorderRadius.circular(20)),
            child: const Text(
              'القلق والحزن والخوف بالحمل، خصوصاً بهالظروف، شائعين كتير، ومش علامة ضعف. نفسيتكِ مهمة زي صحة جسمكِ تماماً 💕',
              style: TextStyle(fontSize: 15.5, height: 1.6),
            ),
          ),
          const SizedBox(height: 16),
          _Action(
            icon: Icons.favorite_outline_rounded,
            title: 'احكي مع رفق',
            subtitle: 'فحص مزاج سريع، وتمارين تهدئة وتنفّس',
            onTap: () => RafqScreen.open(context, start: 'mood'),
          ),
          _Action(
            icon: Icons.psychology_alt_outlined,
            title: 'احجزي جلسة مع أخصائية نفسية',
            subtitle: 'مكالمة صوتية أو زيارة، وبسرّية',
            onTap: () => BookingScreen.open(context, specialty: 'psych'),
          ),
          const Padding(
            padding: EdgeInsets.only(top: 14, bottom: 8),
            child: Text('خطوط دعم بالتلفون', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
          ),
          for (final h in helplines)
            _Action(
              icon: Icons.call_outlined,
              title: h.name,
              subtitle: '${h.desc} · ${h.shown}',
              onTap: () => launchUrl(Uri.parse('tel:${h.tel}')),
            ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: const Color(0xFFFDECEC), borderRadius: BorderRadius.circular(16)),
            child: const Text(
              'إذا إجتكِ أفكار إنك تأذي حالك، احكي فوراً مع حدا قريب منكِ وخليه يضل معكِ، وروحي على أقرب طوارئ أو اتصلي بالإسعاف 101.',
              style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700, height: 1.5),
            ),
          ),
        ],
      ),
    );
  }
}

class _Action extends StatelessWidget {
  const _Action({required this.icon, required this.title, required this.subtitle, required this.onTap});
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
            leading: CircleAvatar(backgroundColor: AppColors.roseSoft, child: Icon(icon, color: AppColors.roseDeep)),
            title: Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
            subtitle: Text(subtitle, style: const TextStyle(fontSize: 14, color: AppColors.textMuted)),
            trailing: const Icon(Icons.chevron_left_rounded),
            onTap: onTap,
          ),
        ),
      );
}
