import '../../core/network/api_client.dart';
import '../../domain/models/medication_log_models.dart';

/// Maps the routes exposed by `SchedulesController`.
class ScheduleSyncService {
  ScheduleSyncService(this._client);
  final ApiClient _client;

  Future<PatientScheduleSync> me({int days = 7}) => _client.getJson(
        '/api/schedules/me',
        query: {'days': days},
        fromJson: (d) =>
            PatientScheduleSync.fromJson(d as Map<String, dynamic>),
      );

  Future<PatientScheduleSync> forPatient(int patientId, {int days = 7}) =>
      _client.getJson(
        '/api/schedules/patient/$patientId',
        query: {'days': days},
        fromJson: (d) =>
            PatientScheduleSync.fromJson(d as Map<String, dynamic>),
      );
}
