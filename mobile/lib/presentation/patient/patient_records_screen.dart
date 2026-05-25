import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../l10n/l10n.dart';

/// "My Records" tab. A simple menu of medical-record categories backed by
/// the records API.
class PatientRecordsScreen extends ConsumerWidget {
  const PatientRecordsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final items = <_RecordItem>[
      _RecordItem(
        icon: Icons.description_outlined,
        color: const Color(0xFF1FA971),
        bg: const Color(0xFFE7F8F0),
        title: l10n.medicalHistory,
        onTap: () => context.push('/records/medical-history'),
      ),
      _RecordItem(
        icon: Icons.science_outlined,
        color: const Color(0xFF179863),
        bg: const Color(0xFFE7F8F0),
        title: l10n.labResults,
        onTap: () => context.push('/records/lab-results'),
      ),
      _RecordItem(
        icon: Icons.medication_outlined,
        color: const Color(0xFFFFB400),
        bg: const Color(0xFFFFF6E0),
        title: l10n.medications,
        onTap: () => context.push('/records/medications'),
      ),
      _RecordItem(
        icon: Icons.warning_amber_outlined,
        color: const Color(0xFFE07C00),
        bg: const Color(0xFFFFF1E0),
        title: l10n.allergies,
        onTap: () => context.push('/records/allergies'),
      ),
      _RecordItem(
        icon: Icons.favorite_border,
        color: const Color(0xFFD92D20),
        bg: const Color(0xFFFEE4E2),
        title: l10n.vitalSigns,
        onTap: () => context.push('/records/vital-signs'),
      ),
      _RecordItem(
        icon: Icons.folder_copy_outlined,
        color: const Color(0xFF1E88E5),
        bg: const Color(0xFFE0F0FE),
        title: l10n.documents,
        onTap: () => context.push('/records/documents'),
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text(l10n.myRecords),
      ),
      body: SafeArea(
        child: ListView.separated(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          itemCount: items.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (_, i) => _RecordTile(item: items[i]),
        ),
      ),
    );
  }
}

class _RecordItem {
  _RecordItem({
    required this.icon,
    required this.color,
    required this.bg,
    required this.title,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final Color bg;
  final String title;
  final VoidCallback onTap;
}

class _RecordTile extends StatelessWidget {
  const _RecordTile({required this.item});
  final _RecordItem item;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: item.onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFEDEFF3)),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: item.bg,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(item.icon, color: item.color, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  item.title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Icon(
                Directionality.of(context) == TextDirection.rtl
                    ? Icons.chevron_left
                    : Icons.chevron_right,
                color: const Color(0xFF98A2B3),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
