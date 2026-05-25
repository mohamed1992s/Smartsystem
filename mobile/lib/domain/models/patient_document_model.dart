enum PatientDocumentType { report, prescription, labResult, scan, other }

class PatientDocument {
  PatientDocument({
    required this.id,
    required this.patientId,
    required this.title,
    required this.documentType,
    required this.fileName,
    required this.fileUrl,
    required this.uploadedAt,
    this.uploadedByUserId,
    this.notes,
  });

  final int id;
  final int patientId;
  final String title;
  final PatientDocumentType documentType;
  final String fileName;
  final String fileUrl;
  final DateTime uploadedAt;
  final String? uploadedByUserId;
  final String? notes;

  factory PatientDocument.fromJson(Map<String, dynamic> j) {
    return PatientDocument(
      id: (j['id'] as num).toInt(),
      patientId: (j['patientId'] as num).toInt(),
      title: j['title'] as String? ?? '',
      documentType: _type(j['documentType']),
      fileName: j['fileName'] as String? ?? '',
      fileUrl: j['fileUrl'] as String? ?? '',
      uploadedAt: DateTime.parse(j['uploadedAt'] as String),
      uploadedByUserId: j['uploadedByUserId'] as String?,
      notes: j['notes'] as String?,
    );
  }
}

class PatientDocumentDownload {
  PatientDocumentDownload({
    required this.id,
    required this.fileName,
    required this.fileUrl,
  });

  final int id;
  final String fileName;
  final String fileUrl;

  factory PatientDocumentDownload.fromJson(Map<String, dynamic> j) {
    return PatientDocumentDownload(
      id: (j['id'] as num).toInt(),
      fileName: j['fileName'] as String? ?? '',
      fileUrl: j['fileUrl'] as String? ?? '',
    );
  }
}

PatientDocumentType _type(Object? value) {
  if (value is num) {
    return switch (value.toInt()) {
      1 => PatientDocumentType.report,
      2 => PatientDocumentType.prescription,
      3 => PatientDocumentType.labResult,
      4 => PatientDocumentType.scan,
      _ => PatientDocumentType.other,
    };
  }

  return switch (value?.toString().toLowerCase()) {
    'report' => PatientDocumentType.report,
    'prescription' => PatientDocumentType.prescription,
    'labresult' ||
    'lab_result' ||
    'lab result' =>
      PatientDocumentType.labResult,
    'scan' => PatientDocumentType.scan,
    _ => PatientDocumentType.other,
  };
}
