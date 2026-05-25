import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/widgets/async_view.dart';
import '../../domain/models/appointment_models.dart';
import 'doctor_providers.dart';

/// Doctor "Schedule" tab.
///
/// Mockup-driven layout:
///   • AppBar: title "Schedule" + calendar icon.
///   • Day/Week/Month segmented selector.
///   • Date navigator with chevrons + "Tuesday, 21 May 2024" label.
///   • Hour-aligned colored cards from 9:00 AM through 5:00 PM populated from
///     the doctor's appointments (color-rotated per row to match the mockup).
class DoctorScheduleScreen extends ConsumerStatefulWidget {
  const DoctorScheduleScreen({super.key});

  @override
  ConsumerState<DoctorScheduleScreen> createState() =>
      _DoctorScheduleScreenState();
}

enum _Range { day, week, month }

class _DoctorScheduleScreenState extends ConsumerState<DoctorScheduleScreen> {
  _Range _range = _Range.day;
  late DateTime _selectedDay = _stripToDate(DateTime.now());

  static const _hourStart = 9; // 09:00
  static const _hourEnd = 17; // 17:00 (inclusive label, exclusive slot)

  // Card color rotation derived from the mockup palette.
  static const _palette = <Color>[
    Color(0xFFE3EAFD), // blue tint
    Color(0xFFE3F8E8), // green tint
    Color(0xFFEFE3FB), // purple tint
    Color(0xFFFCF1D6), // amber tint
    Color(0xFFFCE3E0), // red tint
  ];
  static const _accents = <Color>[
    Color(0xFF1E88E5),
    Color(0xFF2E7D32),
    Color(0xFF6A1B9A),
    Color(0xFFB28704),
    Color(0xFFC62828),
  ];

  @override
  Widget build(BuildContext context) {
    final apptsAsync = ref.watch(doctorAppointmentsProvider);
    final dateLabel = DateFormat('EEEE, d MMMM y').format(_selectedDay);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.menu),
          onPressed: () {},
        ),
        title: const Text(
          'Schedule',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_month_outlined),
            onPressed: _pickDate,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(doctorAppointmentsProvider);
          await Future.delayed(const Duration(milliseconds: 250));
        },
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
          children: [
            _RangeToggle(
              value: _range,
              onChanged: (r) => setState(() => _range = r),
            ),
            const SizedBox(height: 16),
            _DateNavigator(
              label: dateLabel,
              onPrev: () => setState(() => _selectedDay =
                  _selectedDay.subtract(const Duration(days: 1))),
              onNext: () => setState(() =>
                  _selectedDay = _selectedDay.add(const Duration(days: 1))),
            ),
            const SizedBox(height: 16),
            AsyncView<List<Appointment>>(
              value: apptsAsync,
              onRetry: () => ref.invalidate(doctorAppointmentsProvider),
              data: (list) => _buildTimeline(context, list),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimeline(BuildContext context, List<Appointment> all) {
    final dayStart = _selectedDay;
    final dayEnd = _selectedDay.add(const Duration(days: 1));
    final ofDay = all.where((a) {
      final t = a.scheduledAt.toLocal();
      return t.isAfter(dayStart.subtract(const Duration(seconds: 1))) &&
          t.isBefore(dayEnd);
    }).toList()
      ..sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));

    // Build a map: hour -> appointment (first one in that hour).
    final byHour = <int, Appointment>{};
    var idx = 0;
    for (final a in ofDay) {
      final h = a.scheduledAt.toLocal().hour;
      byHour[h] = a;
      idx++;
    }

    final rows = <Widget>[];
    var colorIdx = 0;
    for (var h = _hourStart; h <= _hourEnd; h++) {
      final a = byHour[h];
      rows.add(_HourRow(
        hourLabel: _formatHour(h),
        child: a == null
            ? const SizedBox(height: 56, width: double.infinity)
            : _AppointmentBlock(
                a: a,
                bg: _palette[colorIdx % _palette.length],
                accent: _accents[colorIdx % _accents.length],
                onTap: () => context.push('/doctor/patients/${a.patientId}'),
              ),
      ));
      if (a != null) colorIdx++;
    }

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
      ),
      child: Column(children: rows),
    );
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDay,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) setState(() => _selectedDay = _stripToDate(picked));
  }

  static String _formatHour(int h) {
    final dt = DateTime(2024, 1, 1, h);
    return DateFormat('hh:mm a').format(dt);
  }
}

/// ─────────────────────────────────────────────────────────────────────────
///  Day / Week / Month segmented selector
/// ─────────────────────────────────────────────────────────────────────────
class _RangeToggle extends StatelessWidget {
  const _RangeToggle({required this.value, required this.onChanged});
  final _Range value;
  final ValueChanged<_Range> onChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    Widget seg(String label, _Range r) {
      final selected = r == value;
      return Expanded(
        child: GestureDetector(
          onTap: () => onChanged(r),
          child: Container(
            margin: const EdgeInsets.all(4),
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(
              color: selected ? scheme.primary : Colors.transparent,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Center(
              child: Text(
                label,
                style: TextStyle(
                  color: selected ? scheme.onPrimary : scheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Row(
        children: [
          seg('Day', _Range.day),
          seg('Week', _Range.week),
          seg('Month', _Range.month),
        ],
      ),
    );
  }
}

/// ─────────────────────────────────────────────────────────────────────────
///  Date navigator with chevrons
/// ─────────────────────────────────────────────────────────────────────────
class _DateNavigator extends StatelessWidget {
  const _DateNavigator({
    required this.label,
    required this.onPrev,
    required this.onNext,
  });

  final String label;
  final VoidCallback onPrev;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        IconButton(
          onPressed: onPrev,
          icon: const Icon(Icons.chevron_left),
        ),
        Expanded(
          child: Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
          ),
        ),
        IconButton(
          onPressed: onNext,
          icon: const Icon(Icons.chevron_right),
        ),
      ],
    );
  }
}

/// ─────────────────────────────────────────────────────────────────────────
///  One row in the hour grid: time gutter + content slot
/// ─────────────────────────────────────────────────────────────────────────
class _HourRow extends StatelessWidget {
  const _HourRow({required this.hourLabel, required this.child});
  final String hourLabel;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 8, top: 14, right: 8),
            child: SizedBox(
              width: 64,
              child: Text(
                hourLabel,
                style: TextStyle(
                  color: scheme.onSurfaceVariant,
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(0, 6, 8, 6),
              child: child,
            ),
          ),
        ],
      ),
    );
  }
}

/// ─────────────────────────────────────────────────────────────────────────
///  Colored appointment block
/// ─────────────────────────────────────────────────────────────────────────
class _AppointmentBlock extends StatelessWidget {
  const _AppointmentBlock({
    required this.a,
    required this.bg,
    required this.accent,
    required this.onTap,
  });

  final Appointment a;
  final Color bg;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(12),
          border: Border(left: BorderSide(color: accent, width: 4)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              a.patientName.isEmpty ? 'Patient' : a.patientName,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            Text(
              a.notes.isEmpty ? a.status.label : a.notes,
              style: TextStyle(
                color: accent,
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

DateTime _stripToDate(DateTime d) => DateTime(d.year, d.month, d.day);
