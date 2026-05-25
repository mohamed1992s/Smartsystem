import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/error/api_exception.dart';
import '../../core/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/models/medical_chat_message_model.dart';
import '../../domain/models/medical_chat_session_model.dart';
import 'patient_providers.dart';

class MedicalChatScreen extends ConsumerStatefulWidget {
  const MedicalChatScreen({
    super.key,
    required this.sessionId,
  });

  final int sessionId;

  @override
  ConsumerState<MedicalChatScreen> createState() => _MedicalChatScreenState();
}

class _MedicalChatScreenState extends ConsumerState<MedicalChatScreen> {
  final _controller = TextEditingController();
  final _scrollController = ScrollController();

  MedicalChatConversation? _conversation;
  bool _loading = true;
  bool _sending = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _controller.addListener(() => setState(() {}));
    _load();
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final data = await ref
          .read(medicalChatServiceProvider)
          .getMedicalChatSession(widget.sessionId);
      if (!mounted) return;
      setState(() {
        _conversation = data;
        _loading = false;
      });
      _scrollToBottom();
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'Unable to load this medical chat.';
        _loading = false;
      });
    }
  }

  Future<void> _send() async {
    if (_sending) return;
    if (_conversation == null) {
      _showMessage('Please wait until the chat is ready.');
      return;
    }

    final text = _controller.text.trim();
    if (text.isEmpty) {
      _showMessage('Please describe your symptoms first.');
      return;
    }

    if (text.length > 2000) {
      _showMessage('Message must be 2000 characters or fewer.');
      return;
    }

    setState(() => _sending = true);
    try {
      final response = await ref
          .read(medicalChatServiceProvider)
          .sendMedicalChatMessage(widget.sessionId, text);

      _controller.clear();
      ref.invalidate(medicalChatSessionsProvider);
      ref.invalidate(medicalChatConversationProvider(widget.sessionId));

      try {
        final refreshed = await ref
            .read(medicalChatServiceProvider)
            .getMedicalChatSession(widget.sessionId);
        if (!mounted) return;
        setState(() {
          _conversation = refreshed;
        });
      } catch (_) {
        final now = DateTime.now();
        final fallbackMessages = [
          ...?_conversation?.messages,
          MedicalChatMessage(
            id: -now.microsecondsSinceEpoch,
            sessionId: widget.sessionId,
            senderRole: 'Patient',
            content: text,
            createdAt: now,
          ),
          MedicalChatMessage(
            id: -now.microsecondsSinceEpoch - 1,
            sessionId: widget.sessionId,
            senderRole: 'Assistant',
            content: response.reply,
            severity: response.severity,
            suggestedSpecialty: response.primarySpecialty,
            emergencyAdvice: response.emergencyAdvice,
            createdAt: now.add(const Duration(milliseconds: 1)),
          ),
        ];
        if (!mounted) return;
        setState(() {
          _conversation = MedicalChatConversation(
            session: _conversation!.session,
            messages: fallbackMessages,
          );
        });
      }

      _scrollToBottom();
    } on ApiException catch (e) {
      _showMessage(e.message);
    } catch (_) {
      _showMessage('Unable to send your message. Please try again.');
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final title = _conversation?.session.title ?? 'Medical Chat';
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(child: _buildBody()),
            const _Disclaimer(),
            _Composer(
              controller: _controller,
              sending: _sending,
              onSend: _send,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline,
                size: 48,
                color: Color(0xFFD92D20),
              ),
              const SizedBox(height: 12),
              Text(
                _error!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Color(0xFF667085)),
              ),
              const SizedBox(height: 16),
              FilledButton.tonal(
                onPressed: _load,
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    final messages = _conversation?.messages ?? const <MedicalChatMessage>[];
    if (messages.isEmpty) {
      return ListView(
        controller: _scrollController,
        padding: const EdgeInsets.fromLTRB(20, 80, 20, 24),
        children: const [
          Icon(
            Icons.medical_information_outlined,
            size: 64,
            color: Color(0xFF98A2B3),
          ),
          SizedBox(height: 12),
          Center(
            child: Text(
              'Describe your symptoms to start.',
              style: TextStyle(color: Color(0xFF667085)),
            ),
          ),
        ],
      );
    }

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView.separated(
        controller: _scrollController,
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
        itemCount: messages.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (_, index) => _MessageBubble(message: messages[index]),
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({required this.message});

  final MedicalChatMessage message;

  @override
  Widget build(BuildContext context) {
    final isPatient = message.isPatient;
    final bg = isPatient ? AppTheme.brandGreen : Colors.white;
    final fg = isPatient ? Colors.white : const Color(0xFF1B1F23);
    final align = isPatient ? Alignment.centerRight : Alignment.centerLeft;
    final maxWidth = MediaQuery.sizeOf(context).width * 0.78;

    return Align(
      alignment: align,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Container(
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(14),
            border: isPatient
                ? null
                : Border.all(color: const Color(0xFFEDEFF3)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                message.content,
                style: TextStyle(
                  color: fg,
                  height: 1.35,
                  fontSize: 14,
                ),
              ),
              if (!isPatient) ...[
                if ((message.severity ?? '').isNotEmpty ||
                    (message.suggestedSpecialty ?? '').isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      if ((message.severity ?? '').isNotEmpty)
                        _MetadataChip(
                          label: message.severity!,
                          color: _severityColor(message.severity!),
                        ),
                      if ((message.suggestedSpecialty ?? '').isNotEmpty)
                        _MetadataChip(
                          label: message.suggestedSpecialty!,
                          color: AppTheme.brandGreen,
                        ),
                    ],
                  ),
                ],
                if ((message.emergencyAdvice ?? '').isNotEmpty) ...[
                  const SizedBox(height: 10),
                  _EmergencyBox(
                    advice: message.emergencyAdvice!,
                    severity: message.severity,
                  ),
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _MetadataChip extends StatelessWidget {
  const _MetadataChip({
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

class _EmergencyBox extends StatelessWidget {
  const _EmergencyBox({
    required this.advice,
    required this.severity,
  });

  final String advice;
  final String? severity;

  @override
  Widget build(BuildContext context) {
    final isCritical = severity?.toLowerCase() == 'critical';
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFE8E6),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFFFB4AB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.warning_amber_rounded,
                color: Color(0xFFD92D20),
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  advice,
                  style: const TextStyle(
                    color: Color(0xFF912018),
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    height: 1.3,
                  ),
                ),
              ),
            ],
          ),
          if (isCritical) ...[
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFFD92D20),
                  foregroundColor: Colors.white,
                ),
                onPressed: () => _callAmbulance(context),
                icon: const Icon(Icons.call),
                label: const Text('Call Ambulance: 123'),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _callAmbulance(BuildContext context) async {
    final uri = Uri(scheme: 'tel', path: '123');
    final launched = await launchUrl(uri);
    if (!launched && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Call Ambulance: 123')),
      );
    }
  }
}

class _Disclaimer extends StatelessWidget {
  const _Disclaimer();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      decoration: const BoxDecoration(
        color: Color(0xFFF6F8FA),
        border: Border(top: BorderSide(color: Color(0xFFEDEFF3))),
      ),
      child: const Text(
        'This assistant does not provide a final diagnosis. Please consult your doctor for medical decisions.',
        textAlign: TextAlign.center,
        style: TextStyle(
          color: Color(0xFF667085),
          fontSize: 12,
          height: 1.25,
        ),
      ),
    );
  }
}

class _Composer extends StatelessWidget {
  const _Composer({
    required this.controller,
    required this.sending,
    required this.onSend,
  });

  final TextEditingController controller;
  final bool sending;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    final canSend = controller.text.trim().isNotEmpty && !sending;
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
      decoration: const BoxDecoration(color: Colors.white),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              enabled: !sending,
              minLines: 1,
              maxLines: 5,
              maxLength: 2000,
              decoration: InputDecoration(
                hintText: 'Describe your symptoms...',
                counterText: '',
                filled: true,
                fillColor: const Color(0xFFF6F8FA),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(18),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          IconButton.filled(
            onPressed: canSend ? onSend : null,
            icon: sending
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.send_rounded),
            tooltip: 'Send',
          ),
        ],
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
