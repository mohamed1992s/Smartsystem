import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../domain/models/pharmacy_order_model.dart';
import '../auth/auth_controller.dart';
import 'pharmacy_providers.dart';
import 'pharmacy_widgets.dart';

class PharmacyAdminDashboardScreen extends ConsumerWidget {
  const PharmacyAdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orders = ref.watch(pharmacyOrdersProvider);
    final medicines = ref.watch(medicinesProvider);
    final lowStock = ref.watch(lowStockMedicinesProvider);

    final pendingCount = orders.maybeWhen(
      data: (items) =>
          items.where((o) => o.status == PharmacyOrderStatus.pending).length,
      orElse: () => 0,
    );
    final medicinesCount = medicines.maybeWhen(
      data: (items) => items.length,
      orElse: () => 0,
    );
    final lowStockCount = lowStock.maybeWhen(
      data: (items) => items.length,
      orElse: () => 0,
    );
    final recentOrders = orders.maybeWhen<List<PharmacyOrder>>(
      data: (items) => items.take(5).toList(),
      orElse: () => const <PharmacyOrder>[],
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pharmacy Admin'),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: () {
              ref.invalidate(pharmacyOrdersProvider);
              ref.invalidate(medicinesProvider);
              ref.invalidate(lowStockMedicinesProvider);
            },
            icon: const Icon(Icons.refresh),
          ),
          IconButton(
            tooltip: 'Sign out',
            onPressed: () => ref.read(authControllerProvider.notifier).logout(),
            icon: const Icon(Icons.logout),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(pharmacyOrdersProvider);
          ref.invalidate(medicinesProvider);
          ref.invalidate(lowStockMedicinesProvider);
        },
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.45,
              children: [
                _MetricCard(
                  label: 'Pending Orders',
                  value: pendingCount,
                  icon: Icons.pending_actions_outlined,
                  onTap: () =>
                      context.push('/pharmacy/admin/orders?status=Pending'),
                ),
                _MetricCard(
                  label: 'Low Stock',
                  value: lowStockCount,
                  icon: Icons.inventory_2_outlined,
                  onTap: () => context.push('/pharmacy/admin/low-stock'),
                ),
                _MetricCard(
                  label: 'Medicines',
                  value: medicinesCount,
                  icon: Icons.medication_outlined,
                  onTap: () => context.push('/pharmacy/admin/medicines'),
                ),
                _MetricCard(
                  label: 'All Orders',
                  value: orders.maybeWhen(
                      data: (items) => items.length, orElse: () => 0),
                  icon: Icons.receipt_long_outlined,
                  onTap: () => context.push('/pharmacy/admin/orders'),
                ),
              ],
            ),
            const SizedBox(height: 20),
            _AdminAction(
              icon: Icons.medication_liquid_outlined,
              title: 'Manage medicines',
              subtitle: 'Add, edit, deactivate, and update stock',
              onTap: () => context.push('/pharmacy/admin/medicines'),
            ),
            const SizedBox(height: 10),
            _AdminAction(
              icon: Icons.assignment_turned_in_outlined,
              title: 'Manage orders',
              subtitle: 'Approve, prepare, complete, or reject orders',
              onTap: () => context.push('/pharmacy/admin/orders'),
            ),
            const SizedBox(height: 10),
            _AdminAction(
              icon: Icons.warning_amber_outlined,
              title: 'Low stock',
              subtitle: 'Medicines with stock quantity of 10 or less',
              onTap: () => context.push('/pharmacy/admin/low-stock'),
            ),
            const SizedBox(height: 10),
            _AdminAction(
              icon: Icons.menu_book_outlined,
              title: 'Medical encyclopedia',
              subtitle: 'Manage educational medical articles',
              onTap: () => context.push('/doctor/medical-articles'),
            ),
            const SizedBox(height: 10),
            _AdminAction(
              icon: Icons.bloodtype_outlined,
              title: 'Blood bank',
              subtitle: 'Manage inventory, donations, and requests',
              onTap: () => context.push('/blood-bank/admin'),
            ),
            const SizedBox(height: 22),
            Text('Recent Orders',
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 10),
            if (recentOrders.isEmpty)
              const PharmacyEmptyState(
                icon: Icons.receipt_long_outlined,
                title: 'No orders yet',
                message: 'Pharmacy orders will appear here.',
              )
            else
              for (final order in recentOrders) ...[
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.local_pharmacy_outlined),
                    title: Text('Order #${order.id}'),
                    subtitle: Text(order.patientName),
                    trailing: PharmacyStatusChip(status: order.status),
                    onTap: () => context.push('/pharmacy/admin/orders'),
                  ),
                ),
                const SizedBox(height: 8),
              ],
          ],
        ),
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final int value;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: scheme.primary),
              const Spacer(),
              Text(
                '$value',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              Text(label, style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ),
      ),
    );
  }
}

class _AdminAction extends StatelessWidget {
  const _AdminAction({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
