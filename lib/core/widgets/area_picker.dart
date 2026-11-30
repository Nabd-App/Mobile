import 'package:flutter/material.dart';

import '../data/areas.dart';
import '../theme/app_colors.dart';

/// اختيار المنطقة: المحافظة، بعدين المنطقة جوّاها، وسؤال "نازحة؟"
class AreaChoice {
  const AreaChoice(this.governorateId, this.locality, this.displaced);
  final String governorateId;
  final String? locality;
  final bool? displaced;

  String get label => Areas.label(governorateId, locality);
}

Future<AreaChoice?> showAreaSheet(BuildContext context, {AreaChoice? initial}) =>
    showModalBottomSheet<AreaChoice>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (_) => _AreaSheet(initial: initial),
    );

class _AreaSheet extends StatefulWidget {
  const _AreaSheet({this.initial});
  final AreaChoice? initial;

  @override
  State<_AreaSheet> createState() => _AreaSheetState();
}

class _AreaSheetState extends State<_AreaSheet> {
  late String? _gov = widget.initial?.governorateId;
  late String? _loc = widget.initial?.locality;
  late bool? _displaced = widget.initial?.displaced;

  Widget _chip(String label, bool on, VoidCallback onTap) => ChoiceChip(
        label: Text(label, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: on ? Colors.white : AppColors.text)),
        selected: on,
        showCheckmark: false,
        selectedColor: AppColors.rose,
        backgroundColor: AppColors.roseSoft,
        side: BorderSide.none,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        onSelected: (_) => onTap(),
      );

  @override
  Widget build(BuildContext context) {
    final g = Areas.byId(_gov);
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(20, 12, 20, 16 + MediaQuery.of(context).viewInsets.bottom),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Center(
                child: Container(width: 44, height: 5, decoration: BoxDecoration(color: AppColors.fieldBorder, borderRadius: BorderRadius.circular(4))),
              ),
              const SizedBox(height: 16),
              const Text('وين إنتِ هلّق؟', style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800)),
              const SizedBox(height: 4),
              const Text('إذا نازحة، اختاري المكان اللي إنتِ فيه هلّق.',
                  style: TextStyle(fontSize: 14, color: AppColors.textMuted)),
              const SizedBox(height: 16),
              const Text('المحافظة', style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              Wrap(spacing: 8, runSpacing: 8, children: [
                for (final x in Areas.all)
                  _chip(x.name, _gov == x.id, () => setState(() {
                        _gov = x.id;
                        _loc = x.localities.length == 1 ? x.localities.first : null;
                      })),
              ]),
              if (g != null && g.localities.length > 1) ...[
                const SizedBox(height: 18),
                const Text('المنطقة', style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800)),
                const SizedBox(height: 8),
                Wrap(spacing: 8, runSpacing: 8, children: [
                  for (final l in g.localities) _chip(l, _loc == l, () => setState(() => _loc = l)),
                ]),
              ],
              const SizedBox(height: 18),
              const Text('نازحة عن بيتك؟', style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              Wrap(spacing: 8, children: [
                _chip('آه', _displaced == true, () => setState(() => _displaced = true)),
                _chip('لا', _displaced == false, () => setState(() => _displaced = false)),
              ]),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: AppColors.roseSoft, borderRadius: BorderRadius.circular(14)),
                child: const Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Icon(Icons.lock_outline_rounded, size: 18, color: AppColors.roseDeep),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'بنستخدمها عشان نوريكِ الفعاليات وأماكن الرعاية الأقرب إلك. والمؤسسات بتشوفها كأرقام مجمّعة بس، بدون اسمك أو رقمك.',
                      style: TextStyle(fontSize: 13, height: 1.5),
                    ),
                  ),
                ]),
              ),
              const SizedBox(height: 16),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.rose,
                  minimumSize: const Size.fromHeight(54),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                onPressed: (g == null || (g.localities.length > 1 && _loc == null))
                    ? null
                    : () => Navigator.of(context).pop(AreaChoice(g.id, _loc, _displaced)),
                child: const Text('تم', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// حقل "منطقتك" داخل نموذج (بالتسجيل وتعديل الحساب)
class AreaField extends FormField<AreaChoice> {
  AreaField({super.key, super.initialValue, ValueChanged<AreaChoice>? onChanged, bool required = true})
      : super(
          validator: (v) => required && v == null ? 'اختاري منطقتك' : null,
          builder: (state) {
            final v = state.value;
            return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Row(children: [
                const Text('منطقتك الحالية', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.text)),
                if (required) const Text(' *', style: TextStyle(color: AppColors.roseDeep, fontWeight: FontWeight.w700)),
              ]),
              const SizedBox(height: 8),
              Material(
                color: AppColors.field,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: BorderSide(color: state.hasError ? AppColors.error : AppColors.fieldBorder),
                ),
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () async {
                    final r = await showAreaSheet(state.context, initial: v);
                    if (r == null) return;
                    state.didChange(r);
                    onChanged?.call(r);
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
                    child: Row(children: [
                      const Icon(Icons.location_on_outlined, color: AppColors.textHint),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(v?.label ?? 'مثال: النصيرات، الوسطى',
                            style: TextStyle(fontSize: 15, color: v == null ? AppColors.textHint : AppColors.text)),
                      ),
                      const Icon(Icons.keyboard_arrow_down_rounded, color: AppColors.textHint),
                    ]),
                  ),
                ),
              ),
              if (state.hasError)
                Padding(
                  padding: const EdgeInsetsDirectional.only(start: 12, top: 6),
                  child: Text(state.errorText!, style: const TextStyle(color: AppColors.error, fontSize: 12)),
                ),
            ]);
          },
        );
}
