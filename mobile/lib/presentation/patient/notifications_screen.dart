import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/providers.dart';
import '../../core/widgets/async_view.dart';
import '../../domain/enums/enums.dart';
import '../../domain/models/notification_models.dart';
import '../auth/auth_controller.dart';
import 'patient_providers.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(notificationsProvider);
    final role = ref.watch(authControllerProvider).valueOrNull?.role;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          IconButton(
            tooltip: 'Mark all read',
            onPressed: () async {
              await ref.read(notificationServiceProvider).markAllRead();
              ref.invalidate(notificationsProvider);
            },
            icon: const Icon(Icons.done_all_outlined),
          ),
        ],
      ),
      body: AsyncView(
        value: async,
        onRetry: () => ref.invalidate(notificationsProvider),
        data: (list) {
          if (list.isEmpty) {
            return const Center(child: Text('You\'re all caught up.'));
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: list.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (_, i) {
              final n = list[i];
              return _NotificationCard(
                n: n,
                onTap: () async {
                  if (!n.isRead) {
                    await ref
                        .read(notificationServiceProvider)
                        .markRead(n.notificationId);
                    ref.invalidate(notificationsProvider);
                  }
                  if (!context.mounted) return;
                  _navigate(context, n, role);
                },
              );
            },
          );
        },
      ),
    );
  }

  void _navigate(BuildContext context, AppNotification n, UserRole? role) {
    switch (n.type) {
      case NotificationType.followUp:
        if (role == UserRole.patient) {
          context.push('/patient/response?nid=${n.notificationId}');
        } else if (role == UserRole.doctor) {
          context.push('/doctor/follow-up');
        }
        break;
      case NotificationType.appointmentReminder:
        if (role == UserRole.doctor) {
          context.push('/doctor');
        } else if (role == UserRole.family) {
          context.push('/family');
        } else {
          context.push('/patient');
        }
        break;
      case NotificationType.medicationReminder:
        if (role == UserRole.patient) {
          context.push('/patient/medications');
        }
        break;
      case NotificationType.emergencyAlert:
        if (role == UserRole.doctor) {
          context.push('/doctor/alerts');
        }
        break;
      case NotificationType.general:
        break;
    }
  }
}

class _NotificationCard extends StatelessWidget {
  const _NotificationCard({required this.n, required this.onTap});
  final AppNotification n;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final df = DateFormat('MMM d, HH:mm');
    final color = n.isEmergency ? scheme.error : scheme.primary;
    return Card(
      color: n.isEmergency ? scheme.errorContainer : null,
      child: ListTile(
        onTap: onTap,
        leading: Icon(_iconFor(n.type), color: color),
        title: Text(
          n.title,
          style: TextStyle(
            fontWeight: n.isRead ? FontWeight.w400 : FontWeight.w700,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(n.body),
            const SizedBox(height: 4),
            Text(df.format(n.createdAt.toLocal()),
                style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
        trailing: n.isRead
            ? null
            : Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                ),
              ),
      ),
    );
  }

  IconData _iconFor(NotificationType t) {
    switch (t) {
      case NotificationType.medicationReminder:
        return Icons.medication_outlined;
      case NotificationType.followUp:
        return Icons.health_and_safety_outlined;
      case NotificationType.emergencyAlert:
        return Icons.emergency_outlined;
      case NotificationType.appointmentReminder:
        return Icons.event_outlined;
      case NotificationType.general:
        return Icons.info_outline;
    }
  }
}
