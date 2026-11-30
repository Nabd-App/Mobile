import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/data/pregnancy_calc.dart';
import '../../core/services/profile_store.dart';
import '../../core/theme/app_colors.dart';
import '../emergency/emergency_screen.dart';

/// عدّاد حركة البيبي (من الأسبوع 28).
/// بتضغط مع كل حركة. الهدف 10 حركات خلال ساعتين. إذا ما وصلت، أو الحركة أقل من العادة، تروح على العيادة بنفس اليوم.
class KickCounterScreen extends StatefulWidget {
  const KickCounterScreen({super.key});

  static Future<void> open(BuildContext context) =>
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => const KickCounterScreen()));

  @override
  State<KickCounterScreen> createState() => _KickCounterScreenState();
}

class _KickCounterScreenState extends State<KickCounterScreen> {
  static const _key = 'nabd_kick_sessions';
  static const goal = 10;
  static const limit = Duration(hours: 2);

  DateTime? _start;
  int _count = 0;
  Timer? _tick;
  List<Map<String, dynamic>> _history = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    final raw = p.getStringList(_key) ?? [];
    setState(() => _history = raw.map((e) => jsonDecode(e) as Map<String, dynamic>).toList().reversed.toList());
  }

  Future<void> _save(DateTime started, int count, Duration took) async {
    final p = await SharedPreferences.getInstance();
    final raw = p.getStringList(_key) ?? [];
    raw.add(jsonEncode({'at': started.toIso8601String(), 'count': count, 'mins': took.inMinutes}));
    await p.setStringList(_key, raw.length > 14 ? raw.sublist(raw.length - 14) : raw);
    await _load();
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  Duration get _elapsed => _start == null ? Duration.zero : DateTime.now().difference(_start!);

  void _begin() {
    _tick?.cancel();
    setState(() {
      _start = DateTime.now();
      _count = 0;
    });
    _tick = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      if (_elapsed >= limit) {
        _finish();
      } else {
        setState(() {});
      }
    });
  }

  void _kick() {
    HapticFeedback.lightImpact();
    setState(() => _count++);
    if (_count >= goal) _finish();
  }

  Future<void> _finish() async {
    if (_start == null) return;
    _tick?.cancel();
    final count = _count;
    final took = _elapsed;
    final started = _start!;
    setState(() => _start = null);
    await _save(started, count, took);
    if (!mounted) return;
    final ok = count >= goal;
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(ok ? 'الحمدلله 💕' : 'الحركة أقل من المطلوب'),
        content: Text(ok
            ? 'حسّيتي بـ $count حركات خلال ${took.inMinutes} دقيقة. البيبي نشيط ما شاء الله.'
            : 'حسّيتي بـ $count حركات بس خلال ساعتين. لازم تروحي على العيادة أو قسم الولادة اليوم عشان يطمّنوا على البيبي، ولا تستني لبكرا.'),
        actions: [
          if (!ok)
            TextButton(
              onPressed: () {
                Navigator.of(ctx).pop();
                EmergencyScreen.open(Navigator.of(context));
              },
              child: const Text('الطوارئ'),
            ),
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('تمام')),
        ],
      ),
    );
  }

  String _fmt(Duration d) =>
      '${d.inMinutes.toString().padLeft(2, '0')}:${(d.inSeconds % 60).toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final week = ProfileStore.instance.week;
    final running = _start != null;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(backgroundColor: AppColors.background, title: const Text('عدّاد حركة البيبي', style: TextStyle(fontWeight: FontWeight.w800))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 30),
        children: [
          if (week != null && week < 28)
            Container(
              padding: const EdgeInsets.all(12),
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(color: const Color(0xFFFFF4E5), borderRadius: BorderRadius.circular(14)),
              child: Text('إنتِ بالأسبوع $week. العدّ المنتظم بيبلّش من الأسبوع 28، قبلها حركة البيبي بتكون متقطعة وهاد طبيعي.',
                  style: const TextStyle(fontSize: 14, height: 1.5)),
            ),
          const Text(
            'اختاري وقت بيكون البيبي عادةً نشيط فيه (مثلاً بعد الأكل)، واقعدي أو تمددي على جنبك الشمال، واضغطي مع كل حركة: ركلة، لفّة، أو رفرفة.',
            style: TextStyle(fontSize: 15, height: 1.55),
          ),
          const SizedBox(height: 22),
          Center(
            child: GestureDetector(
              onTap: running ? _kick : _begin,
              child: Container(
                width: 210,
                height: 210,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: AppColors.buttonGradient,
                  boxShadow: [BoxShadow(color: AppColors.rose.withAlpha(90), blurRadius: 24, offset: const Offset(0, 10))],
                ),
                alignment: Alignment.center,
                child: running
                    ? Column(mainAxisSize: MainAxisSize.min, children: [
                        Text('$_count', style: const TextStyle(color: Colors.white, fontSize: 64, fontWeight: FontWeight.w800)),
                        const Text('اضغطي مع كل حركة', style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w700)),
                      ])
                    : const Text('ابدئي العدّ', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w800)),
              ),
            ),
          ),
          const SizedBox(height: 14),
          if (running) ...[
            Text('${_fmt(_elapsed)} · الهدف $goal حركات خلال ساعتين',
                textAlign: TextAlign.center, style: const TextStyle(fontSize: 15, color: AppColors.textMuted)),
            TextButton(onPressed: _finish, child: const Text('خلصت العدّ')),
          ],
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: const Color(0xFFFDECEC), borderRadius: BorderRadius.circular(16)),
            child: const Text(
              'إذا حسيتي إنه حركة البيبي قلّت عن العادة أو وقفت، روحي على العيادة أو قسم الولادة بنفس اليوم، حتى لو ما كملتي العدّ.',
              style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700, height: 1.5),
            ),
          ),
          if (_history.isNotEmpty) ...[
            const SizedBox(height: 18),
            const Text('آخر مرات العدّ', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            for (final h in _history.take(7))
              ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                leading: Icon(
                  (h['count'] as int) >= goal ? Icons.check_circle_rounded : Icons.error_outline_rounded,
                  color: (h['count'] as int) >= goal ? const Color(0xFF2E7D32) : const Color(0xFFD64545),
                ),
                title: Text('${h['count']} حركات خلال ${h['mins']} دقيقة'),
                subtitle: Text(PregnancyCalc.formatDate(DateTime.parse(h['at'] as String))),
              ),
          ],
        ],
      ),
    );
  }
}
