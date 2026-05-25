import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/async_view.dart';
import '../../domain/enums/enums.dart';
import '../../domain/models/appointment_models.dart';
import '../../domain/models/prescription_models.dart';
import '../../l10n/l10n.dart';
import '../shared/emergency_banner.dart';
import 'emergency_sos_button.dart';
import 'patient_providers.dart';

/// Patient home tab.
///
/// Greets the user, shows the next upcoming appointment in a hero green card,
/// surfaces the four "Quick actions" tiles, and a small "Health Summary"
/// strip with the appointment + active-medications counters. Tapping a quick
/// action either pushes a sub-route (Book Appointment) or jumps to another
/// tab inside the shell via [onNavigate].
class PatientHomeScreen extends ConsumerWidget {
  const PatientHomeScreen({super.key, required this.onNavigate});

  /// Switches the parent shell to a different bottom-navigation tab.
  /// 1 = Appointments, 2 = Records.
  final ValueChanged<int> onNavigate;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(patientProfileProvider);
    final appointments = ref.watch(patientAppointmentsProvider);
    final prescriptions = ref.watch(patientPrescriptionsProvider);
    final notifs = ref.watch(notificationsProvider);
    final l10n = context.l10n;

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(patientProfileProvider);
            ref.invalidate(patientAppointmentsProvider);
            ref.invalidate(patientPrescriptionsProvider);
          },
          child: AsyncView(
            value: profile,
            onRetry: () => ref.invalidate(patientProfileProvider),
            data: (p) => ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              children: [
                _Greeting(
                  name: p.fullName,
                  unread: notifs.maybeWhen(
                    data: (l) => l.where((n) => !n.isRead).length,
                    orElse: () => 0,
                  ),
                  onBell: () => context.push('/patient/notifications'),
                ),
                const SizedBox(height: 20),
                if (p.hasActiveEmergency ||
                    p.conditionLevel == ConditionLevel.critical)
                  const EmergencyBanner(),
                const EmergencySosButton(),
                const SizedBox(height: 16),
                _NextAppointmentCard(
                  doctorName: p.doctorName,
                  doctorSpecialty: p.doctorDisplaySpecialty,
                  next: appointments.maybeWhen(
                    data: _firstUpcoming,
                    orElse: () => null,
                  ),
                ),
                const SizedBox(height: 24),
                _SectionTitle(l10n.quickActions),
                const SizedBox(height: 12),
                _QuickActionsGrid(
                  onBook: () => context.push('/patient/book'),
                  onSpecialties: () => context.push('/patient/specialties'),
                  onAppointments: () => onNavigate(1),
                  onRecords: () => onNavigate(2),
                  onPrescriptions: () => context.push('/patient/prescriptions'),
                  onPharmacy: () => context.push('/pharmacy'),
                  onBloodBank: () => context.push('/blood-bank'),
                  onMedicalEncyclopedia: () =>
                      context.push('/medical-encyclopedia'),
                  onMedicalChat: () => context.push('/patient/medical-chat'),
                ),
                const SizedBox(height: 16),
                _FollowUpQuickRow(
                  onCheckIn: () => context.push('/patient/follow-up'),
                  onMyQr: () => context.push('/patient/qr'),
                  onHistory: () => context.push('/patient/history'),
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _SectionTitle(l10n.healthSummary),
                    TextButton(
                      onPressed: () => onNavigate(2),
                      child: Text(l10n.viewAll),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                _HealthSummary(
                  appointmentsThisMonth: _countThisMonth(
                    appointments.maybeWhen(
                      data: (l) => l,
                      orElse: () => const <Appointment>[],
                    ),
                  ),
                  activeMedications: _countActiveMedications(
                    prescriptions.maybeWhen(
                      data: (l) => l,
                      orElse: () => const <Prescription>[],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static Appointment? _firstUpcoming(List<Appointment> list) {
    final now = DateTime.now();
    final upcoming = list
        .where((a) =>
            a.status == AppointmentStatus.scheduled &&
            a.scheduledAt.isAfter(now))
        .toList()
      ..sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));
    return upcoming.isEmpty ? null : upcoming.first;
  }

  static int _countThisMonth(List<Appointment> list) {
    final now = DateTime.now();
    return list
        .where((a) =>
            a.scheduledAt.year == now.year && a.scheduledAt.month == now.month)
        .length;
  }

  static int _countActiveMedications(List<Prescription> list) {
    final now = DateTime.now();
    var n = 0;
    for (final p in list) {
      for (final m in p.medications) {
        if (m.endDate.isAfter(now)) n++;
      }
    }
    return n;
  }
}

class _Greeting extends StatelessWidget {
  const _Greeting({
    required this.name,
    required this.unread,
    required this.onBell,
  });

  final String name;
  final int unread;
  final VoidCallback onBell;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.l10n.goodMorning,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: const Color(0xFF667085),
                ),
              ),
              const SizedBox(height: 2),
              Row(
                children: [
                  Flexible(
                    child: Text(
                      name.isEmpty ? context.l10n.patient : name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                        fontSize: 22,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Text('👋', style: TextStyle(fontSize: 20)),
                ],
              ),
            ],
          ),
        ),
        Stack(
          clipBehavior: Clip.none,
          children: [
            InkWell(
              onTap: onBell,
              borderRadius: BorderRadius.circular(40),
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.notifications_outlined,
                  color: Color(0xFF1B1F23),
                ),
              ),
            ),
            if (unread > 0)
              Positioned(
                right: 4,
                top: 4,
                child: Container(
                  width: 10,
                  height: 10,
                  decoration: const BoxDecoration(
                    color: Colors.red,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(width: 8),
        const _Avatar(size: 44),
      ],
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({this.size = 64});
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppTheme.brandGreen.withValues(alpha: 0.1),
        border: Border.all(color: Colors.white, width: 2),
      ),
      child: Icon(
        Icons.person,
        color: AppTheme.brandGreen,
        size: size * 0.6,
      ),
    );
  }
}

