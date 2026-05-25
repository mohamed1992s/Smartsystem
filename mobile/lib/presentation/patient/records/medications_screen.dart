import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/async_view.dart';
import '../../../domain/models/medication_record_model.dart';
import '../patient_providers.dart';
import 'record_screen_widgets.dart';

class MedicationsScreen extends ConsumerWidget {
  const MedicationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(medicationRecordsProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Medications')),
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(medicationRecordsProvider),
        child: AsyncView(
          value: async,
          onRetry: () => ref.invalidate(medicationRecordsProvider),
          data: (records) {
            if (records.isEmpty) {
              return const RecordsEmptyState(
                message: 'No medications found.',
                icon: Icons.medication_outlined,
              );
            }

            return ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: records.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (_, index) =>
                  _MedicationRecordCard(record: records[index]),
            );
          },
        ),
      ),
    );
  }
}

class _MedicationRecordCard extends StatelessWidget {
  const _MedicationRecordCard({required this.record});

  final MedicationRecord record;

  @override
  Widget build(BuildContext context) {
    return RecordCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  record.medicineName,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              const SizedBox(width: 8),
              RecordChip(
                label: record.isActive ? 'Active' : 'Inactive',
                color: record.isActive ? Colors.green : Colors.blueGrey,
              ),
            ],
          ),
          RecordInfoRow(
            icon: Icons.medication_liquid_outlined,
            label: 'Dosage',
            value: record.dosage,
          ),
          RecordInfoRow(
            icon: Icons.schedule_outlined,
            label: 'Frequency',
            value: record.frequency,
          ),
          RecordInfoRow(
            icon: Icons.date_range_outlined,
            label: 'Dates',
            value: formatRecordDateRange(record.startDate, record.endDate),
          ),
          if (hasText(record.prescribedBy))
            RecordInfoRow(
              icon: Icons.person_outline,
              label: 'Prescribed by',
              value: record.prescribedBy!,
            ),
          if (hasText(record.instructions))
            RecordInfoRow(
              icon: Icons.notes_outlined,
              label: 'Instructions',
              value: record.instructions!,
            ),
        ],
      ),
    );
  }
}
