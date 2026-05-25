import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/providers.dart';
import '../../domain/enums/enums.dart';
import '../../core/widgets/async_view.dart';
import '../../domain/models/appointment_models.dart';
import '../../domain/models/emergency_models.dart';
import '../auth/auth_controller.dart';
import '../patient/patient_providers.dart';
import 'doctor_providers.dart';

/// Doctor home screen.
///
/// Mockup-driven layout:
///   • Top: greeting + circular avatar + (notifications bell)
///   • Hero card: Today's appointments (count + next appointment summary)
///   • Overview row: Patients total / Consultations total
///   • Today's Schedule list (top 3 of upcoming appointments)
class DoctorDashboardScreen extends ConsumerWidget {
  const DoctorDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(authControllerProvider).value;
    final patientsAsync = ref.watch(doctorPatientsProvider);
    final apptsAsync = ref.watch(doctorAppointmentsProvider);
    final notifications = ref.watch(notificationsProvider);
    final emergenciesAsync = ref.watch(activeEmergenciesProvider);

    ref.listen<AsyncValue<EmergencyRealtimeEvent>>(
      emergencyRealtimeEventsProvider,
      (_, next) {
        next.whenData((event) {
          ref.invalidate(activeEmergenciesProvider);
          if (event.type == EmergencyRealtimeEventType.alert) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'SOS: ${event.incident.patientName.isEmpty ? 'Patient #${event.incident.patientId}' : event.incident.patientName}',
                ),
              ),
            );
          }
        });
      },
    );
    ref.watch(emergencyRealtimeEventsProvider);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(doctorPatientsProvider);
            ref.invalidate(doctorAppointmentsProvider);
            ref.invalidate(activeEmergenciesProvider);
            await Future.delayed(const Duration(milliseconds: 250));
          },
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
            physics: const AlwaysScrollableScrollPhysics(),
            children: [
              _Header(
                fullName: session?.fullName ?? 'Doctor',
                unread: notifications.maybeWhen(
                  data: (list) => list.where((n) => !n.isRead).length,
                  orElse: () => 0,
                ),
                onTapBell: () => context.push('/doctor/notifications'),
              ),
              const SizedBox(height: 20),
              _ActiveEmergenciesStrip(
                value: emergenciesAsync,
                onAcknowledge: (e) => _acknowledge(context, ref, e),
                onResolve: (e) => _resolve(context, ref, e),
              ),
              _TodayAppointmentsHero(value: apptsAsync),
              const SizedBox(height: 24),
              Row(
                children: [
                  Text(
                    'Overview',
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: () {},
                    child: const Text('View all'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              _OverviewRow(
                patientsAsync: patientsAsync,
                apptsAsync: apptsAsync,
              ),
              const SizedBox(height: 24),
              Text(
                'Today\'s Schedule',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              _TodayList(value: apptsAsync),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _acknowledge(
    BuildContext context,
    WidgetRef ref,
    EmergencyIncident emergency,
  ) async {
    try {
      try {
        await ref
            .read(emergencyRealtimeServiceProvider)
            .acknowledge(emergency.emergencyId);
      } catch (_) {
        await ref.read(emergencyServiceProvider).acknowledge(
              emergency.emergencyId,
            );
      }
      ref.invalidate(activeEmergenciesProvider);
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not acknowledge SOS.')),
      );
    }
  }

  Future<void> _resolve(
    BuildContext context,
    WidgetRef ref,
    EmergencyIncident emergency,
  ) async {
    try {
      try {
        await ref.read(emergencyRealtimeServiceProvider).resolve(
              emergency.emergencyId,
              notes: 'Resolved from doctor dashboard.',
            );
      } catch (_) {
        await ref.read(emergencyServiceProvider).resolve(
              emergency.emergencyId,
              notes: 'Resolved from doctor dashboard.',
            );
      }
      ref.invalidate(activeEmergenciesProvider);
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not resolve SOS.')),
      );
    }
  }
}

class _ActiveEmergenciesStrip extends StatelessWidget {
  const _ActiveEmergenciesStrip({
    required this.value,
    required this.onAcknowledge,
    required this.onResolve,
  });

  final AsyncValue<List<EmergencyIncident>> value;
  final ValueChanged<EmergencyIncident> onAcknowledge;
  final ValueChanged<EmergencyIncident> onResolve;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return value.maybeWhen(
      data: (items) {
        if (items.isEmpty) return const SizedBox.shrink();
        final visible = items.take(2).toList();
        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: scheme.errorContainer,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: scheme.error.withValues(alpha: 0.5)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.emergency_share_outlined, color: scheme.error),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Emergency SOS',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: scheme.onErrorContainer,
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                  ),
                  Text(
                    '${items.length} active',
                    style: TextStyle(
                      color: scheme.onErrorContainer,
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              for (final item in visible) ...[
                _EmergencyRow(
                  emergency: item,
                  onAcknowledge: () => onAcknowledge(item),
                  onResolve: () => onResolve(item),
                ),
                if (item != visible.last) const SizedBox(height: 8),
              ],
            ],
          ),
        );
      },
      orElse: () => const SizedBox.shrink(),
    );
  }
}

