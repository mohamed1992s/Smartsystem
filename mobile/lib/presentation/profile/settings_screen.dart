import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers.dart';
import '../../core/widgets/async_view.dart';
import '../../domain/models/settings_models.dart';
import '../../l10n/l10n.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(appSettingsControllerProvider);
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.settings)),
      body: SafeArea(
        child: AsyncView(
          value: async,
          onRetry: () => ref.invalidate(appSettingsControllerProvider),
          data: (settings) {
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  l10n.appSettings,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 12),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        _SettingsTile(
                          icon: Icons.language_outlined,
                          title: l10n.languageArabicEnglish,
                          subtitle: settings.languageCode == 'ar'
                              ? l10n.arabic
                              : l10n.english,
                          onTap: () => context.push(
                            '/profile/settings/language',
                          ),
                        ),
                        const SizedBox(height: 12),
                        DropdownButtonFormField<AppThemePreference>(
                          initialValue: settings.themeMode,
                          decoration: InputDecoration(
                            labelText: l10n.theme,
                            prefixIcon: const Icon(Icons.dark_mode_outlined),
                          ),
                          items: [
                            for (final mode in AppThemePreference.values)
                              DropdownMenuItem(
                                value: mode,
                                child: Text(_themeLabel(l10n, mode)),
                              ),
                          ],
                          onChanged: (value) {
                            if (value == null) return;
                            ref
                                .read(appSettingsControllerProvider.notifier)
                                .setThemeMode(value);
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Card(
                  child: Column(
                    children: [
                      SwitchListTile(
                        secondary:
                            const Icon(Icons.notifications_active_outlined),
                        title: Text(l10n.notifications),
                        value: settings.notificationsEnabled,
                        onChanged: (value) async {
                          await ref
                              .read(appSettingsControllerProvider.notifier)
                              .setNotificationsEnabled(value);
                          if (!value) {
                            await ref
                                .read(localNotificationsServiceProvider)
                                .cancelAll();
                          }
                        },
                      ),
                      const Divider(),
                      ListTile(
                        leading: const Icon(Icons.lock_outline),
                        title: Text(l10n.changePassword),
                        trailing: Icon(_forwardIcon(context)),
                        onTap: () => _changePassword(context, ref),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Future<void> _changePassword(BuildContext context, WidgetRef ref) async {
    final input = await showDialog<_PasswordInput>(
      context: context,
      builder: (_) => const _ChangePasswordDialog(),
    );
    if (input == null) return;

    try {
      await ref.read(authServiceProvider).changePassword(
            currentPassword: input.currentPassword,
            newPassword: input.newPassword,
          );
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.passwordChanged)),
      );
    } catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.toString())),
      );
    }
  }
}

class _SettingsTile extends StatelessWidget {
  const _SettingsTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Material(
      color: scheme.surface,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
          child: Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: scheme.primary.withValues(alpha: 0.12),
                child: Icon(icon, color: scheme.primary),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: TextStyle(
                        color: scheme.onSurfaceVariant,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                _forwardIcon(context),
                color: scheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PasswordInput {
  const _PasswordInput({
    required this.currentPassword,
    required this.newPassword,
  });

  final String currentPassword;
  final String newPassword;
}

class _ChangePasswordDialog extends StatefulWidget {
  const _ChangePasswordDialog();

  @override
  State<_ChangePasswordDialog> createState() => _ChangePasswordDialogState();
}

class _ChangePasswordDialogState extends State<_ChangePasswordDialog> {
  final _formKey = GlobalKey<FormState>();
  final _currentCtrl = TextEditingController();
  final _newCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();

  @override
  void dispose() {
    _currentCtrl.dispose();
    _newCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(l10n.changePassword),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _currentCtrl,
              obscureText: true,
              decoration: InputDecoration(labelText: l10n.currentPassword),
              validator: (value) =>
                  value == null || value.isEmpty ? l10n.required : null,
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _newCtrl,
              obscureText: true,
              decoration: InputDecoration(labelText: l10n.newPassword),
              validator: (value) {
                if (value == null || value.length < 6) {
                  return l10n.passwordMinLength;
                }
                return null;
              },
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _confirmCtrl,
              obscureText: true,
              decoration: InputDecoration(labelText: l10n.confirmPassword),
              validator: (value) {
                if (value != _newCtrl.text) return l10n.passwordsDoNotMatch;
                return null;
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: _submit,
          child: Text(l10n.save),
        ),
      ],
    );
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    Navigator.of(context).pop(
      _PasswordInput(
        currentPassword: _currentCtrl.text,
        newPassword: _newCtrl.text,
      ),
    );
  }
}

String _themeLabel(AppLocalizations l10n, AppThemePreference mode) {
  switch (mode) {
    case AppThemePreference.system:
      return l10n.systemDefault;
    case AppThemePreference.light:
      return l10n.light;
    case AppThemePreference.dark:
      return l10n.dark;
  }
}

IconData _forwardIcon(BuildContext context) {
  return Directionality.of(context) == TextDirection.rtl
      ? Icons.chevron_left
      : Icons.chevron_right;
}
