import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/error/api_exception.dart';
import '../../core/providers.dart';
import '../../core/widgets/async_view.dart';
import '../../domain/models/blood_inventory_model.dart';
import 'blood_bank_providers.dart';
import 'blood_bank_widgets.dart';

class BloodInventoryManagementScreen extends ConsumerWidget {
  const BloodInventoryManagementScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final inventory = ref.watch(bloodInventoryProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Blood Inventory')),
      body: AsyncView<List<BloodInventory>>(
        value: inventory,
        onRetry: () => ref.invalidate(bloodInventoryProvider),
        data: (items) => RefreshIndicator(
          onRefresh: () async => ref.invalidate(bloodInventoryProvider),
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (_, index) {
              final item = items[index];
              return Card(
                child: ListTile(
                  leading: BloodTypeBadge(bloodType: item.bloodType),
                  title: Text('${item.availableUnits} available'),
                  subtitle: Text(
                    'Reserved ${item.reservedUnits} • Minimum ${item.minimumRequiredUnits}',
                  ),
                  trailing: item.isLowStock ? const LowStockChip() : null,
                  onTap: () => _adjust(context, ref, item),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Future<void> _adjust(
    BuildContext context,
    WidgetRef ref,
    BloodInventory item,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final result = await showDialog<_Adjustment>(
      context: context,
      builder: (_) => _AdjustInventoryDialog(bloodType: item.bloodType),
    );
    if (result == null) return;

    try {
      await ref.read(bloodBankServiceProvider).adjustBloodInventory(
            AdjustBloodInventoryRequest(
              bloodType: item.bloodType,
              unitsChange: result.unitsChange,
              reason: result.reason,
            ),
          );
      ref.invalidate(bloodInventoryProvider);
      ref.invalidate(lowStockBloodTypesProvider);
      messenger
          .showSnackBar(const SnackBar(content: Text('Inventory updated.')));
    } on ApiException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }
}

class _Adjustment {
  _Adjustment({required this.unitsChange, this.reason});
  final int unitsChange;
  final String? reason;
}

class _AdjustInventoryDialog extends StatefulWidget {
  const _AdjustInventoryDialog({required this.bloodType});

  final String bloodType;

  @override
  State<_AdjustInventoryDialog> createState() => _AdjustInventoryDialogState();
}

class _AdjustInventoryDialogState extends State<_AdjustInventoryDialog> {
  final _units = TextEditingController();
  final _reason = TextEditingController();

  @override
  void dispose() {
    _units.dispose();
    _reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Adjust ${widget.bloodType}'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _units,
            autofocus: true,
            keyboardType: const TextInputType.numberWithOptions(signed: true),
            decoration: const InputDecoration(
              labelText: 'Units change',
              hintText: 'Use negative values to reduce stock',
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _reason,
            decoration: const InputDecoration(labelText: 'Reason'),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            final units = int.tryParse(_units.text.trim());
            if (units == null || units == 0) return;
            Navigator.pop(
              context,
              _Adjustment(unitsChange: units, reason: _reason.text.trim()),
            );
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}
