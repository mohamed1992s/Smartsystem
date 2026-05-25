import '../../core/network/api_client.dart';
import '../../domain/models/patient_qr_models.dart';

/// Maps the routes exposed by `PatientsQrController`.
class PatientQrService {
  PatientQrService(this._client);
  final ApiClient _client;

  Future<PatientQr> mine() => _client.getJson(
        '/api/patientsqr/me',
        fromJson: (d) => PatientQr.fromJson(d as Map<String, dynamic>),
      );

  Future<ScannedPatient> scan(String qrPayload) => _client.postJson(
        '/api/patientsqr/scan',
        body: {'qrPayload': qrPayload},
        fromJson: (d) => ScannedPatient.fromJson(d as Map<String, dynamic>),
      );

  Future<void> revoke(int patientId) => _client.postJson<void>(
        '/api/patientsqr/$patientId/revoke',
        fromJson: (_) {},
      );
}