class _EmergencyRow extends StatelessWidget {
  const _EmergencyRow({
    required this.emergency,
    required this.onAcknowledge,
    required this.onResolve,
  });

  final EmergencyIncident emergency;
  final VoidCallback onAcknowledge;
  final VoidCallback onResolve;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final fmt = DateFormat('h:mm a');
    final canAcknowledge = emergency.status == EmergencyStatus.pending;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: scheme.surface.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  emergency.patientName.isEmpty
                      ? 'Patient #${emergency.patientId}'
                      : emergency.patientName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
              _EmergencyChip(
                label: emergency.triageLevel.label,
                color: _triageColor(emergency.triageLevel, scheme),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '${emergency.status.label} - ${fmt.format(emergency.triggeredAt)}',
            style: TextStyle(
              color: scheme.onSurfaceVariant,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.end,
            children: [
              if (canAcknowledge)
                OutlinedButton(
                  onPressed: onAcknowledge,
                  child: const Text('Acknowledge'),
                ),
              FilledButton.tonal(
                onPressed: onResolve,
                child: const Text('Resolve'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Color _triageColor(EmergencyTriageLevel level, ColorScheme scheme) {
    return switch (level) {
      EmergencyTriageLevel.red => scheme.error,
      EmergencyTriageLevel.orange => Colors.deepOrange,
      EmergencyTriageLevel.yellow => Colors.amber.shade700,
    };
  }
}

class _EmergencyChip extends StatelessWidget {
  const _EmergencyChip({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

/// ─────────────────────────────────────────────────────────────────────────
///  Header
/// ─────────────────────────────────────────────────────────────────────────
class _Header extends StatelessWidget {
  const _Header({
    required this.fullName,
    required this.unread,
    required this.onTapBell,
  });

  final String fullName;
  final int unread;
  final VoidCallback onTapBell;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Good Morning,',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
              ),
              const SizedBox(height: 4),
              Text(
                'Dr. $fullName 👋',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        Stack(
          clipBehavior: Clip.none,
          children: [
            IconButton(
              onPressed: onTapBell,
              style: IconButton.styleFrom(
                backgroundColor: scheme.surface,
                shape: const CircleBorder(),
                padding: const EdgeInsets.all(10),
              ),
              icon: const Icon(Icons.notifications_outlined),
            ),
            if (unread > 0)
              Positioned(
                top: 6,
                right: 6,
                child: Container(
                  padding: const EdgeInsets.all(3),
                  decoration: const BoxDecoration(
                    color: Colors.red,
                    shape: BoxShape.circle,
                  ),
                  constraints: const BoxConstraints(
                    minWidth: 16,
                    minHeight: 16,
                  ),
                  child: Text(
                    '$unread',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 9,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(width: 8),
        CircleAvatar(
          radius: 24,
          backgroundColor: scheme.primaryContainer,
          child: Icon(
            Icons.medical_services_outlined,
            color: scheme.primary,
          ),
        ),
      ],
    );
  }
}

/// ─────────────────────────────────────────────────────────────────────────
///  Today's appointments hero card
/// ─────────────────────────────────────────────────────────────────────────
class _TodayAppointmentsHero extends StatelessWidget {
  const _TodayAppointmentsHero({required this.value});
  final AsyncValue<List<Appointment>> value;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final today = _todayBounds();
    final timeFmt = DateFormat('h:mm a');

    return value.when(
      loading: () => _HeroShell(child: _heroPlaceholder(context)),
      error: (e, _) => _HeroShell(
        child: Text(
          'Could not load appointments',
          style: TextStyle(color: scheme.onPrimary),
        ),
      ),
      data: (list) {
        final todays = list
            .where((a) =>
                a.scheduledAt.toLocal().isAfter(today.start) &&
                a.scheduledAt.toLocal().isBefore(today.end))
            .toList()
          ..sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));
        final next = todays.firstWhere(
          (a) => a.scheduledAt.isAfter(DateTime.now().toUtc()),
          orElse: () => todays.isNotEmpty ? todays.first : _emptyAppt(),
        );
        return _HeroShell(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Today\'s Appointments',
                      style: TextStyle(
                        color: scheme.onPrimary.withValues(alpha: 0.9),
                        fontSize: 13,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          todays.length.toString().padLeft(2, '0'),
                          style: TextStyle(
                            color: scheme.onPrimary,
                            fontSize: 36,
                            fontWeight: FontWeight.bold,
                            height: 1,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: 4),
                            child: Text(
                              'Total Appointments',
                              style: TextStyle(
                                color: scheme.onPrimary.withValues(alpha: 0.85),
                                fontSize: 12,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    if (todays.isEmpty)
                      Text(
                        'No appointments scheduled for today.',
                        style: TextStyle(
                          color: scheme.onPrimary.withValues(alpha: 0.85),
                          fontSize: 12,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      )
                    else
                      Text(
                        'Next: ${timeFmt.format(next.scheduledAt.toLocal())} · ${next.patientName}',
                        style: TextStyle(
                          color: scheme.onPrimary.withValues(alpha: 0.95),
                          fontSize: 12,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: scheme.onPrimary.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.calendar_today_outlined,
                  color: scheme.onPrimary,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _heroPlaceholder(BuildContext context) {
    final color = Theme.of(context).colorScheme.onPrimary;
    return SizedBox(
      height: 80,
      child: Center(
        child: SizedBox(
          height: 24,
          width: 24,
          child: CircularProgressIndicator(
            strokeWidth: 2.5,
            color: color,
          ),
        ),
      ),
    );
  }
}

class _HeroShell extends StatelessWidget {
  const _HeroShell({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [scheme.primary, scheme.primary.withValues(alpha: 0.78)],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: scheme.primary.withValues(alpha: 0.25),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: child,
    );
  }
}

/// ─────────────────────────────────────────────────────────────────────────
///  Overview row (Patients / Consultations)
/// ─────────────────────────────────────────────────────────────────────────
class _OverviewRow extends StatelessWidget {
  const _OverviewRow({
    required this.patientsAsync,
    required this.apptsAsync,
  });

  final AsyncValue patientsAsync;
  final AsyncValue<List<Appointment>> apptsAsync;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _StatCard(
            label: 'Patients',
            value: patientsAsync.maybeWhen(
              data: (list) => (list as List).length.toString(),
              orElse: () => '—',
            ),
            footer: 'Total Patients',
            trend: '+12%',
            trendIcon: Icons.trending_up,
            trendColor: Colors.green,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _StatCard(
            label: 'Consultations',
            value: apptsAsync.maybeWhen(
              data: (list) => list.length.toString(),
              orElse: () => '—',
            ),
            footer: 'Total',
            trend: '+8%',
            trendIcon: Icons.trending_up,
            trendColor: Colors.red,
          ),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.footer,
    required this.trend,
    required this.trendIcon,
    required this.trendColor,
  });

  final String label;
  final String value;
  final String footer;
  final String trend;
  final IconData trendIcon;
  final Color trendColor;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              color: scheme.onSurfaceVariant,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            footer,
            style: TextStyle(
              color: scheme.onSurfaceVariant,
              fontSize: 11,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(trendIcon, color: trendColor, size: 16),
              const SizedBox(width: 4),
              Text(
                trend,
                style: TextStyle(
                  color: trendColor,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              Icon(
                Icons.show_chart,
                size: 18,
                color: trendColor.withValues(alpha: 0.7),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// ─────────────────────────────────────────────────────────────────────────
///  Today's appointment list (top 3)
/// ─────────────────────────────────────────────────────────────────────────
class _TodayList extends StatelessWidget {
  const _TodayList({required this.value});
  final AsyncValue<List<Appointment>> value;

  @override
  Widget build(BuildContext context) {
    return AsyncView(
      value: value,
      data: (list) {
        final today = _todayBounds();
        final todays = list
            .where((a) =>
                a.scheduledAt.toLocal().isAfter(today.start) &&
                a.scheduledAt.toLocal().isBefore(today.end))
            .toList()
          ..sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));
        if (todays.isEmpty) {
          return _emptyCard(context, 'No appointments today.');
        }
        final visible = todays.take(3).toList();
        return Column(
          children: [
            for (final a in visible) _AppointmentRow(a: a),
          ],
        );
      },
    );
  }
}

class _AppointmentRow extends StatelessWidget {
  const _AppointmentRow({required this.a});
  final Appointment a;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final timeFmt = DateFormat('h:mm a');

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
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
            ),
          ),
          const SizedBox(width: 10),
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
          const SizedBox(width: 10),
          _StatusChip(status: a.status.label),
        ],
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.status});
  final String status;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isUpcoming = status.toLowerCase() == 'scheduled';
    final color = isUpcoming ? scheme.primary : scheme.onSurfaceVariant;
    final label = isUpcoming ? 'Upcoming' : status;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

Widget _emptyCard(BuildContext context, String text) {
  final scheme = Theme.of(context).colorScheme;
  return Container(
    width: double.infinity,
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: scheme.surface,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: scheme.outlineVariant),
    ),
    child: Center(
      child: Text(
        text,
        style: TextStyle(color: scheme.onSurfaceVariant),
      ),
    ),
  );
}

/// Returns local-time bounds for "today" so we can filter the appointment list.
({DateTime start, DateTime end}) _todayBounds() {
  final now = DateTime.now();
  final start = DateTime(now.year, now.month, now.day)
      .subtract(const Duration(seconds: 1));
  final end = start.add(const Duration(days: 1, seconds: 2));
  return (start: start, end: end);
}

Appointment _emptyAppt() => Appointment(
      appointmentId: 0,
      doctorId: 0,
      doctorName: '',
      patientId: 0,
      patientName: '—',
      scheduledAt: DateTime.now(),
      notes: '',
      status: AppointmentStatus.scheduled,
    );
