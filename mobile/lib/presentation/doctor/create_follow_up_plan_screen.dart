import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/error/api_exception.dart';
import '../../core/providers.dart';
import '../../domain/enums/enums.dart';
import '../../domain/models/follow_up_models.dart';
import 'doctor_providers.dart';
import 'follow_up_dashboard_screen.dart';
import 'follow_up_helpers.dart';

/// Doctor: create a new follow-up plan for a patient.
///
/// Inputs:
///   • patient (preselected when arriving with `?pid=`, otherwise picker)
///   • risk level (Stable / Moderate / Critical) – drives cadence on the server
///   • duration (7 / 14 / 30 / custom)
///   • optional notes
///   • optional extra yes/no questions
class CreateFollowUpPlanScreen extends ConsumerStatefulWidget {
  const CreateFollowUpPlanScreen({super.key, this.patientId});
  final int? patientId;

  @override
  ConsumerState<CreateFollowUpPlanScreen> createState() =>
      _CreateFollowUpPlanScreenState();
}

class _CreateFollowUpPlanScreenState
    extends ConsumerState<CreateFollowUpPlanScreen> {
  int? _patientId;
  RiskLevel _risk = RiskLevel.stable;
  int _duration = 7;
  final _customDuration = TextEditingController();
  final _notes = TextEditingController();
  final List<_QuestionDraft> _extras = [];
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _patientId = widget.patientId == 0 ? null : widget.patientId;
  }

  @override
  void dispose() {
    _customDuration.dispose();
    _notes.dispose();
    for (final q in _extras) {
      q.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    if (_patientId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please pick a patient first.')),
      );
      return;
    }

    final duration = _resolveDuration();
    if (duration == null || duration <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Duration must be a positive number of days.')),
      );
      return;
    }

    setState(() => _busy = true);
    try {
      final extras = _extras
          .where((q) =>
              q.code.text.trim().isNotEmpty && q.text.text.trim().isNotEmpty)
          .map((q) => (
                code: q.code.text.trim(),
                text: q.text.text.trim(),
                isRequired: q.required,
              ))
          .toList();

      await ref.read(followUpServiceProvider).createPlan(
            CreateFollowUpPlanRequest(
              patientId: _patientId!,
              riskLevel: _risk,
              durationDays: duration,
              notes: _notes.text.trim().isEmpty ? null : _notes.text.trim(),
              extraQuestions: extras,
            ),
          );

      ref.invalidate(doctorFollowUpDashboardProvider);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Follow-up plan created.')),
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

  int? _resolveDuration() {
    if (_duration > 0) return _duration;
    return int.tryParse(_customDuration.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final patientsAsync = ref.watch(doctorPatientsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('New follow-up plan')),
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
            Text('Patient',
                style: Theme.of(context)
                    .textTheme
                    .titleSmall
                    ?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            patientsAsync.when(
              loading: () => const LinearProgressIndicator(),
              error: (e, _) => Text('Could not load patients: $e',
                  style: TextStyle(color: scheme.error)),
              data: (list) {
                return DropdownButtonFormField<int>(
                  initialValue: _patientId,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    hintText: 'Select a patient',
                  ),
                  items: list
                      .map(
                        (p) => DropdownMenuItem<int>(
                          value: p.patientId,
                          child: Text(
                            p.fullName.isEmpty
                                ? 'Patient #${p.patientId}'
                                : p.fullName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (v) => setState(() => _patientId = v),
                );
              },
            ),
            const SizedBox(height: 20),
            Text('Risk level',
                style: Theme.of(context)
                    .textTheme
                    .titleSmall
                    ?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: RiskLevel.values.map((r) {
                final selected = r == _risk;
                final color = riskColor(r);
                return ChoiceChip(
                  selected: selected,
                  onSelected: (_) => setState(() => _risk = r),
                  label: Text(r.label),
                  labelStyle: TextStyle(
                    color: selected ? Colors.white : color,
                    fontWeight: FontWeight.w600,
                  ),
                  selectedColor: color,
                  backgroundColor: color.withValues(alpha: 0.1),
                  side: BorderSide(color: color.withValues(alpha: 0.6)),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),
            Text('Duration',
                style: Theme.of(context)
                    .textTheme
                    .titleSmall
                    ?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                for (final d in const [7, 14, 30])
                  ChoiceChip(
                    selected: _duration == d,
                    onSelected: (_) => setState(() => _duration = d),
                    label: Text('$d days'),
                  ),
                ChoiceChip(
                  selected: _duration == 0,
                  onSelected: (_) => setState(() => _duration = 0),
                  label: const Text('Custom'),
                ),
              ],
            ),
            if (_duration == 0) ...[
              const SizedBox(height: 8),
              TextField(
                controller: _customDuration,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Custom duration (days)',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
            const SizedBox(height: 20),
            TextField(
              controller: _notes,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Notes (optional)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: Text('Extra yes/no questions',
                      style: Theme.of(context)
                          .textTheme
                          .titleSmall
                          ?.copyWith(fontWeight: FontWeight.w700)),
                ),
                IconButton(
                  tooltip: 'Add question',
                  onPressed: () =>
                      setState(() => _extras.add(_QuestionDraft())),
                  icon: const Icon(Icons.add_circle_outline),
                ),
              ],
            ),
            for (var i = 0; i < _extras.length; i++) ...[
              const SizedBox(height: 8),
              _ExtraQuestionEditor(
                draft: _extras[i],
                onRemove: () => setState(() {
                  _extras.removeAt(i).dispose();
                }),
                onChanged: () => setState(() {}),
              ),
            ],
            const SizedBox(height: 28),
            FilledButton(
              onPressed: _busy ? null : _submit,
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(50),
              ),
              child: _busy
                  ? const SizedBox(
                      height: 22,
                      width: 22,
                      child: CircularProgressIndicator(strokeWidth: 2.5),
                    )
                  : const Text('Create plan'),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

class _QuestionDraft {
  _QuestionDraft();
  final TextEditingController code = TextEditingController();
  final TextEditingController text = TextEditingController();
  bool required = true;

  void dispose() {
    code.dispose();
    text.dispose();
  }
}

class _ExtraQuestionEditor extends StatelessWidget {
  const _ExtraQuestionEditor({
    required this.draft,
    required this.onRemove,
    required this.onChanged,
  });

  final _QuestionDraft draft;
  final VoidCallback onRemove;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: draft.code,
            decoration: const InputDecoration(
              labelText: 'Code (e.g. PAIN, FEVER)',
              isDense: true,
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: draft.text,
            decoration: const InputDecoration(
              labelText: 'Question text',
              isDense: true,
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Switch(
                value: draft.required,
                onChanged: (v) {
                  draft.required = v;
                  onChanged();
                },
              ),
              const Expanded(
                child: Text(
                  'Required',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              TextButton.icon(
                onPressed: onRemove,
                icon: const Icon(Icons.delete_outline),
                label: const Text('Remove'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
