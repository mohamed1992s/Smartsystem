import '../../core/error/api_exception.dart';
import '../../core/network/api_client.dart';
import '../../domain/models/medicine_category_model.dart';
import '../../domain/models/medicine_model.dart';
import '../../domain/models/pharmacy_order_model.dart';

class PharmacyApiService {
  PharmacyApiService(this._client);
  final ApiClient _client;

  Future<List<MedicineCategory>> getMedicineCategories() async {
    try {
      return await _client.getJson(
        '/api/pharmacy/categories',
        fromJson: (d) => (d as List)
            .cast<Map<String, dynamic>>()
            .map(MedicineCategory.fromJson)
            .toList(),
      );
    } on ApiException catch (e) {
      if (e.statusCode == 404) return const <MedicineCategory>[];
      rethrow;
    }
  }

  Future<MedicineCategory> createMedicineCategory({
    required String nameEn,
    String nameAr = '',
    String descriptionEn = '',
    String descriptionAr = '',
  }) =>
      _client.postJson(
        '/api/pharmacy/categories',
        body: {
          'nameEn': nameEn,
          'nameAr': nameAr,
          'descriptionEn': descriptionEn,
          'descriptionAr': descriptionAr,
          'isActive': true,
        },
        fromJson: (d) => MedicineCategory.fromJson(d as Map<String, dynamic>),
      );

  Future<List<Medicine>> getMedicines() async {
    try {
      return await _client.getJson(
        '/api/pharmacy/medicines',
        fromJson: (d) => (d as List)
            .cast<Map<String, dynamic>>()
            .map(Medicine.fromJson)
            .toList(),
      );
    } on ApiException catch (e) {
      if (e.statusCode == 404) return const <Medicine>[];
      rethrow;
    }
  }

  Future<List<Medicine>> searchMedicines(String query) => _client.getJson(
        '/api/pharmacy/medicines/search',
        query: {'query': query},
        fromJson: (d) => (d as List)
            .cast<Map<String, dynamic>>()
            .map(Medicine.fromJson)
            .toList(),
      );

  Future<List<Medicine>> getMedicinesByCategory(int categoryId) =>
      _client.getJson(
        '/api/pharmacy/medicines/category/$categoryId',
        fromJson: (d) => (d as List)
            .cast<Map<String, dynamic>>()
            .map(Medicine.fromJson)
            .toList(),
      );

  Future<Medicine> getMedicineDetails(int id) => _client.getJson(
        '/api/pharmacy/medicines/$id',
        fromJson: (d) => Medicine.fromJson(d as Map<String, dynamic>),
      );

  Future<Medicine> createMedicine(Medicine medicine) => _client.postJson(
        '/api/pharmacy/medicines',
        body: medicine.toUpsertJson(),
        fromJson: (d) => Medicine.fromJson(d as Map<String, dynamic>),
      );

  Future<Medicine> updateMedicine(Medicine medicine) => _client.putJson(
        '/api/pharmacy/medicines/${medicine.id}',
        body: medicine.toUpsertJson(),
        fromJson: (d) => Medicine.fromJson(d as Map<String, dynamic>),
      );

  Future<void> deactivateMedicine(int medicineId) => _client.patchJson(
        '/api/pharmacy/medicines/$medicineId/deactivate',
        fromJson: (_) {},
      );

  Future<int> createPharmacyOrder(CreatePharmacyOrderRequest request) =>
      _client.postJson(
        '/api/pharmacy/orders',
        body: request.toJson(),
        fromJson: (d) => (d as Map<String, dynamic>)['orderId'] as int,
      );

  Future<int> createOrderFromPrescription(int prescriptionId) =>
      _client.postJson(
        '/api/pharmacy/orders/from-prescription/$prescriptionId',
        fromJson: (d) => (d as Map<String, dynamic>)['orderId'] as int,
      );

  Future<PharmacyOrder> getPharmacyOrder(int orderId) => _client.getJson(
        '/api/pharmacy/orders/$orderId',
        fromJson: (d) => PharmacyOrder.fromJson(d as Map<String, dynamic>),
      );

  Future<List<PharmacyOrder>> getPatientOrders(int patientId) =>
      _client.getJson(
        '/api/pharmacy/orders/patient/$patientId',
        fromJson: (d) => (d as List)
            .cast<Map<String, dynamic>>()
            .map(PharmacyOrder.fromJson)
            .toList(),
      );

  Future<List<PharmacyOrder>> getAllPharmacyOrders() => _client.getJson(
        '/api/pharmacy/orders',
        fromJson: (d) => (d as List)
            .cast<Map<String, dynamic>>()
            .map(PharmacyOrder.fromJson)
            .toList(),
      );

  Future<List<PharmacyOrder>> getOrdersByStatus(
    PharmacyOrderStatus status,
  ) =>
      _client.getJson(
        '/api/pharmacy/orders/status/${status.wire}',
        fromJson: (d) => (d as List)
            .cast<Map<String, dynamic>>()
            .map(PharmacyOrder.fromJson)
            .toList(),
      );

  Future<PharmacyOrder> updatePharmacyOrderStatus(
    int orderId,
    PharmacyOrderStatus status, {
    String? rejectionReason,
  }) =>
      _client.patchJson(
        '/api/pharmacy/orders/$orderId/status',
        body: {
          'status': status.wire,
          'rejectionReason': rejectionReason,
        },
        fromJson: (d) => PharmacyOrder.fromJson(d as Map<String, dynamic>),
      );

  Future<void> cancelPharmacyOrder(int orderId) => _client.patchJson(
        '/api/pharmacy/orders/$orderId/cancel',
        fromJson: (_) {},
      );

  Future<Medicine> updateMedicineStock(
    int medicineId,
    int quantity, {
    String reason = 'Updated from mobile admin.',
  }) =>
      _client.patchJson(
        '/api/pharmacy/medicines/$medicineId/stock',
        body: {
          'stockQuantity': quantity,
          'reason': reason,
        },
        fromJson: (d) => Medicine.fromJson(d as Map<String, dynamic>),
      );

  Future<List<Medicine>> getLowStockMedicines() => _client.getJson(
        '/api/pharmacy/medicines/low-stock',
        fromJson: (d) => (d as List)
            .cast<Map<String, dynamic>>()
            .map(Medicine.fromJson)
            .toList(),
      );
}
