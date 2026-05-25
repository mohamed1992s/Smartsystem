import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/error/api_exception.dart';
import '../../core/providers.dart';
import '../../domain/enums/enums.dart';
import '../../domain/models/blood_inventory_model.dart';
import '../../domain/models/blood_request_model.dart';
import '../auth/auth_controller.dart';
import 'blood_bank_providers.dart';

class CreateBloodRequestScreen extends ConsumerStatefulWidget {
  const CreateBloodRequestScreen({super.key, this.initialBloodType});

  final String? initialBloodType;

  @override
  ConsumerState<CreateBloodRequestScreen> createState() =>
      _CreateBloodRequestScreenState();
}

class _CreateBloodRequestScreenState
    extends ConsumerState<CreateBloodRequestScreen> {
  final _formKey = GlobalKey<FormState>();
  final _patientId = TextEditingController();
  final _units = TextEditingController(text: '1');
  final _reason = TextEditingController();

  late String _bloodType = standardBloodTypes.contains(widget.initialBloodType)
      ? widget.initialBloodType!
      : standardBloodTypes.first;
  BloodRequestUrgency _urgency = BloodRequestUrgency.normal;
  bool _saving = false;

  @override
  void dispose() {
    _patientId.dispose();
    _units.dispose();
    _reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final role = ref.watch(authControllerProvider).value?.role;
    final needsPatientId = role == UserRole.doctor ||
        role == UserRole.serviceManagement ||
        role == UserRole.family;

    return Scaffold(
      appBar: AppBar(title: const Text('Request Blood')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          children: [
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
            const SizedBox(height: 12),
            TextFormField(
              controller: _units,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Units requested'),
              validator: _positiveInt,
            ),
            if (needsPatientId) ...[
              const SizedBox(height: 12),
              TextFormField(
                controller: _patientId,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Patient ID'),
                validator: _positiveInt,
              ),
            ],
            const SizedBox(height: 12),
            DropdownButtonFormField<BloodRequestUrgency>(
              initialValue: _urgency,
              decoration: const InputDecoration(labelText: 'Urgency'),
              items: [
                for (final urgency in BloodRequestUrgency.values)
                  DropdownMenuItem(value: urgency, child: Text(urgency.wire)),
              ],
              onChanged: (value) {
                if (value != null) setState(() => _urgency = value);
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _reason,
              minLines: 4,
              maxLines: 8,
              decoration: const InputDecoration(
                labelText: 'Reason',
                alignLabelWithHint: true,
              ),
              validator: _required,
            ),
            const SizedBox(height: 18),
            FilledButton.icon(
              onPressed: _saving ? null : () => _submit(needsPatientId),
              icon: _saving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.send_outlined),
              label: Text(_saving ? 'Submitting...' : 'Submit request'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _submit(bool needsPatientId) async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final messenger = ScaffoldMessenger.of(context);
    final request = CreateBloodRequestRequest(
      patientId: needsPatientId ? int.tryParse(_patientId.text.trim()) : null,
      requestedBloodType: _bloodType,
      unitsRequested: int.parse(_units.text.trim()),
      reason: _reason.text.trim(),
      urgency: _urgency,
    );

    try {
      await ref.read(bloodBankServiceProvider).createBloodRequest(request);
      ref.invalidate(myBloodRequestsProvider);
      if (!mounted) return;
      context.pop();
    } on ApiException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  String? _required(String? value) =>
      value == null || value.trim().isEmpty ? 'Required' : null;

  String? _positiveInt(String? value) {
    final parsed = int.tryParse(value?.trim() ?? '');
    return parsed == null || parsed <= 0 ? 'Enter a valid number' : null;
  }
}
