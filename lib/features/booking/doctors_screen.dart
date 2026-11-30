import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/data/booking_models.dart';
import '../../core/services/booking_service.dart';
import '../../core/theme/app_colors.dart';
import 'booking_flow.dart';
import 'booking_widgets.dart';

/// قائمة الدكاترة والأخصائيات: بحث، منطقة، نوع الجلسة
class DoctorsScreen extends StatefulWidget {
  const DoctorsScreen({super.key, required this.specialty});
  final String specialty;

  @override
  State<DoctorsScreen> createState() => _DoctorsScreenState();
}

class _DoctorsScreenState extends State<DoctorsScreen> {
  String _q = '';
  String _area = areas.first;
  SessionType? _type;
  List<Doctor>? _list;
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
      final l = await BookingService.instance.doctors(specialty: widget.specialty, area: _area, type: _type, query: _q);
      if (mounted && r == _req) setState(() => _list = l);
    } catch (_) {
      if (mounted && r == _req) setState(() => _error = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final spec = specialtyOf(widget.specialty);
    return BookingScaffold(
      title: spec.name,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
        children: [
          if (BookingService.instance.isSample) const SampleNote(),
          TextField(
            onChanged: (v) {
              _q = v.trim();
              _load();
            },
            decoration: InputDecoration(
              hintText: 'ابحثي بالاسم أو العيادة ...',
              hintStyle: const TextStyle(color: AppColors.textHint, fontSize: 14.5),
              prefixIcon: const Icon(Icons.search_rounded, color: AppColors.textHint),
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: kLine)),
              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AppColors.rose)),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 42,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: areas.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, i) => Pill(
                label: areas[i],
                icon: i == 0 ? Icons.place_outlined : null,
                on: _area == areas[i],
                onTap: () {
                  _area = areas[i];
                  _load();
                },
              ),
            ),
          ),
          const SizedBox(height: 8),
          Wrap(spacing: 8, children: [
            Pill(label: 'كل الجلسات', on: _type == null, onTap: () {
              _type = null;
              _load();
            }),
            for (final t in SessionType.values)
              Pill(
                label: t.label,
                icon: t == SessionType.voice ? Icons.call_outlined : Icons.local_hospital_outlined,
                on: _type == t,
                onTap: () {
                  _type = t;
                  _load();
                },
              ),
          ]),
          const SizedBox(height: 14),
          if (_error)
            ErrorState(onRetry: _load)
          else if (_list == null)
            const Padding(padding: EdgeInsets.all(30), child: Center(child: CircularProgressIndicator(color: AppColors.rose)))
          else if (_list!.isEmpty)
            EmptyState(
              icon: Icons.person_search_outlined,
              title: 'ما لقينا حدا بهالبحث',
              body: 'جربي منطقة تانية، أو اختاري "أول أخصائية متاحة" ونحنا بنوصلك بأقرب وحدة.',
              action: OutlinedButton(
                onPressed: () => Navigator.of(context).pushReplacement(
                  MaterialPageRoute(builder: (_) => FirstAvailableScreen(specialty: widget.specialty)),
                ),
                child: const Text('أول أخصائية متاحة'),
              ),
            )
          else
            for (final d in _list!) DoctorCard(d),
        ],
      ),
    );
  }
}

class DoctorCard extends StatelessWidget {
  const DoctorCard(this.d, {super.key});
  final Doctor d;

  @override
  Widget build(BuildContext context) => CardBox(
        onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => DoctorProfileScreen(doctor: d))),
        child: Row(children: [
          DoctorAvatar(d),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Flexible(child: Text(d.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800))),
                if (d.verified) ...[const SizedBox(width: 6), const VerifiedTag()],
              ]),
              const SizedBox(height: 2),
              Text(specialtyOf(d.specialty).name, style: const TextStyle(fontSize: 13, color: AppColors.roseDeep, fontWeight: FontWeight.w700)),
              const SizedBox(height: 4),
              Row(children: [
                const Icon(Icons.location_on_outlined, size: 15, color: AppColors.textMuted),
                const SizedBox(width: 3),
                Expanded(
                  child: Text('${d.clinic} · ${d.area}',
                      maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13, color: AppColors.textMuted)),
                ),
              ]),
              const SizedBox(height: 6),
              Wrap(spacing: 6, children: [for (final t in d.types) _TypeTag(t)]),
            ]),
          ),
          const Icon(Icons.chevron_left_rounded),
        ]),
      );
}

