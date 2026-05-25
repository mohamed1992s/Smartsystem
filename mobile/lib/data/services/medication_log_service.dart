import '../../core/network/api_client.dart';
import '../../domain/enums/enums.dart';
import '../../domain/models/medication_log_models.dart';

/// Maps the routes exposed by `MedicationLogsController`.
class MedicationLogService {
  MedicationLogService(this._client);
  final ApiClient _client;

  Future<MedicationLog> mark({
    required int medicationDoseId,
    MedicationLogStatus status = MedicationLogStatus.taken,
    String? notes,
  }) =>
      _client.postJson(
        '/api/medicationlogs/mark',
        body: {
          'medicationDoseId': medicationDoseId,
          'status': status.wire,
          'notes': notes,
        },
        fromJson: (d) => MedicationLog.fromJson(d as Map<String, dynamic>),
      );

  Future<List<MedicationLog>> today() => _client.getJson(
        '/api/medicationlogs/today',
        fromJson: (d) => (d as List)
            .cast<Map<String, dynamic>>()
            .map(MedicationLog.fromJson)
            .toList(),
      );

  Future<List<MedicationLog>> history({int take = 100}) => _client.getJson(
        '/api/medicationlogs/history',
        query: {'take': take},
        fromJson: (d) => (d as List)
            .cast<Map<String, dynamic>>()
            .map(MedicationLog.fromJson)
            .toList(),
      );

  Future<MedicationAdherenceSummary> summary({int days = 7}) => _client.getJson(
        '/api/medicationlogs/summary',
        query: {'days': days},
        fromJson: (d) =>
            MedicationAdherenceSummary.fromJson(d as Map<String, dynamic>),
      );

  Future<MedicationAdherenceSummary> summaryForPatient(
    int patientId, {
    int days = 7,
  }) =>
      _client.getJson(
        '/api/medicationlogs/patient/$patientId/summary',
        query: {'days': days},
        fromJson: (d) =>
            MedicationAdherenceSummary.fromJson(d as Map<String, dynamic>),
      );

  Future<List<MedicationLog>> todayForPatient(int patientId) => _client.getJson(
        '/api/medicationlogs/patient/$patientId/today',
        fromJson: (d) => (d as List)
            .cast<Map<String, dynamic>>()
            .map(MedicationLog.fromJson)
            .toList(),
      );
}
