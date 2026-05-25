import 'package:flutter/material.dart';

import '../../domain/models/blood_request_model.dart';

class BloodTypeBadge extends StatelessWidget {
  const BloodTypeBadge(
      {super.key, required this.bloodType, this.large = false});

  final String bloodType;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.error;
    return Container(
      width: large ? 58 : 42,
      height: large ? 58 : 42,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        shape: BoxShape.circle,
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Text(
        bloodType,
        style: TextStyle(
          color: color,
          fontSize: large ? 18 : 14,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}

class LowStockChip extends StatelessWidget {
  const LowStockChip({super.key});

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.error;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        'Low stock',
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class BloodStatusChip extends StatelessWidget {
  const BloodStatusChip({super.key, required this.status});

  final BloodRequestStatus status;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = switch (status) {
      BloodRequestStatus.pending => Colors.orange.shade700,
      BloodRequestStatus.approved => scheme.primary,
      BloodRequestStatus.rejected => scheme.error,
      BloodRequestStatus.fulfilled => Colors.green.shade700,
      BloodRequestStatus.cancelled => scheme.onSurfaceVariant,
    };
    return _Chip(label: status.wire, color: color);
  }
}

class BloodUrgencyChip extends StatelessWidget {
  const BloodUrgencyChip({super.key, required this.urgency});

  final BloodRequestUrgency urgency;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = switch (urgency) {
      BloodRequestUrgency.normal => scheme.primary,
      BloodRequestUrgency.urgent => Colors.deepOrange,
      BloodRequestUrgency.critical => scheme.error,
    };
    return _Chip(label: urgency.wire, color: color);
  }
}

class BloodEmptyState extends StatelessWidget {
  const BloodEmptyState({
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
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 42, color: scheme.error),
                const SizedBox(height: 10),
                Text(title, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 4),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: scheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}
