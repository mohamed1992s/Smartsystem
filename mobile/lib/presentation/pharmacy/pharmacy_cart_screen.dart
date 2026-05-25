import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/error/api_exception.dart';
import '../../core/providers.dart';
import '../../domain/models/pharmacy_order_model.dart';
import '../auth/auth_controller.dart';
import 'pharmacy_providers.dart';
import 'pharmacy_widgets.dart';

class PharmacyCartScreen extends ConsumerStatefulWidget {
  const PharmacyCartScreen({super.key});

  @override
  ConsumerState<PharmacyCartScreen> createState() => _PharmacyCartScreenState();
}

class _PharmacyCartScreenState extends ConsumerState<PharmacyCartScreen> {
  final _notesCtrl = TextEditingController();
  bool _submitting = false;

  @override
  void dispose() {
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final session = ref.read(authControllerProvider).value;
    final patientId = session?.linkedPatientId;
    final cart = ref.read(pharmacyCartProvider);
    if (patientId == null) {
      _showError('Patient profile is not linked to this account.');
      return;
    }
    if (cart.isEmpty) return;

    setState(() => _submitting = true);
    try {
      final orderId =
          await ref.read(pharmacyApiServiceProvider).createPharmacyOrder(
                CreatePharmacyOrderRequest(
                  patientId: patientId,
                  notes: _notesCtrl.text.trim(),
                  items: [
                    for (final item in cart)
                      CreatePharmacyOrderItemRequest(
                        medicineId: item.medicine.id,
                        quantity: item.quantity,
                      ),
                  ],
                ),
              );
      ref.read(pharmacyCartProvider.notifier).clear();
      ref.invalidate(patientPharmacyOrdersProvider);
      if (mounted) context.go('/pharmacy/orders/$orderId');
    } on ApiException catch (e) {
      _showError(e.message);
    } catch (e) {
      _showError(e.toString());
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final cart = ref.watch(pharmacyCartProvider);
    final total = ref.watch(pharmacyCartTotalProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Pharmacy Cart')),
      body: cart.isEmpty
          ? const PharmacyEmptyState(
              icon: Icons.shopping_cart_outlined,
              title: 'Cart is empty',
              message:
                  'Add medicines from the pharmacy list to submit an order.',
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
              children: [
                for (final item in cart) ...[
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.medicine.displayName,
                                  style:
                                      Theme.of(context).textTheme.titleMedium,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${formatMoney(item.medicine.price)} each',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                                if (item.medicine.requiresPrescription) ...[
                                  const SizedBox(height: 6),
                                  Text(
                                    'Prescription required',
                                    style: TextStyle(
                                      color:
                                          Theme.of(context).colorScheme.primary,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          IconButton(
                            tooltip: 'Decrease',
                            onPressed: () => ref
                                .read(pharmacyCartProvider.notifier)
                                .decrement(item.medicine.id),
                            icon: const Icon(Icons.remove_circle_outline),
                          ),
                          Text(
                            '${item.quantity}',
                            style: const TextStyle(fontWeight: FontWeight.w800),
                          ),
                          IconButton(
                            tooltip: 'Increase',
                            onPressed: () => ref
                                .read(pharmacyCartProvider.notifier)
                                .increment(item.medicine.id),
                            icon: const Icon(Icons.add_circle_outline),
                          ),
                          IconButton(
                            tooltip: 'Remove',
                            onPressed: () => ref
                                .read(pharmacyCartProvider.notifier)
                                .remove(item.medicine.id),
                            icon: const Icon(Icons.delete_outline),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
                const SizedBox(height: 8),
                TextField(
                  controller: _notesCtrl,
                  minLines: 2,
                  maxLines: 4,
                  decoration: const InputDecoration(
                    labelText: 'Notes',
                    prefixIcon: Icon(Icons.notes_outlined),
                  ),
                ),
              ],
            ),
      bottomNavigationBar: cart.isEmpty
          ? null
          : SafeArea(
              child: Container(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  border: Border(top: BorderSide(color: Color(0xFFEDEFF3))),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Total'),
                          Text(
                            formatMoney(total),
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ],
                      ),
                    ),
                    SizedBox(
                      width: 148,
                      child: FilledButton.icon(
                        onPressed: _submitting ? null : _submit,
                        icon: _submitting
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(Icons.send_outlined),
                        label: const Text('Submit'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
