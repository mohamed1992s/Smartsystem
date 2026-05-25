enum AllergySeverity { mild, moderate, severe }

class AllergyRecord {
  AllergyRecord({
    required this.id,
    required this.patientId,
    required this.allergen,
    required this.reaction,
    required this.severity,
    required this.recordedAt,
    required this.createdAt,
    this.notes,
  });

  final int id;
  final int patientId;
  final String allergen;
  final String reaction;
  final AllergySeverity severity;
  final String? notes;
  final DateTime recordedAt;
  final DateTime createdAt;

  factory AllergyRecord.fromJson(Map<String, dynamic> j) {
    return AllergyRecord(
      id: (j['id'] as num).toInt(),
      patientId: (j['patientId'] as num).toInt(),
      allergen: j['allergen'] as String? ?? '',
      reaction: j['reaction'] as String? ?? '',
      severity: _severity(j['severity']),
      notes: j['notes'] as String?,
      recordedAt: DateTime.parse(j['recordedAt'] as String),
      createdAt: DateTime.parse(j['createdAt'] as String),
    );
  }
}

AllergySeverity _severity(Object? value) {
  if (value is num) {
    return switch (value.toInt()) {
      2 => AllergySeverity.moderate,
      3 => AllergySeverity.severe,
      _ => AllergySeverity.mild,
    };
  }

  return switch (value?.toString().toLowerCase()) {
    'moderate' => AllergySeverity.moderate,
    'severe' => AllergySeverity.severe,
    _ => AllergySeverity.mild,
  };
}
