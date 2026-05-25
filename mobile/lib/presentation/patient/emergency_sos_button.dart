import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/error/api_exception.dart';
import '../../core/providers.dart';
import '../../domain/enums/enums.dart';
import 'patient_providers.dart';

class EmergencySosButton extends ConsumerStatefulWidget {
  const EmergencySosButton({super.key});

  @override
  ConsumerState<EmergencySosButton> createState() => _EmergencySosButtonState();
}

class _EmergencySosButtonState extends ConsumerState<EmergencySosButton> {
  bool _submitting = false;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SizedBox(
      width: double.infinity,
      child: FilledButton.icon(
        style: FilledButton.styleFrom(
          backgroundColor: scheme.error,
          foregroundColor: scheme.onError,
          minimumSize: const Size.fromHeight(56),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        onPressed: _submitting ? null : _confirmAndSend,
        icon: _submitting
            ? SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: scheme.onError,
                ),
              )
            : const Icon(Icons.sos_rounded),
        label: Text(_submitting ? 'Sending SOS...' : 'Emergency SOS'),
      ),
    );
  }

  Future<void> _confirmAndSend() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Send emergency SOS?'),
        content: const Text(
          'Your medical team will be alerted immediately.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Send SOS'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;
    setState(() => _submitting = true);

    try {
      try {
        await ref.read(emergencyRealtimeServiceProvider).triggerEmergency(
              triageLevel: EmergencyTriageLevel.red,
              reason: 'Patient pressed Emergency SOS.',
            );
      } catch (_) {
        await ref.read(emergencyServiceProvider).trigger(
              triageLevel: EmergencyTriageLevel.red,
              reason: 'Patient pressed Emergency SOS.',
            );
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Emergency SOS sent.')),
      );
      ref.invalidate(patientProfileProvider);
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not send SOS. Please try again.')),
      );
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }
}
