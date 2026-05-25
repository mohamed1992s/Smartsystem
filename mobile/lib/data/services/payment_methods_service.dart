import '../../core/network/api_client.dart';
import '../../domain/models/profile_menu_models.dart';

class PaymentMethodsService {
  PaymentMethodsService(this._client);
  final ApiClient _client;

  Future<List<PaymentMethod>> list() => _client.getJson(
        '/api/payment-methods',
        fromJson: (data) => (data as List)
            .cast<Map<String, dynamic>>()
            .map(PaymentMethod.fromJson)
            .toList(),
      );

  Future<PaymentMethod> add(CreatePaymentMethodRequest request) =>
      _client.postJson(
        '/api/payment-methods',
        body: request.toJson(),
        fromJson: (data) =>
            PaymentMethod.fromJson(data as Map<String, dynamic>),
      );

  Future<void> delete(int id) => _client.deleteJson(
        '/api/payment-methods/$id',
        fromJson: (_) {},
      );

  Future<void> setDefault(int id) => _client.patchJson(
        '/api/payment-methods/$id/set-default',
        fromJson: (_) {},
      );
}
