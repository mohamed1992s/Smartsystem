import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/async_view.dart';
import '../../../domain/models/medical_history_model.dart';
import '../patient_providers.dart';
import 'record_screen_widgets.dart';

class MedicalHistoryScreen extends ConsumerWidget {
  const MedicalHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(medicalHistoryRecordsProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Medical History')),
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(medicalHistoryRecordsProvider),
        child: AsyncView(
          value: async,
          onRetry: () => ref.invalidate(medicalHistoryRecordsProvider),
          data: (records) {
            if (records.isEmpty) {
              return const RecordsEmptyState(
                message: 'No medical history records found.',
                icon: Icons.description_outlined,
              );
            }

            return ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: records.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (_, index) =>
                  _MedicalHistoryCard(record: records[index]),
            );
          },
        ),
      ),
    );
  }
}

class _MedicalHistoryCard extends StatelessWidget {
  const _MedicalHistoryCard({required this.record});

  final MedicalHistoryRecord record;

  @override
  Widget build(BuildContext context) {
    return RecordCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(record.title, style: Theme.of(context).textTheme.titleMedium),
          if (hasText(record.description)) ...[
            const SizedBox(height: 8),
            Text(record.description),
          ],
          RecordInfoRow(
            icon: Icons.medical_information_outlined,
            label: 'Diagnosis',
            value: record.diagnosis,
          ),
          if (hasText(record.doctorName))
            RecordInfoRow(
              icon: Icons.person_outline,
              label: 'Doctor',
              value: record.doctorName!,
            ),
          RecordInfoRow(
            icon: Icons.event_outlined,
            label: 'Visit date',
            value: formatRecordDate(record.visitDate),
          ),
          if (hasText(record.notes))
            RecordInfoRow(
              icon: Icons.notes_outlined,
              label: 'Notes',
              value: record.notes!,
            ),
        ],
      ),
    );
  }
}
