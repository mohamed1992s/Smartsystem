import '../../core/network/api_client.dart';
import '../../domain/models/risk_alert_models.dart';

/// Maps the routes exposed by `AlertsController`.
class AlertService {
  AlertService(this._client);
  final ApiClient _client;

  Future<List<RiskAlert>> mine({bool onlyOpen = true}) => _client.getJson(
        '/api/alerts/mine',
        query: {'onlyOpen': onlyOpen},
        fromJson: (d) => (d as List)
            .cast<Map<String, dynamic>>()
            .map(RiskAlert.fromJson)
            .toList(),
      );

  Future<List<RiskAlert>> forPatient(int patientId) => _client.getJson(
        '/api/alerts/patient/$patientId',
        fromJson: (d) => (d as List)
            .cast<Map<String, dynamic>>()
            .map(RiskAlert.fromJson)
            .toList(),
      );

  Future<void> acknowledge(int alertId) => _client.postJson<void>(
        '/api/alerts/$alertId/acknowledge',
        fromJson: (_) {},
      );

  Future<void> resolve(int alertId, {String? notes}) => _client.postJson<void>(
        '/api/alerts/$alertId/resolve',
        body: {'notes': notes},
        fromJson: (_) {},
      );

  Future<List<DoctorDashboardPatient>> dashboard() => _client.getJson(
        '/api/alerts/dashboard',
        fromJson: (d) => (d as List)
            .cast<Map<String, dynamic>>()
            .map(DoctorDashboardPatient.fromJson)
            .toList(),
      );
}
