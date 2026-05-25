import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/providers.dart';
import '../../core/widgets/async_view.dart';
import '../../domain/models/risk_alert_models.dart';
import 'follow_up_helpers.dart';

/// Dashboard rows powered by `GET /api/alerts/dashboard`.
final doctorFollowUpDashboardProvider =
    FutureProvider.autoDispose<List<DoctorDashboardPatient>>((ref) {
  return ref.watch(alertServiceProvider).dashboard();
});

/// Doctor's primary post-discharge dashboard. Sorted server-side
/// Critical → Moderate → Stable. Tapping a row drills into the patient's
/// detail screen which already exists in the app.
class FollowUpDashboardScreen extends ConsumerWidget {
  const FollowUpDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncRows = ref.watch(doctorFollowUpDashboardProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Follow-up dashboard'),
        actions: [
          IconButton(
            tooltip: 'New plan',
            onPressed: () => context.push('/doctor/follow-up/new'),
            icon: const Icon(Icons.add_circle_outline),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(doctorFollowUpDashboardProvider);
          await Future<void>.delayed(const Duration(milliseconds: 250));
        },
        child: AsyncView<List<DoctorDashboardPatient>>(
          value: asyncRows,
          onRetry: () => ref.invalidate(doctorFollowUpDashboardProvider),
          data: (rows) {
            if (rows.isEmpty) {
              return ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: const [
                  SizedBox(height: 120),
                  _Empty(
                    title: 'No patients yet',
                    body:
                        'Once you create a follow-up plan, your patients will appear here ranked by risk.',
                  ),
                ],
              );
            }
            return ListView.separated(
              padding: EdgeInsets.fromLTRB(
                16,
                16,
                16,
                16 + MediaQuery.paddingOf(context).bottom,
              ),
              itemCount: rows.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (_, i) => _DashboardRow(row: rows[i]),
            );
          },
        ),
      ),
    );
  }
}

class _DashboardRow extends StatelessWidget {
  const _DashboardRow({required this.row});
  final DoctorDashboardPatient row;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = riskColor(row.riskLevel);
    final fmt = DateFormat('MMM d, h:mm a');
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () => context.push('/doctor/patients/${row.patientId}'),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: scheme.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: scheme.outlineVariant),
        ),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 4,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      row.fullName.isEmpty
                          ? 'Patient #${row.patientId}'
                          : row.fullName,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        RiskChip(
                          label: row.riskLevel.label,
                          color: color,
                        ),
                        RiskChip(
                          label: row.conditionLevel.label,
                          color: conditionColor(row.conditionLevel),
                        ),
                        if (row.openAlerts > 0)
                          RiskChip(
                            label:
                                '${row.openAlerts} alert${row.openAlerts == 1 ? '' : 's'}',
                            color: Colors.red.shade700,
                          ),
                        if (row.hasActivePlan)
                          RiskChip(
                            label: 'Active plan',
                            color: scheme.primary,
                          ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      [
                        if (row.lastCheckInAt != null)
                          'Last: ${fmt.format(row.lastCheckInAt!)}',
                        if (row.lastStatus != null)
                          '• ${row.lastStatus!.label}',
                        if (row.nextPromptAt != null)
                          '• Next ${fmt.format(row.nextPromptAt!)}',
                      ].join(' '),
                      style: TextStyle(
                        color: scheme.onSurfaceVariant,
                        fontSize: 11,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.title, required this.body});
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Icon(Icons.medical_services_outlined,
              size: 56, color: scheme.primary),
          const SizedBox(height: 12),
          Text(title,
              style:
                  const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          Text(
            body,
            textAlign: TextAlign.center,
            style: TextStyle(color: scheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}
