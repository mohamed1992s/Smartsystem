import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/widgets/async_view.dart';
import '../../l10n/l10n.dart';
import '../auth/auth_controller.dart';
import '../profile/avatar_circle.dart';
import 'doctor_providers.dart';

/// Doctor "Profile" tab.
///
/// Mockup-driven layout:
///   • Centered avatar + name + specialization + qualifications
///   • Vertical menu of profile actions
///   • Logout in red at the bottom (calls AuthController.logout()).
///
class DoctorProfileScreen extends ConsumerWidget {
  const DoctorProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(authControllerProvider).value;
    final scheme = Theme.of(context).colorScheme;
    final profile = ref.watch(doctorProfileProvider);
    final l10n = context.l10n;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          l10n.profile,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: AsyncView(
          value: profile,
          onRetry: () => ref.invalidate(doctorProfileProvider),
          data: (p) => ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
            children: [
              const SizedBox(height: 8),
              Center(
                child: AvatarCircle(
                  size: 96,
                  imageUrl: p.avatar,
                  fallbackIcon: Icons.medical_services_outlined,
                  backgroundColor: scheme.primaryContainer,
                  foregroundColor: scheme.primary,
                ),
              ),
              const SizedBox(height: 14),
              Center(
                child: Text(
                  'Dr. ${p.fullName.isEmpty ? session?.fullName ?? l10n.doctor : p.fullName}',
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Center(
                child: Text(
                  p.displaySpecialty,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: scheme.onSurfaceVariant,
                    fontSize: 13,
                  ),
                ),
              ),
              const SizedBox(height: 2),
              Center(
                child: Text(
                  '${l10n.specialty}: ${p.displaySpecialty}',
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: scheme.onSurfaceVariant,
                    fontSize: 12,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              _MenuTile(
                icon: Icons.person_outline,
                label: l10n.personalInformation,
                onTap: () => context.push('/profile/personal-info'),
              ),
              _MenuTile(
                icon: Icons.credit_card_outlined,
                label: l10n.paymentMethods,
                onTap: () => context.push('/profile/payment-methods'),
              ),
              _MenuTile(
                icon: Icons.notifications_outlined,
                label: l10n.notifications,
                onTap: () => context.push('/profile/notifications'),
              ),
              _MenuTile(
                icon: Icons.menu_book_outlined,
                label: 'Medical Articles',
                onTap: () => context.push('/doctor/medical-articles'),
              ),
              _MenuTile(
                icon: Icons.bloodtype_outlined,
                label: 'Blood Bank',
                onTap: () => context.push('/blood-bank'),
              ),
              _MenuTile(
                icon: Icons.settings_outlined,
                label: l10n.settings,
                onTap: () => context.push('/profile/settings'),
              ),
              _MenuTile(
                icon: Icons.help_outline,
                label: l10n.helpSupport,
                onTap: () => context.push('/profile/help-support'),
              ),
              const SizedBox(height: 8),
              _MenuTile(
                icon: Icons.logout,
                label: l10n.logout,
                danger: true,
                onTap: () => _confirmLogout(context, ref),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _confirmLogout(BuildContext context, WidgetRef ref) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(context.l10n.logOutQuestion),
        content: Text(context.l10n.signInAgain),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(context.l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(context.l10n.logout),
          ),
        ],
      ),
    );
    if (ok == true) {
      await ref.read(authControllerProvider.notifier).logout();
    }
  }
}

class _MenuTile extends StatelessWidget {
  const _MenuTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.danger = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = danger ? scheme.error : scheme.onSurface;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: scheme.outlineVariant),
            ),
            child: Row(
              children: [
                Icon(icon, color: color, size: 22),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    label,
                    style: TextStyle(
                      color: color,
                      fontWeight: danger ? FontWeight.w700 : FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                ),
                if (!danger)
                  Icon(
                    Directionality.of(context) == TextDirection.rtl
                        ? Icons.chevron_left
                        : Icons.chevron_right,
                    color: scheme.onSurfaceVariant,
                    size: 22,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
