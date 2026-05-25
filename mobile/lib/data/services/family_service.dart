import '../../core/network/api_client.dart';
import '../../domain/enums/enums.dart';
import '../../domain/models/appointment_models.dart';
import '../../domain/models/family_models.dart';
import '../../domain/models/patient_models.dart';
import '../../domain/models/prescription_models.dart';

class FamilyService {
  FamilyService(this._client);
  final ApiClient _client;

  Future<FamilyPatientView> getLinkedPatient() => _client.getJson(
        '/api/family/patient',
        fromJson: (d) => FamilyPatientView.fromJson(d as Map<String, dynamic>),
      );

  Future<List<Prescription>> getPrescriptions() => _client.getJson(
        '/api/family/prescriptions',
        fromJson: (d) => (d as List)
            .cast<Map<String, dynamic>>()
            .map(Prescription.fromJson)
            .toList(),
      );

  Future<List<Appointment>> getAppointments() => _client.getJson(
        '/api/family/appointments',
        fromJson: (d) => (d as List)
            .cast<Map<String, dynamic>>()
            .map(Appointment.fromJson)
            .toList(),
      );

  Future<List<PatientResponseHistory>> getResponses({int take = 100}) =>
      _client.getJson(
        '/api/family/responses',
        query: {'take': take},
        fromJson: (d) => (d as List)
            .cast<Map<String, dynamic>>()
            .map(PatientResponseHistory.fromJson)
            .toList(),
      );

  Future<void> submitResponse({
    required PatientResponseStatus status,
    String? comment,
  }) =>
      _client.postJson<void>(
        '/api/family/response',
        body: {
          'status': status.wire,
          'comment': comment,
        },
        fromJson: (_) {},
      );
}
