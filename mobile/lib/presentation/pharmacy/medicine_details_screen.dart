import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/widgets/async_view.dart';
import '../../domain/models/medicine_model.dart';
import 'pharmacy_providers.dart';
import 'pharmacy_widgets.dart';

class MedicineDetailsScreen extends ConsumerWidget {
  const MedicineDetailsScreen({super.key, required this.medicineId});

  final int medicineId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final medicine = ref.watch(medicineDetailsProvider(medicineId));
    return Scaffold(
      appBar: AppBar(
        title: const Text('Medicine Details'),
        actions: [
          IconButton(
            tooltip: 'Cart',
            onPressed: () => context.push('/pharmacy/cart'),
            icon: const Icon(Icons.shopping_cart_outlined),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: AsyncView<Medicine>(
        value: medicine,
        onRetry: () => ref.invalidate(medicineDetailsProvider(medicineId)),
        data: (m) => ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 58,
                          height: 58,
                          decoration: BoxDecoration(
                            color: Theme.of(context)
                                .colorScheme
                                .primary
                                .withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            Icons.medication_outlined,
                            color: Theme.of(context).colorScheme.primary,
                            size: 32,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                m.displayName,
                                style:
                                    Theme.of(context).textTheme.headlineSmall,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                m.categoryName,
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    _InfoRow(label: 'Dosage form', value: m.dosageForm),
                    _InfoRow(label: 'Strength', value: m.strength),
                    _InfoRow(label: 'Manufacturer', value: m.manufacturer),
                    _InfoRow(label: 'Price', value: formatMoney(m.price)),
                    _InfoRow(
                      label: 'Stock',
                      value: m.isInStock
                          ? '${m.stockQuantity} available'
                          : 'Out of stock',
                    ),
                    _InfoRow(
                      label: 'Prescription',
                      value:
                          m.requiresPrescription ? 'Required' : 'Not required',
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Description',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      m.descriptionEn.isEmpty
                          ? 'No description available.'
                          : m.descriptionEn,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),
            FilledButton.icon(
              onPressed: !m.isInStock
                  ? null
                  : () {
                      ref.read(pharmacyCartProvider.notifier).add(m);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                            content: Text('Added to pharmacy cart.')),
                      );
                    },
              icon: const Icon(Icons.add_shopping_cart),
              label: const Text('Add to cart'),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: () => context.push('/pharmacy/cart'),
              icon: const Icon(Icons.shopping_cart_checkout),
              label: const Text('Go to cart'),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          SizedBox(
            width: 124,
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
          Expanded(
            child: Text(
              value.isEmpty ? '-' : value,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}
