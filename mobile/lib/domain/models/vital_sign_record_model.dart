class VitalSignRecord {
  VitalSignRecord({
    required this.id,
    required this.patientId,
    required this.recordedAt,
    required this.createdAt,
    this.bloodPressureSystolic,
    this.bloodPressureDiastolic,
    this.heartRate,
    this.temperature,
    this.oxygenSaturation,
    this.weight,
    this.height,
    this.notes,
  });

  final int id;
  final int patientId;
  final int? bloodPressureSystolic;
  final int? bloodPressureDiastolic;
  final int? heartRate;
  final double? temperature;
  final double? oxygenSaturation;
  final double? weight;
  final double? height;
  final DateTime recordedAt;
  final String? notes;
  final DateTime createdAt;

  factory VitalSignRecord.fromJson(Map<String, dynamic> j) {
    return VitalSignRecord(
      id: (j['id'] as num).toInt(),
      patientId: (j['patientId'] as num).toInt(),
      bloodPressureSystolic: _int(j['bloodPressureSystolic']),
      bloodPressureDiastolic: _int(j['bloodPressureDiastolic']),
      heartRate: _int(j['heartRate']),
      temperature: _double(j['temperature']),
      oxygenSaturation: _double(j['oxygenSaturation']),
      weight: _double(j['weight']),
      height: _double(j['height']),
      recordedAt: DateTime.parse(j['recordedAt'] as String),
      notes: j['notes'] as String?,
      createdAt: DateTime.parse(j['createdAt'] as String),
    );
  }
}

int? _int(Object? value) {
  if (value == null) return null;
  if (value is num) return value.toInt();
  return int.tryParse(value.toString());
}

double? _double(Object? value) {
  if (value == null) return null;
  if (value is num) return value.toDouble();
  return double.tryParse(value.toString());
}
