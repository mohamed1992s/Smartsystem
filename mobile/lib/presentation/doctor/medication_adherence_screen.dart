import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/providers.dart';
import '../../core/widgets/async_view.dart';
import '../../domain/enums/enums.dart';
import '../../domain/models/medication_log_models.dart';

/// Doctor view: medication adherence for a single patient.
///
///   • Big percentage card (last N days)
///   • Breakdown stats (Taken / Skipped / Delayed / Missed / Pending)
///   • Today's dose list with status badges
class MedicationAdherenceScreen extends ConsumerStatefulWidget {
  const MedicationAdherenceScreen({super.key, required this.patientId});
  final int patientId;

  @override
  ConsumerState<MedicationAdherenceScreen> createState() =>
      _MedicationAdherenceScreenState();
}

class _MedicationAdherenceScreenState
    extends ConsumerState<MedicationAdherenceScreen> {
  int _days = 7;

  late final _summaryFamily =
      FutureProvider.autoDispose.family<MedicationAdherenceSummary, int>(
    (ref, days) => ref
        .watch(medicationLogServiceProvider)
        .summaryForPatient(widget.patientId, days: days),
  );

  late final _todayProvider = FutureProvider.autoDispose<List<MedicationLog>>(
    (ref) => ref
        .watch(medicationLogServiceProvider)
        .todayForPatient(widget.patientId),
  );

  @override
  Widget build(BuildContext context) {
    final summary = ref.watch(_summaryFamily(_days));
    final today = ref.watch(_todayProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Medication adherence'),
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(_summaryFamily(_days));
          ref.invalidate(_todayProvider);
          await Future<void>.delayed(const Duration(milliseconds: 250));
        },
        child: ListView(
          padding: EdgeInsets.fromLTRB(
            16,
            16,
            16,
            16 + MediaQuery.paddingOf(context).bottom,
          ),
          children: [
            _RangePicker(
              days: _days,
              onChanged: (d) => setState(() => _days = d),
            ),
            const SizedBox(height: 16),
            AsyncView<MedicationAdherenceSummary>(
              value: summary,
              onRetry: () => ref.invalidate(_summaryFamily(_days)),
              data: (s) => _SummaryCard(summary: s),
            ),
            const SizedBox(height: 24),
            const Text(
              "Today's doses",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            AsyncView<List<MedicationLog>>(
              value: today,
              onRetry: () => ref.invalidate(_todayProvider),
              data: (rows) {
                if (rows.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.all(24),
                    child: Center(
                      child: Text('No doses scheduled for today.'),
                    ),
                  );
                }
                return Column(
                  children: [
                    for (final r in rows) _DoseRow(log: r),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _RangePicker extends StatelessWidget {
  const _RangePicker({required this.days, required this.onChanged});
  final int days;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: SegmentedButton<int>(
          segments: const [
            ButtonSegment(value: 7, label: Text('7d')),
            ButtonSegment(value: 14, label: Text('14d')),
            ButtonSegment(value: 30, label: Text('30d')),
          ],
          selected: {days},
          onSelectionChanged: (s) => onChanged(s.first),
        ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.summary});
  final MedicationAdherenceSummary summary;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final percent = summary.adherencePercent.clamp(0, 100).toDouble();
    final color = percent >= 85
        ? Colors.green.shade600
        : percent >= 60
            ? Colors.orange.shade700
            : Colors.red.shade700;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SizedBox(
                width: 86,
                height: 86,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 86,
                      height: 86,
                      child: CircularProgressIndicator(
                        value: percent / 100,
                        strokeWidth: 8,
                        backgroundColor: color.withValues(alpha: 0.15),
                        color: color,
                      ),
                    ),
                    Text(
                      '${percent.toStringAsFixed(0)}%',
                      style: TextStyle(
                        color: color,
                        fontWeight: FontWeight.w800,
                        fontSize: 18,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Adherence',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${summary.taken} taken · ${summary.totalDoses} total',
                      style: TextStyle(
                        color: scheme.onSurfaceVariant,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _Pill(
                  label: 'Taken',
                  value: summary.taken,
                  color: Colors.green.shade600),
              _Pill(
                  label: 'Skipped',
                  value: summary.skipped,
                  color: Colors.orange.shade700),
              _Pill(
                  label: 'Delayed',
                  value: summary.delayed,
                  color: Colors.amber.shade700),
              _Pill(
                  label: 'Missed',
                  value: summary.missed,
                  color: Colors.red.shade700),
              _Pill(
                  label: 'Pending',
                  value: summary.pending,
                  color: Colors.blueGrey),
            ],
          ),
        ],
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.label, required this.value, required this.color});
  final String label;
  final int value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Text(
        '$label · $value',
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
      ),
    );
  }
}

class _DoseRow extends StatelessWidget {
  const _DoseRow({required this.log});
  final MedicationLog log;

  Color _statusColor() {
    switch (log.status) {
      case MedicationLogStatus.taken:
        return Colors.green.shade600;
      case MedicationLogStatus.delayed:
        return Colors.amber.shade700;
      case MedicationLogStatus.skipped:
        return Colors.orange.shade700;
      case MedicationLogStatus.missed:
        return Colors.red.shade700;
      case MedicationLogStatus.pending:
        return Colors.blueGrey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final timeFmt = DateFormat('h:mm a');
    final color = _statusColor();
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            width: 64,
            child: Text(
              timeFmt.format(log.scheduledAt),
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
                  log.medicineName.isEmpty ? 'Medication' : log.medicineName,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  log.dosageAmount.isEmpty ? '—' : log.dosageAmount,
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
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 96),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                log.status.label,
                style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.w700,
                  fontSize: 11,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
