import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/data/booking_models.dart';
import '../../core/services/booking_service.dart';
import '../../core/theme/app_colors.dart';
import '../tools/booking_screen.dart';
import 'booking_flow.dart';
import 'booking_widgets.dart';

/// حجوزاتي: الجاية والسابقة
class MyBookingsScreen extends StatefulWidget {
  const MyBookingsScreen({super.key});

  static Future<void> open(BuildContext context) =>
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => const MyBookingsScreen()));

  @override
  State<MyBookingsScreen> createState() => _MyBookingsScreenState();
}

class _MyBookingsScreenState extends State<MyBookingsScreen> {
  List<Booking>? _all;

  @override
  void initState() {
    super.initState();
    BookingService.instance.addListener(_load);
    _load();
  }

  @override
  void dispose() {
    BookingService.instance.removeListener(_load);
    super.dispose();
  }

  bool _error = false;

  Future<void> _load() async {
    try {
      final l = await BookingService.instance.myBookings();
      if (mounted) setState(() {
        _all = l;
        _error = false;
      });
    } catch (_) {
      if (mounted) setState(() => _error = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final up = _all?.where((b) => b.isUpcoming).toList() ?? [];
    final past = (_all?.where((b) => !b.isUpcoming).toList() ?? []).reversed.toList();
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: const Text('حجوزاتي', style: TextStyle(fontWeight: FontWeight.w800)),
          bottom: TabBar(
            labelColor: AppColors.roseDeep,
            unselectedLabelColor: AppColors.textMuted,
            indicatorColor: AppColors.roseDeep,
            labelStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
            tabs: [Tab(text: 'الجاية (${up.length})'), Tab(text: 'السابقة')],
          ),
        ),
        floatingActionButton: FloatingActionButton.extended(
          backgroundColor: AppColors.roseDeep,
          foregroundColor: Colors.white,
          onPressed: () => BookingScreen.open(context),
          icon: const Icon(Icons.add_rounded),
          label: const Text('حجز جديد', style: TextStyle(fontWeight: FontWeight.w800)),
        ),
        body: DecoratedBox(
          decoration: const BoxDecoration(gradient: AppColors.pageGradient),
          child: _error && _all == null
              ? ListView(children: [ErrorState(onRetry: _load)])
              : _all == null
              ? const Center(child: CircularProgressIndicator(color: AppColors.rose))
              : TabBarView(children: [
                  _List(items: up, empty: const EmptyState(
                    icon: Icons.event_available_outlined,
                    title: 'ما عندك حجوزات جاية',
                    body: 'بتقدري تحجزي جلسة مع طبيبة أو قابلة أو أخصائية نفسية، وبنذكّرك قبل الموعد.',
                  )),
                  _List(items: past, empty: const EmptyState(
                    icon: Icons.history_rounded,
                    title: 'ما في حجوزات سابقة',
                    body: 'الحجوزات اللي خلصت أو انلغت بتطلع هون.',
                  )),
                ]),
        ),
      ),
    );
  }
}

class _List extends StatelessWidget {
  const _List({required this.items, required this.empty});
  final List<Booking> items;
  final Widget empty;

  @override
  Widget build(BuildContext context) => ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
        children: [
          if (BookingService.instance.isSample) const SampleNote(),
          if (items.isEmpty) empty,
          for (final b in items) BookingCard(b),
        ],
      );
}

class BookingCard extends StatelessWidget {
  const BookingCard(this.b, {super.key});
  final Booking b;

  @override
  Widget build(BuildContext context) => CardBox(
        onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => BookingDetailsScreen(bookingId: b.id))),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          IconSquare(specialtyIcon(b.specialty)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(
                  child: Text(b.doctorName ?? 'أول ${specialtyOf(b.specialty).name} متاحة',
                      style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800)),
                ),
                StatusChip(b.status),
              ]),
              const SizedBox(height: 4),
              Text(BookingFmt.when(b), style: const TextStyle(fontSize: 13.5, color: AppColors.text)),
              const SizedBox(height: 2),
              Text('${b.type.label}${b.clinic != null ? ' · ${b.clinic}' : ''}',
                  style: const TextStyle(fontSize: 12.5, color: AppColors.textMuted)),
            ]),
          ),
        ]),
      );
}

