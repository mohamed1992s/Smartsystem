import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/widgets/async_view.dart';
import '../../domain/models/medicine_model.dart';
import 'pharmacy_providers.dart';
import 'pharmacy_widgets.dart';

class LowStockScreen extends ConsumerWidget {
  const LowStockScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final medicines = ref.watch(lowStockMedicinesProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Low Stock')),
      body: AsyncView<List<Medicine>>(
        value: medicines,
        onRetry: () => ref.invalidate(lowStockMedicinesProvider),
        data: (items) {
          if (items.isEmpty) {
            return const PharmacyEmptyState(
              icon: Icons.inventory_2_outlined,
              title: 'Stock looks healthy',
              message:
                  'Medicines with stock quantity of 10 or less appear here.',
            );
          }
          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(lowStockMedicinesProvider),
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              itemCount: items.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                return MedicineCard(medicine: items[index]);
              },
            ),
          );
        },
      ),
    );
  }
}
