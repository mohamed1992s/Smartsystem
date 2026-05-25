import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../../../core/widgets/async_view.dart';
import '../../../domain/models/patient_document_model.dart';
import '../patient_providers.dart';
import 'record_screen_widgets.dart';

class DocumentsScreen extends ConsumerWidget {
  const DocumentsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(patientDocumentsProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Documents')),
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(patientDocumentsProvider),
        child: AsyncView(
          value: async,
          onRetry: () => ref.invalidate(patientDocumentsProvider),
          data: (documents) {
            if (documents.isEmpty) {
              return const RecordsEmptyState(
                message: 'No documents found.',
                icon: Icons.folder_copy_outlined,
              );
            }

            return ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: documents.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (_, index) =>
                  _PatientDocumentCard(document: documents[index]),
            );
          },
        ),
      ),
    );
  }
}

class _PatientDocumentCard extends ConsumerStatefulWidget {
  const _PatientDocumentCard({required this.document});

  final PatientDocument document;

  @override
  ConsumerState<_PatientDocumentCard> createState() =>
      _PatientDocumentCardState();
}

class _PatientDocumentCardState extends ConsumerState<_PatientDocumentCard> {
  bool _opening = false;

  Future<void> _open() async {
    setState(() => _opening = true);
    try {
      final download = await ref
          .read(recordsServiceProvider)
          .getDocumentDownload(widget.document.id);
      if (mounted) await openRecordUrl(context, download.fileUrl);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString())),
        );
      }
    } finally {
      if (mounted) setState(() => _opening = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final document = widget.document;
    return RecordCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  document.title,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              const SizedBox(width: 8),
              RecordChip(
                label: document.documentType.label,
                color: Theme.of(context).colorScheme.primary,
              ),
            ],
          ),
          RecordInfoRow(
            icon: Icons.insert_drive_file_outlined,
            label: 'File',
            value: document.fileName,
          ),
          RecordInfoRow(
            icon: Icons.event_outlined,
            label: 'Uploaded',
            value: formatRecordDate(document.uploadedAt),
          ),
          if (hasText(document.notes))
            RecordInfoRow(
              icon: Icons.notes_outlined,
              label: 'Notes',
              value: document.notes!,
            ),
          if (hasText(document.fileUrl)) ...[
            const SizedBox(height: 8),
            TextButton.icon(
              onPressed: _opening ? null : _open,
              icon: _opening
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.open_in_new_outlined),
              label: const Text('Open document'),
            ),
          ],
        ],
      ),
    );
  }
}

extension _PatientDocumentTypeUi on PatientDocumentType {
  String get label {
    return switch (this) {
      PatientDocumentType.report => 'Report',
      PatientDocumentType.prescription => 'Prescription',
      PatientDocumentType.labResult => 'Lab result',
      PatientDocumentType.scan => 'Scan',
      PatientDocumentType.other => 'Other',
    };
  }
}
