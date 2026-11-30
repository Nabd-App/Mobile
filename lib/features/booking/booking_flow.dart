import 'package:flutter/material.dart';

import '../../core/data/booking_models.dart';
import '../../core/services/booking_service.dart';
import '../../core/theme/app_colors.dart';
import 'booking_widgets.dart';
import 'my_bookings_screen.dart';

/// مسودة الحجز اللي بتنتقل بين الخطوات
class BookingDraft {
  BookingDraft({
    required this.specialty,
    required this.type,
    this.doctor,
    this.at,
    this.preferredDay,
    this.preferredPart,
    this.phone = '',
    this.note = '',
    this.rescheduleOf,
  });

  final String specialty;
  final SessionType type;
  final Doctor? doctor;
  final DateTime? at;
  final DateTime? preferredDay;
  final DayPart? preferredPart;
  final String phone;
  final String note;

  /// إذا مش null: هاد تغيير موعد لحجز موجود
  final Booking? rescheduleOf;
}

bool _validPhone(String p) => p.replaceAll(RegExp(r'[^0-9]'), '').length >= 9;

/// حقل رقم الجوال + ملاحظة (بنعبّي الرقم المحفوظ تلقائياً)
class ContactFields extends StatefulWidget {
  const ContactFields({super.key, required this.phone, required this.note, this.notePsych = false});
  final TextEditingController phone;
  final TextEditingController note;
  final bool notePsych;

  @override
  State<ContactFields> createState() => _ContactFieldsState();
}

class _ContactFieldsState extends State<ContactFields> {
  @override
  void initState() {
    super.initState();
    if (widget.phone.text.isEmpty) {
      BookingService.instance.savedPhone().then((p) {
        if (p != null && mounted && widget.phone.text.isEmpty) setState(() => widget.phone.text = p);
      });
    }
  }

  InputDecoration _dec(String hint, IconData? icon) => InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: AppColors.textHint, fontSize: 14.5),
        prefixIcon: icon == null ? null : Icon(icon, color: AppColors.textHint),
        filled: true,
        fillColor: Colors.white,
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: kLine)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AppColors.rose)),
      );

  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const Label('رقم جوالكِ للتواصل'),
        TextField(
          controller: widget.phone,
          keyboardType: TextInputType.phone,
          textDirection: TextDirection.ltr,
          textAlign: TextAlign.right,
          decoration: _dec('059xxxxxxx', Icons.phone_outlined),
        ),
        const Label('بدك تحكيلهم إشي؟ (اختياري)'),
        TextField(
          controller: widget.note,
          maxLines: 3,
          decoration: _dec(widget.notePsych ? 'مثلاً: بحس بقلق كتير بالليل' : 'مثلاً: عندي وجع خفيف بالظهر من كم يوم', null),
        ),
      ]);
}

// ============================================================================
// أول أخصائية متاحة: نوع الجلسة، اليوم، الفترة، الرقم
// ============================================================================
class FirstAvailableScreen extends StatefulWidget {
  const FirstAvailableScreen({super.key, required this.specialty, this.rescheduleOf});
  final String specialty;
  final Booking? rescheduleOf;

  @override
  State<FirstAvailableScreen> createState() => _FirstAvailableScreenState();
}

class _FirstAvailableScreenState extends State<FirstAvailableScreen> {
  late SessionType _type = widget.rescheduleOf?.type ?? SessionType.voice;
  late DateTime _day = DayStrip.dayOnly(DateTime.now().add(const Duration(days: 1)));
  late DayPart _part = widget.rescheduleOf?.preferredPart ?? DayPart.morning;
  final _phone = TextEditingController();
  final _note = TextEditingController();

  bool get _re => widget.rescheduleOf != null;

