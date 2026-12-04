import 'package:flutter/material.dart';

import '../../core/data/areas.dart';
import '../../core/services/events_service.dart';
import '../../core/services/notification_service.dart';
import '../../core/services/profile_store.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/area_picker.dart';
import '../booking/booking_widgets.dart';

const _months = ['يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو', 'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر'];
const _days = ['الإثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة', 'السبت', 'الأحد'];

String _time(DateTime d) {
  final h = d.hour % 12 == 0 ? 12 : d.hour % 12;
  final part = d.hour < 12 ? 'الصبح' : (d.hour < 16 ? 'الظهر' : 'المسا');
  final m = d.minute == 0 ? '' : ':${d.minute.toString().padLeft(2, '0')}';
  return '$h$m $part';
}

String _when(NabdEvent e) => '${_days[e.start.weekday - 1]} ${e.start.day} ${_months[e.start.month - 1]} · ${_time(e.start)}';

String _duration(int min) => min < 60 ? '$min دقيقة' : (min % 60 == 0 ? '${min ~/ 60} ساعة' : '${min ~/ 60} ساعة ونص');

/// الندوات والفعاليات: العيادات والمؤسسات بتضيفها، والأم بتسجّل حضورها
class EventsScreen extends StatefulWidget {
  const EventsScreen({super.key});

  static Future<void> open(BuildContext context) =>
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => const EventsScreen()));

  @override
  State<EventsScreen> createState() => _EventsScreenState();
}

enum _Filter { near, all, mine }

class _EventsScreenState extends State<EventsScreen> {
  late Future<List<NabdEvent>> _future;
  _Filter _filter = ProfileStore.instance.hasArea ? _Filter.near : _Filter.all;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  void _reload() => _future = EventsService.instance.upcoming(governorateId: ProfileStore.instance.governorateId);

  Future<void> _changeArea() async {
    final s = ProfileStore.instance;
    final r = await showAreaSheet(context,
        initial: s.hasArea ? AreaChoice(s.governorateId!, s.locality, s.displaced) : null);
    if (r == null) return;
    await s.setArea(governorateId: r.governorateId, locality: r.locality, displaced: r.displaced);
    setState(() {
      _filter = _Filter.near;
      _reload();
    });
  }

