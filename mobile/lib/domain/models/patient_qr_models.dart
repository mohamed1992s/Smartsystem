import '../enums/enums.dart';

class PatientQr {
  final int patientId;
  final String qrPayload;
  final DateTime issuedAt;
  final DateTime? expiresAt;

  const PatientQr({
    required this.patientId,
    required this.qrPayload,
    required this.issuedAt,
    required this.expiresAt,
  });

  factory PatientQr.fromJson(Map<String, dynamic> json) => PatientQr(
        patientId: json['patientId'] as int,
        qrPayload: json['qrPayload'] as String? ?? '',
        issuedAt: DateTime.parse(json['issuedAt'] as String).toLocal(),
        expiresAt: json['expiresAt'] == null
            ? null
            : DateTime.parse(json['expiresAt'] as String).toLocal(),
      );
}

class ScannedPatient {
  final int patientId;
  final String fullName;
  final Gender gender;
  final DateTime dateOfBirth;
  final String phoneNumber;
  final String diagnosis;
  final ConditionLevel conditionLevel;
  final RiskLevel? latestRiskLevel;
  final DateTime? lastCheckInAt;
  final int openAlerts;
  final bool hasActivePlan;

  const ScannedPatient({
    required this.patientId,
    required this.fullName,
    required this.gender,
    required this.dateOfBirth,
    required this.phoneNumber,
    required this.diagnosis,
    required this.conditionLevel,
    required this.latestRiskLevel,
    required this.lastCheckInAt,
    required this.openAlerts,
    required this.hasActivePlan,
  });

  factory ScannedPatient.fromJson(Map<String, dynamic> json) => ScannedPatient(
        patientId: json['patientId'] as int,
        fullName: json['fullName'] as String? ?? '',
        gender: Gender.fromWire(json['gender']),
        dateOfBirth: DateTime.parse(json['dateOfBirth'] as String).toLocal(),
        phoneNumber: json['phoneNumber'] as String? ?? '',
        diagnosis: json['diagnosis'] as String? ?? '',
        conditionLevel: ConditionLevel.fromWire(json['conditionLevel']),
        latestRiskLevel: json['latestRiskLevel'] == null
            ? null
            : RiskLevel.fromWire(json['latestRiskLevel']),
        lastCheckInAt: json['lastCheckInAt'] == null
            ? null
            : DateTime.parse(json['lastCheckInAt'] as String).toLocal(),
        openAlerts: json['openAlerts'] as int? ?? 0,
        hasActivePlan: json['hasActivePlan'] as bool? ?? false,
      );
}
