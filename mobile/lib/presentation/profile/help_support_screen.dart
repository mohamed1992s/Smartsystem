import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/providers.dart';
import '../../core/widgets/async_view.dart';
import '../../domain/models/profile_menu_models.dart';
import 'profile_providers.dart';

class HelpSupportScreen extends ConsumerStatefulWidget {
  const HelpSupportScreen({super.key});

  @override
  ConsumerState<HelpSupportScreen> createState() => _HelpSupportScreenState();
}

class _HelpSupportScreenState extends ConsumerState<HelpSupportScreen> {
  final _formKey = GlobalKey<FormState>();
  final _subjectCtrl = TextEditingController();
  final _messageCtrl = TextEditingController();
  bool _sending = false;

  @override
  void dispose() {
    _subjectCtrl.dispose();
    _messageCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tickets = ref.watch(supportTicketsProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Help & Support')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const _FaqSection(),
            const SizedBox(height: 12),
            _SupportForm(
              formKey: _formKey,
              subjectCtrl: _subjectCtrl,
              messageCtrl: _messageCtrl,
              sending: _sending,
              onSubmit: _submit,
            ),
            const SizedBox(height: 12),
            _AppInfoCard(),
            const SizedBox(height: 18),
            Text('My tickets', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            AsyncView(
              value: tickets,
              onRetry: () => ref.invalidate(supportTicketsProvider),
              data: (items) {
                if (items.isEmpty) {
                  return const Card(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Text('No support tickets yet.'),
                    ),
                  );
                }
                return Column(
                  children: [
                    for (final ticket in items) ...[
                      _TicketCard(ticket: ticket),
                      const SizedBox(height: 8),
                    ],
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _sending = true);
    try {
      await ref.read(supportServiceProvider).createTicket(
            CreateSupportTicketRequest(
              subject: _subjectCtrl.text.trim(),
              message: _messageCtrl.text.trim(),
            ),
          );
      _subjectCtrl.clear();
      _messageCtrl.clear();
      ref.invalidate(supportTicketsProvider);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Support ticket sent.')),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.toString())),
      );
    } finally {
      if (mounted) {
        setState(() => _sending = false);
      }
    }
  }
}

class _FaqSection extends StatelessWidget {
  const _FaqSection();

  @override
  Widget build(BuildContext context) {
    return const Card(
      child: Column(
        children: [
          ExpansionTile(
            leading: Icon(Icons.help_outline),
            title: Text('How do I book an appointment?'),
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: Text(
                  'Open Appointments from the bottom bar and choose an available doctor and time.',
                ),
              ),
            ],
          ),
          Divider(),
          ExpansionTile(
            leading: Icon(Icons.notifications_outlined),
            title: Text('Where do reminders appear?'),
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: Text(
                  'Open Notifications from Profile to view follow-up, medication, appointment, and emergency messages.',
                ),
              ),
            ],
          ),
          Divider(),
          ExpansionTile(
            leading: Icon(Icons.lock_outline),
            title: Text('Can I change my password?'),
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: Text('Open Settings and choose Change password.'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SupportForm extends StatelessWidget {
  const _SupportForm({
    required this.formKey,
    required this.subjectCtrl,
    required this.messageCtrl,
    required this.sending,
    required this.onSubmit,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController subjectCtrl;
  final TextEditingController messageCtrl;
  final bool sending;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Contact support',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: subjectCtrl,
                decoration: const InputDecoration(labelText: 'Subject'),
                validator: _required,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: messageCtrl,
                decoration: const InputDecoration(labelText: 'Message'),
                minLines: 4,
                maxLines: 6,
                validator: _required,
              ),
              const SizedBox(height: 14),
              FilledButton.icon(
                onPressed: sending ? null : onSubmit,
                icon: sending
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.send_outlined),
                label: Text(sending ? 'Sending...' : 'Send message'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static String? _required(String? value) {
    if (value == null || value.trim().isEmpty) return 'Required';
    return null;
  }
}

class _AppInfoCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return const Card(
      child: ListTile(
        leading: Icon(Icons.info_outline),
        title: Text('Napd'),
        subtitle: Text('Smart Patient Follow-Up System'),
      ),
    );
  }
}

class _TicketCard extends StatelessWidget {
  const _TicketCard({required this.ticket});
  final SupportTicket ticket;

  @override
  Widget build(BuildContext context) {
    final df = DateFormat('MMM d, yyyy HH:mm');
    return Card(
      child: ListTile(
        title: Text(
          ticket.subject,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(
            '${ticket.message}\n${df.format(ticket.createdAt.toLocal())}',
          ),
        ),
        isThreeLine: true,
        trailing: Chip(label: Text(ticket.status.label)),
      ),
    );
  }
}