  @override
  Widget build(BuildContext context) {
    final store = ProfileStore.instance;
    return BookingScaffold(
      title: 'الندوات والفعاليات',
      body: ListenableBuilder(
        listenable: EventsService.instance,
        builder: (context, _) => FutureBuilder<List<NabdEvent>>(
          future: _future,
          builder: (context, snap) {
            if (snap.hasError) return ErrorState(onRetry: () => setState(_reload));
            if (!snap.hasData) return const Center(child: CircularProgressIndicator(color: AppColors.rose));
            final regs = EventsService.instance.myRegistrations;
            final list = snap.data!.where((e) => switch (_filter) {
                  _Filter.near => e.governorateId == store.governorateId,
                  _Filter.all => true,
                  _Filter.mine => regs.containsKey(e.id),
                }).toList();
            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              children: [
                Material(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  child: ListTile(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    leading: const Icon(Icons.location_on_outlined, color: AppColors.roseDeep),
                    title: Text(Areas.label(store.governorateId, store.locality),
                        style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800)),
                    subtitle: const Text('بنوريكِ الفعاليات القريبة منك أول', style: TextStyle(fontSize: 13)),
                    trailing: TextButton(onPressed: _changeArea, child: Text(store.hasArea ? 'غيّري' : 'حدّدي')),
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(spacing: 8, runSpacing: 8, children: [
                  if (store.hasArea)
                    Pill(label: 'قريب منك', icon: Icons.near_me_outlined, on: _filter == _Filter.near, onTap: () => setState(() => _filter = _Filter.near)),
                  Pill(label: 'كل المناطق', on: _filter == _Filter.all, onTap: () => setState(() => _filter = _Filter.all)),
                  Pill(label: 'سجّلت فيها (${regs.length})', icon: Icons.check_circle_outline, on: _filter == _Filter.mine, onTap: () => setState(() => _filter = _Filter.mine)),
                ]),
                const SizedBox(height: 12),
                if (EventsService.instance.isSample)
                  const SampleNote(text: 'نسخة تجريبية: الفعاليات نموذج، والتسجيل ما بيوصل لجهة حقيقية.'),
                const SizedBox(height: 4),
                if (list.isEmpty)
                  EmptyState(
                    icon: Icons.event_busy_outlined,
                    title: _filter == _Filter.mine ? 'لسا ما سجّلتِ بأي فعالية' : 'ما في فعاليات قريبة هلّق',
                    body: _filter == _Filter.near
                        ? 'لما عيادة أو مؤسسة بمنطقتك تضيف فعالية، بتبين هون. شوفي كل المناطق كمان.'
                        : 'تابعي هالصفحة، الفعاليات الجديدة بتنضاف أول بأول.',
                    action: _filter == _Filter.near
                        ? OutlinedButton(onPressed: () => setState(() => _filter = _Filter.all), child: const Text('كل المناطق'))
                        : null,
                  )
                else
                  for (final e in list) _EventCard(e: e, registered: regs.containsKey(e.id)),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _EventCard extends StatelessWidget {
  const _EventCard({required this.e, required this.registered});
  final NabdEvent e;
  final bool registered;

  @override
  Widget build(BuildContext context) {
    return CardBox(
      onTap: () => EventDetailsScreen.open(context, e),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          width: 58,
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(color: AppColors.roseSoft, borderRadius: BorderRadius.circular(14)),
          child: Column(children: [
            Text('${e.start.day}', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.roseDeep)),
            Text(_months[e.start.month - 1], style: const TextStyle(fontSize: 12, color: AppColors.roseDeep, fontWeight: FontWeight.w700)),
          ]),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(e.kind.label, style: const TextStyle(fontSize: 12.5, color: AppColors.rose, fontWeight: FontWeight.w800)),
            const SizedBox(height: 2),
            Text(e.title, style: const TextStyle(fontSize: 16.5, fontWeight: FontWeight.w800, height: 1.35)),
            const SizedBox(height: 6),
            _line(Icons.schedule_rounded, _when(e)),
            _line(e.online ? Icons.videocam_outlined : Icons.location_on_outlined,
                e.online ? 'أونلاين' : '${e.locality}، ${Areas.byId(e.governorateId)?.name ?? ''}'),
            const SizedBox(height: 6),
            Row(children: [
              Expanded(
                child: Text(e.organizer,
                    maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13, color: AppColors.textMuted)),
              ),
              if (registered)
                _tag('سجّلتِ ✓', const Color(0xFFE5F4EC), const Color(0xFF2E7D4F))
              else if (e.full)
                _tag('مكتملة', const Color(0xFFF1F1F3), AppColors.textMuted)
              else if (e.left != null && e.left! <= 10)
                _tag('باقي ${e.left} أماكن', const Color(0xFFFFF4E5), const Color(0xFFB26A00)),
            ]),
          ]),
        ),
      ]),
    );
  }

  static Widget _line(IconData i, String t) => Padding(
        padding: const EdgeInsets.only(top: 3),
        child: Row(children: [
          Icon(i, size: 16, color: AppColors.textHint),
          const SizedBox(width: 6),
          Expanded(child: Text(t, style: const TextStyle(fontSize: 13.5, color: AppColors.text))),
        ]),
      );

  static Widget _tag(String t, Color bg, Color fg) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
        child: Text(t, style: TextStyle(color: fg, fontSize: 12, fontWeight: FontWeight.w800)),
      );
}

/// تفاصيل الفعالية والتسجيل
class EventDetailsScreen extends StatefulWidget {
  const EventDetailsScreen({super.key, required this.e});
  final NabdEvent e;

  static Future<void> open(BuildContext context, NabdEvent e) =>
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => EventDetailsScreen(e: e)));

  @override
  State<EventDetailsScreen> createState() => _EventDetailsScreenState();
}

class _EventDetailsScreenState extends State<EventDetailsScreen> {
  bool _busy = false;

