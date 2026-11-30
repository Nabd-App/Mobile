import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/data/care_places.dart';
import '../../core/data/pregnancy_calc.dart';
import '../../core/services/care_service.dart';
import '../../core/theme/app_colors.dart';
import '../booking/booking_widgets.dart';

/// أماكن الرعاية القريبة (من تصميم الفيجما)
class CarePlacesScreen extends StatefulWidget {
  const CarePlacesScreen({super.key});

  static Future<void> open(BuildContext context) =>
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => const CarePlacesScreen()));

  @override
  State<CarePlacesScreen> createState() => _CarePlacesScreenState();
}

class _CarePlacesScreenState extends State<CarePlacesScreen> {
  String _q = '';
  List<CarePlace>? _list;
  bool _error = false;
  int _req = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final r = ++_req;
    setState(() {
      _list = null;
      _error = false;
    });
    try {
      final l = await CareService.instance.places(query: _q);
      if (mounted && r == _req) setState(() => _list = l);
    } catch (_) {
      if (mounted && r == _req) setState(() => _error = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final list = _list ?? const <CarePlace>[];
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('أماكن الرعاية القريبة', style: TextStyle(fontWeight: FontWeight.w800)),
        shape: const Border(bottom: BorderSide(color: Color(0xFFF3E6EA))),
      ),
      body: DecoratedBox(
        decoration: const BoxDecoration(gradient: AppColors.pageGradient),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 30),
          children: [
            TextField(
              onChanged: (v) {
                _q = v.trim();
                _load();
              },
              decoration: InputDecoration(
                hintText: 'ابحثي عن مركز رعاية أو نقطة طبية ...',
                hintStyle: const TextStyle(color: AppColors.textHint, fontSize: 14.5),
                prefixIcon: const Icon(Icons.search_rounded, color: AppColors.textHint),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
                enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AppColors.fieldBorder)),
                focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AppColors.rose)),
              ),
            ),
            const SizedBox(height: 14),
            if (CareService.instance.isSample) const SampleNote(text: 'نسخة تجريبية: الأماكن نموذج لحد ما نربطها بمصدر رسمي موثّق.'),
            if (_error)
              ErrorState(onRetry: _load)
            else if (_list == null)
              const Padding(padding: EdgeInsets.all(30), child: Center(child: CircularProgressIndicator(color: AppColors.rose)))
            else if (list.isEmpty)
              const Padding(
                padding: EdgeInsets.all(30),
                child: Text('ما لقينا مكان بهالاسم', textAlign: TextAlign.center, style: TextStyle(color: AppColors.textMuted)),
              ),
            for (final p in list) _PlaceCard(p),
          ],
        ),
      ),
    );
  }
}

class _PlaceCard extends StatelessWidget {
  const _PlaceCard(this.p);
  final CarePlace p;

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFF3E6EA)),
          boxShadow: [BoxShadow(color: Colors.black.withAlpha(8), blurRadius: 10, offset: const Offset(0, 3))],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => CarePlaceDetailScreen(p))),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(children: [
                const _HospitalIcon(),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(p.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 6),
                    Row(children: [
                      const Icon(Icons.location_on_outlined, size: 16, color: AppColors.textMuted),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(p.address ?? 'العنوان يظهر بعد ربط مصدر رسمي',
                            style: const TextStyle(fontSize: 13, color: AppColors.textMuted)),
                      ),
                    ]),
                    const SizedBox(height: 4),
                    Text(p.servicesLine, style: const TextStyle(fontSize: 12.5, color: Color(0xFF4CA37A))),
                  ]),
                ),
                const Icon(Icons.chevron_left_rounded),
              ]),
            ),
          ),
        ),
      );
}

class _HospitalIcon extends StatelessWidget {
  const _HospitalIcon();
  @override
  Widget build(BuildContext context) => Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(color: AppColors.roseSoft, borderRadius: BorderRadius.circular(14)),
        child: const Icon(Icons.local_hospital_outlined, color: AppColors.roseDeep),
      );
}

