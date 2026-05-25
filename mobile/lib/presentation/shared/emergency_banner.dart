import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Prominent red banner shown whenever the patient has an active emergency
/// (set when condition becomes Critical or after an Emergency response).
class EmergencyBanner extends StatelessWidget {
  const EmergencyBanner({super.key, this.message});

  final String? message;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.errorContainer,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: scheme.error, width: 1.5),
      ),
      child: Row(
        children: [
          Icon(Icons.emergency, color: scheme.error, size: 32),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Emergency status active',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: scheme.onErrorContainer,
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  message ??
                      'Your medical team has been notified. '
                          'Please follow your doctor\'s instructions.',
                  style: TextStyle(color: scheme.onErrorContainer),
                ),
              ],
            ),
          ),
          IconButton(
            icon: Icon(Icons.notifications_active, color: scheme.error),
            onPressed: () {
              final loc = GoRouterState.of(context).uri.toString();
              if (loc.startsWith('/family')) {
                context.push('/family/notifications');
              } else if (loc.startsWith('/doctor')) {
                context.push('/doctor/notifications');
              } else {
                context.push('/patient/notifications');
              }
            },
          ),
        ],
      ),
    );
  }
}
