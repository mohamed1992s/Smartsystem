import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/error/api_exception.dart';
import '../../core/providers.dart';
import '../../core/widgets/async_view.dart';
import '../../domain/models/risk_alert_models.dart';
import 'follow_up_helpers.dart';

final doctorAlertsProvider =
    FutureProvider.autoDispose.family<List<RiskAlert>, bool>((ref, onlyOpen) {
  return ref.watch(alertServiceProvider).mine(onlyOpen: onlyOpen);
});

class AlertsScreen extends ConsumerStatefulWidget {
  const AlertsScreen({super.key});

  @override
  ConsumerState<AlertsScreen> createState() => _AlertsScreenState();
}

class _AlertsScreenState extends ConsumerState<AlertsScreen> {
  bool _onlyOpen = true;

  @override
  Widget build(BuildContext context) {
    final asyncRows = ref.watch(doctorAlertsProvider(_onlyOpen));
    return Scaffold(
      appBar: AppBar(
        title: const Text('Risk alerts'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(64),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
            child: SizedBox(
              width: double.infinity,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: SegmentedButton<bool>(
                  segments: const [
                    ButtonSegment(value: true, label: Text('Open')),
                    ButtonSegment(value: false, label: Text('All')),
                  ],
                  selected: {_onlyOpen},
                  onSelectionChanged: (s) =>
                      setState(() => _onlyOpen = s.first),
                ),
              ),
            ),
          ),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(doctorAlertsProvider(_onlyOpen));
          await Future<void>.delayed(const Duration(milliseconds: 250));
        },
        child: AsyncView<List<RiskAlert>>(
          value: asyncRows,
          onRetry: () => ref.invalidate(doctorAlertsProvider(_onlyOpen)),
          data: (rows) {
            if (rows.isEmpty) {
              return ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: const [
                  SizedBox(height: 120),
                  Center(child: Text('No alerts.')),
                ],
              );
            }
            return ListView.separated(
              padding: EdgeInsets.fromLTRB(
                16,
                16,
                16,
                16 + MediaQuery.paddingOf(context).bottom,
              ),
              itemCount: rows.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (_, i) => _AlertCard(
                alert: rows[i],
                onAcknowledge: () => _ack(rows[i]),
                onResolve: () => _resolve(rows[i]),
              ),
            );
          },
        ),
      ),
    );
  }

  Future<void> _ack(RiskAlert a) async {
    try {
      await ref.read(alertServiceProvider).acknowledge(a.riskAlertId);
      ref.invalidate(doctorAlertsProvider(_onlyOpen));
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  Future<void> _resolve(RiskAlert a) async {
    final notes = await showDialog<String?>(
      context: context,
      builder: (_) => const _ResolveNotesDialog(),
    );
    if (notes == null) return;
    try {
      await ref.read(alertServiceProvider).resolve(
            a.riskAlertId,
            notes: notes.isEmpty ? null : notes,
          );
      ref.invalidate(doctorAlertsProvider(_onlyOpen));
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.message)));
    }
  }
}

class _AlertCard extends StatelessWidget {
  const _AlertCard({
    required this.alert,
    required this.onAcknowledge,
    required this.onResolve,
  });
  final RiskAlert alert;
  final VoidCallback onAcknowledge;
  final VoidCallback onResolve;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = severityColor(alert.severity);
    final fmt = DateFormat('MMM d, h:mm a');
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: color),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  alert.patientName.isEmpty
                      ? 'Patient #${alert.patientId}'
                      : alert.patientName,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              RiskChip(
                label: alert.severity.name.toUpperCase(),
                color: color,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(alert.message, style: const TextStyle(fontSize: 13)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 4,
            children: [
              RiskChip(
                label: alert.riskLevel.label,
                color: riskColor(alert.riskLevel),
              ),
              RiskChip(
                label: alert.type.name,
                color: scheme.primary,
              ),
              if (alert.acknowledged)
                RiskChip(
                    label: 'Acknowledged', color: Colors.blueGrey.shade600),
              if (alert.resolved)
                RiskChip(label: 'Resolved', color: Colors.green.shade700),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Raised ${fmt.format(alert.raisedAt)}',
            style: TextStyle(
              color: scheme.onSurfaceVariant,
              fontSize: 11,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.end,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              TextButton.icon(
                onPressed: () =>
                    context.push('/doctor/patients/${alert.patientId}'),
                icon: const Icon(Icons.person_outline),
                label: const Text('Open patient'),
              ),
              if (!alert.acknowledged)
                OutlinedButton(
                  onPressed: onAcknowledge,
                  child: const Text('Acknowledge'),
                ),
              if (!alert.resolved)
                FilledButton.tonal(
                  onPressed: onResolve,
                  child: const Text('Resolve'),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ResolveNotesDialog extends StatefulWidget {
  const _ResolveNotesDialog();
  @override
  State<_ResolveNotesDialog> createState() => _ResolveNotesDialogState();
}

class _ResolveNotesDialogState extends State<_ResolveNotesDialog> {
  final _ctrl = TextEditingController();
  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      scrollable: true,
      title: const Text('Resolve alert'),
      content: TextField(
        controller: _ctrl,
        maxLines: 3,
        decoration: const InputDecoration(
          hintText: 'Optional notes…',
          border: OutlineInputBorder(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(null),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_ctrl.text.trim()),
          child: const Text('Resolve'),
        ),
      ],
    );
  }
}
