import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/error/api_exception.dart';
import '../../core/providers.dart';
import '../../core/widgets/async_view.dart';
import '../../domain/models/blood_donation_model.dart';
import '../../domain/models/blood_inventory_model.dart';
import 'blood_bank_providers.dart';
import 'blood_bank_widgets.dart';

class BloodDonationsScreen extends ConsumerWidget {
  const BloodDonationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final donations = ref.watch(bloodDonationsProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Blood Donations')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _addDonation(context, ref),
        icon: const Icon(Icons.add),
        label: const Text('Donation'),
      ),
      body: AsyncView<List<BloodDonation>>(
        value: donations,
        onRetry: () => ref.invalidate(bloodDonationsProvider),
        data: (items) {
          if (items.isEmpty) {
            return const BloodEmptyState(
              icon: Icons.volunteer_activism_outlined,
              title: 'No donations',
              message: 'Donation history will appear here.',
            );
          }
          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(bloodDonationsProvider),
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 96),
              itemCount: items.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (_, index) => _DonationCard(item: items[index]),
            ),
          );
        },
      ),
    );
  }

  Future<void> _addDonation(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    final donation = await showDialog<CreateBloodDonationRequest>(
      context: context,
      builder: (_) => const _DonationDialog(),
    );
    if (donation == null) return;

    try {
      await ref.read(bloodBankServiceProvider).createBloodDonation(donation);
      ref.invalidate(bloodDonationsProvider);
      ref.invalidate(bloodInventoryProvider);
      ref.invalidate(lowStockBloodTypesProvider);
      messenger.showSnackBar(const SnackBar(content: Text('Donation added.')));
    } on ApiException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }
}

class _DonationCard extends StatelessWidget {
  const _DonationCard({required this.item});

  final BloodDonation item;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: ListTile(
        leading: BloodTypeBadge(bloodType: item.donorBloodType),
        title: Text(item.donorName),
        subtitle: Text(
          '${item.unitsDonated} unit${item.unitsDonated == 1 ? '' : 's'} • ${DateFormat.yMMMd().format(item.donationDate.toLocal())}',
        ),
        trailing: Icon(Icons.volunteer_activism_outlined, color: scheme.error),
      ),
    );
  }
}

class _DonationDialog extends StatefulWidget {
  const _DonationDialog();

  @override
  State<_DonationDialog> createState() => _DonationDialogState();
}

class _DonationDialogState extends State<_DonationDialog> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _units = TextEditingController(text: '1');
  final _notes = TextEditingController();
  String _bloodType = standardBloodTypes.first;
  DateTime _donationDate = DateTime.now();

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _units.dispose();
    _notes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add Donation'),
      content: SizedBox(
        width: 480,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: _name,
                  decoration: const InputDecoration(labelText: 'Donor name'),
                  validator: _required,
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _phone,
                  decoration: const InputDecoration(labelText: 'Phone'),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  initialValue: _bloodType,
                  decoration: const InputDecoration(labelText: 'Blood type'),
                  items: [
                    for (final type in standardBloodTypes)
                      DropdownMenuItem(value: type, child: Text(type)),
                  ],
                  onChanged: (value) {
                    if (value != null) setState(() => _bloodType = value);
                  },
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _units,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Units donated'),
                  validator: _positiveInt,
                ),
                const SizedBox(height: 10),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Donation date'),
                  subtitle: Text(DateFormat.yMMMd().format(_donationDate)),
                  trailing: const Icon(Icons.calendar_today_outlined),
                  onTap: _pickDate,
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _notes,
                  minLines: 2,
                  maxLines: 4,
                  decoration: const InputDecoration(labelText: 'Notes'),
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

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      firstDate: DateTime.now().subtract(const Duration(days: 3650)),
      lastDate: DateTime.now().add(const Duration(days: 1)),
      initialDate: _donationDate,
    );
    if (picked != null) setState(() => _donationDate = picked);
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(
      context,
      CreateBloodDonationRequest(
        donorName: _name.text.trim(),
        donorPhone: _phone.text.trim(),
        donorBloodType: _bloodType,
        unitsDonated: int.parse(_units.text.trim()),
        donationDate: _donationDate,
        notes: _notes.text.trim(),
      ),
    );
  }

  String? _required(String? value) =>
      value == null || value.trim().isEmpty ? 'Required' : null;

  String? _positiveInt(String? value) {
    final parsed = int.tryParse(value?.trim() ?? '');
    return parsed == null || parsed <= 0 ? 'Enter a valid number' : null;
  }
}
