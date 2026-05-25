import '../../core/network/api_client.dart';
import '../../domain/enums/enums.dart';
import '../../domain/models/emergency_models.dart';

class EmergencyService {
  EmergencyService(this._client);
  final ApiClient _client;

  Future<List<EmergencyIncident>> active() => _client.getJson(
        '/api/emergencies/active',
        fromJson: (d) => (d as List)
            .cast<Map<String, dynamic>>()
            .map(EmergencyIncident.fromJson)
            .toList(),
      );

  Future<EmergencyIncident> trigger({
    EmergencyTriageLevel triageLevel = EmergencyTriageLevel.red,
    String? reason,
  }) =>
      _client.postJson(
        '/api/emergencies/trigger',
        body: {
          'triageLevel': triageLevel.wire,
          'reason': reason,
        },
        fromJson: (d) => EmergencyIncident.fromJson(d as Map<String, dynamic>),
      );

  Future<EmergencyIncident> acknowledge(String emergencyId) => _client.postJson(
        '/api/emergencies/$emergencyId/acknowledge',
        fromJson: (d) => EmergencyIncident.fromJson(d as Map<String, dynamic>),
      );

  Future<EmergencyIncident> resolve(String emergencyId, {String? notes}) =>
      _client.postJson(
        '/api/emergencies/$emergencyId/resolve',
        body: {'notes': notes},
        fromJson: (d) => EmergencyIncident.fromJson(d as Map<String, dynamic>),
      );
}
