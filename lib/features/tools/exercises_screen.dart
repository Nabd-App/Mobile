import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';

import '../../core/data/exercises.dart';
import '../../core/services/profile_store.dart';
import '../../core/theme/app_colors.dart';

/// قائمة التمارين المناسبة لأسبوعها
class ExercisesScreen extends StatefulWidget {
  const ExercisesScreen({super.key});

  static Future<void> open(BuildContext context) =>
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ExercisesScreen()));

  @override
  State<ExercisesScreen> createState() => _ExercisesScreenState();
}

class _ExercisesScreenState extends State<ExercisesScreen> {
  bool _all = false;

  @override
  Widget build(BuildContext context) {
    final week = ProfileStore.instance.week;
    final list = _all ? exercises : exercisesFor(week);
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        title: const Text('تمارين الحمل', style: TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 30),
        children: [
          Text(
            week == null ? 'تمارين خفيفة وآمنة بتنعمل بمكان صغير' : 'تمارين بتناسب الأسبوع $week، وبتنعمل بمكان صغير',
            style: const TextStyle(fontSize: 15, color: AppColors.textMuted),
          ),
          const SizedBox(height: 8),
          Wrap(spacing: 8, children: [
            ChoiceChip(label: const Text('المناسبة إلي'), selected: !_all, onSelected: (_) => setState(() => _all = false)),
            ChoiceChip(label: const Text('كل التمارين'), selected: _all, onSelected: (_) => setState(() => _all = true)),
          ]),
          const SizedBox(height: 12),
          for (final e in list)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Material(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                child: InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => ExerciseDetailScreen(e))),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(children: [
                      ExerciseImage(e, size: 70),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(e.title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                          const SizedBox(height: 4),
                          Text(e.why, maxLines: 2, overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 13.5, color: AppColors.textMuted, height: 1.4)),
                        ]),
                      ),
                      const Icon(Icons.chevron_left_rounded),
                    ]),
                  ),
                ),
              ),
            ),
          const SizedBox(height: 6),
          const _Safety(),
        ],
      ),
    );
  }
}

/// رسمة التمرين، وإذا لسا مش موجودة بيطلع أيقونة
class ExerciseImage extends StatelessWidget {
  const ExerciseImage(this.e, {super.key, this.size = 70});
  final Exercise e;
  final double size;

  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Container(
          width: size,
          height: size,
          color: AppColors.roseSoft,
          child: Image.asset(
            e.image,
            fit: BoxFit.contain,
            errorBuilder: (_, __, ___) => Icon(Icons.self_improvement_rounded, color: AppColors.roseDeep, size: size * 0.5),
          ),
        ),
      );
}

class _Safety extends StatelessWidget {
  const _Safety();
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: const Color(0xFFFDECEC), borderRadius: BorderRadius.circular(16)),
        child: const Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(Icons.health_and_safety_outlined, color: Color(0xFFB03030)),
          SizedBox(width: 10),
          Expanded(child: Text(exerciseSafetyNote, style: TextStyle(fontSize: 14, height: 1.5, fontWeight: FontWeight.w600))),
        ]),
      );
}

/// تفاصيل التمرين + "احكيلي وعدّي معي" بالصوت (بيشتغل بدون نت إذا صوت العربي منزّل على الجوال)
class ExerciseDetailScreen extends StatefulWidget {
  const ExerciseDetailScreen(this.e, {super.key});
  final Exercise e;

  @override
  State<ExerciseDetailScreen> createState() => _ExerciseDetailScreenState();
}

class _ExerciseDetailScreenState extends State<ExerciseDetailScreen> {
  final _tts = FlutterTts();
  bool _running = false;
  String _status = '';
  int _token = 0; // بنزيده عشان نوقف الجلسة القديمة

  @override
  void initState() {
    super.initState();
    _initTts();
  }

