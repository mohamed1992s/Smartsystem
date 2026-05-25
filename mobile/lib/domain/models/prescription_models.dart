class Prescription {
  Prescription({
    required this.prescriptionId,
    required this.doctorId,
    required this.patientId,
    required this.patientName,
    required this.issuedAt,
    required this.notes,
    required this.medications,
  });

  final int prescriptionId;
  final int doctorId;
  final int patientId;
  final String patientName;
  final DateTime issuedAt;
  final String notes;
  final List<MedicationSchedule> medications;

  factory Prescription.fromJson(Map<String, dynamic> j) => Prescription(
        prescriptionId: j['prescriptionId'] as int,
        doctorId: j['doctorId'] as int,
        patientId: j['patientId'] as int,
        patientName: j['patientName'] as String? ?? '',
        issuedAt: DateTime.parse(j['issuedAt'] as String),
        notes: j['notes'] as String? ?? '',
        medications: ((j['medications'] as List?) ?? const [])
            .cast<Map<String, dynamic>>()
            .map(MedicationSchedule.fromJson)
            .toList(),
      );
}

class MedicationSchedule {
  MedicationSchedule({
    required this.medicationScheduleId,
    required this.medicineName,
    required this.dosageAmount,
    required this.timesPerDay,
    required this.startDate,
    required this.endDate,
    required this.notes,
    required this.scheduledTimes,
  });

  final int medicationScheduleId;
  final String medicineName;
  final String dosageAmount;
  final int timesPerDay;
  final DateTime startDate;
  final DateTime endDate;
  final String notes;
  final List<DateTime> scheduledTimes;

  factory MedicationSchedule.fromJson(Map<String, dynamic> j) =>
      MedicationSchedule(
        medicationScheduleId: j['medicationScheduleId'] as int,
        medicineName: j['medicineName'] as String? ?? '',
        dosageAmount: j['dosageAmount'] as String? ?? '',
        timesPerDay: j['timesPerDay'] as int? ?? 0,
        startDate: DateTime.parse(j['startDate'] as String),
        endDate: DateTime.parse(j['endDate'] as String),
        notes: j['notes'] as String? ?? '',
        scheduledTimes: ((j['scheduledTimes'] as List?) ?? const [])
            .map((e) => DateTime.parse(e.toString()))
            .toList(),
      );
}

/// Body for `POST /api/prescriptions`.
class CreatePrescriptionRequest {
  CreatePrescriptionRequest({
    required this.patientId,
    required this.notes,
    required this.medications,
  });

  final int patientId;
  final String notes;
  final List<MedicationItemRequest> medications;

  Map<String, dynamic> toJson() => {
        'patientId': patientId,
        'notes': notes,
        'medications': medications.map((e) => e.toJson()).toList(),
      };
}

class MedicationItemRequest {
  MedicationItemRequest({
    required this.medicineName,
    required this.dosageAmount,
    required this.timesPerDay,
    required this.startDate,
    required this.endDate,
    this.notes = '',
  });

  final String medicineName;
  final String dosageAmount;
  final int timesPerDay;
  final DateTime startDate;
  final DateTime endDate;
  final String notes;

  Map<String, dynamic> toJson() => {
        'medicineName': medicineName,
        'dosageAmount': dosageAmount,
        'timesPerDay': timesPerDay,
        'startDate': startDate.toUtc().toIso8601String(),
        'endDate': endDate.toUtc().toIso8601String(),
        'notes': notes,
      };
}