class _NextAppointmentCard extends StatelessWidget {
  const _NextAppointmentCard({
    required this.doctorName,
    required this.doctorSpecialty,
    required this.next,
  });

  final String doctorName;
  final String doctorSpecialty;
  final Appointment? next;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toLanguageTag();
    final fmtDate = DateFormat('d MMMM yyyy', locale);
    final l10n = context.l10n;
    final fmtTime = DateFormat('hh:mm a', locale);
    final hasNext = next != null;
    final time = hasNext ? fmtTime.format(next!.scheduledAt.toLocal()) : '--';
    final date = hasNext ? fmtDate.format(next!.scheduledAt.toLocal()) : '';
    final shownDoctor = hasNext && next!.doctorName.isNotEmpty
        ? next!.doctorName
        : (doctorName.isEmpty ? l10n.noDoctorAssigned : doctorName);
    final appointmentSpecialty = next?.doctorSpecialization?.trim() ?? '';
    final shownSpecialty = hasNext && appointmentSpecialty.isNotEmpty
        ? next!.displayDoctorSpecialty
        : doctorSpecialty;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppTheme.brandGreen, AppTheme.brandGreenDark],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: AppTheme.brandGreen.withValues(alpha: 0.25),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.nextAppointment,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  hasNext ? '$time | $date' : l10n.noUpcomingAppointments,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  shownDoctor == l10n.noDoctorAssigned
                      ? shownDoctor
                      : 'Dr. $shownDoctor',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                  ),
                ),
                if (shownDoctor != l10n.noDoctorAssigned) ...[
                  const SizedBox(height: 2),
                  Text(
                    shownSpecialty,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                    ),
                  ),
                ],
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.calendar_month_rounded,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        color: Color(0xFF1B1F23),
      ),
    );
  }
}

