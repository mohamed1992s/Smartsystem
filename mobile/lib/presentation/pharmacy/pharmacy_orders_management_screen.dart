import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/error/api_exception.dart';
import '../../core/providers.dart';
import '../../core/widgets/async_view.dart';
import '../../domain/models/pharmacy_order_model.dart';
import 'pharmacy_providers.dart';
import 'pharmacy_widgets.dart';

class PharmacyOrdersManagementScreen extends ConsumerStatefulWidget {
  const PharmacyOrdersManagementScreen({super.key, this.initialStatus});

  final PharmacyOrderStatus? initialStatus;

  @override
  ConsumerState<PharmacyOrdersManagementScreen> createState() =>
      _PharmacyOrdersManagementScreenState();
}

class _PharmacyOrdersManagementScreenState
    extends ConsumerState<PharmacyOrdersManagementScreen> {
  late PharmacyOrderStatus? _status = widget.initialStatus;
  bool _busy = false;

  Future<void> _updateStatus(
    PharmacyOrder order,
    PharmacyOrderStatus status,
  ) async {
    String? reason;
    if (status == PharmacyOrderStatus.rejected) {
      reason = await showDialog<String>(
        context: context,
        builder: (_) => const _RejectionDialog(),
      );
      if (reason == null || reason.trim().isEmpty) return;
    }

    setState(() => _busy = true);
    try {
      await ref.read(pharmacyApiServiceProvider).updatePharmacyOrderStatus(
            order.id,
            status,
            rejectionReason: reason,
          );
      ref.invalidate(pharmacyOrdersProvider);
      ref.invalidate(lowStockMedicinesProvider);
      ref.invalidate(medicinesProvider);
    } on ApiException catch (e) {
      _show(e.message);
    } catch (e) {
      _show(e.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _show(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final orders = ref.watch(pharmacyOrdersProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pharmacy Orders'),
        actions: [
          if (_busy)
            const Padding(
              padding: EdgeInsets.only(right: 16),
              child: Center(
                child: SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 10),
            child: DropdownButtonFormField<PharmacyOrderStatus?>(
              initialValue: _status,
              decoration: const InputDecoration(
                labelText: 'Filter by status',
                prefixIcon: Icon(Icons.filter_list),
              ),
              items: [
                const DropdownMenuItem(
                  value: null,
                  child: Text('All statuses'),
                ),
                for (final status in PharmacyOrderStatus.values)
                  DropdownMenuItem(
                    value: status,
                    child: Text(status.label),
                  ),
              ],
              onChanged: (value) => setState(() => _status = value),
            ),
          ),
          Expanded(
            child: AsyncView<List<PharmacyOrder>>(
              value: orders,
              onRetry: () => ref.invalidate(pharmacyOrdersProvider),
              data: (items) {
                final filtered = _status == null
                    ? items
                    : items.where((order) => order.status == _status).toList();

                if (filtered.isEmpty) {
                  return const PharmacyEmptyState(
                    icon: Icons.receipt_long_outlined,
                    title: 'No orders found',
                    message: 'Try another status filter.',
                  );
                }

                return RefreshIndicator(
                  onRefresh: () async => ref.invalidate(pharmacyOrdersProvider),
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                    itemCount: filtered.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final order = filtered[index];
                      return _AdminOrderCard(
                        order: order,
                        onTap: () => _showOrderDetails(order),
                        onStatus: (status) => _updateStatus(order, status),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _showOrderDetails(PharmacyOrder order) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (_) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Order #${order.id}',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                PharmacyStatusChip(status: order.status),
              ],
            ),
            const SizedBox(height: 8),
            Text(order.patientName,
                style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 14),
            for (final item in order.items)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.medication_outlined),
                title: Text(item.displayName),
                subtitle:
                    Text('${item.quantity} x ${formatMoney(item.unitPrice)}'),
                trailing: Text(formatMoney(item.totalPrice)),
              ),
            const Divider(),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Total'),
              trailing: Text(
                formatMoney(order.totalPrice),
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AdminOrderCard extends StatelessWidget {
  const _AdminOrderCard({
    required this.order,
    required this.onTap,
    required this.onStatus,
  });

  final PharmacyOrder order;
  final VoidCallback onTap;
  final ValueChanged<PharmacyOrderStatus> onStatus;

  @override
  Widget build(BuildContext context) {
    final date =
        DateFormat('d MMM yyyy, h:mm a').format(order.createdAt.toLocal());
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Order #${order.id} - ${order.patientName}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(date, style: Theme.of(context).textTheme.bodySmall),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        PharmacyStatusChip(status: order.status),
                        Text(
                          formatMoney(order.totalPrice),
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              PopupMenuButton<PharmacyOrderStatus>(
                tooltip: 'Update status',
                onSelected: onStatus,
                itemBuilder: (_) => const [
                  PopupMenuItem(
                    value: PharmacyOrderStatus.approved,
                    child: Text('Approve'),
                  ),
                  PopupMenuItem(
                    value: PharmacyOrderStatus.rejected,
                    child: Text('Reject'),
                  ),
                  PopupMenuItem(
                    value: PharmacyOrderStatus.preparing,
                    child: Text('Preparing'),
                  ),
                  PopupMenuItem(
                    value: PharmacyOrderStatus.readyForPickup,
                    child: Text('Ready for pickup'),
                  ),
                  PopupMenuItem(
                    value: PharmacyOrderStatus.completed,
                    child: Text('Complete'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RejectionDialog extends StatefulWidget {
  const _RejectionDialog();

  @override
  State<_RejectionDialog> createState() => _RejectionDialogState();
}

class _RejectionDialogState extends State<_RejectionDialog> {
  final _ctrl = TextEditingController();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Reject Order'),
      content: TextField(
        controller: _ctrl,
        autofocus: true,
        minLines: 2,
        maxLines: 4,
        decoration: const InputDecoration(labelText: 'Reason'),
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
