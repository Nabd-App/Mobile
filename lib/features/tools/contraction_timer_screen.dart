import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/app_colors.dart';
import '../emergency/emergency_screen.dart';

/// مؤقّت الطلق: بتضغط لما يبلّش الطلق ولما يخلص.
/// بيحسب مدة كل طلق، والوقت بين كل طلق والتاني، وبيحكيلها إمتى تطلع على المستشفى.
class ContractionTimerScreen extends StatefulWidget {
  const ContractionTimerScreen({super.key});

  static Future<void> open(BuildContext context) =>
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ContractionTimerScreen()));

  @override
  State<ContractionTimerScreen> createState() => _ContractionTimerScreenState();
}

class _Contraction {
  _Contraction(this.start);
  final DateTime start;
  DateTime? end;
  Duration get length => (end ?? DateTime.now()).difference(start);
}

class _ContractionTimerScreenState extends State<ContractionTimerScreen> {
  final _list = <_Contraction>[];
  Timer? _tick;

  bool get _active => _list.isNotEmpty && _list.last.end == null;

  @override
  void initState() {
    super.initState();
    _tick = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  void _toggle() {
    HapticFeedback.mediumImpact();
    setState(() {
      if (_active) {
        _list.last.end = DateTime.now();
      } else {
        _list.add(_Contraction(DateTime.now()));
      }
    });
  }

  /// الوقت من بداية طلق لبداية اللي بعده
  Duration? _gap(int i) => i == 0 ? null : _list[i].start.difference(_list[i - 1].start);

  /// آخر 4 طلقات خلصوا: معدّل المدة والوقت بينهم
  ({Duration avgGap, Duration avgLen, int n})? get _recent {
    final done = _list.where((c) => c.end != null).toList();
    if (done.length < 3) return null;
    final last = done.sublist(done.length > 4 ? done.length - 4 : 0);
    var gaps = Duration.zero, lens = Duration.zero;
    for (var i = 1; i < last.length; i++) {
      gaps += last[i].start.difference(last[i - 1].start);
    }
    for (final c in last) {
      lens += c.length;
    }
    return (avgGap: gaps ~/ (last.length - 1), avgLen: lens ~/ last.length, n: last.length);
  }

  String _fmt(Duration d) =>
      d.inMinutes > 0 ? '${d.inMinutes} د ${d.inSeconds % 60} ث' : '${d.inSeconds} ث';

  ({String text, Color color, bool go}) _advice() {
    final r = _recent;
    if (r == null) {
      return (text: 'سجّلي 3 طلقات على الأقل عشان نحسبلك.', color: AppColors.textMuted, go: false);
    }
    final gapMin = r.avgGap.inSeconds / 60, lenSec = r.avgLen.inSeconds;
    if (gapMin <= 5 && lenSec >= 45) {
      return (text: 'الطلق صار منتظم وقريب (كل ${gapMin.toStringAsFixed(0)} دقايق تقريباً). **روحي على المستشفى هلأ.**', color: const Color(0xFFC62828), go: true);
    }
    if (gapMin <= 10) {
      return (
        text: 'الطلق كل ${gapMin.toStringAsFixed(0)} دقايق تقريباً. جهّزي حالك وشنطتك. إذا المستشفى بعيد أو المواصلات صعبة، اطلعي من هلأ.',
        color: const Color(0xFFB26A00),
        go: false
      );
    }
    return (text: 'الطلق لسا متباعد (كل ${gapMin.toStringAsFixed(0)} دقيقة تقريباً). ارتاحي، واشربي مي، وضلّي سجّلي.', color: const Color(0xFF2E7D32), go: false);
  }

  @override
  Widget build(BuildContext context) {
    final adv = _advice();
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        title: const Text('مؤقّت الطلق', style: TextStyle(fontWeight: FontWeight.w800)),
        actions: [
          if (_list.isNotEmpty)
            IconButton(tooltip: 'من الأول', icon: const Icon(Icons.restart_alt_rounded), onPressed: () => setState(_list.clear)),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 30),
        children: [
          const Text('اضغطي لما يبلّش الطلق، واضغطي كمان مرة لما يخلص.', style: TextStyle(fontSize: 15, height: 1.5)),
          const SizedBox(height: 20),
          Center(
            child: GestureDetector(
              onTap: _toggle,
              child: Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _active ? const Color(0xFFC62828) : null,
                  gradient: _active ? null : AppColors.buttonGradient,
                ),
                alignment: Alignment.center,
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Text(_active ? 'خلص الطلق' : 'بلّش الطلق',
                      style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800)),
                  if (_active)
                    Text(_fmt(_list.last.length), style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700)),
                ]),
              ),
            ),
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: adv.color.withAlpha(25), borderRadius: BorderRadius.circular(16)),
            child: Text(adv.text.replaceAll('**', ''),
                style: TextStyle(fontSize: 15.5, height: 1.5, fontWeight: FontWeight.w700, color: adv.color)),
          ),
          if (adv.go) ...[
            const SizedBox(height: 10),
            FilledButton.icon(
              style: FilledButton.styleFrom(backgroundColor: const Color(0xFFC62828), minimumSize: const Size.fromHeight(52)),
              onPressed: () => EmergencyScreen.open(Navigator.of(context)),
              icon: const Icon(Icons.emergency_rounded),
              label: const Text('الطوارئ والإسعاف', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
            ),
          ],
          const SizedBox(height: 12),
          const Text(
            'وروحي فوراً بدون ما تستني الطلق إذا: نزلت مية، أو نزل دم، أو قلّت حركة البيبي، أو صار الوجع قوي كتير ومستمر.',
            style: TextStyle(fontSize: 14, color: Color(0xFFB03030), fontWeight: FontWeight.w700, height: 1.5),
          ),
          if (_list.isNotEmpty) ...[
            const SizedBox(height: 18),
            const Text('الطلقات', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
            for (var i = _list.length - 1; i >= 0; i--)
              ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                leading: CircleAvatar(radius: 14, backgroundColor: AppColors.roseSoft, child: Text('${i + 1}', style: const TextStyle(fontSize: 12))),
                title: Text('المدة: ${_fmt(_list[i].length)}${_list[i].end == null ? ' (هلأ)' : ''}'),
                subtitle: _gap(i) == null ? null : Text('بعد اللي قبله بـ ${_fmt(_gap(i)!)}'),
              ),
          ],
        ],
      ),
    );
  }
}