class _QuickActionsGrid extends StatelessWidget {
  const _QuickActionsGrid({
    required this.onBook,
    required this.onSpecialties,
    required this.onAppointments,
    required this.onRecords,
    required this.onPrescriptions,
    required this.onPharmacy,
    required this.onBloodBank,
    required this.onMedicalEncyclopedia,
    required this.onMedicalChat,
  });

  final VoidCallback onBook;
  final VoidCallback onSpecialties;
  final VoidCallback onAppointments;
  final VoidCallback onRecords;
  final VoidCallback onPrescriptions;
  final VoidCallback onPharmacy;
  final VoidCallback onBloodBank;
  final VoidCallback onMedicalEncyclopedia;
  final VoidCallback onMedicalChat;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 2.6,
      children: [
        _ActionTile(
          icon: Icons.calendar_month_outlined,
          label: l10n.bookAppointment,
          onTap: onBook,
        ),
        _ActionTile(
          icon: Icons.local_hospital_outlined,
          label: l10n.doctorSpecialties,
          onTap: onSpecialties,
        ),
        _ActionTile(
          icon: Icons.event_note_outlined,
          label: l10n.myAppointments,
          onTap: onAppointments,
        ),
        _ActionTile(
          icon: Icons.folder_open_outlined,
          label: l10n.myRecords,
          onTap: onRecords,
        ),
        _ActionTile(
          icon: Icons.receipt_long_outlined,
          label: l10n.prescriptions,
          onTap: onPrescriptions,
        ),
        _ActionTile(
          icon: Icons.local_pharmacy_outlined,
          label: l10n.pharmacy,
          onTap: onPharmacy,
        ),
        _ActionTile(
          icon: Icons.bloodtype_outlined,
          label: 'Blood Bank',
          onTap: onBloodBank,
        ),
        _ActionTile(
          icon: Icons.menu_book_outlined,
          label: 'Medical Encyclopedia',
          onTap: onMedicalEncyclopedia,
        ),
        _ActionTile(
          icon: Icons.medical_information_outlined,
          label: 'Medical Chat',
          onTap: onMedicalChat,
        ),
      ],
    );
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFEDEFF3)),
          ),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppTheme.brandGreen.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  icon,
                  color: AppTheme.brandGreen,
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1B1F23),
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

class _FollowUpQuickRow extends StatelessWidget {
  const _FollowUpQuickRow({
    required this.onCheckIn,
    required this.onMyQr,
    required this.onHistory,
  });

  final VoidCallback onCheckIn;
  final VoidCallback onMyQr;
  final VoidCallback onHistory;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Row(
      children: [
        Expanded(
          child: _ActionTile(
            icon: Icons.health_and_safety_outlined,
            label: l10n.dailyCheckIn,
            onTap: onCheckIn,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _ActionTile(
            icon: Icons.qr_code_2_outlined,
            label: l10n.myQr,
            onTap: onMyQr,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _ActionTile(
            icon: Icons.timeline_outlined,
            label: l10n.history,
            onTap: onHistory,
          ),
        ),
      ],
    );
  }
}

class _HealthSummary extends StatelessWidget {
  const _HealthSummary({
    required this.appointmentsThisMonth,
    required this.activeMedications,
  });

  final int appointmentsThisMonth;
  final int activeMedications;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Row(
      children: [
        Expanded(
          child: _SummaryCard(
            label: l10n.appointments,
            value: appointmentsThisMonth,
            caption: l10n.thisMonth,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _SummaryCard(
            label: l10n.medications,
            value: activeMedications,
            caption: l10n.active,
          ),
        ),
      ],
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.label,
    required this.value,
    required this.caption,
  });

  final String label;
  final int value;
  final String caption;

  @override
  Widget build(BuildContext context) {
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
          Text(
            label,
            style: const TextStyle(
              color: Color(0xFF667085),
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value.toString().padLeft(2, '0'),
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1B1F23),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            caption,
            style: const TextStyle(
              color: Color(0xFF98A2B3),
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
