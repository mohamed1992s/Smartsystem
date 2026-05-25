import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/widgets/async_view.dart';
import '../../domain/enums/enums.dart';
import '../../domain/models/appointment_models.dart';
import '../../domain/models/doctor_models.dart';
import '../../domain/models/prescription_models.dart';
import '../shared/emergency_banner.dart';
import 'doctor_providers.dart';

/// Patient details screen (mockup #3).
///
/// Layout:
///   • AppBar: back arrow + "Patient Details" title + 3-dot menu.
///   • Gradient header card with avatar, name, "<age> Years, <gender>",
///     and patient ID.
///   • Tab bar: Overview / History / Prescriptions / Notes.
///   • Overview pane: contact rows (Phone, Email, Last Visit, Blood Group,
///     Allergies) + "Medical History" section.
///   • Other tabs: appointments list, prescriptions list, plain notes.
class DoctorPatientDetailScreen extends ConsumerStatefulWidget {
  const DoctorPatientDetailScreen({super.key, required this.patientId});
  final int patientId;

  @override
  ConsumerState<DoctorPatientDetailScreen> createState() =>
      _DoctorPatientDetailScreenState();
}

class _DoctorPatientDetailScreenState
    extends ConsumerState<DoctorPatientDetailScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tab = TabController(length: 4, vsync: this);

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final patient = ref.watch(doctorPatientProvider(widget.patientId));
    final appts =
        ref.watch(doctorPatientAppointmentsProvider(widget.patientId));
    final rxs = ref.watch(doctorPatientPrescriptionsProvider(widget.patientId));

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text(
          'Patient Details',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        centerTitle: true,
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert),
            onSelected: (v) {
              switch (v) {
                case 'appointment':
                  context
                      .push('/doctor/appointment/new?pid=${widget.patientId}');
                case 'prescription':
                  context
                      .push('/doctor/prescription/new?pid=${widget.patientId}');
                case 'condition':
                  context.push('/doctor/condition/new?pid=${widget.patientId}');
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem(
                value: 'appointment',
                child: Text('New appointment'),
              ),
              PopupMenuItem(
                value: 'prescription',
                child: Text('New prescription'),
              ),
              PopupMenuItem(
                value: 'condition',
                child: Text('Update condition'),
              ),
            ],
          ),
        ],
      ),
      body: AsyncView<DoctorPatientSummary>(
        value: patient,
        onRetry: () => ref.invalidate(doctorPatientProvider(widget.patientId)),
        data: (p) => RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(doctorPatientProvider(widget.patientId));
            ref.invalidate(doctorPatientAppointmentsProvider(widget.patientId));
            ref.invalidate(
                doctorPatientPrescriptionsProvider(widget.patientId));
          },
          child: LayoutBuilder(
            builder: (context, constraints) {
              final bottomPadding = MediaQuery.paddingOf(context).bottom;
              // Reserve a sensible portion of the viewport for the tab body
              // so it scrolls internally on small screens instead of forcing
              // the parent to overflow.
              final tabHeight =
                  (constraints.maxHeight - 220).clamp(320.0, 720.0).toDouble();
              return ListView(
                padding: EdgeInsets.fromLTRB(16, 8, 16, 24 + bottomPadding),
                children: [
                  if (p.conditionLevel == ConditionLevel.critical)
                    const Padding(
                      padding: EdgeInsets.only(bottom: 12),
                      child: EmergencyBanner(),
                    ),
                  _PatientHero(p: p),
                  const SizedBox(height: 16),
                  _DoctorTabBar(controller: _tab),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: tabHeight,
                    child: TabBarView(
                      controller: _tab,
                      children: [
                        _OverviewPane(p: p),
                        _HistoryPane(value: appts),
                        _PrescriptionsPane(value: rxs),
                        const _NotesPane(),
                      ],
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
}

/// ─────────────────────────────────────────────────────────────────────────
///  Gradient hero card
/// ─────────────────────────────────────────────────────────────────────────
class _PatientHero extends StatelessWidget {
  const _PatientHero({required this.p});
  final DoctorPatientSummary p;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final years = _years(p.dateOfBirth);
    return Container(
      padding: const EdgeInsets.all(18),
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
      child: Row(
        children: [
          CircleAvatar(
            radius: 32,
            backgroundColor: scheme.onPrimary.withValues(alpha: 0.18),
            child: Icon(Icons.person, size: 36, color: scheme.onPrimary),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  p.fullName,
                  style: TextStyle(
                    color: scheme.onPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  '$years Years, ${p.gender == Gender.female ? 'Female' : 'Male'}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: scheme.onPrimary.withValues(alpha: 0.92),
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'ID: PT-${p.patientId.toString().padLeft(5, '0')}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: scheme.onPrimary.withValues(alpha: 0.92),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static int _years(DateTime dob) {
    final now = DateTime.now();
    var y = now.year - dob.year;
    if (now.month < dob.month ||
        (now.month == dob.month && now.day < dob.day)) {
      y--;
    }
    return y;
  }
}

/// ─────────────────────────────────────────────────────────────────────────
///  Underlined tab bar
/// ─────────────────────────────────────────────────────────────────────────
class _DoctorTabBar extends StatelessWidget {
  const _DoctorTabBar({required this.controller});
  final TabController controller;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      child: TabBar(
        controller: controller,
        isScrollable: true,
        labelPadding: const EdgeInsets.symmetric(horizontal: 14),
        labelColor: scheme.primary,
        unselectedLabelColor: scheme.onSurfaceVariant,
        indicatorColor: scheme.primary,
        indicatorWeight: 3,
        labelStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
        unselectedLabelStyle:
            const TextStyle(fontWeight: FontWeight.w500, fontSize: 13),
        tabs: const [
          Tab(text: 'Overview'),
          Tab(text: 'History'),
          Tab(text: 'Prescriptions'),
          Tab(text: 'Notes'),
        ],
      ),
    );
  }
}

/// ─────────────────────────────────────────────────────────────────────────
///  Overview pane – contact rows + medical history
/// ─────────────────────────────────────────────────────────────────────────
class _OverviewPane extends StatelessWidget {
  const _OverviewPane({required this.p});
  final DoctorPatientSummary p;

  @override
  Widget build(BuildContext context) {
    final fmt = DateFormat('d MMM y');
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        _InfoRow(
          icon: Icons.phone_outlined,
          label: 'Phone',
          value: p.phoneNumber.isEmpty ? '—' : p.phoneNumber,
        ),
        _InfoRow(
          icon: Icons.email_outlined,
          label: 'Email',
          value: p.email.isEmpty ? '—' : p.email,
        ),
        _InfoRow(
          icon: Icons.calendar_today_outlined,
          label: 'Last Visit',
          value: p.lastFollowUpAt == null
              ? '—'
              : fmt.format(p.lastFollowUpAt!.toLocal()),
        ),
        const _InfoRow(
          icon: Icons.water_drop_outlined,
          label: 'Blood Group',
          value: '—',
        ),
        const _InfoRow(
          icon: Icons.warning_amber_outlined,
          label: 'Allergies',
          value: '—',
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            const Text(
              'Medical History',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
            ),
            const Spacer(),
            TextButton(
              onPressed: () {},
              child: const Text('View all'),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          p.diagnosis.isEmpty ? 'No chronic diseases' : p.diagnosis,
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
            fontSize: 13,
          ),
        ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    color: scheme.onSurfaceVariant,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          Icon(icon, color: scheme.onSurfaceVariant, size: 22),
        ],
      ),
    );
  }
}

/// ─────────────────────────────────────────────────────────────────────────
///  History pane – appointments
/// ─────────────────────────────────────────────────────────────────────────
class _HistoryPane extends StatelessWidget {
  const _HistoryPane({required this.value});
  final AsyncValue<List<Appointment>> value;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return AsyncView<List<Appointment>>(
      value: value,
      data: (list) {
        if (list.isEmpty) {
          return Center(
            child: Text(
              'No appointments yet.',
              style: TextStyle(color: scheme.onSurfaceVariant),
            ),
          );
        }
        final fmt = DateFormat('d MMM y · h:mm a');
        final sorted = [...list]
          ..sort((a, b) => b.scheduledAt.compareTo(a.scheduledAt));
        return ListView.separated(
          padding: EdgeInsets.zero,
          itemCount: sorted.length,
          separatorBuilder: (_, __) => const SizedBox(height: 8),
          itemBuilder: (_, i) {
            final a = sorted[i];
            return Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: scheme.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: scheme.outlineVariant),
              ),
              child: Row(
                children: [
                  Icon(Icons.event, color: scheme.primary),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          fmt.format(a.scheduledAt.toLocal()),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        if (a.notes.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: Text(
                              a.notes,
                              style: TextStyle(
                                color: scheme.onSurfaceVariant,
                                fontSize: 12,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 96),
                    child: Text(
                      a.status.label,
                      textAlign: TextAlign.end,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: scheme.onSurfaceVariant,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

/// ─────────────────────────────────────────────────────────────────────────
///  Prescriptions pane
/// ─────────────────────────────────────────────────────────────────────────
class _PrescriptionsPane extends StatelessWidget {
  const _PrescriptionsPane({required this.value});
  final AsyncValue<List<Prescription>> value;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return AsyncView<List<Prescription>>(
      value: value,
      data: (list) {
        if (list.isEmpty) {
          return Center(
            child: Text(
              'No prescriptions yet.',
              style: TextStyle(color: scheme.onSurfaceVariant),
            ),
          );
        }
        final fmt = DateFormat('d MMM y');
        return ListView.separated(
          padding: EdgeInsets.zero,
          itemCount: list.length,
          separatorBuilder: (_, __) => const SizedBox(height: 8),
          itemBuilder: (_, i) {
            final r = list[i];
            return Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: scheme.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: scheme.outlineVariant),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Issued ${fmt.format(r.issuedAt.toLocal())}',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  if (r.notes.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      r.notes,
                      style: TextStyle(
                        color: scheme.onSurfaceVariant,
                        fontSize: 12,
                      ),
                    ),
                  ],
                  const SizedBox(height: 8),
                  for (final m in r.medications)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      child: Row(
                        children: [
                          Icon(Icons.medication_outlined,
                              size: 18, color: scheme.primary),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              '${m.medicineName} · ${m.dosageAmount} · '
                              '${m.timesPerDay}/day',
                              style: const TextStyle(fontSize: 13),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

/// ─────────────────────────────────────────────────────────────────────────
///  Notes pane – static placeholder for now
/// ─────────────────────────────────────────────────────────────────────────
class _NotesPane extends StatelessWidget {
  const _NotesPane();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Text(
          'No clinical notes captured yet.',
          textAlign: TextAlign.center,
          style: TextStyle(color: scheme.onSurfaceVariant),
        ),
      ),
    );
  }
}
