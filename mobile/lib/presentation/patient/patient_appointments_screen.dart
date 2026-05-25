import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/async_view.dart';
import '../../domain/enums/enums.dart';
import '../../domain/models/appointment_models.dart';
import '../../l10n/l10n.dart';
import 'patient_providers.dart';

/// "My Appointments" tab with three categories: Upcoming, Completed, Cancelled.
class PatientAppointmentsScreen extends ConsumerStatefulWidget {
  const PatientAppointmentsScreen({super.key});

  @override
  ConsumerState<PatientAppointmentsScreen> createState() =>
      _PatientAppointmentsScreenState();
}

class _PatientAppointmentsScreenState
    extends ConsumerState<PatientAppointmentsScreen> {
  int _filter = 0; // 0 upcoming, 1 completed, 2 cancelled

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(patientAppointmentsProvider);
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text(l10n.myAppointments),
        actions: [
          IconButton(
            tooltip: l10n.bookNew,
            onPressed: () => context.push('/patient/book'),
            icon: const Icon(Icons.add_circle_outline),
          ),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async => ref.invalidate(patientAppointmentsProvider),
          child: AsyncView(
            value: async,
            onRetry: () => ref.invalidate(patientAppointmentsProvider),
            data: (list) {
              final filtered = _filterList(list, _filter);
              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                    child: _FilterChips(
                      index: _filter,
                      onChanged: (i) => setState(() => _filter = i),
                    ),
                  ),
                  Expanded(
                    child: filtered.isEmpty
                        ? const _EmptyState()
                        : ListView.separated(
                            padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                            itemCount: filtered.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: 10),
                            itemBuilder: (_, i) =>
                                _AppointmentTile(a: filtered[i]),
                          ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  List<Appointment> _filterList(List<Appointment> all, int f) {
    final now = DateTime.now();
    switch (f) {
      case 0:
        return all
            .where((a) =>
                a.status == AppointmentStatus.scheduled &&
                a.scheduledAt.isAfter(now))
            .toList()
          ..sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));
      case 1:
        return all
            .where((a) => a.status == AppointmentStatus.completed)
            .toList()
          ..sort((a, b) => b.scheduledAt.compareTo(a.scheduledAt));
      case 2:
      default:
        return all
            .where((a) =>
                a.status == AppointmentStatus.cancelled ||
                a.status == AppointmentStatus.noShow)
            .toList()
          ..sort((a, b) => b.scheduledAt.compareTo(a.scheduledAt));
    }
  }
}

class _FilterChips extends StatelessWidget {
  const _FilterChips({required this.index, required this.onChanged});
  final int index;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final labels = [
      context.l10n.upcoming,
      context.l10n.completed,
      context.l10n.cancelled,
    ];
    return Row(
      children: List.generate(labels.length, (i) {
        final selected = i == index;
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(right: i < 2 ? 8 : 0),
            child: InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: () => onChanged(i),
              child: Container(
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: selected ? AppTheme.brandGreen : Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: selected
                        ? AppTheme.brandGreen
                        : const Color(0xFFE6E8EC),
                  ),
                ),
                child: Text(
                  labels[i],
                  style: TextStyle(
                    color: selected ? Colors.white : const Color(0xFF1B1F23),
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
              ),
            ),
          ),
        );
      }),
    );
  }
}

class _AppointmentTile extends StatelessWidget {
  const _AppointmentTile({required this.a});
  final Appointment a;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toLanguageTag();
    final fmtDate = DateFormat('d MMMM yyyy', locale);
    final fmtTime = DateFormat('hh:mm a', locale);
    final l10n = context.l10n;
    final (color, bg, text) = _badge(context, a.status);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFEDEFF3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '${fmtDate.format(a.scheduledAt.toLocal())} | '
                  '${fmtTime.format(a.scheduledAt.toLocal())}',
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF667085),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  text,
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.w600,
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            a.doctorName.isEmpty ? l10n.doctor : 'Dr. ${a.doctorName}',
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            '${l10n.specialty}: ${a.displayDoctorSpecialty}',
            style: const TextStyle(
              fontSize: 12,
              color: Color(0xFF667085),
            ),
          ),
          if (a.notes.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              a.notes,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 12,
                color: Color(0xFF667085),
              ),
            ),
          ],
        ],
      ),
    );
  }

  (Color, Color, String) _badge(BuildContext context, AppointmentStatus s) {
    final l10n = context.l10n;
    switch (s) {
      case AppointmentStatus.scheduled:
        return (
          AppTheme.brandGreen,
          AppTheme.brandGreen.withValues(alpha: 0.12),
          l10n.upcoming,
        );
      case AppointmentStatus.completed:
        return (
          const Color(0xFF179863),
          const Color(0xFFE7F8F0),
          l10n.completed,
        );
      case AppointmentStatus.cancelled:
        return (
          const Color(0xFFD92D20),
          const Color(0xFFFEE4E2),
          l10n.cancelled,
        );
      case AppointmentStatus.noShow:
        return (
          const Color(0xFFB54708),
          const Color(0xFFFFF6E5),
          'No-show',
        );
    }
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        const SizedBox(height: 80),
        const Icon(
          Icons.event_busy_outlined,
          size: 64,
          color: Color(0xFF98A2B3),
        ),
        const SizedBox(height: 12),
        Center(
          child: Text(
            context.l10n.noAppointmentsHere,
            style: const TextStyle(color: Color(0xFF667085)),
          ),
        ),
      ],
    );
  }
}
