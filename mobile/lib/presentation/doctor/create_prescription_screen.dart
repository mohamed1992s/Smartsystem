import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/error/api_exception.dart';
import '../../core/providers.dart';
import '../../domain/models/prescription_models.dart';
import 'doctor_providers.dart';

class CreatePrescriptionScreen extends ConsumerStatefulWidget {
  const CreatePrescriptionScreen({super.key, required this.patientId});
  final int patientId;

  @override
  ConsumerState<CreatePrescriptionScreen> createState() =>
      _CreatePrescriptionScreenState();
}

class _MedDraft {
  _MedDraft();
  final name = TextEditingController();
  final dosage = TextEditingController();
  final notes = TextEditingController();
  int timesPerDay = 1;
  DateTime startDate = DateTime.now();
  DateTime endDate = DateTime.now().add(const Duration(days: 7));

  void dispose() {
    name.dispose();
    dosage.dispose();
    notes.dispose();
  }
}

class _CreatePrescriptionScreenState
    extends ConsumerState<CreatePrescriptionScreen> {
  final _notes = TextEditingController();
  final List<_MedDraft> _meds = [_MedDraft()];
  bool _busy = false;

  @override
  void dispose() {
    _notes.dispose();
    for (final m in _meds) {
      m.dispose();
    }
    super.dispose();
  }

  Future<DateTime?> _pickDate(DateTime initial) {
    return showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime.now().subtract(const Duration(days: 1)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
  }

  Future<void> _submit() async {
    for (final m in _meds) {
      if (m.name.text.trim().isEmpty || m.dosage.text.trim().isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Each medication needs a name and dosage.'),
          ),
        );
        return;
      }
    }
    setState(() => _busy = true);
    try {
      final req = CreatePrescriptionRequest(
        patientId: widget.patientId,
        notes: _notes.text.trim(),
        medications: _meds
            .map(
              (m) => MedicationItemRequest(
                medicineName: m.name.text.trim(),
                dosageAmount: m.dosage.text.trim(),
                timesPerDay: m.timesPerDay,
                startDate: DateTime(
                    m.startDate.year, m.startDate.month, m.startDate.day, 8),
                endDate: DateTime(
                    m.endDate.year, m.endDate.month, m.endDate.day, 22),
                notes: m.notes.text.trim(),
              ),
            )
            .toList(),
      );
      await ref.read(doctorServiceProvider).createPrescription(req);
      ref.invalidate(doctorPatientPrescriptionsProvider(widget.patientId));
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Prescription created.')),
      );
      context.pop();
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.message)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final fmt = DateFormat('MMM d');
    return Scaffold(
      appBar: AppBar(title: const Text('New prescription')),
      body: SafeArea(
        child: ListView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: EdgeInsets.fromLTRB(
            16,
            16,
            16,
            16 + MediaQuery.viewInsetsOf(context).bottom,
          ),
          children: [
            TextField(
              controller: _notes,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Prescription notes',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            Text('Medications', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            for (var i = 0; i < _meds.length; i++) ...[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Medication ${i + 1}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.titleSmall,
                            ),
                          ),
                          if (_meds.length > 1)
                            IconButton(
                              icon: const Icon(Icons.delete_outline),
                              onPressed: () => setState(() {
                                _meds[i].dispose();
                                _meds.removeAt(i);
                              }),
                            ),
                        ],
                      ),
                      TextField(
                        controller: _meds[i].name,
                        decoration:
                            const InputDecoration(labelText: 'Medicine name'),
                      ),
                      TextField(
                        controller: _meds[i].dosage,
                        decoration: const InputDecoration(
                            labelText: 'Dosage (e.g. 500mg)'),
                      ),
                      Row(
                        children: [
                          const Flexible(child: Text('Times per day:')),
                          const SizedBox(width: 12),
                          DropdownButton<int>(
                            value: _meds[i].timesPerDay,
                            items: List.generate(
                              6,
                              (v) => DropdownMenuItem(
                                  value: v + 1, child: Text('${v + 1}')),
                            ),
                            onChanged: (v) =>
                                setState(() => _meds[i].timesPerDay = v ?? 1),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              icon: const Icon(Icons.event),
                              label: Text(
                                'Start ${fmt.format(_meds[i].startDate)}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              onPressed: () async {
                                final d = await _pickDate(_meds[i].startDate);
                                if (d != null) {
                                  setState(() => _meds[i].startDate = d);
                                }
                              },
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: OutlinedButton.icon(
                              icon: const Icon(Icons.event_available),
                              label: Text(
                                'End ${fmt.format(_meds[i].endDate)}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              onPressed: () async {
                                final d = await _pickDate(_meds[i].endDate);
                                if (d != null) {
                                  setState(() => _meds[i].endDate = d);
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                      TextField(
                        controller: _meds[i].notes,
                        decoration: const InputDecoration(
                            labelText: 'Notes (optional)'),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
            ],
            OutlinedButton.icon(
              icon: const Icon(Icons.add),
              label: const Text('Add medication'),
              onPressed: () => setState(() => _meds.add(_MedDraft())),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _busy ? null : _submit,
              child: _busy
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2))
                  : const Text('Save prescription'),
            ),
          ],
        ),
      ),
    );
  }
}
