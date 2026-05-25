import '../../core/network/api_client.dart';
import '../../domain/models/follow_up_models.dart';

/// Maps the routes exposed by `FollowUpsController`.
class FollowUpService {
  FollowUpService(this._client);
  final ApiClient _client;

  // ─────────── Doctor ───────────

  Future<FollowUpPlan> createPlan(CreateFollowUpPlanRequest req) =>
      _client.postJson(
        '/api/followups',
        body: req.toJson(),
        fromJson: (d) => FollowUpPlan.fromJson(d as Map<String, dynamic>),
      );

  Future<void> pausePlan(int planId) => _client.postJson<void>(
        '/api/followups/$planId/pause',
        fromJson: (_) {},
      );

  Future<void> resumePlan(int planId) => _client.postJson<void>(
        '/api/followups/$planId/resume',
        fromJson: (_) {},
      );

  Future<void> endPlan(int planId) => _client.postJson<void>(
        '/api/followups/$planId/end',
        fromJson: (_) {},
      );

  Future<List<FollowUpPlan>> myPlans() => _client.getJson(
        '/api/followups/mine',
        fromJson: (d) => (d as List)
            .cast<Map<String, dynamic>>()
            .map(FollowUpPlan.fromJson)
            .toList(),
      );

  Future<FollowUpPlan?> activePlanForPatient(int patientId) => _client.getJson(
        '/api/followups/patient/$patientId/active',
        fromJson: (d) =>
            d == null ? null : FollowUpPlan.fromJson(d as Map<String, dynamic>),
      );

  Future<List<FollowUpResponse>> patientResponses(
    int patientId, {
    int take = 50,
  }) =>
      _client.getJson(
        '/api/followups/patient/$patientId/responses',
        query: {'take': take},
        fromJson: (d) => (d as List)
            .cast<Map<String, dynamic>>()
            .map(FollowUpResponse.fromJson)
            .toList(),
      );

  // ─────────── Patient ───────────

  Future<FollowUpPlan?> myActivePlan() => _client.getJson(
        '/api/followups/active',
        fromJson: (d) =>
            d == null ? null : FollowUpPlan.fromJson(d as Map<String, dynamic>),
      );

  Future<FollowUpResponse> submitResponse(
    SubmitFollowUpResponseRequest req,
  ) =>
      _client.postJson(
        '/api/followups/responses',
        body: req.toJson(),
        fromJson: (d) => FollowUpResponse.fromJson(d as Map<String, dynamic>),
      );

  Future<List<FollowUpResponse>> myHistory({int take = 50}) => _client.getJson(
        '/api/followups/responses',
        query: {'take': take},
        fromJson: (d) => (d as List)
            .cast<Map<String, dynamic>>()
            .map(FollowUpResponse.fromJson)
            .toList(),
      );

  // ─────────── Family ───────────

  Future<FollowUpResponse> submitByFamily(
    SubmitFollowUpResponseRequest req,
  ) =>
      _client.postJson(
        '/api/followups/responses/by-family',
        body: req.toJson(),
        fromJson: (d) => FollowUpResponse.fromJson(d as Map<String, dynamic>),
      );
}
