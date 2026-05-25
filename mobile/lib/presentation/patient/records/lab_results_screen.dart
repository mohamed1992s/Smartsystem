import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/async_view.dart';
import '../../../domain/models/lab_result_model.dart';
import '../patient_providers.dart';
import 'record_screen_widgets.dart';

class LabResultsScreen extends ConsumerWidget {
  const LabResultsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(labResultsProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Lab Results')),
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(labResultsProvider),
        child: AsyncView(
          value: async,
          onRetry: () => ref.invalidate(labResultsProvider),
          data: (results) {
            if (results.isEmpty) {
              return const RecordsEmptyState(
                message: 'No lab results found.',
                icon: Icons.science_outlined,
              );
            }

            return ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: results.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (_, index) => _LabResultCard(result: results[index]),
            );
          },
        ),
      ),
    );
  }
}

class _LabResultCard extends StatelessWidget {
  const _LabResultCard({required this.result});

  final LabResult result;

  @override
  Widget build(BuildContext context) {
    final value = [result.resultValue, result.unit]
        .where((part) => hasText(part))
        .join(' ');

    return RecordCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  result.testName,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              const SizedBox(width: 8),
              RecordChip(
                  label: result.status.label, color: result.status.color),
            ],
          ),
          RecordInfoRow(
            icon: Icons.monitor_heart_outlined,
            label: 'Result',
            value: value,
          ),
          RecordInfoRow(
            icon: Icons.event_outlined,
            label: 'Test date',
            value: formatRecordDate(result.testDate),
          ),
          if (hasText(result.referenceRange))
            RecordInfoRow(
              icon: Icons.fact_check_outlined,
              label: 'Reference range',
              value: result.referenceRange!,
            ),
          if (hasText(result.labName))
            RecordInfoRow(
              icon: Icons.biotech_outlined,
              label: 'Lab',
              value: result.labName!,
            ),
          if (hasText(result.notes))
            RecordInfoRow(
              icon: Icons.notes_outlined,
              label: 'Notes',
              value: result.notes!,
            ),
          if (hasText(result.attachmentUrl)) ...[
            const SizedBox(height: 8),
            TextButton.icon(
              onPressed: () => openRecordUrl(context, result.attachmentUrl!),
              icon: const Icon(Icons.attach_file_outlined),
              label: const Text('Open attachment'),
            ),
          ],
        ],
      ),
    );
  }
}

extension _LabResultStatusUi on LabResultStatus {
  String get label {
    return switch (this) {
      LabResultStatus.normal => 'Normal',
      LabResultStatus.high => 'High',
      LabResultStatus.low => 'Low',
      LabResultStatus.critical => 'Critical',
      LabResultStatus.pending => 'Pending',
    };
  }

  Color get color {
    return switch (this) {
      LabResultStatus.normal => Colors.green,
      LabResultStatus.high || LabResultStatus.low => Colors.orange,
      LabResultStatus.critical => Colors.red,
      LabResultStatus.pending => Colors.blueGrey,
    };
  }
}
