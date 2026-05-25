import '../enums/enums.dart';

class MedicationLog {
  final int medicationLogId;
  final int medicationDoseId;
  final int medicationScheduleId;
  final String medicineName;
  final String dosageAmount;
  final DateTime scheduledAt;
  final MedicationLogStatus status;
  final DateTime? actedAt;
  final String? notes;

  const MedicationLog({
    required this.medicationLogId,
    required this.medicationDoseId,
    required this.medicationScheduleId,
    required this.medicineName,
    required this.dosageAmount,
    required this.scheduledAt,
    required this.status,
    required this.actedAt,
    required this.notes,
  });

  factory MedicationLog.fromJson(Map<String, dynamic> json) => MedicationLog(
        medicationLogId: (json['medicationLogId'] as num).toInt(),
        medicationDoseId: (json['medicationDoseId'] as num).toInt(),
        medicationScheduleId: json['medicationScheduleId'] as int,
        medicineName: json['medicineName'] as String? ?? '',
        dosageAmount: json['dosageAmount'] as String? ?? '',
        scheduledAt: DateTime.parse(json['scheduledAt'] as String).toLocal(),
        status: MedicationLogStatus.fromWire(json['status']),
        actedAt: json['actedAt'] == null
            ? null
            : DateTime.parse(json['actedAt'] as String).toLocal(),
        notes: json['notes'] as String?,
      );
}

class MedicationAdherenceSummary {
  final int patientId;
  final int totalDoses;
  final int taken, skipped, delayed, missed, pending;
  final double adherencePercent;

  const MedicationAdherenceSummary({
    required this.patientId,
    required this.totalDoses,
    required this.taken,
    required this.skipped,
    required this.delayed,
    required this.missed,
    required this.pending,
    required this.adherencePercent,
  });

  factory MedicationAdherenceSummary.fromJson(Map<String, dynamic> json) =>
      MedicationAdherenceSummary(
        patientId: json['patientId'] as int,
        totalDoses: json['totalDoses'] as int? ?? 0,
        taken: json['taken'] as int? ?? 0,
        skipped: json['skipped'] as int? ?? 0,
        delayed: json['delayed'] as int? ?? 0,
        missed: json['missed'] as int? ?? 0,
        pending: json['pending'] as int? ?? 0,
        adherencePercent: (json['adherencePercent'] as num?)?.toDouble() ?? 0,
      );
}

class ScheduledFollowUp {
  final int followUpPlanId;
  final DateTime scheduledAt;
  final String title;
  final String body;

  const ScheduledFollowUp({
    required this.followUpPlanId,
    required this.scheduledAt,
    required this.title,
    required this.body,
  });

  factory ScheduledFollowUp.fromJson(Map<String, dynamic> json) =>
      ScheduledFollowUp(
        followUpPlanId: json['followUpPlanId'] as int,
        scheduledAt: DateTime.parse(json['scheduledAt'] as String).toLocal(),
        title: json['title'] as String? ?? 'Follow-up check-in',
        body: json['body'] as String? ?? '',
      );
}

class ScheduledMedicationDose {
  final int medicationDoseId;
  final int medicationScheduleId;
  final String medicineName;
  final String dosageAmount;
  final DateTime scheduledAt;

  const ScheduledMedicationDose({
    required this.medicationDoseId,
    required this.medicationScheduleId,
    required this.medicineName,
    required this.dosageAmount,
    required this.scheduledAt,
  });

  factory ScheduledMedicationDose.fromJson(Map<String, dynamic> json) =>
      ScheduledMedicationDose(
        medicationDoseId: (json['medicationDoseId'] as num).toInt(),
        medicationScheduleId: json['medicationScheduleId'] as int,
        medicineName: json['medicineName'] as String? ?? '',
        dosageAmount: json['dosageAmount'] as String? ?? '',
        scheduledAt: DateTime.parse(json['scheduledAt'] as String).toLocal(),
      );
}

class PatientScheduleSync {
  final int patientId;
  final DateTime generatedAt;
  final List<ScheduledFollowUp> followUps;
  final List<ScheduledMedicationDose> medications;

  const PatientScheduleSync({
    required this.patientId,
    required this.generatedAt,
    required this.followUps,
    required this.medications,
  });

  factory PatientScheduleSync.fromJson(Map<String, dynamic> json) =>
      PatientScheduleSync(
        patientId: json['patientId'] as int,
        generatedAt: DateTime.parse(json['generatedAt'] as String).toLocal(),
        followUps: (json['followUps'] as List?)
                ?.map((e) =>
                    ScheduledFollowUp.fromJson(e as Map<String, dynamic>))
                .toList() ??
            const [],
        medications: (json['medications'] as List?)
                ?.map((e) =>
                    ScheduledMedicationDose.fromJson(e as Map<String, dynamic>))
                .toList() ??
            const [],
      );
}
