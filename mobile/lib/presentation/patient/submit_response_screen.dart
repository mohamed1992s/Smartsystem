import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/error/api_exception.dart';
import '../../core/providers.dart';
import '../../domain/enums/enums.dart';
import 'patient_providers.dart';

class SubmitResponseScreen extends ConsumerStatefulWidget {
  const SubmitResponseScreen({super.key, this.followUpNotificationId});
  final int? followUpNotificationId;

  @override
  ConsumerState<SubmitResponseScreen> createState() =>
      _SubmitResponseScreenState();
}

class _SubmitResponseScreenState extends ConsumerState<SubmitResponseScreen> {
  PatientResponseStatus _status = PatientResponseStatus.good;
  final _commentCtrl = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _commentCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _busy = true);
    try {
      await ref.read(patientServiceProvider).submitResponse(
            status: _status,
            comment: _commentCtrl.text.trim().isEmpty
                ? null
                : _commentCtrl.text.trim(),
            followUpNotificationId: widget.followUpNotificationId,
          );
      ref.invalidate(patientProfileProvider);
      ref.invalidate(patientResponsesProvider);
      ref.invalidate(notificationsProvider);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Response sent. Thank you.')),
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
      appBar: AppBar(title: const Text('How do you feel?')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _StatusOption(
              status: PatientResponseStatus.good,
              selected: _status == PatientResponseStatus.good,
              icon: Icons.sentiment_satisfied,
              title: 'I feel good',
              color: Colors.green,
              onTap: () => setState(() => _status = PatientResponseStatus.good),
            ),
            const SizedBox(height: 12),
            _StatusOption(
              status: PatientResponseStatus.notGood,
              selected: _status == PatientResponseStatus.notGood,
              icon: Icons.sentiment_dissatisfied,
              title: 'I do not feel well',
              color: Colors.orange,
              onTap: () =>
                  setState(() => _status = PatientResponseStatus.notGood),
            ),
            const SizedBox(height: 12),
            _StatusOption(
              status: PatientResponseStatus.emergency,
              selected: _status == PatientResponseStatus.emergency,
              icon: Icons.emergency,
              title: 'It is an emergency',
              color: scheme.error,
              onTap: () =>
                  setState(() => _status = PatientResponseStatus.emergency),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _commentCtrl,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Comment (optional)',
              ),
            ),
            const Spacer(),
            FilledButton(
              onPressed: _busy ? null : _submit,
              child: _busy
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2))
                  : const Text('Send'),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusOption extends StatelessWidget {
  const _StatusOption({
    required this.status,
    required this.selected,
    required this.icon,
    required this.title,
    required this.color,
    required this.onTap,
  });

  final PatientResponseStatus status;
  final bool selected;
  final IconData icon;
  final String title;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: selected ? color.withValues(alpha: 0.12) : null,
          border: Border.all(
            color:
                selected ? color : Theme.of(context).colorScheme.outlineVariant,
            width: selected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            if (selected) Icon(Icons.check_circle, color: color),
          ],
        ),
      ),
    );
  }
}
