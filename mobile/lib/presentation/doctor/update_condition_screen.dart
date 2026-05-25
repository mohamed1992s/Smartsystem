import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/error/api_exception.dart';
import '../../core/providers.dart';
import '../../domain/enums/enums.dart';
import 'doctor_providers.dart';

class UpdateConditionScreen extends ConsumerStatefulWidget {
  const UpdateConditionScreen({super.key, required this.patientId});
  final int patientId;

  @override
  ConsumerState<UpdateConditionScreen> createState() =>
      _UpdateConditionScreenState();
}

class _UpdateConditionScreenState extends ConsumerState<UpdateConditionScreen> {
  ConditionLevel _level = ConditionLevel.stable;
  final _notes = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _notes.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _busy = true);
    try {
      await ref.read(doctorServiceProvider).setCondition(
            patientId: widget.patientId,
            level: _level,
            notes: _notes.text.trim().isEmpty ? null : _notes.text.trim(),
          );
      ref.invalidate(doctorPatientProvider(widget.patientId));
      ref.invalidate(doctorPatientsProvider);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Condition updated.')),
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
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Update condition')),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
            final minHeight =
                (constraints.maxHeight - 32).clamp(0.0, double.infinity);

            return SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + bottomInset),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: minHeight.toDouble()),
                child: IntrinsicHeight(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      RadioGroup<ConditionLevel>(
                        groupValue: _level,
                        onChanged: (v) => setState(
                          () => _level = v ?? ConditionLevel.stable,
                        ),
                        child: Column(
                          children: [
                            for (final lvl in ConditionLevel.values)
                              RadioListTile<ConditionLevel>(
                                value: lvl,
                                title: Text(lvl.label),
                                secondary: Icon(
                                  switch (lvl) {
                                    ConditionLevel.stable => Icons.check_circle,
                                    ConditionLevel.medium =>
                                      Icons.warning_amber,
                                    ConditionLevel.critical => Icons.emergency,
                                  },
                                  color: switch (lvl) {
                                    ConditionLevel.stable => Colors.green,
                                    ConditionLevel.medium => Colors.orange,
                                    ConditionLevel.critical => scheme.error,
                                  },
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _notes,
                        maxLines: 3,
                        decoration: const InputDecoration(
                          labelText: 'Notes (optional)',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const Spacer(),
                      FilledButton(
                        onPressed: _busy ? null : _submit,
                        child: _busy
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Text('Save'),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
