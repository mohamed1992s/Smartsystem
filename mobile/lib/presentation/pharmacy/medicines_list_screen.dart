import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/widgets/async_view.dart';
import '../../domain/models/medicine_model.dart';
import 'pharmacy_providers.dart';
import 'pharmacy_widgets.dart';

class MedicinesListScreen extends ConsumerStatefulWidget {
  const MedicinesListScreen({
    super.key,
    this.initialCategoryId,
    this.initialQuery = '',
  });

  final int? initialCategoryId;
  final String initialQuery;

  @override
  ConsumerState<MedicinesListScreen> createState() =>
      _MedicinesListScreenState();
}

class _MedicinesListScreenState extends ConsumerState<MedicinesListScreen> {
  late final TextEditingController _searchCtrl;
  late int? _categoryId = widget.initialCategoryId;
  late String _query = widget.initialQuery;

  @override
  void initState() {
    super.initState();
    _searchCtrl = TextEditingController(text: widget.initialQuery);
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final categories = ref.watch(medicineCategoriesProvider);
    final medicines = ref.watch(medicineSearchProvider(_query));
    final cartCount = ref.watch(pharmacyCartProvider).length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Medicines'),
        actions: [
          IconButton(
            tooltip: 'Cart',
            onPressed: () => context.push('/pharmacy/cart'),
            icon: Badge.count(
              count: cartCount,
              isLabelVisible: cartCount > 0,
              child: const Icon(Icons.shopping_cart_outlined),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 10),
            child: TextField(
              controller: _searchCtrl,
              textInputAction: TextInputAction.search,
              onChanged: (value) => setState(() => _query = value.trim()),
              decoration: InputDecoration(
                hintText: 'Search by medicine name',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Clear',
                        onPressed: () {
                          _searchCtrl.clear();
                          setState(() => _query = '');
                        },
                        icon: const Icon(Icons.close),
                      ),
              ),
            ),
          ),
          SizedBox(
            height: 44,
            child: categories.maybeWhen(
              data: (items) => ListView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                scrollDirection: Axis.horizontal,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: const Text('All'),
                      selected: _categoryId == null,
                      onSelected: (_) => setState(() => _categoryId = null),
                    ),
                  ),
                  for (final category in items)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(category.displayName),
                        selected: _categoryId == category.id,
                        onSelected: (_) =>
                            setState(() => _categoryId = category.id),
                      ),
                    ),
                ],
              ),
              orElse: () => const SizedBox.shrink(),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: AsyncView<List<Medicine>>(
              value: medicines,
              onRetry: () => ref.invalidate(medicineSearchProvider(_query)),
              data: (items) {
                final filtered = _categoryId == null
                    ? items
                    : items.where((m) => m.categoryId == _categoryId).toList();
                if (filtered.isEmpty) {
                  return const PharmacyEmptyState(
                    icon: Icons.search_off,
                    title: 'No medicines found',
                    message: 'Try another search or category.',
                  );
                }
                return RefreshIndicator(
                  onRefresh: () async {
                    ref.invalidate(medicineSearchProvider(_query));
                    ref.invalidate(medicineCategoriesProvider);
                  },
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                    itemCount: filtered.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final medicine = filtered[index];
                      return MedicineCard(
                        medicine: medicine,
                        onTap: () => context.push(
                          '/pharmacy/medicines/${medicine.id}',
                        ),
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
}