class _TypeTag extends StatelessWidget {
  const _TypeTag(this.t);
  final SessionType t;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(color: const Color(0xFFF7EEF0), borderRadius: BorderRadius.circular(20)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(t == SessionType.voice ? Icons.call_outlined : Icons.local_hospital_outlined, size: 13, color: AppColors.textMuted),
          const SizedBox(width: 4),
          Text(t.label, style: const TextStyle(fontSize: 11.5, color: AppColors.textMuted)),
        ]),
      );
}

/// صفحة الدكتورة
class DoctorProfileScreen extends StatelessWidget {
  const DoctorProfileScreen({super.key, required this.doctor});
  final Doctor doctor;

  /// بيفتح الخريطة: بالإحداثيات إذا موجودة، وإلا بحث باسم العيادة والمنطقة
  static Future<void> _directions(BuildContext context, Doctor d) async {
    if (d.sample) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('هاي عيادة نموذج. الموقع الحقيقي بيظهر لما تنضم العيادة لنبض.')),
      );
      return;
    }
    final url = d.lat != null && d.lng != null
        ? 'https://www.google.com/maps/dir/?api=1&destination=${d.lat},${d.lng}'
        : 'https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent('${d.clinic} ${d.area}')}';
    await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final d = doctor;
    return BookingScaffold(
      title: 'صفحة الأخصائية',
      bottom: GradientButton(
        label: 'احجزي موعد',
        icon: Icons.event_available_outlined,
        onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => SlotPickerScreen(doctor: d))),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
        children: [
          if (d.sample) const SampleNote(),
          CardBox(
            padding: const EdgeInsets.fromLTRB(16, 22, 16, 18),
            child: Column(children: [
              DoctorAvatar(d, size: 84),
              const SizedBox(height: 12),
              Text(d.name, style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w800)),
              const SizedBox(height: 4),
              Text(specialtyOf(d.specialty).name,
                  style: const TextStyle(fontSize: 14.5, color: AppColors.roseDeep, fontWeight: FontWeight.w700)),
              if (d.verified) ...[const SizedBox(height: 6), const VerifiedTag()],
            ]),
          ),
          if (d.specialty == 'psych') const PrivacyNote(),
          CardBox(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('نبذة', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
              const SizedBox(height: 6),
              Text(d.about, style: const TextStyle(fontSize: 14.5, height: 1.6)),
            ]),
          ),
          CardBox(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('المكان', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              Row(children: [
                const IconSquare(Icons.local_hospital_outlined, size: 38),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(d.clinic, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                    Text(d.area, style: const TextStyle(fontSize: 13.5, color: AppColors.textMuted)),
                  ]),
                ),
              ]),
              if (d.hours != null) ...[
                const SizedBox(height: 10),
                Row(children: [
                  const Icon(Icons.schedule_rounded, size: 20, color: AppColors.rose),
                  const SizedBox(width: 8),
                  Expanded(child: Text(d.hours!, style: const TextStyle(fontSize: 14))),
                ]),
              ],
              const SizedBox(height: 12),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.roseDeep,
                  side: const BorderSide(color: kLine),
                  minimumSize: const Size.fromHeight(46),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: () => _directions(context, d),
                icon: const Icon(Icons.near_me_outlined),
                label: const Text('الاتجاهات', style: TextStyle(fontWeight: FontWeight.w800)),
              ),
            ]),
          ),
          CardBox(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('أنواع الجلسات', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              for (final t in d.types)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(children: [
                    Icon(t == SessionType.voice ? Icons.call_outlined : Icons.local_hospital_outlined, size: 20, color: AppColors.rose),
                    const SizedBox(width: 8),
                    Text(t.label, style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600)),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        t == SessionType.voice ? '(الأخصائية بتتصل فيكِ)' : '(بتروحي على العيادة)',
                        style: const TextStyle(fontSize: 12.5, color: AppColors.textMuted),
                      ),
                    ),
                  ]),
                ),
            ]),
          ),
        ],
      ),
    );
  }
}
