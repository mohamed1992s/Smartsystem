import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/error/api_exception.dart';
import '../../core/providers.dart';
import '../../core/widgets/async_view.dart';
import '../../domain/enums/enums.dart';
import '../../domain/models/follow_up_models.dart';
import '../doctor/follow_up_helpers.dart';

/// Loads the patient's currently active follow-up plan.
/// If [planId] is provided, the screen still uses the active plan (the
/// backend exposes a single active plan per patient) but uses the id only
/// for analytics/deep-link breadcrumb purposes.
final activeFollowUpProvider = FutureProvider.autoDispose<FollowUpPlan?>((ref) {
  return ref.watch(followUpServiceProvider).myActivePlan();
});

/// Patient: complete the daily check-in.
class FollowUpCheckScreen extends ConsumerStatefulWidget {
  const FollowUpCheckScreen({super.key, this.planId});
  final int? planId;

  @override
  ConsumerState<FollowUpCheckScreen> createState() =>
      _FollowUpCheckScreenState();
}

class _FollowUpCheckScreenState extends ConsumerState<FollowUpCheckScreen> {
  PatientResponseStatus _status = PatientResponseStatus.good;
  final Map<int, YesNo> _answers = {};
  final _comment = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  Future<void> _submit(FollowUpPlan plan) async {
    // Required questions must be answered.
    final missing = plan.questions
        .where(
            (q) => q.isRequired && !_answers.containsKey(q.followUpQuestionId))
        .toList();
    if (missing.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Please answer all required questions (${missing.length} left).',
          ),
        ),
      );
      return;
    }

    setState(() => _busy = true);
    try {
      await ref.read(followUpServiceProvider).submitResponse(
            SubmitFollowUpResponseRequest(
              followUpPlanId: plan.followUpPlanId,
              status: _status,
              comment:
                  _comment.text.trim().isEmpty ? null : _comment.text.trim(),
              answers: plan.questions
                  .where((q) => _answers.containsKey(q.followUpQuestionId))
                  .map(
                    (q) => (
                      questionId: q.followUpQuestionId,
                      code: q.code,
                      answer: _answers[q.followUpQuestionId]!,
                    ),
                  )
                  .toList(),
            ),
          );

      ref.invalidate(activeFollowUpProvider);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Thanks — your check-in was saved.')),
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
    final asyncPlan = ref.watch(activeFollowUpProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Daily check-in')),
      body: AsyncView<FollowUpPlan?>(
        value: asyncPlan,
        onRetry: () => ref.invalidate(activeFollowUpProvider),
        data: (plan) {
          if (plan == null) {
            return const _NoActivePlan();
          }
          return _Form(
            plan: plan,
            status: _status,
            answers: _answers,
            comment: _comment,
            busy: _busy,
            onStatus: (s) => setState(() => _status = s),
            onAnswer: (qid, ans) => setState(() => _answers[qid] = ans),
            onSubmit: () => _submit(plan),
          );
        },
      ),
    );
  }
}

class _NoActivePlan extends StatelessWidget {
  const _NoActivePlan();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.check_circle_outline, size: 56, color: scheme.primary),
            const SizedBox(height: 12),
            const Text(
              'No active follow-up plan',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            Text(
              'Your doctor will schedule one when needed.',
              textAlign: TextAlign.center,
              style: TextStyle(color: scheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}

class _Form extends StatelessWidget {
  const _Form({
    required this.plan,
    required this.status,
    required this.answers,
    required this.comment,
    required this.busy,
    required this.onStatus,
    required this.onAnswer,
    required this.onSubmit,
  });

  final FollowUpPlan plan;
  final PatientResponseStatus status;
  final Map<int, YesNo> answers;
  final TextEditingController comment;
  final bool busy;
  final ValueChanged<PatientResponseStatus> onStatus;
  final void Function(int questionId, YesNo answer) onAnswer;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: scheme.primaryContainer.withValues(alpha: 0.4),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              Icon(Icons.health_and_safety_outlined, color: scheme.primary),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'How are you feeling today, ${plan.patientName.isEmpty ? "" : plan.patientName.split(' ').first}?',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              RiskChip(
                label: plan.riskLevel.label,
                color: riskColor(plan.riskLevel),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        const Text(
          'Overall status',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        _StatusPicker(value: status, onChanged: onStatus),
        const SizedBox(height: 24),
        if (plan.questions.isNotEmpty) ...[
          const Text(
            'Quick questions',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          for (final q in plan.questions)
            _QuestionTile(
              question: q,
              value: answers[q.followUpQuestionId],
              onChanged: (a) => onAnswer(q.followUpQuestionId, a),
            ),
          const SizedBox(height: 12),
        ],
        const Text('Notes (optional)',
            style: TextStyle(fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        TextField(
          controller: comment,
          maxLines: 3,
          decoration: const InputDecoration(
            hintText: 'Anything you want your doctor to know?',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 24),
        FilledButton(
          onPressed: busy ? null : onSubmit,
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(50),
          ),
          child: busy
              ? const SizedBox(
                  height: 22,
                  width: 22,
                  child: CircularProgressIndicator(strokeWidth: 2.5),
                )
              : const Text('Submit check-in'),
        ),
      ],
    );
  }
}

class _StatusPicker extends StatelessWidget {
  const _StatusPicker({required this.value, required this.onChanged});
  final PatientResponseStatus value;
  final ValueChanged<PatientResponseStatus> onChanged;

  Color _colorFor(PatientResponseStatus s) {
    switch (s) {
      case PatientResponseStatus.good:
        return Colors.green.shade600;
      case PatientResponseStatus.notGood:
        return Colors.orange.shade700;
      case PatientResponseStatus.emergency:
        return Colors.red.shade700;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: PatientResponseStatus.values.map((s) {
        final selected = s == value;
        final color = _colorFor(s);
        return ChoiceChip(
          selected: selected,
          onSelected: (_) => onChanged(s),
          label: Text(s.label),
          labelStyle: TextStyle(
            color: selected ? Colors.white : color,
            fontWeight: FontWeight.w700,
          ),
          selectedColor: color,
          backgroundColor: color.withValues(alpha: 0.1),
          side: BorderSide(color: color.withValues(alpha: 0.6)),
        );
      }).toList(),
    );
  }
}

class _QuestionTile extends StatelessWidget {
  const _QuestionTile({
    required this.question,
    required this.value,
    required this.onChanged,
  });

  final FollowUpQuestion question;
  final YesNo? value;
  final ValueChanged<YesNo> onChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  question.text,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
              if (question.isRequired)
                Text('*', style: TextStyle(color: scheme.error)),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _YesNoButton(
                  label: 'Yes',
                  selected: value == YesNo.yes,
                  color: Colors.red.shade700,
                  onTap: () => onChanged(YesNo.yes),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _YesNoButton(
                  label: 'No',
                  selected: value == YesNo.no,
                  color: Colors.green.shade600,
                  onTap: () => onChanged(YesNo.no),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _YesNoButton extends StatelessWidget {
  const _YesNoButton({
    required this.label,
    required this.selected,
    required this.color,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: selected ? color : color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withValues(alpha: 0.5)),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.white : color,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
