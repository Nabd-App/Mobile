import 'package:flutter/material.dart';

import '../../core/services/profile_store.dart';
import '../../core/theme/app_colors.dart';

/// إضافة أو تعديل شخص الطوارئ. بترجع true إذا انحفظ.
Future<bool?> showEmergencyContactSheet(BuildContext context) {
  final s = ProfileStore.instance;
  final name = TextEditingController(text: s.emergencyName ?? '');
  final phone = TextEditingController(text: s.emergencyPhone ?? '');
  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: Colors.white,
    builder: (ctx) => Padding(
      padding: EdgeInsets.fromLTRB(24, 0, 24, 20 + MediaQuery.of(ctx).viewInsets.bottom),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const Text('شخص للطوارئ', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
        const SizedBox(height: 6),
        const Text('حدا قريب منكِ بيقدر يجي بسرعة: الزوج، الأم، الأخت، أو جارة. بزر الطوارئ بتبعتيله رسالة بضغطة وحدة.',
            style: TextStyle(fontSize: 14.5, color: AppColors.textMuted, height: 1.5)),
        const SizedBox(height: 14),
        TextField(controller: name, decoration: const InputDecoration(labelText: 'الاسم', prefixIcon: Icon(Icons.person_outline))),
        const SizedBox(height: 10),
        TextField(
          controller: phone,
          keyboardType: TextInputType.phone,
          textDirection: TextDirection.ltr,
          decoration: const InputDecoration(labelText: 'رقم الجوال', hintText: '059xxxxxxx', prefixIcon: Icon(Icons.phone_outlined)),
        ),
        const SizedBox(height: 16),
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
          onPressed: () async {
            if (phone.text.replaceAll(RegExp(r'[^0-9]'), '').length < 7) {
              ScaffoldMessenger.of(ctx).showSnackBar(const SnackBar(content: Text('اكتبي رقم جوال صحيح')));
              return;
            }
            await s.setEmergencyContact(name.text, phone.text);
            if (ctx.mounted) Navigator.of(ctx).pop(true);
          },
          child: const Text('حفظ', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
        ),
        if (s.emergencyPhone != null)
          TextButton(
            onPressed: () async {
              await s.setEmergencyContact(null, null);
              if (ctx.mounted) Navigator.of(ctx).pop(false);
            },
            child: const Text('احذفي الشخص'),
          ),
      ]),
    ),
  );
}
