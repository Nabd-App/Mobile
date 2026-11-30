import 'package:flutter/material.dart';

import '../../core/data/pregnancy_data.dart';
import '../../core/services/profile_store.dart';
import '../../core/theme/app_colors.dart';

/// نافذة اختيار أسبوع الحمل
Future<void> pickWeek(BuildContext context) async {
  final store = ProfileStore.instance;
  var value = store.week ?? 12;
  final result = await showModalBottomSheet<int>(
    context: context,
    showDragHandle: true,
    backgroundColor: Colors.white,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setSheet) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            const Text('بأي أسبوع إنتِ؟', textAlign: TextAlign.center, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
            const SizedBox(height: 4),
            const Text('إذا مش متأكدة، اسألي القابلة أو احسبيه من أول يوم بآخر دورة.',
                textAlign: TextAlign.center, style: TextStyle(color: AppColors.textMuted, fontSize: 14)),
            const SizedBox(height: 16),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              IconButton.filledTonal(
                tooltip: 'زيدي أسبوع',
                onPressed: value < PregnancyData.maxWeek ? () => setSheet(() => value++) : null,
                icon: const Icon(Icons.add),
              ),
              const SizedBox(width: 18),
              Text('$value', style: const TextStyle(fontSize: 44, fontWeight: FontWeight.w800, color: AppColors.roseDeep)),
              const SizedBox(width: 18),
              IconButton.filledTonal(
                tooltip: 'نقّصي أسبوع',
                onPressed: value > PregnancyData.minWeek ? () => setSheet(() => value--) : null,
                icon: const Icon(Icons.remove),
              ),
            ]),
            Slider(
              value: value.toDouble(),
              min: PregnancyData.minWeek.toDouble(),
              max: PregnancyData.maxWeek.toDouble(),
              divisions: PregnancyData.maxWeek - PregnancyData.minWeek,
              label: 'الأسبوع $value',
              onChanged: (v) => setSheet(() => value = v.round()),
            ),
            const SizedBox(height: 8),
            FilledButton(
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(50), backgroundColor: AppColors.rose),
              onPressed: () => Navigator.pop(ctx, value),
              child: const Text('حفظ', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
            ),
          ]),
        ),
      ),
    ),
  );
  if (result != null) await store.setWeek(result);
}

/// اختيار تاريخ الموعد الجاي
Future<void> pickAppointment(BuildContext context) async {
  final store = ProfileStore.instance;
  final now = DateTime.now();
  final d = await showDatePicker(
    context: context,
    initialDate: store.nextAppointment != null && store.nextAppointment!.isAfter(now) ? store.nextAppointment! : now,
    firstDate: DateTime(now.year, now.month, now.day),
    lastDate: now.add(const Duration(days: 300)),
    helpText: 'موعدي الجاي',
    cancelText: 'إلغاء',
    confirmText: 'حفظ',
  );
  if (d != null) await store.setNextAppointment(d);
}
