import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/error/api_exception.dart';
import '../../core/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/async_view.dart';
import '../../domain/models/medical_chat_session_model.dart';
import 'patient_providers.dart';

class MedicalChatSessionsScreen extends ConsumerStatefulWidget {
  const MedicalChatSessionsScreen({super.key});

  @override
  ConsumerState<MedicalChatSessionsScreen> createState() =>
      _MedicalChatSessionsScreenState();
}

class _MedicalChatSessionsScreenState
    extends ConsumerState<MedicalChatSessionsScreen> {
  bool _creating = false;

  Future<void> _createNewChat() async {
    if (_creating) return;
    setState(() => _creating = true);
    try {
      final sessionId = await ref
          .read(medicalChatServiceProvider)
          .createMedicalChatSession('Symptoms consultation');
      ref.invalidate(medicalChatSessionsProvider);
      if (mounted) context.push('/patient/medical-chat/$sessionId');
    } on ApiException catch (e) {
      _showError(e.message);
    } catch (_) {
      _showError('Unable to start a medical chat. Please try again.');
    } finally {
      if (mounted) setState(() => _creating = false);
    }
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final sessions = ref.watch(medicalChatSessionsProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Medical Chat'),
        actions: [
          TextButton.icon(
            onPressed: _creating ? null : _createNewChat,
            icon: _creating
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.add_comment_outlined),
            label: const Text('New Chat'),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(medicalChatSessionsProvider),
        child: AsyncView<List<MedicalChatSession>>(
          value: sessions,
          onRetry: () => ref.invalidate(medicalChatSessionsProvider),
          data: (items) {
            if (items.isEmpty) {
              return ListView(
                children: const [
                  SizedBox(height: 120),
                  Icon(
                    Icons.medical_information_outlined,
                    size: 64,
                    color: Color(0xFF98A2B3),
                  ),
                  SizedBox(height: 12),
                  Center(
                    child: Text(
                      'No medical chats yet.',
                      style: TextStyle(color: Color(0xFF667085)),
                    ),
                  ),
                ],
              );
            }

            return ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              itemCount: items.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (_, index) {
                final session = items[index];
                return _SessionTile(
                  session: session,
                  onTap: () => context.push(
                    '/patient/medical-chat/${session.id}',
                  ),
                );
              },
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _creating ? null : _createNewChat,
        icon: const Icon(Icons.add),
        label: const Text('New Chat'),
      ),
    );
  }
}

class _SessionTile extends StatelessWidget {
  const _SessionTile({
    required this.session,
    required this.onTap,
  });

  final MedicalChatSession session;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final date = DateFormat('MMM d, y - h:mm a')
        .format(session.updatedAt.toLocal());
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFEDEFF3)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: AppTheme.brandGreen.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.chat_bubble_outline,
                      color: AppTheme.brandGreen,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          session.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF1B1F23),
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          date,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFF667085),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right, color: Color(0xFF98A2B3)),
                ],
              ),
              if ((session.latestSeverity ?? '').isNotEmpty ||
                  (session.primarySpecialty ?? '').isNotEmpty) ...[
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    if ((session.latestSeverity ?? '').isNotEmpty)
                      _SmallChip(
                        label: session.latestSeverity!,
                        color: _severityColor(session.latestSeverity!),
                      ),
                    if ((session.primarySpecialty ?? '').isNotEmpty)
                      _SmallChip(
                        label: session.primarySpecialty!,
                        color: AppTheme.brandGreen,
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _SmallChip extends StatelessWidget {
  const _SmallChip({
    required this.label,
    required this.color,
  });

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

Color _severityColor(String severity) {
  switch (severity.toLowerCase()) {
    case 'critical':
      return const Color(0xFFD92D20);
    case 'moderate':
      return const Color(0xFFB54708);
    case 'normal':
    default:
      return const Color(0xFF179863);
  }
}
