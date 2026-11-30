import 'package:flutter/material.dart';

import '../../core/data/booking_models.dart';
import '../booking/booking_flow.dart';
import '../booking/booking_widgets.dart';
import '../booking/doctors_screen.dart';
import '../booking/my_bookings_screen.dart';

/// احجزي جلسة (البداية): مع مين بدك تحكي، وكيف بدك تختاري.
/// "أول أخصائية متاحة": الجهة الشريكة بتعيّن الأخصائية والوقت.
/// "اختاري بنفسك": قائمة الدكاترة ← صفحة الدكتورة ← المواعيد.
class BookingScreen extends StatefulWidget {
  const BookingScreen({super.key, this.specialty = 'obgyn'});
  final String specialty;

  static Future<void> open(BuildContext context, {String specialty = 'obgyn'}) =>
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => BookingScreen(specialty: specialty)));

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  late String _spec = widget.specialty;
  bool _firstAvailable = true;

  void _next() {
    if (_firstAvailable) {
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => FirstAvailableScreen(specialty: _spec)));
    } else {
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => DoctorsScreen(specialty: _spec)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return BookingScaffold(
      title: 'احجزي جلسة',
      actions: [
        TextButton.icon(
          onPressed: () => MyBookingsScreen.open(context),
          icon: const Icon(Icons.event_note_outlined, size: 20),
          label: const Text('حجوزاتي', style: TextStyle(fontWeight: FontWeight.w800)),
        ),
      ],
      bottom: GradientButton(label: 'التالي', onPressed: _next),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          const Label('مع مين بدك تحكي؟', top: 10),
          for (final s in specialtiesList)
            CardBox(
              selected: _spec == s.id,
              onTap: () => setState(() => _spec = s.id),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(children: [
                IconSquare(specialtyIcon(s.id)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(s.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                    Text(s.desc, style: const TextStyle(fontSize: 13.5, color: Color(0xFF858590))),
                  ]),
                ),
                if (_spec == s.id) const Icon(Icons.check_circle_rounded, color: Color(0xFFC85372)),
              ]),
            ),
          if (_spec == 'psych') const PrivacyNote(),
          const Label('كيف بدك تختاري؟'),
          _Way(
            on: _firstAvailable,
            icon: Icons.bolt_rounded,
            title: 'أول أخصائية متاحة',
            tag: 'الأسرع',
            body: 'بتختاري اليوم والوقت المناسب، والجهة الشريكة بتوصلك بأقرب أخصائية متاحة.',
            onTap: () => setState(() => _firstAvailable = true),
          ),
          _Way(
            on: !_firstAvailable,
            icon: Icons.person_search_outlined,
            title: 'اختاري بنفسك',
            body: 'شوفي الأسماء والأماكن والمواعيد الفاضية، واختاري اللي بيناسبك.',
            onTap: () => setState(() => _firstAvailable = false),
          ),
        ],
      ),
    );
  }
}

class _Way extends StatelessWidget {
  const _Way({required this.on, required this.icon, required this.title, required this.body, required this.onTap, this.tag});
  final bool on;
  final IconData icon;
  final String title;
  final String body;
  final String? tag;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => CardBox(
        selected: on,
        onTap: onTap,
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          IconSquare(icon),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                if (tag != null) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(color: const Color(0xFFE5F4EC), borderRadius: BorderRadius.circular(20)),
                    child: Text(tag!, style: const TextStyle(fontSize: 11.5, color: Color(0xFF2E7D4F), fontWeight: FontWeight.w800)),
                  ),
                ],
              ]),
              const SizedBox(height: 4),
              Text(body, style: const TextStyle(fontSize: 13.5, color: Color(0xFF858590), height: 1.5)),
            ]),
          ),
          const SizedBox(width: 6),
          Icon(on ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded,
              color: on ? const Color(0xFFC85372) : const Color(0xFFBDBDC4)),
        ]),
      );
}
