import '../../core/network/api_client.dart';
import '../../domain/models/blood_donation_model.dart';
import '../../domain/models/blood_inventory_model.dart';
import '../../domain/models/blood_request_model.dart';

class BloodBankService {
  BloodBankService(this._client);
  final ApiClient _client;

  Future<List<BloodInventory>> getBloodInventory() {
    return _client.getJson<List<BloodInventory>>(
      '/api/blood-bank/inventory',
      fromJson: (data) => _asList(data).map(BloodInventory.fromJson).toList(),
    );
  }

  Future<BloodInventory> getBloodInventoryByType(String bloodType) {
    return _client.getJson<BloodInventory>(
      '/api/blood-bank/inventory/${Uri.encodeComponent(bloodType)}',
      fromJson: (data) => BloodInventory.fromJson(_asMap(data)),
    );
  }

  Future<List<BloodInventory>> getLowStockBloodTypes() {
    return _client.getJson<List<BloodInventory>>(
      '/api/blood-bank/inventory/low-stock',
      fromJson: (data) => _asList(data).map(BloodInventory.fromJson).toList(),
    );
  }

  Future<BloodDonation> createBloodDonation(
    CreateBloodDonationRequest request,
  ) {
    return _client.postJson<BloodDonation>(
      '/api/blood-bank/donations',
      body: request.toJson(),
      fromJson: (data) => BloodDonation.fromJson(_asMap(data)),
    );
  }

  Future<List<BloodDonation>> getBloodDonations() {
    return _client.getJson<List<BloodDonation>>(
      '/api/blood-bank/donations',
      fromJson: (data) => _asList(data).map(BloodDonation.fromJson).toList(),
    );
  }

  Future<BloodRequest> createBloodRequest(CreateBloodRequestRequest request) {
    return _client.postJson<BloodRequest>(
      '/api/blood-bank/requests',
      body: request.toJson(),
      fromJson: (data) => BloodRequest.fromJson(_asMap(data)),
    );
  }

  Future<List<BloodRequest>> getMyBloodRequests() {
    return _client.getJson<List<BloodRequest>>(
      '/api/blood-bank/requests/my',
      fromJson: (data) => _asList(data).map(BloodRequest.fromJson).toList(),
    );
  }

  Future<List<BloodRequest>> getAllBloodRequests() {
    return _client.getJson<List<BloodRequest>>(
      '/api/blood-bank/requests',
      fromJson: (data) => _asList(data).map(BloodRequest.fromJson).toList(),
    );
  }

  Future<BloodRequest> updateBloodRequestStatus(
    int id,
    UpdateBloodRequestStatusRequest request,
  ) {
    return _client.patchJson<BloodRequest>(
      '/api/blood-bank/requests/$id/status',
      body: request.toJson(),
      fromJson: (data) => BloodRequest.fromJson(_asMap(data)),
    );
  }

  Future<BloodRequest> cancelBloodRequest(int id) {
    return _client.patchJson<BloodRequest>(
      '/api/blood-bank/requests/$id/cancel',
      fromJson: (data) => BloodRequest.fromJson(_asMap(data)),
    );
  }

  Future<BloodInventory> adjustBloodInventory(
    AdjustBloodInventoryRequest request,
  ) {
    return _client.patchJson<BloodInventory>(
      '/api/blood-bank/inventory/adjust',
      body: request.toJson(),
      fromJson: (data) => BloodInventory.fromJson(_asMap(data)),
    );
  }
}

Map<String, dynamic> _asMap(Object? value) {
  if (value is Map<String, dynamic>) return value;
  if (value is Map) {
    return value.map((key, val) => MapEntry(key.toString(), val));
  }
  return const <String, dynamic>{};
}

List<Map<String, dynamic>> _asList(Object? value) {
  if (value is! List) return const <Map<String, dynamic>>[];
  return value.map(_asMap).toList();
}
