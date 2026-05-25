import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/providers.dart';
import '../../core/widgets/async_view.dart';
import '../../domain/enums/enums.dart';
import '../../domain/models/follow_up_models.dart';
import '../doctor/follow_up_helpers.dart';

final myFollowUpHistoryProvider =
    FutureProvider.autoDispose<List<FollowUpResponse>>((ref) {
  return ref.watch(followUpServiceProvider).myHistory();
});

/// Patient screen: timeline of every follow-up response submitted.
class HealthStatusHistoryScreen extends ConsumerWidget {
  const HealthStatusHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncRows = ref.watch(myFollowUpHistoryProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Health history')),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(myFollowUpHistoryProvider);
          await Future<void>.delayed(const Duration(milliseconds: 250));
        },
        child: AsyncView<List<FollowUpResponse>>(
          value: asyncRows,
          onRetry: () => ref.invalidate(myFollowUpHistoryProvider),
          data: (rows) {
            if (rows.isEmpty) {
              return ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: const [
                  SizedBox(height: 120),
                  Center(child: Text('No check-ins yet.')),
                ],
              );
            }
            return ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: rows.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (_, i) => _ResponseCard(r: rows[i]),
            );
          },
        ),
      ),
    );
  }
}

class _ResponseCard extends StatelessWidget {
  const _ResponseCard({required this.r});
  final FollowUpResponse r;

  Color _statusColor(PatientResponseStatus s) {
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
    final scheme = Theme.of(context).colorScheme;
    final fmt = DateFormat('EEE, MMM d · h:mm a');
    final color = _statusColor(r.status);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 4,
                height: 32,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  fmt.format(r.createdAt),
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              RiskChip(
                label: r.status.label,
                color: color,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 4,
            children: [
              RiskChip(
                label: 'Risk: ${r.riskLevel.label}',
                color: riskColor(r.riskLevel),
              ),
              RiskChip(
                label: 'Score: ${r.riskScore}',
                color: scheme.primary,
              ),
              if (r.submittedByFamily)
                RiskChip(
                  label: 'By family',
                  color: Colors.blueGrey.shade600,
                ),
            ],
          ),
          if ((r.comment ?? '').isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              r.comment!,
              style: TextStyle(
                color: scheme.onSurfaceVariant,
                fontSize: 13,
              ),
            ),
          ],
          if (r.answers.isNotEmpty) ...[
            const SizedBox(height: 10),
            const Divider(height: 1),
            const SizedBox(height: 8),
            for (final a in r.answers) _AnswerRow(answer: a),
          ],
        ],
      ),
    );
  }
}

class _AnswerRow extends StatelessWidget {
  const _AnswerRow({required this.answer});
  final FollowUpAnswer answer;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final yes = answer.answer == YesNo.yes;
    final color = yes ? Colors.red.shade700 : Colors.green.shade600;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Icon(
            yes ? Icons.check_box_outlined : Icons.check_box_outline_blank,
            size: 16,
            color: color,
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              answer.questionCode,
              style: TextStyle(
                color: scheme.onSurfaceVariant,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Text(
            yes ? 'Yes' : 'No',
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
