import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/error/api_exception.dart';
import '../../core/providers.dart';
import '../../core/widgets/async_view.dart';
import '../../domain/models/medicine_category_model.dart';
import '../../domain/models/medicine_model.dart';
import 'pharmacy_providers.dart';
import 'pharmacy_widgets.dart';

class ManageMedicinesScreen extends ConsumerWidget {
  const ManageMedicinesScreen({super.key});

  void _refresh(WidgetRef ref) {
    ref.invalidate(medicinesProvider);
    ref.invalidate(medicineCategoriesProvider);
    ref.invalidate(lowStockMedicinesProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final medicines = ref.watch(medicinesProvider);
    final categories = ref.watch(medicineCategoriesProvider);
    final categoryList = categories.maybeWhen(
      data: (items) => items,
      orElse: () => const <MedicineCategory>[],
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Medicines'),
        actions: [
          IconButton(
            tooltip: 'Add category',
            onPressed: () => _addCategory(context, ref),
            icon: const Icon(Icons.create_new_folder_outlined),
          ),
          const SizedBox(width: 8),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Add medicine',
        onPressed: () => _editMedicine(context, ref, categoryList),
        child: const Icon(Icons.add),
      ),
      body: AsyncView<List<Medicine>>(
        value: medicines,
        onRetry: () => ref.invalidate(medicinesProvider),
        data: (items) {
          if (items.isEmpty) {
            return const PharmacyEmptyState(
              icon: Icons.medication_outlined,
              title: 'No medicines',
              message: 'Add categories first, then add medicines.',
            );
          }
          return RefreshIndicator(
            onRefresh: () async => _refresh(ref),
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 96),
              itemCount: items.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final medicine = items[index];
                return MedicineCard(
                  medicine: medicine,
                  trailing: PopupMenuButton<_MedicineAction>(
                    tooltip: 'Actions',
                    onSelected: (action) {
                      switch (action) {
                        case _MedicineAction.edit:
                          _editMedicine(context, ref, categoryList, medicine);
                        case _MedicineAction.stock:
                          _updateStock(context, ref, medicine);
                        case _MedicineAction.deactivate:
                          _deactivate(context, ref, medicine);
                      }
                    },
                    itemBuilder: (_) => const [
                      PopupMenuItem(
                        value: _MedicineAction.edit,
                        child: Text('Edit'),
                      ),
                      PopupMenuItem(
                        value: _MedicineAction.stock,
                        child: Text('Update stock'),
                      ),
                      PopupMenuItem(
                        value: _MedicineAction.deactivate,
                        child: Text('Deactivate'),
                      ),
                    ],
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }

  Future<void> _addCategory(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    final name = await showDialog<String>(
      context: context,
      builder: (_) => const _CategoryDialog(),
    );
    if (name == null || name.trim().isEmpty) return;

    try {
      await ref.read(pharmacyApiServiceProvider).createMedicineCategory(
            nameEn: name.trim(),
          );
      _refresh(ref);
    } on ApiException catch (e) {
      _show(messenger, e.message);
    } catch (e) {
      _show(messenger, e.toString());
    }
  }

  Future<void> _editMedicine(
    BuildContext context,
    WidgetRef ref,
    List<MedicineCategory> categories, [
    Medicine? medicine,
  ]) async {
    final messenger = ScaffoldMessenger.of(context);
    if (categories.isEmpty) {
      _show(messenger, 'Please add a medicine category first.');
      return;
    }

    final result = await showDialog<Medicine>(
      context: context,
      builder: (_) => _MedicineEditorDialog(
        categories: categories,
        medicine: medicine,
      ),
    );
    if (result == null) return;

    try {
      if (medicine == null) {
        await ref.read(pharmacyApiServiceProvider).createMedicine(result);
      } else {
        await ref.read(pharmacyApiServiceProvider).updateMedicine(result);
      }
      _refresh(ref);
    } on ApiException catch (e) {
      _show(messenger, e.message);
    } catch (e) {
      _show(messenger, e.toString());
    }
  }

  Future<void> _updateStock(
    BuildContext context,
    WidgetRef ref,
    Medicine medicine,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final stock = await showDialog<int>(
      context: context,
      builder: (_) => _StockDialog(initialStock: medicine.stockQuantity),
    );
    if (stock == null) return;

    try {
      await ref.read(pharmacyApiServiceProvider).updateMedicineStock(
            medicine.id,
            stock,
          );
      _refresh(ref);
    } on ApiException catch (e) {
      _show(messenger, e.message);
    } catch (e) {
      _show(messenger, e.toString());
    }
  }

  Future<void> _deactivate(
    BuildContext context,
    WidgetRef ref,
    Medicine medicine,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Deactivate medicine'),
        content: Text('Deactivate ${medicine.displayName}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Deactivate'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    try {
      await ref
          .read(pharmacyApiServiceProvider)
          .deactivateMedicine(medicine.id);
      _refresh(ref);
    } on ApiException catch (e) {
      _show(messenger, e.message);
    } catch (e) {
      _show(messenger, e.toString());
    }
  }

  void _show(ScaffoldMessengerState messenger, String message) {
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }
}

enum _MedicineAction { edit, stock, deactivate }

class _CategoryDialog extends StatefulWidget {
  const _CategoryDialog();

  @override
  State<_CategoryDialog> createState() => _CategoryDialogState();
}

class _CategoryDialogState extends State<_CategoryDialog> {
  final _ctrl = TextEditingController();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add Category'),
      content: TextField(
        controller: _ctrl,
        autofocus: true,
        decoration: const InputDecoration(labelText: 'English name'),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, _ctrl.text),
          child: const Text('Save'),
        ),
      ],
    );
  }
}

class _StockDialog extends StatefulWidget {
  const _StockDialog({required this.initialStock});

  final int initialStock;

  @override
  State<_StockDialog> createState() => _StockDialogState();
}

class _StockDialogState extends State<_StockDialog> {
  late final TextEditingController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController(text: '${widget.initialStock}');
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Update Stock'),
      content: TextField(
        controller: _ctrl,
        autofocus: true,
        keyboardType: TextInputType.number,
        decoration: const InputDecoration(labelText: 'New stock quantity'),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            final value = int.tryParse(_ctrl.text.trim());
            if (value == null || value < 0) return;
            Navigator.pop(context, value);
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}

class _MedicineEditorDialog extends StatefulWidget {
  const _MedicineEditorDialog({
    required this.categories,
    this.medicine,
  });

  final List<MedicineCategory> categories;
  final Medicine? medicine;

  @override
  State<_MedicineEditorDialog> createState() => _MedicineEditorDialogState();
}

class _MedicineEditorDialogState extends State<_MedicineEditorDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameEn;
  late final TextEditingController _nameAr;
  late final TextEditingController _descriptionEn;
  late final TextEditingController _descriptionAr;
  late final TextEditingController _dosageForm;
  late final TextEditingController _strength;
  late final TextEditingController _manufacturer;
  late final TextEditingController _price;
  late final TextEditingController _stock;
  late int _categoryId;
  late bool _requiresPrescription;

  @override
  void initState() {
    super.initState();
    final medicine = widget.medicine;
    _nameEn = TextEditingController(text: medicine?.nameEn ?? '');
    _nameAr = TextEditingController(text: medicine?.nameAr ?? '');
    _descriptionEn = TextEditingController(text: medicine?.descriptionEn ?? '');
    _descriptionAr = TextEditingController(text: medicine?.descriptionAr ?? '');
    _dosageForm = TextEditingController(text: medicine?.dosageForm ?? '');
    _strength = TextEditingController(text: medicine?.strength ?? '');
    _manufacturer = TextEditingController(text: medicine?.manufacturer ?? '');
    _price =
        TextEditingController(text: medicine?.price.toStringAsFixed(2) ?? '');
    _stock =
        TextEditingController(text: medicine?.stockQuantity.toString() ?? '0');
    _categoryId = medicine?.categoryId ?? widget.categories.first.id;
    _requiresPrescription = medicine?.requiresPrescription ?? false;
  }

  @override
  void dispose() {
    _nameEn.dispose();
    _nameAr.dispose();
    _descriptionEn.dispose();
    _descriptionAr.dispose();
    _dosageForm.dispose();
    _strength.dispose();
    _manufacturer.dispose();
    _price.dispose();
    _stock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.medicine == null ? 'Add Medicine' : 'Edit Medicine'),
      content: SizedBox(
        width: 520,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: _nameEn,
                  decoration: const InputDecoration(labelText: 'Name EN'),
                  validator: _required,
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _nameAr,
                  decoration: const InputDecoration(labelText: 'Name AR'),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<int>(
                  initialValue: _categoryId,
                  decoration: const InputDecoration(labelText: 'Category'),
                  items: [
                    for (final category in widget.categories)
                      DropdownMenuItem(
                        value: category.id,
                        child: Text(category.displayName),
                      ),
                  ],
                  onChanged: (value) {
                    if (value != null) setState(() => _categoryId = value);
                  },
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _dosageForm,
                  decoration: const InputDecoration(labelText: 'Dosage form'),
                  validator: _required,
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _strength,
                  decoration: const InputDecoration(labelText: 'Strength'),
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _manufacturer,
                  decoration: const InputDecoration(labelText: 'Manufacturer'),
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _price,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(labelText: 'Price'),
                  validator: _numberRequired,
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _stock,
                  keyboardType: TextInputType.number,
                  decoration:
                      const InputDecoration(labelText: 'Stock quantity'),
                  validator: _intRequired,
                ),
                const SizedBox(height: 10),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Requires prescription'),
                  value: _requiresPrescription,
                  onChanged: (value) =>
                      setState(() => _requiresPrescription = value),
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _descriptionEn,
                  minLines: 2,
                  maxLines: 4,
                  decoration:
                      const InputDecoration(labelText: 'Description EN'),
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _descriptionAr,
                  minLines: 2,
                  maxLines: 4,
                  decoration:
                      const InputDecoration(labelText: 'Description AR'),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _save,
          child: const Text('Save'),
        ),
      ],
    );
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(
      context,
      Medicine(
        id: widget.medicine?.id ?? 0,
        nameEn: _nameEn.text.trim(),
        nameAr: _nameAr.text.trim(),
        descriptionEn: _descriptionEn.text.trim(),
        descriptionAr: _descriptionAr.text.trim(),
        categoryId: _categoryId,
        categoryNameEn: '',
        categoryNameAr: '',
        dosageForm: _dosageForm.text.trim(),
        strength: _strength.text.trim(),
        manufacturer: _manufacturer.text.trim(),
        price: double.parse(_price.text.trim()),
        stockQuantity: int.parse(_stock.text.trim()),
        requiresPrescription: _requiresPrescription,
        isActive: true,
      ),
    );
  }

  String? _required(String? value) {
    return value == null || value.trim().isEmpty ? 'Required' : null;
  }

  String? _numberRequired(String? value) {
    final parsed = double.tryParse(value?.trim() ?? '');
    return parsed == null || parsed < 0 ? 'Enter a valid number' : null;
  }

  String? _intRequired(String? value) {
    final parsed = int.tryParse(value?.trim() ?? '');
    return parsed == null || parsed < 0 ? 'Enter a valid quantity' : null;
  }
}
