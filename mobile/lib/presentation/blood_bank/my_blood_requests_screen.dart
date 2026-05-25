import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/widgets/async_view.dart';
import '../../domain/models/blood_request_model.dart';
import 'blood_bank_providers.dart';
import 'blood_bank_widgets.dart';

class MyBloodRequestsScreen extends ConsumerWidget {
  const MyBloodRequestsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final requests = ref.watch(myBloodRequestsProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('My Blood Requests')),
      body: AsyncView<List<BloodRequest>>(
        value: requests,
        onRetry: () => ref.invalidate(myBloodRequestsProvider),
        data: (items) {
          if (items.isEmpty) {
            return const BloodEmptyState(
              icon: Icons.receipt_long_outlined,
              title: 'No requests',
              message: 'Submitted blood requests will appear here.',
            );
          }
          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(myBloodRequestsProvider),
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              itemCount: items.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (_, index) => _RequestCard(request: items[index]),
            ),
          );
        },
      ),
    );
  }
}

class _RequestCard extends StatelessWidget {
  const _RequestCard({required this.request});

  final BloodRequest request;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            BloodTypeBadge(bloodType: request.requestedBloodType, large: true),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${request.unitsRequested} unit${request.unitsRequested == 1 ? '' : 's'} requested',
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    request.reason,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: scheme.onSurfaceVariant,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      BloodStatusChip(status: request.status),
                      BloodUrgencyChip(urgency: request.urgency),
                    ],
                  ),
                  if ((request.rejectionReason ?? '').trim().isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      request.rejectionReason!,
                      style: TextStyle(color: scheme.error, fontSize: 12),
                    ),
                  ],
                  const SizedBox(height: 8),
                  Text(
                    DateFormat.yMMMd().add_jm().format(
                          request.createdAt.toLocal(),
                        ),
                    style: TextStyle(
                      color: scheme.onSurfaceVariant,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
