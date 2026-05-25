import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../domain/models/medicine_model.dart';
import '../../domain/models/pharmacy_order_model.dart';

final _moneyFormat = NumberFormat.currency(symbol: 'EGP ', decimalDigits: 2);

String formatMoney(num value) => _moneyFormat.format(value);

Color pharmacyStatusColor(PharmacyOrderStatus status) {
  return switch (status) {
    PharmacyOrderStatus.pending => const Color(0xFFF79009),
    PharmacyOrderStatus.approved => const Color(0xFF0078E7),
    PharmacyOrderStatus.preparing => const Color(0xFF7A5AF8),
    PharmacyOrderStatus.readyForPickup => const Color(0xFF0E9384),
    PharmacyOrderStatus.completed => const Color(0xFF12B76A),
    PharmacyOrderStatus.rejected => const Color(0xFFD92D20),
    PharmacyOrderStatus.cancelled => const Color(0xFFD92D20),
  };
}

class PharmacyStatusChip extends StatelessWidget {
  const PharmacyStatusChip({super.key, required this.status});

  final PharmacyOrderStatus status;

  @override
  Widget build(BuildContext context) {
    final color = pharmacyStatusColor(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        status.label,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w700,
          fontSize: 12,
        ),
      ),
    );
  }
}

class MedicineCard extends StatelessWidget {
  const MedicineCard({
    super.key,
    required this.medicine,
    this.onTap,
    this.trailing,
  });

  final Medicine medicine;
  final VoidCallback? onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final theme = Theme.of(context);
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: scheme.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.medication_outlined,
                  color: scheme.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      medicine.displayName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      [
                        if (medicine.dosageForm.isNotEmpty) medicine.dosageForm,
                        if (medicine.strength.isNotEmpty) medicine.strength,
                      ].join(' - '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall,
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        _SmallPill(
                          text: medicine.isInStock
                              ? 'Stock ${medicine.stockQuantity}'
                              : 'Out of stock',
                          color: medicine.isInStock
                              ? const Color(0xFF12B76A)
                              : const Color(0xFFD92D20),
                        ),
                        if (medicine.requiresPrescription)
                          const _SmallPill(
                            text: 'Prescription',
                            color: Color(0xFF0078E7),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              trailing ??
                  Text(
                    formatMoney(medicine.price),
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SmallPill extends StatelessWidget {
  const _SmallPill({required this.text, required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class PharmacyEmptyState extends StatelessWidget {
  const PharmacyEmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
  });

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: scheme.primary.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: scheme.primary, size: 32),
            ),
            const SizedBox(height: 14),
            Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 6),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}
