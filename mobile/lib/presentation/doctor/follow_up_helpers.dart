import 'package:flutter/material.dart';

import '../../domain/enums/enums.dart';

/// Maps a [RiskLevel] to the brand color the design system requires.
Color riskColor(RiskLevel level) {
  switch (level) {
    case RiskLevel.stable:
      return Colors.green.shade600;
    case RiskLevel.moderate:
      return Colors.orange.shade700;
    case RiskLevel.critical:
      return Colors.red.shade700;
  }
}

/// Same color mapping but for the [ConditionLevel] (Stable / Medium / Critical).
Color conditionColor(ConditionLevel level) {
  switch (level) {
    case ConditionLevel.stable:
      return Colors.green.shade600;
    case ConditionLevel.medium:
      return Colors.orange.shade700;
    case ConditionLevel.critical:
      return Colors.red.shade700;
  }
}

Color severityColor(AlertSeverity s) {
  switch (s) {
    case AlertSeverity.info:
      return Colors.blueGrey.shade600;
    case AlertSeverity.warning:
      return Colors.orange.shade700;
    case AlertSeverity.critical:
      return Colors.red.shade700;
  }
}

/// Compact, capsule-style chip used to show risk / condition / severity.
class RiskChip extends StatelessWidget {
  const RiskChip({super.key, required this.label, required this.color});
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 180),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.45)),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.2,
        ),
      ),
    );
  }
}
