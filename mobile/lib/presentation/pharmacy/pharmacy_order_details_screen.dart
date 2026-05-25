import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/error/api_exception.dart';
import '../../core/providers.dart';
import '../../core/widgets/async_view.dart';
import '../../domain/models/pharmacy_order_model.dart';
import 'pharmacy_providers.dart';
import 'pharmacy_widgets.dart';

class PharmacyOrderDetailsScreen extends ConsumerStatefulWidget {
  const PharmacyOrderDetailsScreen({super.key, required this.orderId});

  final int orderId;

  @override
  ConsumerState<PharmacyOrderDetailsScreen> createState() =>
      _PharmacyOrderDetailsScreenState();
}

class _PharmacyOrderDetailsScreenState
    extends ConsumerState<PharmacyOrderDetailsScreen> {
  bool _cancelling = false;

  Future<void> _cancel() async {
    setState(() => _cancelling = true);
    try {
      await ref
          .read(pharmacyApiServiceProvider)
          .cancelPharmacyOrder(widget.orderId);
      ref.invalidate(pharmacyOrderProvider(widget.orderId));
      ref.invalidate(patientPharmacyOrdersProvider);
    } on ApiException catch (e) {
      _show(e.message);
    } catch (e) {
      _show(e.toString());
    } finally {
      if (mounted) setState(() => _cancelling = false);
    }
  }

  void _show(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final orderValue = ref.watch(pharmacyOrderProvider(widget.orderId));
    return Scaffold(
      appBar: AppBar(title: Text('Order #${widget.orderId}')),
      body: AsyncView<PharmacyOrder>(
        value: orderValue,
        onRetry: () => ref.invalidate(pharmacyOrderProvider(widget.orderId)),
        data: (order) {
          final date = DateFormat('d MMM yyyy, h:mm a')
              .format(order.createdAt.toLocal());
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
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
                      Text(date, style: Theme.of(context).textTheme.bodySmall),
                      const SizedBox(height: 12),
                      _Info(
                          label: 'Total', value: formatMoney(order.totalPrice)),
                      if (order.doctorName.isNotEmpty)
                        _Info(
                          label: 'Doctor',
                          value:
                              'Dr. ${order.doctorName} - ${order.doctorDisplaySpecialty}',
                        ),
                      if (order.prescriptionId != null)
                        _Info(
                          label: 'Prescription',
                          value: '#${order.prescriptionId}',
                        ),
                      if (order.notes.isNotEmpty)
                        _Info(label: 'Notes', value: order.notes),
                      if (order.rejectionReason?.isNotEmpty == true)
                        _Info(
                          label: 'Reason',
                          value: order.rejectionReason!,
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text('Items', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              for (final item in order.items) ...[
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.medication_outlined),
                    title: Text(item.displayName),
                    subtitle: Text(
                        '${item.quantity} x ${formatMoney(item.unitPrice)}'),
                    trailing: Text(
                      formatMoney(item.totalPrice),
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
              ],
              const SizedBox(height: 12),
              Text(
                'Status Timeline',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              _StatusTimeline(current: order.status),
              if (order.status == PharmacyOrderStatus.pending) ...[
                const SizedBox(height: 18),
                OutlinedButton.icon(
                  onPressed: _cancelling ? null : _cancel,
                  icon: _cancelling
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.cancel_outlined),
                  label: const Text('Cancel order'),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _Info extends StatelessWidget {
  const _Info({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          SizedBox(
            width: 104,
            child: Text(label, style: Theme.of(context).textTheme.bodySmall),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusTimeline extends StatelessWidget {
  const _StatusTimeline({required this.current});

  final PharmacyOrderStatus current;

  static const _steps = [
    PharmacyOrderStatus.pending,
    PharmacyOrderStatus.approved,
    PharmacyOrderStatus.preparing,
    PharmacyOrderStatus.readyForPickup,
    PharmacyOrderStatus.completed,
  ];

  @override
  Widget build(BuildContext context) {
    final currentIndex = _steps.indexOf(current);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            for (var i = 0; i < _steps.length; i++)
              _TimelineStep(
                status: _steps[i],
                active: currentIndex >= i,
                terminal: i == _steps.length - 1,
              ),
            if (current == PharmacyOrderStatus.rejected ||
                current == PharmacyOrderStatus.cancelled)
              _TimelineStep(
                status: current,
                active: true,
                terminal: true,
              ),
          ],
        ),
      ),
    );
  }
}

class _TimelineStep extends StatelessWidget {
  const _TimelineStep({
    required this.status,
    required this.active,
    required this.terminal,
  });

  final PharmacyOrderStatus status;
  final bool active;
  final bool terminal;

  @override
  Widget build(BuildContext context) {
    final color =
        active ? pharmacyStatusColor(status) : const Color(0xFF98A2B3);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Icon(
              active ? Icons.check_circle : Icons.radio_button_unchecked,
              color: color,
              size: 20,
            ),
            if (!terminal)
              Container(
                width: 2,
                height: 28,
                color: color.withValues(alpha: 0.35),
              ),
          ],
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 1),
            child: Text(
              status.label,
              style: TextStyle(
                color:
                    active ? const Color(0xFF132535) : const Color(0xFF667085),
                fontWeight: active ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
