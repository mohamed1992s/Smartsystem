import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/widgets/async_view.dart';
import '../../core/widgets/info_card.dart';
import '../../domain/enums/enums.dart';
import '../auth/auth_controller.dart';
import '../patient/patient_providers.dart';
import '../shared/emergency_banner.dart';
import 'family_providers.dart';

class FamilyDashboardScreen extends ConsumerWidget {
  const FamilyDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final patient = ref.watch(familyPatientProvider);
    final notifications = ref.watch(notificationsProvider);
    final responses = ref.watch(familyResponsesProvider);
    final appointments = ref.watch(familyAppointmentsProvider);
    final prescriptions = ref.watch(familyPrescriptionsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Family overview'),
        actions: [
          notifications.maybeWhen(
            data: (list) {
              final unread = list.where((n) => !n.isRead).length;
              return _Bell(
                unread: unread,
                onTap: () => context.push('/family/notifications'),
              );
            },
            orElse: () => IconButton(
              icon: const Icon(Icons.notifications_outlined),
              onPressed: () => context.push('/family/notifications'),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => ref.read(authControllerProvider.notifier).logout(),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(familyPatientProvider);
          ref.invalidate(familyResponsesProvider);
          ref.invalidate(familyAppointmentsProvider);
          ref.invalidate(familyPrescriptionsProvider);
        },
        child: AsyncView(
          value: patient,
          onRetry: () => ref.invalidate(familyPatientProvider),
          data: (p) => ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (p.hasActiveEmergency ||
                  p.conditionLevel == ConditionLevel.critical)
                const EmergencyBanner(),
              _PatientCard(name: p.fullName, condition: p.conditionLevel),
              const SizedBox(height: 12),
              InfoCard(
                leading: const Icon(Icons.medical_services_outlined),
                title: p.doctorName.isEmpty
                    ? 'No doctor assigned'
                    : 'Dr. ${p.doctorName}',
                subtitle: p.diagnosis.isEmpty
                    ? 'Specialty: ${p.doctorDisplaySpecialty}'
                    : 'Specialty: ${p.doctorDisplaySpecialty} - ${p.diagnosis}',
              ),
              const SizedBox(height: 8),
              if (p.nextFollowUpAt != null)
                InfoCard(
                  leading: const Icon(Icons.event_note_outlined),
                  title: 'Next follow-up',
                  subtitle: DateFormat('MMM d, y · HH:mm')
                      .format(p.nextFollowUpAt!.toLocal()),
                ),
              const SizedBox(height: 16),
              FilledButton.icon(
                icon: const Icon(Icons.health_and_safety),
                label: const Text('Submit status update'),
                onPressed: () => context.push('/family/response'),
              ),
              const SizedBox(height: 24),
              Text('Recent responses',
                  style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              _ResponsesList(value: responses),
              const SizedBox(height: 16),
              Text('Appointments',
                  style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              _AppointmentsList(value: appointments),
              const SizedBox(height: 16),
              Text('Prescriptions',
                  style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              _PrescriptionsList(value: prescriptions),
            ],
          ),
        ),
      ),
    );
  }
}

class _PatientCard extends StatelessWidget {
  const _PatientCard({required this.name, required this.condition});
  final String name;
  final ConditionLevel condition;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = switch (condition) {
      ConditionLevel.stable => Colors.green,
      ConditionLevel.medium => Colors.orange,
      ConditionLevel.critical => scheme.error,
    };
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              radius: 28,
              backgroundColor: scheme.primaryContainer,
              child: Icon(Icons.person, color: scheme.primary, size: 32),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 4),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      condition.label,
                      style:
                          TextStyle(color: color, fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ResponsesList extends StatelessWidget {
  const _ResponsesList({required this.value});
  final AsyncValue value;

  @override
  Widget build(BuildContext context) {
    return value.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Text('Failed: $e'),
      data: (list) {
        if ((list as List).isEmpty) {
          return const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text('No responses yet.'),
            ),
          );
        }
        final fmt = DateFormat('MMM d · HH:mm');
        final visible = list.take(5);
        return Column(
          children: [
            for (final r in visible)
              InfoCard(
                leading: Icon(
                  _statusIcon(r.status as PatientResponseStatus),
                  color:
                      _statusColor(r.status as PatientResponseStatus, context),
                ),
                title: (r.status as PatientResponseStatus).label,
                subtitle:
                    '${fmt.format(r.submittedAt.toLocal())}${r.comment == null ? '' : ' · ${r.comment}'}',
              ),
          ],
        );
      },
    );
  }
}

class _AppointmentsList extends StatelessWidget {
  const _AppointmentsList({required this.value});
  final AsyncValue value;

  @override
  Widget build(BuildContext context) {
    return value.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Text('Failed: $e'),
      data: (list) {
        if ((list as List).isEmpty) {
          return const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text('No appointments.'),
            ),
          );
        }
        final fmt = DateFormat('MMM d, y · HH:mm');
        return Column(
          children: [
            for (final a in list.take(5))
              InfoCard(
                leading: const Icon(Icons.event),
                title: fmt.format(a.scheduledAt.toLocal()),
                subtitle: a.doctorName.isEmpty
                    ? 'Doctor - ${a.displayDoctorSpecialty} - ${a.status.label}'
                    : 'with Dr. ${a.doctorName} - ${a.displayDoctorSpecialty} - ${a.status.label}',
              ),
          ],
        );
      },
    );
  }
}

class _PrescriptionsList extends StatelessWidget {
  const _PrescriptionsList({required this.value});
  final AsyncValue value;

  @override
  Widget build(BuildContext context) {
    return value.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Text('Failed: $e'),
      data: (list) {
        if ((list as List).isEmpty) {
          return const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text('No prescriptions.'),
            ),
          );
        }
        final fmt = DateFormat('MMM d, y');
        return Column(
          children: [
            for (final r in list.take(3))
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Issued ${fmt.format(r.issuedAt.toLocal())}',
                          style: Theme.of(context).textTheme.titleSmall),
                      for (final m in r.medications)
                        ListTile(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          leading:
                              const Icon(Icons.medication_outlined, size: 20),
                          title: Text('${m.medicineName} · ${m.dosageAmount}'),
                          subtitle: Text('${m.timesPerDay}/day'),
                        ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

IconData _statusIcon(PatientResponseStatus s) => switch (s) {
      PatientResponseStatus.good => Icons.sentiment_satisfied,
      PatientResponseStatus.notGood => Icons.sentiment_dissatisfied,
      PatientResponseStatus.emergency => Icons.emergency,
    };

Color _statusColor(PatientResponseStatus s, BuildContext context) =>
    switch (s) {
      PatientResponseStatus.good => Colors.green,
      PatientResponseStatus.notGood => Colors.orange,
      PatientResponseStatus.emergency => Theme.of(context).colorScheme.error,
    };

class _Bell extends StatelessWidget {
  const _Bell({required this.unread, required this.onTap});
  final int unread;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        IconButton(
          icon: const Icon(Icons.notifications_outlined),
          onPressed: onTap,
        ),
        if (unread > 0)
          Positioned(
            top: 8,
            right: 8,
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: const BoxDecoration(
                color: Colors.red,
                shape: BoxShape.circle,
              ),
              constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
              child: Text(
                '$unread',
                style: const TextStyle(color: Colors.white, fontSize: 10),
                textAlign: TextAlign.center,
              ),
            ),
          ),
      ],
    );
  }
}
