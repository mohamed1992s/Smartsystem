enum LabResultStatus { normal, high, low, critical, pending }

class LabResult {
  LabResult({
    required this.id,
    required this.patientId,
    required this.testName,
    required this.resultValue,
    required this.status,
    required this.testDate,
    required this.createdAt,
    this.unit,
    this.referenceRange,
    this.labName,
    this.notes,
    this.attachmentUrl,
  });

  final int id;
  final int patientId;
  final String testName;
  final String resultValue;
  final String? unit;
  final String? referenceRange;
  final LabResultStatus status;
  final String? labName;
  final DateTime testDate;
  final String? notes;
  final String? attachmentUrl;
  final DateTime createdAt;

  factory LabResult.fromJson(Map<String, dynamic> j) {
    return LabResult(
      id: (j['id'] as num).toInt(),
      patientId: (j['patientId'] as num).toInt(),
      testName: j['testName'] as String? ?? '',
      resultValue: j['resultValue'] as String? ?? '',
      unit: j['unit'] as String?,
      referenceRange: j['referenceRange'] as String?,
      status: _status(j['status']),
      labName: j['labName'] as String?,
      testDate: DateTime.parse(j['testDate'] as String),
      notes: j['notes'] as String?,
      attachmentUrl: j['attachmentUrl'] as String?,
      createdAt: DateTime.parse(j['createdAt'] as String),
    );
  }
}

LabResultStatus _status(Object? value) {
  if (value is num) {
    return switch (value.toInt()) {
      1 => LabResultStatus.normal,
      2 => LabResultStatus.high,
      3 => LabResultStatus.low,
      4 => LabResultStatus.critical,
      _ => LabResultStatus.pending,
    };
  }

  return switch (value?.toString().toLowerCase()) {
    'normal' => LabResultStatus.normal,
    'high' => LabResultStatus.high,
    'low' => LabResultStatus.low,
    'critical' => LabResultStatus.critical,
    _ => LabResultStatus.pending,
  };
}
