import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/error/api_exception.dart';
import '../../core/providers.dart';
import '../../core/widgets/async_view.dart';
import '../../domain/models/blood_request_model.dart';
import 'blood_bank_providers.dart';
import 'blood_bank_widgets.dart';

class BloodRequestsManagementScreen extends ConsumerStatefulWidget {
  const BloodRequestsManagementScreen({super.key});

  @override
  ConsumerState<BloodRequestsManagementScreen> createState() =>
      _BloodRequestsManagementScreenState();
}

class _BloodRequestsManagementScreenState
    extends ConsumerState<BloodRequestsManagementScreen> {
  BloodRequestStatus? _status;
  BloodRequestUrgency? _urgency;

  @override
  Widget build(BuildContext context) {
    final requests = ref.watch(allBloodRequestsProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Blood Requests')),
      body: Column(
        children: [
          _Filters(
            status: _status,
            urgency: _urgency,
            onStatus: (value) => setState(() => _status = value),
            onUrgency: (value) => setState(() => _urgency = value),
          ),
          Expanded(
            child: AsyncView<List<BloodRequest>>(
              value: requests,
              onRetry: () => ref.invalidate(allBloodRequestsProvider),
              data: (items) {
                final filtered = items.where((item) {
                  if (_status != null && item.status != _status) return false;
                  if (_urgency != null && item.urgency != _urgency) {
                    return false;
                  }
                  return true;
                }).toList();

                if (filtered.isEmpty) {
                  return const BloodEmptyState(
                    icon: Icons.receipt_long_outlined,
                    title: 'No requests',
                    message:
                        'Blood requests matching the filters will appear here.',
                  );
                }
                return RefreshIndicator(
                  onRefresh: () async =>
                      ref.invalidate(allBloodRequestsProvider),
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                    itemCount: filtered.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (_, index) => _AdminRequestCard(
                      request: filtered[index],
                      onStatus: (status) =>
                          _updateStatus(filtered[index], status),
                      onCancel: () => _cancel(filtered[index]),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _updateStatus(
    BloodRequest request,
    BloodRequestStatus status,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    String? reason;
    if (status == BloodRequestStatus.rejected) {
      reason = await showDialog<String>(
        context: context,
        builder: (_) => const _ReasonDialog(),
      );
      if (reason == null || reason.trim().isEmpty) return;
    }

    try {
      await ref.read(bloodBankServiceProvider).updateBloodRequestStatus(
            request.id,
            UpdateBloodRequestStatusRequest(
              status: status,
              rejectionReason: reason,
            ),
          );
      _refresh();
      messenger.showSnackBar(const SnackBar(content: Text('Request updated.')));
    } on ApiException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  Future<void> _cancel(BloodRequest request) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(bloodBankServiceProvider).cancelBloodRequest(request.id);
      _refresh();
      messenger
          .showSnackBar(const SnackBar(content: Text('Request cancelled.')));
    } on ApiException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  void _refresh() {
    ref.invalidate(allBloodRequestsProvider);
    ref.invalidate(bloodInventoryProvider);
    ref.invalidate(lowStockBloodTypesProvider);
  }
}

class _Filters extends StatelessWidget {
  const _Filters({
    required this.status,
    required this.urgency,
    required this.onStatus,
    required this.onUrgency,
  });

  final BloodRequestStatus? status;
  final BloodRequestUrgency? urgency;
  final ValueChanged<BloodRequestStatus?> onStatus;
  final ValueChanged<BloodRequestUrgency?> onUrgency;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
      child: Row(
        children: [
          Expanded(
            child: DropdownButtonFormField<BloodRequestStatus?>(
              initialValue: status,
              decoration: const InputDecoration(labelText: 'Status'),
              items: [
                const DropdownMenuItem(value: null, child: Text('All')),
                for (final item in BloodRequestStatus.values)
                  DropdownMenuItem(value: item, child: Text(item.wire)),
              ],
              onChanged: onStatus,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: DropdownButtonFormField<BloodRequestUrgency?>(
              initialValue: urgency,
              decoration: const InputDecoration(labelText: 'Urgency'),
              items: [
                const DropdownMenuItem(value: null, child: Text('All')),
                for (final item in BloodRequestUrgency.values)
                  DropdownMenuItem(value: item, child: Text(item.wire)),
              ],
              onChanged: onUrgency,
            ),
          ),
        ],
      ),
    );
  }
}

class _AdminRequestCard extends StatelessWidget {
  const _AdminRequestCard({
    required this.request,
    required this.onStatus,
    required this.onCancel,
  });

  final BloodRequest request;
  final ValueChanged<BloodRequestStatus> onStatus;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final canChange = request.status != BloodRequestStatus.fulfilled &&
        request.status != BloodRequestStatus.cancelled;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                BloodTypeBadge(
                    bloodType: request.requestedBloodType, large: true),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        request.patientName.isEmpty
                            ? 'Patient #${request.patientId}'
                            : request.patientName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${request.unitsRequested} unit${request.unitsRequested == 1 ? '' : 's'} • ${DateFormat.yMMMd().add_jm().format(request.createdAt.toLocal())}',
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
            const SizedBox(height: 10),
            Text(request.reason),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                BloodStatusChip(status: request.status),
                BloodUrgencyChip(urgency: request.urgency),
              ],
            ),
            if (canChange) ...[
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (request.status == BloodRequestStatus.pending)
                    OutlinedButton(
                      onPressed: () => onStatus(BloodRequestStatus.approved),
                      child: const Text('Approve'),
                    ),
                  OutlinedButton(
                    onPressed: () => onStatus(BloodRequestStatus.rejected),
                    child: const Text('Reject'),
                  ),
                  FilledButton.tonal(
                    onPressed: () => onStatus(BloodRequestStatus.fulfilled),
                    child: const Text('Fulfill'),
                  ),
                  TextButton(
                    onPressed: onCancel,
                    child: const Text('Cancel'),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ReasonDialog extends StatefulWidget {
  const _ReasonDialog();

  @override
  State<_ReasonDialog> createState() => _ReasonDialogState();
}

class _ReasonDialogState extends State<_ReasonDialog> {
  final _ctrl = TextEditingController();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Reject request'),
      content: TextField(
        controller: _ctrl,
        autofocus: true,
        minLines: 3,
        maxLines: 5,
        decoration: const InputDecoration(
          labelText: 'Rejection reason',
          alignLabelWithHint: true,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, _ctrl.text.trim()),
          child: const Text('Reject'),
        ),
      ],
    );
  }
}
