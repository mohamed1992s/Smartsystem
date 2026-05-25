import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../domain/models/blood_request_model.dart';
import 'blood_bank_providers.dart';
import 'blood_bank_widgets.dart';

class BloodBankAdminDashboardScreen extends ConsumerWidget {
  const BloodBankAdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final inventory = ref.watch(bloodInventoryProvider);
    final lowStock = ref.watch(lowStockBloodTypesProvider);
    final requests = ref.watch(allBloodRequestsProvider);

    final totalUnits = inventory.maybeWhen(
      data: (items) =>
          items.fold<int>(0, (sum, item) => sum + item.availableUnits),
      orElse: () => 0,
    );
    final lowStockCount = lowStock.maybeWhen(
      data: (items) => items.length,
      orElse: () => 0,
    );
    final pendingCount = requests.maybeWhen(
      data: (items) => items
          .where((item) => item.status == BloodRequestStatus.pending)
          .length,
      orElse: () => 0,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Blood Bank Management'),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: () {
              ref.invalidate(bloodInventoryProvider);
              ref.invalidate(lowStockBloodTypesProvider);
              ref.invalidate(allBloodRequestsProvider);
            },
            icon: const Icon(Icons.refresh),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(bloodInventoryProvider);
          ref.invalidate(lowStockBloodTypesProvider);
          ref.invalidate(allBloodRequestsProvider);
        },
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 3,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 0.9,
              children: [
                _MetricCard(
                  label: 'Units',
                  value: totalUnits,
                  icon: Icons.bloodtype_outlined,
                ),
                _MetricCard(
                  label: 'Low Stock',
                  value: lowStockCount,
                  icon: Icons.warning_amber_outlined,
                ),
                _MetricCard(
                  label: 'Pending',
                  value: pendingCount,
                  icon: Icons.pending_actions_outlined,
                ),
              ],
            ),
            const SizedBox(height: 18),
            _AdminAction(
              icon: Icons.inventory_2_outlined,
              title: 'Manage inventory',
              subtitle: 'Adjust available units by blood type',
              onTap: () => context.push('/blood-bank/admin/inventory'),
            ),
            const SizedBox(height: 10),
            _AdminAction(
              icon: Icons.volunteer_activism_outlined,
              title: 'Donations',
              subtitle: 'Add donation units and view donation history',
              onTap: () => context.push('/blood-bank/admin/donations'),
            ),
            const SizedBox(height: 10),
            _AdminAction(
              icon: Icons.receipt_long_outlined,
              title: 'Requests',
              subtitle: 'Approve, reject, fulfill, or cancel requests',
              onTap: () => context.push('/blood-bank/admin/requests'),
            ),
            const SizedBox(height: 20),
            Text('Low stock', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 10),
            lowStock.maybeWhen(
              data: (items) {
                if (items.isEmpty) {
                  return const Card(
                    child: ListTile(
                      leading: Icon(Icons.check_circle_outline),
                      title: Text('All blood types are above minimum stock.'),
                    ),
                  );
                }
                return Column(
                  children: [
                    for (final item in items.take(4)) ...[
                      Card(
                        child: ListTile(
                          leading: BloodTypeBadge(bloodType: item.bloodType),
                          title: Text('${item.availableUnits} available'),
                          subtitle:
                              Text('Minimum ${item.minimumRequiredUnits}'),
                          trailing: const LowStockChip(),
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                  ],
                );
              },
              orElse: () => const SizedBox.shrink(),
            ),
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
  });

  final String label;
  final int value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: scheme.error),
            const Spacer(),
            Text(
              '$value',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            Text(label, style: Theme.of(context).textTheme.bodySmall),
          ],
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
        leading: Icon(icon, color: Theme.of(context).colorScheme.error),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