/// تفاصيل الحجز: الحالة، المعلومات، تغيير الموعد، إلغاء، اتصال
class BookingDetailsScreen extends StatefulWidget {
  const BookingDetailsScreen({super.key, required this.bookingId});
  final String bookingId;

  @override
  State<BookingDetailsScreen> createState() => _BookingDetailsScreenState();
}

class _BookingDetailsScreenState extends State<BookingDetailsScreen> {
  Booking? _b;
  Doctor? _doc;

  @override
  void initState() {
    super.initState();
    BookingService.instance.addListener(_load);
    _load();
  }

  @override
  void dispose() {
    BookingService.instance.removeListener(_load);
    super.dispose();
  }

  Future<void> _load() async {
    final all = await BookingService.instance.myBookings();
    final b = all.where((x) => x.id == widget.bookingId).firstOrNull;
    final d = b?.doctorId == null ? null : await BookingService.instance.doctor(b!.doctorId!);
    if (mounted) setState(() {
      _b = b;
      _doc = d;
    });
  }

  void _reschedule() {
    final b = _b!;
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => _doc != null
          ? SlotPickerScreen(doctor: _doc!, rescheduleOf: b)
          : FirstAvailableScreen(specialty: b.specialty, rescheduleOf: b),
    ));
  }

  Future<void> _cancel() async {
    const reasons = ['ما بقدر أوصل بهالوقت', 'حليت المشكلة', 'لقيت مكان تاني', 'سبب تاني'];
    String reason = reasons.first;
    final ok = await showModalBottomSheet<bool>(
      context: context,
      showDragHandle: true,
      backgroundColor: Colors.white,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, set) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              const Text('بدك تلغي الحجز؟', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
              const SizedBox(height: 4),
              const Text('قوليلنا السبب عشان نحسّن الخدمة (اختياري).', style: TextStyle(color: AppColors.textMuted)),
              const SizedBox(height: 8),
              for (final r in reasons)
                RadioListTile<String>(
                  contentPadding: EdgeInsets.zero,
                  activeColor: AppColors.roseDeep,
                  value: r,
                  groupValue: reason,
                  title: Text(r),
                  onChanged: (v) => set(() => reason = v!),
                ),
              const SizedBox(height: 8),
              FilledButton(
                style: FilledButton.styleFrom(backgroundColor: const Color(0xFFD64545), minimumSize: const Size.fromHeight(52)),
                onPressed: () => Navigator.of(ctx).pop(true),
                child: const Text('إلغاء الحجز', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
              ),
              TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('لا، خليه')),
            ]),
          ),
        ),
      ),
    );
    if (ok != true) return;
    await BookingService.instance.cancel(widget.bookingId, reason);
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('انلغى الحجز')));
  }

  void _call() {
    final phone = _doc?.phone;
    if (phone == null || _doc!.sample) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('رقم العيادة بيظهر لما يتأكد الحجز من السيرفر.')));
      return;
    }
    launchUrl(Uri.parse('tel:$phone'));
  }

  @override
  Widget build(BuildContext context) {
    final b = _b;
    if (b == null) {
      return const BookingScaffold(title: 'تفاصيل الحجز', body: Center(child: CircularProgressIndicator(color: AppColors.rose)));
    }
    final spec = specialtyOf(b.specialty);
    final active = b.isUpcoming;
    return BookingScaffold(
      title: 'تفاصيل الحجز',
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 30),
        children: [
          _StatusBanner(b),
          const SizedBox(height: 14),
          CardBox(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                if (_doc != null) DoctorAvatar(_doc!, size: 48) else IconSquare(specialtyIcon(b.specialty), size: 48),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(b.doctorName ?? 'أول ${spec.name} متاحة', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
                    Text(spec.name, style: const TextStyle(fontSize: 13.5, color: AppColors.roseDeep, fontWeight: FontWeight.w700)),
                  ]),
                ),
              ]),
              const Divider(height: 26, color: kLine),
              _Info(Icons.event_outlined, BookingFmt.when(b)),
              _Info(b.type == SessionType.voice ? Icons.call_outlined : Icons.local_hospital_outlined, b.type.label),
              if (b.clinic != null) _Info(Icons.location_on_outlined, '${b.clinic}${_doc != null ? ' · ${_doc!.area}' : ''}'),
              _Info(Icons.phone_outlined, b.phone, ltr: true),
              if (b.note.isNotEmpty) _Info(Icons.notes_rounded, b.note),
              if (b.status == BookingStatus.cancelled && b.cancelReason != null) _Info(Icons.info_outline_rounded, 'سبب الإلغاء: ${b.cancelReason}'),
            ]),
          ),
          if (b.specialty == 'psych') const PrivacyNote(),
          if (active) ...[
            const SizedBox(height: 6),
            GradientButton(label: 'تغيير الموعد', icon: Icons.edit_calendar_outlined, onPressed: _reschedule),
            const SizedBox(height: 10),
            Row(children: [
              if (b.doctorId != null) ...[
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.roseDeep,
                      backgroundColor: Colors.white,
                      side: const BorderSide(color: kLine),
                      minimumSize: const Size.fromHeight(50),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    onPressed: _call,
                    icon: const Icon(Icons.call_outlined),
                    label: const Text('اتصال بالعيادة', style: TextStyle(fontWeight: FontWeight.w800)),
                  ),
                ),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFFD64545),
                    backgroundColor: Colors.white,
                    side: const BorderSide(color: Color(0xFFF1DCDC)),
                    minimumSize: const Size.fromHeight(50),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  onPressed: _cancel,
                  icon: const Icon(Icons.close_rounded),
                  label: const Text('إلغاء الحجز', style: TextStyle(fontWeight: FontWeight.w800)),
                ),
              ),
            ]),
          ],
        ],
      ),
    );
  }
}

