import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/async_view.dart';
import '../../../domain/models/vital_sign_record_model.dart';
import '../patient_providers.dart';
import 'record_screen_widgets.dart';

class VitalSignsScreen extends ConsumerWidget {
  const VitalSignsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(vitalSignRecordsProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Vital Signs')),
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(vitalSignRecordsProvider),
        child: AsyncView(
          value: async,
          onRetry: () => ref.invalidate(vitalSignRecordsProvider),
          data: (records) {
            if (records.isEmpty) {
              return const RecordsEmptyState(
                message: 'No vital signs recorded.',
                icon: Icons.favorite_border,
              );
            }

            return ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: records.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (_, index) =>
                  _VitalSignRecordCard(record: records[index]),
            );
          },
        ),
      ),
    );
  }
}

class _VitalSignRecordCard extends StatelessWidget {
  const _VitalSignRecordCard({required this.record});

  final VitalSignRecord record;

  @override
  Widget build(BuildContext context) {
    final metrics = <_Metric>[
      _Metric(
        'Blood pressure',
        record.bloodPressureSystolic == null ||
                record.bloodPressureDiastolic == null
            ? null
            : '${record.bloodPressureSystolic}/${record.bloodPressureDiastolic}',
        'mmHg',
        Icons.monitor_heart_outlined,
      ),
      _Metric('Heart rate', _number(record.heartRate), 'bpm', Icons.favorite),
      _Metric(
          'Temperature', _number(record.temperature), 'C', Icons.thermostat),
      _Metric(
        'Oxygen saturation',
        _number(record.oxygenSaturation),
        '%',
        Icons.air_outlined,
      ),
      _Metric('Weight', _number(record.weight), 'kg', Icons.scale_outlined),
      _Metric('Height', _number(record.height), 'cm', Icons.height_outlined),
    ].where((metric) => hasText(metric.value)).toList();

    return RecordCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            formatRecordDate(record.recordedAt),
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          if (metrics.isEmpty)
            Text(
              'No measurements available.',
              style: Theme.of(context).textTheme.bodyMedium,
            )
          else
            LayoutBuilder(
              builder: (context, constraints) {
                final width = (constraints.maxWidth - 8) / 2;
                return Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final metric in metrics)
                      _MetricTile(metric: metric, width: width),
                  ],
                );
              },
            ),
          if (hasText(record.notes)) ...[
            const SizedBox(height: 8),
            RecordInfoRow(
              icon: Icons.notes_outlined,
              label: 'Notes',
              value: record.notes!,
            ),
          ],
        ],
      ),
    );
  }

  String? _number(num? value) {
    if (value == null) return null;
    final rounded =
        value.toStringAsFixed(value.truncateToDouble() == value ? 0 : 1);
    return rounded;
  }
}

class _Metric {
  const _Metric(this.label, this.value, this.unit, this.icon);

  final String label;
  final String? value;
  final String unit;
  final IconData icon;
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({required this.metric, required this.width});

  final _Metric metric;
  final double width;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SizedBox(
      width: width,
      child: Container(
        constraints: const BoxConstraints(minHeight: 92),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: scheme.primary.withValues(alpha: 0.07),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: scheme.primary.withValues(alpha: 0.14)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(metric.icon, color: scheme.primary, size: 20),
            const SizedBox(height: 8),
            Text(
              metric.label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 4),
            Text(
              '${metric.value} ${metric.unit}',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