  void _next() {
    if (!_re && !_validPhone(_phone.text)) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('اكتبي رقم جوال صحيح عشان يتواصلوا معكِ')));
      return;
    }
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => ConfirmBookingScreen(
        draft: BookingDraft(
          specialty: widget.specialty,
          type: _type,
          preferredDay: _day,
          preferredPart: _part,
          phone: _re ? widget.rescheduleOf!.phone : _phone.text.trim(),
          note: _note.text.trim(),
          rescheduleOf: widget.rescheduleOf,
        ),
      ),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final spec = specialtyOf(widget.specialty);
    return BookingScaffold(
      title: _re ? 'تغيير الموعد' : 'أول أخصائية متاحة',
      bottom: GradientButton(label: 'التالي', onPressed: _next),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          CardBox(
            child: Row(children: [
              IconSquare(specialtyIcon(spec.id)),
              const SizedBox(width: 12),
              Expanded(
                child: Text('${spec.name}\nبنوصلك بأقرب وحدة متاحة بالوقت اللي بيناسبك',
                    style: const TextStyle(fontSize: 14.5, height: 1.5, fontWeight: FontWeight.w600)),
              ),
            ]),
          ),
          if (!_re) ...[
            const Label('نوع الجلسة', top: 6),
            Wrap(spacing: 8, children: [
              for (final t in SessionType.values)
                Pill(
                  label: t.label,
                  icon: t == SessionType.voice ? Icons.call_outlined : Icons.local_hospital_outlined,
                  on: _type == t,
                  onTap: () => setState(() => _type = t),
                ),
            ]),
          ],
          const Label('أي يوم بيناسبك؟'),
          DayStrip(selected: _day, onSelect: (d) => setState(() => _day = d)),
          const Label('أي وقت؟'),
          Wrap(spacing: 8, children: [
            for (final p in DayPart.values) Pill(label: p.label, on: _part == p, onTap: () => setState(() => _part = p)),
          ]),
          if (!_re) ContactFields(phone: _phone, note: _note, notePsych: widget.specialty == 'psych'),
        ],
      ),
    );
  }
}

// ============================================================================
// اختيار الموعد عند دكتورة معيّنة
// ============================================================================
class SlotPickerScreen extends StatefulWidget {
  const SlotPickerScreen({super.key, required this.doctor, this.rescheduleOf});
  final Doctor doctor;
  final Booking? rescheduleOf;

  @override
  State<SlotPickerScreen> createState() => _SlotPickerScreenState();
}

class _SlotPickerScreenState extends State<SlotPickerScreen> {
  late SessionType _type = widget.rescheduleOf?.type ??
      (widget.doctor.types.contains(SessionType.voice) ? SessionType.voice : SessionType.visit);
  DateTime _day = DayStrip.dayOnly(DateTime.now());
  DateTime? _slot;
  List<DateTime>? _slots;
  bool _error = false;
  final _phone = TextEditingController();
  final _note = TextEditingController();

