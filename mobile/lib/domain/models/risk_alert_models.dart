import '../enums/enums.dart';

class RiskAlert {
  final int riskAlertId;
  final int patientId;
  final String patientName;
  final AlertType type;
  final AlertSeverity severity;
  final RiskLevel riskLevel;
  final String message;
  final DateTime raisedAt;
  final bool acknowledged;
  final DateTime? acknowledgedAt;
  final bool resolved;
  final DateTime? resolvedAt;

  const RiskAlert({
    required this.riskAlertId,
    required this.patientId,
    required this.patientName,
    required this.type,
    required this.severity,
    required this.riskLevel,
    required this.message,
    required this.raisedAt,
    required this.acknowledged,
    required this.acknowledgedAt,
    required this.resolved,
    required this.resolvedAt,
  });

  factory RiskAlert.fromJson(Map<String, dynamic> json) => RiskAlert(
        riskAlertId: (json['riskAlertId'] as num).toInt(),
        patientId: json['patientId'] as int,
        patientName: json['patientName'] as String? ?? '',
        type: AlertType.fromWire(json['type']),
        severity: AlertSeverity.fromWire(json['severity']),
        riskLevel: RiskLevel.fromWire(json['riskLevel']),
        message: json['message'] as String? ?? '',
        raisedAt: DateTime.parse(json['raisedAt'] as String).toLocal(),
        acknowledged: json['acknowledged'] as bool? ?? false,
        acknowledgedAt: json['acknowledgedAt'] == null
            ? null
            : DateTime.parse(json['acknowledgedAt'] as String).toLocal(),
        resolved: json['resolved'] as bool? ?? false,
        resolvedAt: json['resolvedAt'] == null
            ? null
            : DateTime.parse(json['resolvedAt'] as String).toLocal(),
      );
}

class DoctorDashboardPatient {
  final int patientId;
  final String fullName;
  final RiskLevel riskLevel;
  final ConditionLevel conditionLevel;
  final int openAlerts;
  final DateTime? lastCheckInAt;
  final PatientResponseStatus? lastStatus;
  final DateTime? nextPromptAt;
  final bool hasActivePlan;

  const DoctorDashboardPatient({
    required this.patientId,
    required this.fullName,
    required this.riskLevel,
    required this.conditionLevel,
    required this.openAlerts,
    required this.lastCheckInAt,
    required this.lastStatus,
    required this.nextPromptAt,
    required this.hasActivePlan,
  });

  factory DoctorDashboardPatient.fromJson(Map<String, dynamic> json) =>
      DoctorDashboardPatient(
        patientId: json['patientId'] as int,
        fullName: json['fullName'] as String? ?? '',
        riskLevel: RiskLevel.fromWire(json['riskLevel']),
        conditionLevel: ConditionLevel.fromWire(json['conditionLevel']),
        openAlerts: json['openAlerts'] as int? ?? 0,
        lastCheckInAt: json['lastCheckInAt'] == null
            ? null
            : DateTime.parse(json['lastCheckInAt'] as String).toLocal(),
        lastStatus: json['lastStatus'] == null
            ? null
            : PatientResponseStatus.fromWire(json['lastStatus']),
        nextPromptAt: json['nextPromptAt'] == null
            ? null
            : DateTime.parse(json['nextPromptAt'] as String).toLocal(),
        hasActivePlan: json['hasActivePlan'] as bool? ?? false,
      );
}
