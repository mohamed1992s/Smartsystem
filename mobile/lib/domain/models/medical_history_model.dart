class MedicalHistoryRecord {
  MedicalHistoryRecord({
    required this.id,
    required this.patientId,
    required this.title,
    required this.description,
    required this.diagnosis,
    required this.visitDate,
    required this.createdAt,
    required this.updatedAt,
    this.doctorName,
    this.notes,
  });

  final int id;
  final int patientId;
  final String title;
  final String description;
  final String diagnosis;
  final String? doctorName;
  final DateTime visitDate;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  factory MedicalHistoryRecord.fromJson(Map<String, dynamic> j) {
    return MedicalHistoryRecord(
      id: (j['id'] as num).toInt(),
      patientId: (j['patientId'] as num).toInt(),
      title: j['title'] as String? ?? '',
      description: j['description'] as String? ?? '',
      diagnosis: j['diagnosis'] as String? ?? '',
      doctorName: j['doctorName'] as String?,
      visitDate: DateTime.parse(j['visitDate'] as String),
      notes: j['notes'] as String?,
      createdAt: DateTime.parse(j['createdAt'] as String),
      updatedAt: DateTime.parse(j['updatedAt'] as String),
    );
  }
}
