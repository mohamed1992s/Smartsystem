import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/async_view.dart';
import '../../../domain/models/allergy_record_model.dart';
import '../patient_providers.dart';
import 'record_screen_widgets.dart';

class AllergiesScreen extends ConsumerWidget {
  const AllergiesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(allergyRecordsProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Allergies')),
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(allergyRecordsProvider),
        child: AsyncView(
          value: async,
          onRetry: () => ref.invalidate(allergyRecordsProvider),
          data: (records) {
            if (records.isEmpty) {
              return const RecordsEmptyState(
                message: 'No allergies recorded.',
                icon: Icons.warning_amber_outlined,
              );
            }

            return ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: records.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (_, index) =>
                  _AllergyRecordCard(record: records[index]),
            );
          },
        ),
      ),
    );
  }
}

class _AllergyRecordCard extends StatelessWidget {
  const _AllergyRecordCard({required this.record});

  final AllergyRecord record;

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
                  record.allergen,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              const SizedBox(width: 8),
              RecordChip(
                  label: record.severity.label, color: record.severity.color),
            ],
          ),
          RecordInfoRow(
            icon: Icons.sick_outlined,
            label: 'Reaction',
            value: record.reaction,
          ),
          RecordInfoRow(
            icon: Icons.event_outlined,
            label: 'Recorded',
            value: formatRecordDate(record.recordedAt),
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

extension _AllergySeverityUi on AllergySeverity {
  String get label {
    return switch (this) {
      AllergySeverity.mild => 'Mild',
      AllergySeverity.moderate => 'Moderate',
      AllergySeverity.severe => 'Severe',
    };
  }

  Color get color {
    return switch (this) {
      AllergySeverity.mild => Colors.green,
      AllergySeverity.moderate => Colors.orange,
      AllergySeverity.severe => Colors.red,
    };
  }
}
