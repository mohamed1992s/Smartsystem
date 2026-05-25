import '../../core/network/api_client.dart';
import '../../domain/models/allergy_record_model.dart';
import '../../domain/models/lab_result_model.dart';
import '../../domain/models/medical_history_model.dart';
import '../../domain/models/medication_record_model.dart';
import '../../domain/models/patient_document_model.dart';
import '../../domain/models/vital_sign_record_model.dart';

class RecordsService {
  RecordsService(this._client);
  final ApiClient _client;

  Future<List<MedicalHistoryRecord>> getMedicalHistory() => _client.getJson(
        '/api/records/medical-history',
        fromJson: (d) => _list(d, MedicalHistoryRecord.fromJson),
      );

  Future<List<LabResult>> getLabResults() => _client.getJson(
        '/api/records/lab-results',
        fromJson: (d) => _list(d, LabResult.fromJson),
      );

  Future<List<MedicationRecord>> getMedications() => _client.getJson(
        '/api/records/medications',
        fromJson: (d) => _list(d, MedicationRecord.fromJson),
      );

  Future<List<AllergyRecord>> getAllergies() => _client.getJson(
        '/api/records/allergies',
        fromJson: (d) => _list(d, AllergyRecord.fromJson),
      );

  Future<List<VitalSignRecord>> getVitalSigns() => _client.getJson(
        '/api/records/vital-signs',
        fromJson: (d) => _list(d, VitalSignRecord.fromJson),
      );

  Future<List<PatientDocument>> getDocuments() => _client.getJson(
        '/api/records/documents',
        fromJson: (d) => _list(d, PatientDocument.fromJson),
      );

  Future<PatientDocumentDownload> getDocumentDownload(int documentId) {
    return _client.getJson(
      '/api/records/documents/$documentId/download',
      fromJson: (d) =>
          PatientDocumentDownload.fromJson(d as Map<String, dynamic>),
    );
  }

  List<T> _list<T>(Object? data, T Function(Map<String, dynamic>) fromJson) {
    final raw = data is Map<String, dynamic> ? data['items'] : data;
    final list = raw is List ? raw : const [];
    return list
        .cast<Map<String, dynamic>>()
        .map(fromJson)
        .toList(growable: false);
  }
}