/// تفاصيل مركز الرعاية
class CarePlaceDetailScreen extends StatelessWidget {
  const CarePlaceDetailScreen(this.p, {super.key});
  final CarePlace p;

  void _notReady(BuildContext context) => ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('هاي بيانات نموذج. الموقع والرقم بيظهروا بعد التحقق من المصدر الرسمي.')),
      );

  @override
  Widget build(BuildContext context) {
    final hasLoc = p.verified && p.lat != null && p.lng != null;
    final hasPhone = p.verified && p.phone != null;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('تفاصيل مركز الرعاية', style: TextStyle(fontWeight: FontWeight.w800)),
        shape: const Border(bottom: BorderSide(color: Color(0xFFF3E6EA))),
      ),
      body: DecoratedBox(
        decoration: const BoxDecoration(gradient: AppColors.pageGradient),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 30),
          children: [
            // مكان الخريطة: بتنضاف خريطة حقيقية لما يكون في إحداثيات موثقة
            GestureDetector(
              onTap: hasLoc ? () => _openMap(p) : null,
              child: Container(
                height: 170,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  color: const Color(0xFFB9AEB2),
                  boxShadow: [BoxShadow(color: Colors.black.withAlpha(20), blurRadius: 10, offset: const Offset(0, 4))],
                ),
                child: const Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Icon(Icons.location_on_outlined, color: Colors.white, size: 44),
                  SizedBox(height: 4),
                  Text('خريطة الموقع', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w800)),
                ]),
              ),
            ),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFF3E6EA)),
              ),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Icon(p.verified ? Icons.verified_outlined : Icons.shield_outlined, size: 18, color: const Color(0xFF4CA37A)),
                  const SizedBox(width: 6),
                  Text(p.verified ? 'موثّق من مصدر رسمي' : 'نموذج بيانات – غير منشور',
                      style: const TextStyle(fontSize: 12.5, color: Color(0xFF4CA37A), fontWeight: FontWeight.w700)),
                ]),
                const SizedBox(height: 10),
                Text(p.verified ? p.name : 'اسم المركز الصحي', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                const SizedBox(height: 6),
                Text(p.address ?? 'العنوان ووسائل الاتصال تُعرض بعد التحقق من المصدر الرسمي.',
                    style: const TextStyle(fontSize: 14, color: AppColors.textMuted, height: 1.5)),
                const Divider(height: 28, color: Color(0xFFF3E6EA)),
                const Text('الخدمات المتاحة', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                const SizedBox(height: 10),
                Wrap(spacing: 8, runSpacing: 8, children: [
                  for (final s in p.services)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(color: const Color(0xFFF7EEF0), borderRadius: BorderRadius.circular(20)),
                      child: Text(s, style: const TextStyle(fontSize: 12.5, color: AppColors.textMuted)),
                    ),
                ]),
                const SizedBox(height: 12),
                Text(
                  p.updatedAt == null ? 'آخر تحديث: غير متاح في النموذج' : 'آخر تحديث: ${PregnancyCalc.formatDate(p.updatedAt!)}',
                  style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
                ),
              ]),
            ),
            const SizedBox(height: 22),
            Row(children: [
              Expanded(
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.rose,
                    minimumSize: const Size.fromHeight(50),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: hasPhone ? () => launchUrl(Uri.parse('tel:${p.phone}')) : () => _notReady(context),
                  icon: const Icon(Icons.call_outlined),
                  label: const Text('اتصال', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.roseDeep,
                    backgroundColor: Colors.white,
                    side: const BorderSide(color: Color(0xFFF3E6EA)),
                    minimumSize: const Size.fromHeight(50),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: hasLoc ? () => _openMap(p) : () => _notReady(context),
                  icon: const Icon(Icons.near_me_outlined),
                  label: const Text('الاتجاهات', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                ),
              ),
            ]),
          ],
        ),
      ),
    );
  }

  static Future<void> _openMap(CarePlace p) => launchUrl(
        Uri.parse('https://www.google.com/maps/dir/?api=1&destination=${p.lat},${p.lng}'),
        mode: LaunchMode.externalApplication,
      );
}
