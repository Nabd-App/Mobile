import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/theme/app_colors.dart';

/// شنطة الولادة: قائمة بتشطب عليها، ومحفوظة على الجوال
class BirthBagScreen extends StatefulWidget {
  const BirthBagScreen({super.key});

  static Future<void> open(BuildContext context) =>
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => const BirthBagScreen()));

  @override
  State<BirthBagScreen> createState() => _BirthBagScreenState();
}

class _BirthBagScreenState extends State<BirthBagScreen> {
  static const _key = 'nabd_birth_bag';

  static const groups = <(String, List<String>)>[
    ('الأوراق', ['الهوية', 'كرت أو أوراق متابعة الحمل والفحوصات', 'كرت المساعدات أو الأونروا إذا موجود', 'رقم شخص للطوارئ مكتوب على ورقة']),
    ('إلكِ', [
      'فوط ولادة (كمية منيحة)',
      'ملابس داخلية وغيار',
      'شال أو جلباب واسع',
      'شبشب',
      'فرشاة ومعجون ومشط',
      'مي للشرب',
      'أكل خفيف: تمر، بسكويت',
      'ضو أو بطارية، وشاحن',
    ]),
    ('للبيبي', ['حفاضات', '2–3 قطع ملابس', 'طاقية وجرابات', 'لفّة أو بطانية', 'قماش قطن نظيف']),
    ('منيح يكون معكِ', ['مصاري فكّة للمواصلات', 'مناديل مبللة', 'كيس نظيف للأغراض المتّسخة', 'معقّم إيدين']),
  ];

  Set<String> _done = {};

  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((p) {
      if (mounted) setState(() => _done = (p.getStringList(_key) ?? []).toSet());
    });
  }

  Future<void> _toggle(String item, bool v) async {
    setState(() => v ? _done.add(item) : _done.remove(item));
    final p = await SharedPreferences.getInstance();
    await p.setStringList(_key, _done.toList());
  }

  @override
  Widget build(BuildContext context) {
    final total = groups.fold<int>(0, (n, g) => n + g.$2.length);
    final ready = groups.fold<int>(0, (n, g) => n + g.$2.where(_done.contains).length);
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(backgroundColor: AppColors.background, title: const Text('شنطة الولادة', style: TextStyle(fontWeight: FontWeight.w800))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 30),
        children: [
          Text('جاهز $ready من $total', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.roseDeep)),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: total == 0 ? 0 : ready / total,
              minHeight: 10,
              backgroundColor: AppColors.roseSoft,
              color: AppColors.roseDeep,
            ),
          ),
          const SizedBox(height: 6),
          const Text('منيح تكون الشنطة جاهزة جنب الباب من الأسبوع 36.', style: TextStyle(fontSize: 13.5, color: AppColors.textMuted)),
          for (final g in groups) ...[
            Padding(
              padding: const EdgeInsets.only(top: 16, bottom: 4),
              child: Text(g.$1, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
            ),
            Material(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              child: Column(children: [
                for (final it in g.$2)
                  CheckboxListTile(
                    value: _done.contains(it),
                    onChanged: (v) => _toggle(it, v ?? false),
                    activeColor: AppColors.roseDeep,
                    controlAffinity: ListTileControlAffinity.leading,
                    title: Text(it,
                        style: TextStyle(
                          fontSize: 15,
                          decoration: _done.contains(it) ? TextDecoration.lineThrough : null,
                          color: _done.contains(it) ? AppColors.textMuted : AppColors.text,
                        )),
                  ),
              ]),
            ),
          ],
        ],
      ),
    );
  }
}
