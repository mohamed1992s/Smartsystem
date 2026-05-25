import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/error/api_exception.dart';
import '../../core/providers.dart';
import '../../core/widgets/async_view.dart';
import '../../domain/models/prescription_models.dart';
import '../pharmacy/pharmacy_providers.dart';
import 'patient_providers.dart';

class PrescriptionsScreen extends ConsumerWidget {
  const PrescriptionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncList = ref.watch(patientPrescriptionsProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('My Prescriptions')),
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(patientPrescriptionsProvider),
        child: AsyncView(
          value: asyncList,
          onRetry: () => ref.invalidate(patientPrescriptionsProvider),
          data: (list) {
            if (list.isEmpty) {
              return const Center(
                child: Text('No prescriptions yet.'),
              );
            }
            return ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: list.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (_, i) => _PrescriptionCard(p: list[i]),
            );
          },
        ),
      ),
    );
  }
}

class _PrescriptionCard extends ConsumerStatefulWidget {
  const _PrescriptionCard({required this.p});
  final Prescription p;

  @override
  ConsumerState<_PrescriptionCard> createState() => _PrescriptionCardState();
}

class _PrescriptionCardState extends ConsumerState<_PrescriptionCard> {
  bool _busy = false;

  Future<void> _orderFromPrescription() async {
    setState(() => _busy = true);
    try {
      final orderId = await ref
          .read(pharmacyApiServiceProvider)
          .createOrderFromPrescription(widget.p.prescriptionId);
      ref.invalidate(patientPharmacyOrdersProvider);
      if (mounted) context.push('/pharmacy/orders/$orderId');
    } on ApiException catch (e) {
      _show(e.message);
    } catch (e) {
      _show(e.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _show(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final df = DateFormat('MMM d, y');
    final p = widget.p;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.receipt_long_outlined),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Issued ${df.format(p.issuedAt.toLocal())}',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
              ],
            ),
            if (p.notes.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(p.notes),
            ],
            const SizedBox(height: 12),
            for (final m in p.medications) _MedicationTile(m: m),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _busy ? null : _orderFromPrescription,
              icon: _busy
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.local_pharmacy_outlined),
              label: const Text('Order from prescription'),
            ),
          ],
        ),
      ),
    );
  }
}

class _MedicationTile extends StatelessWidget {
  const _MedicationTile({required this.m});
  final MedicationSchedule m;

  @override
  Widget build(BuildContext context) {
    final df = DateFormat('MMM d');
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          const Icon(Icons.medication_outlined, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${m.medicineName} • ${m.dosageAmount}',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                Text(
                  '${m.timesPerDay}× / day · '
                  '${df.format(m.startDate.toLocal())} → ${df.format(m.endDate.toLocal())}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