  Future<void> _register() async {
    setState(() => _busy = true);
    try {
      final code = await EventsService.instance.register(widget.e.id);
      await NotificationService.instance.reschedule();
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text('سجّلتِ حضورك 💕', style: TextStyle(fontWeight: FontWeight.w800)),
          content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('رقم التسجيل، أبرزيه للمنظّمين:'),
            const SizedBox(height: 8),
            Text(code, textDirection: TextDirection.ltr, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: AppColors.roseDeep)),
            const SizedBox(height: 10),
            const Text('بنذكّرك ليلة قبلها، وقبلها بساعتين.', style: TextStyle(color: AppColors.textMuted)),
          ]),
          actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('تمام'))],
        ),
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('ما زبط التسجيل، تأكدي من النت وجربي كمان مرة')));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _unregister() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('إلغاء التسجيل؟'),
        content: const Text('مكانك بيروح لأم تانية بتستنّى.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('لا، خليه')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('ألغي التسجيل')),
        ],
      ),
    );
    if (ok != true) return;
        try {
      await EventsService.instance.unregister(widget.e.id);
      await NotificationService.instance.reschedule();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('ما زبط الإلغاء، تأكدي من النت وجربي كمان مرة')));
      }
    }
  }

  Widget _row(IconData i, String label, String value) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          IconSquare(i, size: 38),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(label, style: const TextStyle(fontSize: 12.5, color: AppColors.textMuted)),
              Text(value, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, height: 1.4)),
            ]),
          ),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    final e = widget.e;
    final week = ProfileStore.instance.week;
    return ListenableBuilder(
      listenable: EventsService.instance,
      builder: (context, _) {
        final code = EventsService.instance.myRegistrations[e.id];
        final Widget bottom = code != null
            ? Row(children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(color: const Color(0xFFE5F4EC), borderRadius: BorderRadius.circular(16)),
                    child: Text('سجّلتِ · $code',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Color(0xFF2E7D4F), fontWeight: FontWeight.w800, fontSize: 15.5)),
                  ),
                ),
                const SizedBox(width: 10),
                TextButton(onPressed: _unregister, child: const Text('إلغاء')),
              ])
            : GradientButton(
                label: e.full ? 'الأماكن مكتملة' : 'سجّلي حضورك',
                icon: Icons.event_available_rounded,
                loading: _busy,
                onPressed: e.full ? null : _register,
              );
        return BookingScaffold(
          title: e.kind.label,
          bottom: bottom,
          body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
            children: [
              Text(e.title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, height: 1.35)),
              const SizedBox(height: 6),
              Row(children: [
                Flexible(child: Text(e.organizer, style: const TextStyle(color: AppColors.textMuted, fontSize: 14))),
                if (e.verified) ...[const SizedBox(width: 6), const VerifiedTag()],
              ]),
              const SizedBox(height: 18),
              _row(Icons.schedule_rounded, 'الموعد', '${_when(e)}\nالمدة: ${_duration(e.durationMin)}'),
              _row(e.online ? Icons.videocam_outlined : Icons.location_on_outlined, 'المكان',
                  e.online ? e.place : '${e.place}\n${e.locality}، ${Areas.byId(e.governorateId)?.name ?? ''}'),
              if (e.seats != null)
                _row(Icons.groups_outlined, 'الأماكن', e.full ? 'مكتملة' : 'باقي ${e.left} من ${e.seats}'),
              if (e.forWeeks != null)
                _row(Icons.pregnant_woman_rounded, 'مناسبة لـ',
                    'من الأسبوع ${e.forWeeks!.$1}${week != null && (week < e.forWeeks!.$1 || week > e.forWeeks!.$2) ? ' (إنتِ بالأسبوع $week)' : ''}'),
              const Label('عن الفعالية', top: 6),
              Text(e.about, style: const TextStyle(fontSize: 15, height: 1.6)),
              if (e.bring.isNotEmpty) ...[
                const Label('جيبي معك'),
                for (final b in e.bring)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Row(children: [
                      const Icon(Icons.check_rounded, size: 18, color: AppColors.rose),
                      const SizedBox(width: 8),
                      Text(b, style: const TextStyle(fontSize: 15)),
                    ]),
                  ),
              ],
              const SizedBox(height: 16),
              if (EventsService.instance.isSample) const SampleNote(text: 'نسخة تجريبية: الفعالية نموذج، والتسجيل ما بيوصل لجهة حقيقية.'),
            ],
          ),
        );
      },
    );
  }
}
