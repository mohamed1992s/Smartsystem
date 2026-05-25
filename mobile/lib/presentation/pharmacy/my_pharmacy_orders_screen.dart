import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/widgets/async_view.dart';
import '../../domain/models/pharmacy_order_model.dart';
import 'pharmacy_providers.dart';
import 'pharmacy_widgets.dart';

class MyPharmacyOrdersScreen extends ConsumerWidget {
  const MyPharmacyOrdersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orders = ref.watch(patientPharmacyOrdersProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('My Pharmacy Orders')),
      body: AsyncView<List<PharmacyOrder>>(
        value: orders,
        onRetry: () => ref.invalidate(patientPharmacyOrdersProvider),
        data: (items) {
          if (items.isEmpty) {
            return const PharmacyEmptyState(
              icon: Icons.receipt_long_outlined,
              title: 'No pharmacy orders',
              message: 'Your submitted medicine orders will appear here.',
            );
          }
          return RefreshIndicator(
            onRefresh: () async =>
                ref.invalidate(patientPharmacyOrdersProvider),
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              itemCount: items.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final order = items[index];
                return _OrderTile(
                  order: order,
                  onTap: () => context.push('/pharmacy/orders/${order.id}'),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

class _OrderTile extends StatelessWidget {
  const _OrderTile({required this.order, required this.onTap});

  final PharmacyOrder order;
  final VoidCallback onTap;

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
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: Theme.of(context)
                      .colorScheme
                      .primary
                      .withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.local_pharmacy_outlined,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Order #${order.id}',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(date, style: Theme.of(context).textTheme.bodySmall),
                    const SizedBox(height: 6),
                    Text(
                      '${order.items.length} item(s) - ${formatMoney(order.totalPrice)}',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
              PharmacyStatusChip(status: order.status),
            ],
          ),
        ),
      ),
    );
  }
}
