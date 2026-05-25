import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/widgets/async_view.dart';
import '../../domain/models/blood_inventory_model.dart';
import 'blood_bank_providers.dart';
import 'blood_bank_widgets.dart';

class BloodBankHomeScreen extends ConsumerWidget {
  const BloodBankHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final inventory = ref.watch(bloodInventoryProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Blood Bank'),
        actions: [
          TextButton.icon(
            onPressed: () => context.push('/blood-bank/my-requests'),
            icon: const Icon(Icons.receipt_long_outlined),
            label: const Text('My Requests'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/blood-bank/request'),
        icon: const Icon(Icons.add),
        label: const Text('Request'),
      ),
      body: AsyncView<List<BloodInventory>>(
        value: inventory,
        onRetry: () => ref.invalidate(bloodInventoryProvider),
        data: (items) {
          if (items.isEmpty) {
            return const BloodEmptyState(
              icon: Icons.bloodtype_outlined,
              title: 'No inventory yet',
              message: 'Blood availability will appear here.',
            );
          }
          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(bloodInventoryProvider),
            child: GridView.builder(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 96),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                mainAxisExtent: 224,
              ),
              itemCount: items.length,
              itemBuilder: (_, index) => _InventoryCard(item: items[index]),
            ),
          );
        },
      ),
    );
  }
}

class _InventoryCard extends StatelessWidget {
  const _InventoryCard({required this.item});

  final BloodInventory item;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                BloodTypeBadge(bloodType: item.bloodType, large: true),
                const Spacer(),
                if (item.isLowStock) const LowStockChip(),
              ],
            ),
            const Spacer(),
            Text(
              '${item.availableUnits}',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w900,
                    color: item.isLowStock ? scheme.error : null,
                  ),
            ),
            Text(
              'Available units',
              style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 12),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () => context.push(
                  '/blood-bank/request?bloodType=${Uri.encodeComponent(item.bloodType)}',
                ),
                child: const Text('Request blood'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
