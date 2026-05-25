import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/widgets/async_view.dart';
import '../../domain/enums/enums.dart';
import '../../domain/models/appointment_models.dart';
import '../../domain/models/doctor_models.dart';
import 'doctor_providers.dart';

/// "Patients / Appointments" tab for the Doctor section.
///
/// Top: horizontal week strip (selectable day) + status filter chips.
/// Bottom: time-grouped list of the doctor's appointments matching the
/// chosen day & filter. Tapping a row navigates to the patient detail.
class DoctorAppointmentsScreen extends ConsumerStatefulWidget {
  const DoctorAppointmentsScreen({super.key});

  @override
  ConsumerState<DoctorAppointmentsScreen> createState() =>
      _DoctorAppointmentsScreenState();
}

enum _Filter { all, upcoming, completed, cancelled }

class _DoctorAppointmentsScreenState
    extends ConsumerState<DoctorAppointmentsScreen> {
  late DateTime _selectedDay = _stripToDate(DateTime.now());
  _Filter _filter = _Filter.all;

  @override
  Widget build(BuildContext context) {
    final apptsAsync = ref.watch(doctorAppointmentsProvider);
    final patientsAsync = ref.watch(doctorPatientsProvider);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.menu),
          onPressed: () {},
        ),
        title: const Text(
          'Appointments',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_month_outlined),
            onPressed: _pickAnyDate,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(doctorAppointmentsProvider);
          ref.invalidate(doctorPatientsProvider);
          await Future.delayed(const Duration(milliseconds: 250));
        },
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
          children: [
            _WeekStrip(
              selected: _selectedDay,
              onSelect: (d) => setState(() => _selectedDay = d),
            ),
            const SizedBox(height: 16),
            _FilterChips(
              selected: _filter,
              onChanged: (f) => setState(() => _filter = f),
            ),
            const SizedBox(height: 16),
            AsyncView<List<Appointment>>(
              value: apptsAsync,
              onRetry: () => ref.invalidate(doctorAppointmentsProvider),
              data: (list) => _buildList(context, list, patientsAsync),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildList(
    BuildContext context,
    List<Appointment> all,
    AsyncValue patientsAsync,
  ) {
    final dayStart = _selectedDay;
    final dayEnd = _selectedDay.add(const Duration(days: 1));
    final filtered = all.where((a) {
      final t = a.scheduledAt.toLocal();
      if (!(t.isAfter(dayStart.subtract(const Duration(seconds: 1))) &&
          t.isBefore(dayEnd))) {
        return false;
      }
      switch (_filter) {
        case _Filter.all:
          return true;
        case _Filter.upcoming:
          return a.status == AppointmentStatus.scheduled;
        case _Filter.completed:
          return a.status == AppointmentStatus.completed;
        case _Filter.cancelled:
          return a.status == AppointmentStatus.cancelled ||
              a.status == AppointmentStatus.noShow;
      }
    }).toList()
      ..sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));

    if (filtered.isEmpty) {
      // If there's nothing on the chosen day, fall back to "patients" so the
      // doctor still has something to interact with from this tab.
      return _PatientFallback(value: patientsAsync);
    }

    return Column(
      children: [
        for (final a in filtered)
          _ApptRow(
            a: a,
            onTap: () => context.push('/doctor/patients/${a.patientId}'),
          ),
      ],
    );
  }

  Future<void> _pickAnyDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDay,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) setState(() => _selectedDay = _stripToDate(picked));
  }
}

/// ─────────────────────────────────────────────────────────────────────────
///  Horizontal week strip (Sun-Sat around the selected day)
/// ─────────────────────────────────────────────────────────────────────────
class _WeekStrip extends StatelessWidget {
  const _WeekStrip({required this.selected, required this.onSelect});