  Future<void> _initTts() async {
    try {
      await _tts.setLanguage('ar');
      await _tts.setSpeechRate(0.45);
      await _tts.awaitSpeakCompletion(true);
    } catch (_) {}
  }

  @override
  void dispose() {
    _token++;
    _tts.stop();
    super.dispose();
  }

  Future<bool> _say(String t, int tok) async {
    if (tok != _token || !mounted) return false;
    setState(() => _status = t);
    try {
      // بنشيل الإيموجي من الكلام المحكي
      await _tts.speak(t.replaceAll(RegExp(r'[^\u0600-\u06FF0-9\s.,،؟!]'), ''));
    } catch (_) {
      await Future.delayed(Duration(milliseconds: 600 + t.length * 40));
    }
    return tok == _token && mounted;
  }

  Future<bool> _count(int n, int tok) async {
    for (var i = 1; i <= n; i++) {
      final start = DateTime.now();
      if (!await _say('$i', tok)) return false;
      final left = const Duration(seconds: 1) - DateTime.now().difference(start);
      if (left > Duration.zero) await Future.delayed(left);
    }
    return true;
  }

  Future<void> _guide() async {
    final e = widget.e;
    final tok = ++_token;
    setState(() => _running = true);
    for (final s in e.steps) {
      if (!await _say(s, tok)) return;
    }
    if (e.reps > 0) {
      if (!await _say('يلا نبلّش سوا.', tok)) return;
      for (var r = 1; r <= e.reps; r++) {
        if (!await _say(e.id.contains('breath') ? 'شهيق' : 'شدّي', tok)) return;
        if (!await _count(e.hold, tok)) return;
        if (!await _say(e.id.contains('breath') ? 'زفير' : 'ارخي', tok)) return;
        if (!await _count(e.relax, tok)) return;
        if (r < e.reps && !await _say('خلصنا $r من ${e.reps}', tok)) return;
      }
    }
    await _say('برافو عليكِ 💕 خلصنا.', tok);
    if (mounted && tok == _token) setState(() => _running = false);
  }

  void _stop() {
    _token++;
    _tts.stop();
    setState(() {
      _running = false;
      _status = '';
    });
  }

  @override
  Widget build(BuildContext context) {
    final e = widget.e;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(backgroundColor: AppColors.background, title: Text(e.title, style: const TextStyle(fontWeight: FontWeight.w800))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 30),
        children: [
          Center(child: ExerciseImage(e, size: 220)),
          const SizedBox(height: 14),
          Text(e.why, style: const TextStyle(fontSize: 15.5, height: 1.55)),
          const SizedBox(height: 14),
          const Text('الخطوات', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          for (var i = 0; i < e.steps.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                CircleAvatar(
                  radius: 13,
                  backgroundColor: AppColors.roseDeep,
                  child: Text('${i + 1}', style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w800)),
                ),
                const SizedBox(width: 10),
                Expanded(child: Text(e.steps[i], style: const TextStyle(fontSize: 15.5, height: 1.5))),
              ]),
            ),
          if (e.note != null) ...[
            const SizedBox(height: 6),
            Text('💡 ${e.note}', style: const TextStyle(fontSize: 14.5, color: AppColors.textMuted, height: 1.5)),
          ],
          const SizedBox(height: 18),
          if (_status.isNotEmpty)
            Container(
              padding: const EdgeInsets.all(16),
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(color: AppColors.roseSoft, borderRadius: BorderRadius.circular(18)),
              child: Text(_status, textAlign: TextAlign.center, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
            ),
          FilledButton.icon(
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(56)),
            onPressed: _running ? _stop : _guide,
            icon: Icon(_running ? Icons.stop_rounded : Icons.record_voice_over_rounded),
            label: Text(_running ? 'وقّفي' : (e.reps > 0 ? 'احكيلي وعدّي معي' : 'احكيلي الخطوات'),
                style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
          ),
          const SizedBox(height: 16),
          const _Safety(),
        ],
      ),
    );
  }
}