  bool get _re => widget.rescheduleOf != null;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _slots = null;
      _slot = null;
      _error = false;
    });
    try {
      final s = await BookingService.instance.freeSlots(widget.doctor.id, _day);
      if (mounted) setState(() => _slots = s);
    } catch (_) {
      if (mounted) setState(() => _error = true);
    }
  }

  void _next() {
    if (_slot == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('اختاري وقت')));
      return;
    }
    if (!_re && !_validPhone(_phone.text)) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('اكتبي رقم جوال صحيح عشان يتواصلوا معكِ')));
      return;
    }
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => ConfirmBookingScreen(
        draft: BookingDraft(
          specialty: widget.doctor.specialty,
          type: _type,
          doctor: widget.doctor,
          at: _slot,
          phone: _re ? widget.rescheduleOf!.phone : _phone.text.trim(),
          note: _note.text.trim(),
          rescheduleOf: widget.rescheduleOf,
        ),
      ),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final d = widget.doctor;
    return BookingScaffold(
      title: _re ? 'تغيير الموعد' : 'اختاري الموعد',
      bottom: GradientButton(label: 'التالي', onPressed: _slot == null ? null : _next),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          CardBox(
            padding: const EdgeInsets.all(12),
            child: Row(children: [
              DoctorAvatar(d, size: 46),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(d.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                  Text('${specialtyOf(d.specialty).name} · ${d.area}',
                      style: const TextStyle(fontSize: 13, color: AppColors.textMuted)),
                ]),
              ),
            ]),
          ),
          if (!_re && d.types.length > 1) ...[
            const Label('نوع الجلسة', top: 6),
            Wrap(spacing: 8, children: [
              for (final t in d.types)
                Pill(
                  label: t.label,
                  icon: t == SessionType.voice ? Icons.call_outlined : Icons.local_hospital_outlined,
                  on: _type == t,
                  onTap: () => setState(() => _type = t),
                ),
            ]),
          ],
          const Label('اليوم'),
          DayStrip(
            selected: _day,
            onSelect: (x) {
              _day = x;
              _load();
            },
          ),
          const Label('المواعيد الفاضية'),
          if (_error)
            ErrorState(onRetry: _load)
          else if (_slots == null)
            const Padding(
              padding: EdgeInsets.all(20),
              child: Center(child: CircularProgressIndicator(color: AppColors.rose)),
            )
          else if (_slots!.isEmpty)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: kLine)),
              child: const Text('ما في مواعيد فاضية بهاليوم. جربي يوم تاني 🌸',
                  textAlign: TextAlign.center, style: TextStyle(color: AppColors.textMuted)),
            )
          else
            Wrap(spacing: 8, runSpacing: 8, children: [
              for (final s in _slots!) Pill(label: BookingFmt.time(s), on: _slot == s, onTap: () => setState(() => _slot = s)),
            ]),
          if (!_re) ContactFields(phone: _phone, note: _note, notePsych: d.specialty == 'psych'),
        ],
      ),
    );
  }
}

// ============================================================================
// تأكيد الحجز
// ============================================================================
class ConfirmBookingScreen extends StatefulWidget {
  const ConfirmBookingScreen({super.key, required this.draft});
  final BookingDraft draft;

  @override
  State<ConfirmBookingScreen> createState() => _ConfirmBookingScreenState();
}

class _ConfirmBookingScreenState extends State<ConfirmBookingScreen> {
  bool _busy = false;

