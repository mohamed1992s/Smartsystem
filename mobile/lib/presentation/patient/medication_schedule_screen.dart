import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/widgets/async_view.dart';
import '../../domain/models/patient_models.dart';
import 'patient_providers.dart';

class MedicationScheduleScreen extends ConsumerWidget {
  const MedicationScheduleScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(medicationScheduleProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Medication Schedule')),
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(medicationScheduleProvider),
        child: AsyncView(
          value: async,
          onRetry: () => ref.invalidate(medicationScheduleProvider),
          data: (list) {
            if (list.isEmpty) {
              return const Center(child: Text('No upcoming doses.'));
            }
            // Group by day for a daily view.
            final grouped = <String, List<MedicationScheduleItem>>{};
            final keyFmt = DateFormat('EEE, MMM d');
            for (final item in list) {
              final key = keyFmt.format(item.scheduledAt.toLocal());
              grouped.putIfAbsent(key, () => []).add(item);
            }
            final keys = grouped.keys.toList();
            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: keys.length,
              itemBuilder: (_, i) {
                final day = keys[i];
                final doses = grouped[day]!;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(day, style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 8),
                      Card(
                        child: Column(
                          children: [
                            for (var k = 0; k < doses.length; k++) ...[
                              if (k > 0) const Divider(height: 0),
                              _DoseTile(item: doses[k]),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class _DoseTile extends StatelessWidget {
  const _DoseTile({required this.item});
  final MedicationScheduleItem item;

  @override
  Widget build(BuildContext context) {
    final tf = DateFormat('HH:mm');
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: item.taken
            ? Colors.green.withValues(alpha: 0.15)
            : Theme.of(context).colorScheme.primaryContainer,
        child: Icon(
          item.taken ? Icons.check : Icons.medication_outlined,
          color:
              item.taken ? Colors.green : Theme.of(context).colorScheme.primary,
        ),
      ),
      title: Text('${item.medicineName} • ${item.dosageAmount}'),
      subtitle: Text(tf.format(item.scheduledAt.toLocal())),
      trailing: item.reminderSent
          ? const Icon(Icons.notifications_active_outlined,
              color: Colors.orange)
          : null,
    );
  }
}
