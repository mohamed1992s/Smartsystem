import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/widgets/async_view.dart';
import '../../domain/models/medicine_model.dart';
import 'pharmacy_providers.dart';
import 'pharmacy_widgets.dart';

class PharmacyHomeScreen extends ConsumerStatefulWidget {
  const PharmacyHomeScreen({super.key});

  @override
  ConsumerState<PharmacyHomeScreen> createState() => _PharmacyHomeScreenState();
}

class _PharmacyHomeScreenState extends ConsumerState<PharmacyHomeScreen> {
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _openSearch() {
    final query = Uri.encodeComponent(_searchCtrl.text.trim());
    context.push('/pharmacy/medicines${query.isEmpty ? '' : '?query=$query'}');
  }

  @override
  Widget build(BuildContext context) {
    final categories = ref.watch(medicineCategoriesProvider);
    final medicines = ref.watch(medicinesProvider);
    final cartCount = ref.watch(pharmacyCartProvider).length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pharmacy'),
        actions: [
          TextButton.icon(
            onPressed: () => context.push('/pharmacy/orders'),
            icon: const Icon(Icons.receipt_long_outlined),
            label: const Text('My Orders'),
          ),
          Stack(
            clipBehavior: Clip.none,
            children: [
              IconButton(
                tooltip: 'Cart',
                onPressed: () => context.push('/pharmacy/cart'),
                icon: const Icon(Icons.shopping_cart_outlined),
              ),
              if (cartCount > 0)
                Positioned(
                  right: 8,
                  top: 8,
                  child: Container(
                    width: 16,
                    height: 16,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      color: Color(0xFFD92D20),
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      cartCount > 9 ? '9+' : '$cartCount',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(medicineCategoriesProvider);
          ref.invalidate(medicinesProvider);
        },
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            TextField(
              controller: _searchCtrl,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => _openSearch(),
              decoration: InputDecoration(
                hintText: 'Search medicines',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  tooltip: 'Search',
                  onPressed: _openSearch,
                  icon: const Icon(Icons.arrow_forward),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Categories',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                TextButton(
                  onPressed: () => context.push('/pharmacy/medicines'),
                  child: const Text('View all'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            categories.when(
              loading: () => const SizedBox(
                height: 44,
                child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
              ),
              error: (e, _) => Text(
                e.toString(),
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
              data: (items) => SizedBox(
                height: 44,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: items.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final category = items[index];
                    return ActionChip(
                      avatar: const Icon(Icons.category_outlined, size: 18),
                      label: Text(category.displayName),
                      onPressed: () => context.push(
                        '/pharmacy/medicines?categoryId=${category.id}',
                      ),
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 22),
            Text(
              'Available medicines',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 10),
            AsyncView<List<Medicine>>(
              value: medicines,
              onRetry: () => ref.invalidate(medicinesProvider),
              data: (items) {
                final available =
                    items.where((m) => m.isInStock).take(6).toList();
                if (available.isEmpty) {
                  return const SizedBox(
                    height: 220,
                    child: PharmacyEmptyState(
                      icon: Icons.medication_outlined,
                      title: 'No medicines yet',
                      message: 'Available medicines will appear here.',
                    ),
                  );
                }
                return Column(
                  children: [
                    for (final medicine in available) ...[
                      MedicineCard(
                        medicine: medicine,
                        onTap: () => context.push(
                          '/pharmacy/medicines/${medicine.id}',
                        ),
                      ),
                      const SizedBox(height: 10),
                    ],
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