  Future<void> _submit() async {
    final d = widget.draft;
    setState(() => _busy = true);
    try {
      final svc = BookingService.instance;
      final Booking b = d.rescheduleOf != null
          ? await svc.reschedule(d.rescheduleOf!.id, at: d.at, preferredDay: d.preferredDay, preferredPart: d.preferredPart)
          : await svc.create(
              specialty: d.specialty,
              type: d.type,
              phone: d.phone,
              doctor: d.doctor,
              at: d.at,
              preferredDay: d.preferredDay,
              preferredPart: d.preferredPart,
              note: d.note,
            );
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => BookingSuccessScreen(booking: b, rescheduled: d.rescheduleOf != null)),
        (r) => r.isFirst,
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _busy = false);
      final msg = e is StateError ? e.message : 'ما زبط الحجز، تأكدي من النت وجربي كمان مرة';
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final d = widget.draft;
    final spec = specialtyOf(d.specialty);
    final when = d.at != null
        ? '${BookingFmt.date(d.at!)} · ${BookingFmt.time(d.at!)}'
        : '${BookingFmt.date(d.preferredDay!)} · ${d.preferredPart!.label}';
    return BookingScaffold(
      title: d.rescheduleOf != null ? 'تأكيد الموعد الجديد' : 'تأكيد الحجز',
      bottom: GradientButton(
        label: d.rescheduleOf != null ? 'تأكيد التغيير' : 'تأكيد الحجز',
        icon: Icons.check_rounded,
        loading: _busy,
        onPressed: _submit,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        children: [
          if (BookingService.instance.isSample) const SampleNote(),
          CardBox(
            child: Column(children: [
              _Row(icon: specialtyIcon(spec.id), label: 'مع مين', value: d.doctor?.name ?? 'أول ${spec.name} متاحة'),
              _Row(icon: Icons.medical_information_outlined, label: 'التخصص', value: spec.name),
              if (d.doctor != null) _Row(icon: Icons.location_on_outlined, label: 'المكان', value: '${d.doctor!.clinic} · ${d.doctor!.area}'),
              _Row(icon: Icons.event_outlined, label: d.at != null ? 'الموعد' : 'الوقت المفضّل', value: when),
              _Row(icon: d.type == SessionType.voice ? Icons.call_outlined : Icons.local_hospital_outlined, label: 'نوع الجلسة', value: d.type.label),
              _Row(icon: Icons.phone_outlined, label: 'رقمك', value: d.phone, ltr: true, last: d.note.isEmpty),
              if (d.note.isNotEmpty) _Row(icon: Icons.notes_rounded, label: 'ملاحظتك', value: d.note, last: true),
            ]),
          ),
          if (d.specialty == 'psych') const PrivacyNote(),
          Text(
            d.type == SessionType.voice
                ? 'بعد ما تأكدي، بيوصل الطلب للعيادة. لما يتأكد بيوصلك إشعار، وبوقت الموعد الأخصائية بتتصل فيكِ على رقمك.'
                : 'بعد ما تأكدي، بيوصل الطلب للعيادة. لما يتأكد بيوصلك إشعار، وتذكير قبل الموعد بيوم.',
            style: const TextStyle(fontSize: 14, color: AppColors.textMuted, height: 1.6),
          ),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.icon, required this.label, required this.value, this.ltr = false, this.last = false});
  final IconData icon;
  final String label;
  final String value;
  final bool ltr;
  final bool last;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(border: last ? null : const Border(bottom: BorderSide(color: kLine))),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(icon, size: 20, color: AppColors.rose),
          const SizedBox(width: 10),
          SizedBox(width: 92, child: Text(label, style: const TextStyle(fontSize: 14, color: AppColors.textMuted))),
          Expanded(
            child: Text(value,
                textDirection: ltr ? TextDirection.ltr : null,
                textAlign: ltr ? TextAlign.right : TextAlign.start,
                style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700, height: 1.4)),
          ),
        ]),
      );
}

// ============================================================================
// تمّ الحجز
// ============================================================================
class BookingSuccessScreen extends StatelessWidget {
  const BookingSuccessScreen({super.key, required this.booking, this.rescheduled = false});
  final Booking booking;
  final bool rescheduled;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: DecoratedBox(
        decoration: const BoxDecoration(gradient: AppColors.pageGradient),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 20),
            child: Column(children: [
              const Spacer(),
              Container(
                width: 110,
                height: 110,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: AppColors.buttonGradient,
                  boxShadow: [BoxShadow(color: AppColors.rose.withAlpha(90), blurRadius: 24, offset: const Offset(0, 10))],
                ),
                child: const Icon(Icons.check_rounded, color: Colors.white, size: 60),
              ),
              const SizedBox(height: 22),
              Text(rescheduled ? 'وصل طلب تغيير الموعد 💕' : 'وصل طلبكِ 💕',
                  textAlign: TextAlign.center, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
              const SizedBox(height: 10),
              Text(
                booking.isFirstAvailable
                    ? 'رح نوصلك بأقرب ${specialtyOf(booking.specialty).name} متاحة، ولما يتحدد الموعد بيوصلك إشعار.'
                    : 'الطلب وصل لـ ${booking.doctorName}. لما يتأكد بيوصلك إشعار، وتذكير قبل الموعد.',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 15.5, color: AppColors.textMuted, height: 1.6),
              ),
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: kLine)),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  const Icon(Icons.event_outlined, color: AppColors.rose, size: 20),
                  const SizedBox(width: 8),
                  Flexible(child: Text(BookingFmt.when(booking), style: const TextStyle(fontWeight: FontWeight.w700))),
                ]),
              ),
              const Spacer(),
              GradientButton(
                label: 'حجوزاتي',
                icon: Icons.event_note_outlined,
                onPressed: () => Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const MyBookingsScreen())),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('رجوع للرئيسية', style: TextStyle(fontWeight: FontWeight.w700)),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}