  final DateTime selected;
  final ValueChanged<DateTime> onSelect;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    // Build a 6-day window centered on selected (matches the mockup density).
    final start =
        selected.subtract(Duration(days: selected.weekday % 7)); // Sun
    final days =
        List.generate(6, (i) => start.add(Duration(days: i))); // Sun..Fri
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        for (final d in days)
          Expanded(
            child: GestureDetector(
              onTap: () => onSelect(d),
              behavior: HitTestBehavior.opaque,
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 3),
                padding:
                    const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
                decoration: BoxDecoration(
                  color: _sameDay(d, selected)
                      ? scheme.primary
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      DateFormat('E').format(d).substring(0, 3),
                      style: TextStyle(
                        color: _sameDay(d, selected)
                            ? scheme.onPrimary
                            : scheme.onSurfaceVariant,
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      DateFormat('d').format(d),
                      style: TextStyle(
                        color: _sameDay(d, selected)
                            ? scheme.onPrimary
                            : Theme.of(context).textTheme.titleMedium?.color,
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// ─────────────────────────────────────────────────────────────────────────
///  Filter chips
/// ─────────────────────────────────────────────────────────────────────────
class _FilterChips extends StatelessWidget {
  const _FilterChips({required this.selected, required this.onChanged});

  final _Filter selected;
  final ValueChanged<_Filter> onChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    Widget chip(String label, _Filter f) {
      final isSel = f == selected;
      return Padding(
        padding: const EdgeInsets.only(right: 8),
        child: GestureDetector(
          onTap: () => onChanged(f),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: isSel
                  ? scheme.primary.withValues(alpha: 0.12)
                  : scheme.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: isSel ? scheme.primary : scheme.outlineVariant,
              ),
            ),
            child: Text(
              label,
              style: TextStyle(
                color: isSel ? scheme.primary : scheme.onSurfaceVariant,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      );
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          chip('All', _Filter.all),
          chip('Upcoming', _Filter.upcoming),
          chip('Completed', _Filter.completed),
          chip('Cancelled', _Filter.cancelled),
        ],
      ),
    );
  }
}

/// ─────────────────────────────────────────────────────────────────────────
///  Single appointment row
/// ─────────────────────────────────────────────────────────────────────────
class _ApptRow extends StatelessWidget {
  const _ApptRow({required this.a, required this.onTap});
  final Appointment a;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final timeFmt = DateFormat('h:mm a');
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: scheme.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: scheme.outlineVariant),
          ),
          child: Row(
            children: [
              SizedBox(
                width: 70,
                child: Text(
                  timeFmt.format(a.scheduledAt.toLocal()),
                  style: TextStyle(
                    color: scheme.onSurfaceVariant,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      a.patientName.isEmpty ? 'Patient' : a.patientName,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      a.notes.isEmpty ? a.status.label : a.notes,
                      style: TextStyle(
                        color: scheme.onSurfaceVariant,
                        fontSize: 12,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              _StatusBadge(status: a.status),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.status});
  final AppointmentStatus status;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    Color color;
    String label;
    switch (status) {
      case AppointmentStatus.scheduled:
        color = scheme.primary;
        label = 'Upcoming';
      case AppointmentStatus.completed:
        color = Colors.green;
        label = 'Done';
      case AppointmentStatus.cancelled:
        color = scheme.error;
        label = 'Cancelled';
      case AppointmentStatus.noShow:
        color = Colors.orange;
        label = 'No-show';
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

/// Falls back to a patients list when the chosen day has zero appointments,
/// so the tab is still useful (the doctor can tap a patient to act on them).
class _PatientFallback extends StatelessWidget {
  const _PatientFallback({required this.value});
  final AsyncValue value;

  @override
  Widget build(BuildContext context) {
    return value.when(
      loading: () => const Padding(
        padding: EdgeInsets.symmetric(vertical: 32),
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (e, _) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: Center(child: Text('Failed: $e')),
      ),
      data: (raw) {
        final list = (raw as List).cast<DoctorPatientSummary>();
        if (list.isEmpty) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 32),
            child: Center(
              child: Text(
                'No appointments here yet.',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 4, bottom: 8),
              child: Text(
                'Your patients',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            for (final p in list) _PatientRow(p: p),
          ],
        );
      },
    );
  }
}

class _PatientRow extends StatelessWidget {
  const _PatientRow({required this.p});
  final DoctorPatientSummary p;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = switch (p.conditionLevel) {
      ConditionLevel.stable => Colors.green,
      ConditionLevel.medium => Colors.orange,
      ConditionLevel.critical => scheme.error,
    };
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => context.push('/doctor/patients/${p.patientId}'),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: scheme.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: scheme.outlineVariant),
          ),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: scheme.primaryContainer,
                child: Icon(Icons.person, color: scheme.primary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      p.fullName,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      p.diagnosis.isEmpty ? p.email : p.diagnosis,
                      style: TextStyle(
                        color: scheme.onSurfaceVariant,
                        fontSize: 12,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 96),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    p.conditionLevel.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: color,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

DateTime _stripToDate(DateTime d) => DateTime(d.year, d.month, d.day);
bool _sameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;
