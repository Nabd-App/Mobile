import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/data/pregnancy_data.dart';
import '../../core/services/profile_store.dart';
import '../../core/theme/app_colors.dart';
import '../emergency/emergency_screen.dart';

/// علامات الخطر + زر اتصال مباشر بالإسعاف (الاتصال ما بيحتاج نت)
Future<void> showDangerSheet(BuildContext context) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: Colors.white,
    builder: (ctx) => SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          const Text('علامات الخطر اللي ما بتستنى',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: Color(0xFFB03030))),
          const SizedBox(height: 12),
          for (final s in dangerSigns)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Padding(
                  padding: EdgeInsets.only(top: 7),
                  child: Icon(Icons.circle, size: 8, color: Color(0xFFD64545)),
                ),
                const SizedBox(width: 10),
                Expanded(child: Text(s, style: const TextStyle(fontSize: 16, height: 1.45))),
              ]),
            ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: const Color(0xFFFDECEC), borderRadius: BorderRadius.circular(16)),
            child: const Text('إذا عندك إشي منهم هلأ، روحي على أقرب طوارئ أو قسم ولادة فوراً، ولا تستني.',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, height: 1.5)),
          ),
          const SizedBox(height: 14),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFD64545),
              minimumSize: const Size.fromHeight(54),
            ),
            onPressed: () => launchUrl(Uri.parse('tel:101')),
            icon: const Icon(Icons.call),
            label: const Text('اتصلي بالإسعاف 101', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(50), foregroundColor: AppColors.roseDeep),
            onPressed: () => EmergencyScreen.smsContact(ctx),
            icon: const Icon(Icons.sms_outlined),
            label: Text(
                ProfileStore.instance.emergencyName == null
                    ? 'ابعتي رسالة لحدا قريب'
                    : 'ابعتي رسالة لـ ${ProfileStore.instance.emergencyName}',
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
          ),
        ]),
      ),
    ),
  );
}