class _StatusBanner extends StatelessWidget {
  const _StatusBanner(this.b);
  final Booking b;

  @override
  Widget build(BuildContext context) {
    final (bg, fg, icon, text) = switch (b.status) {
      BookingStatus.pending => (
          const Color(0xFFFFF4E5),
          const Color(0xFF8A5300),
          Icons.hourglass_top_rounded,
          b.isFirstAvailable
              ? 'طلبكِ وصل، وعم نلاقيلك أقرب أخصائية متاحة. بيوصلك إشعار لما يتحدد الموعد.'
              : 'طلبكِ وصل للعيادة، وبانتظار ما يأكدوه. بيوصلك إشعار.'
        ),
      BookingStatus.confirmed => (
          const Color(0xFFE5F4EC),
          const Color(0xFF2E7D4F),
          Icons.check_circle_rounded,
          b.type == SessionType.voice
              ? 'الحجز مؤكد. بوقت الموعد الأخصائية بتتصل فيكِ على رقمك.'
              : 'الحجز مؤكد. بنذكّرك قبل الموعد بيوم.'
        ),
      BookingStatus.cancelled => (const Color(0xFFF1F1F3), AppColors.textMuted, Icons.cancel_outlined, 'هالحجز انلغى.'),
      BookingStatus.done => (AppColors.roseSoft, AppColors.roseDeep, Icons.favorite_rounded, 'الجلسة خلصت. الله يطمّنك 💕'),
    };
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(16)),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icon, color: fg),
        const SizedBox(width: 10),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(b.status.label, style: TextStyle(color: fg, fontWeight: FontWeight.w800, fontSize: 15.5)),
            const SizedBox(height: 2),
            Text(text, style: TextStyle(color: fg, fontSize: 13.5, height: 1.5)),
          ]),
        ),
      ]),
    );
  }
}

class _Info extends StatelessWidget {
  const _Info(this.icon, this.text, {this.ltr = false});
  final IconData icon;
  final String text;
  final bool ltr;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(icon, size: 20, color: AppColors.rose),
          const SizedBox(width: 10),
          Expanded(
            child: Text(text,
                textDirection: ltr ? TextDirection.ltr : null,
                textAlign: ltr ? TextAlign.right : TextAlign.start,
                style: const TextStyle(fontSize: 14.5, height: 1.45)),
          ),
        ]),
      );
}
