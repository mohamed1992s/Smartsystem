class MedicationRecord {
  MedicationRecord({
    required this.id,
    required this.patientId,
    required this.medicineName,
    required this.dosage,
    required this.frequency,
    required this.startDate,
    required this.isActive,
    required this.createdAt,
    this.endDate,
    this.instructions,
    this.prescribedBy,
  });

  final int id;
  final int patientId;
  final String medicineName;
  final String dosage;
  final String frequency;
  final DateTime startDate;
  final DateTime? endDate;
  final String? instructions;
  final String? prescribedBy;
  final bool isActive;
  final DateTime createdAt;

  factory MedicationRecord.fromJson(Map<String, dynamic> j) {
    return MedicationRecord(
      id: (j['id'] as num).toInt(),
      patientId: (j['patientId'] as num).toInt(),
      medicineName: j['medicineName'] as String? ?? '',
      dosage: j['dosage'] as String? ?? '',
      frequency: j['frequency'] as String? ?? '',
      startDate: DateTime.parse(j['startDate'] as String),
      endDate: _date(j['endDate']),
      instructions: j['instructions'] as String?,
      prescribedBy: j['prescribedBy'] as String?,
      isActive: j['isActive'] as bool? ?? false,
      createdAt: DateTime.parse(j['createdAt'] as String),
    );
  }
}

DateTime? _date(Object? value) {
  if (value == null) return null;
  return DateTime.tryParse(value.toString());
}
