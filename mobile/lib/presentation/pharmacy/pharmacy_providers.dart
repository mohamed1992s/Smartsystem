import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../../domain/models/medicine_category_model.dart';
import '../../domain/models/medicine_model.dart';
import '../../domain/models/pharmacy_order_model.dart';
import '../auth/auth_controller.dart';

final medicineCategoriesProvider =
    FutureProvider<List<MedicineCategory>>((ref) {
  return ref.watch(pharmacyApiServiceProvider).getMedicineCategories();
});

final medicinesProvider = FutureProvider<List<Medicine>>((ref) {
  return ref.watch(pharmacyApiServiceProvider).getMedicines();
});

final medicineSearchProvider =
    FutureProvider.family<List<Medicine>, String>((ref, query) {
  if (query.trim().isEmpty) {
    return ref.watch(pharmacyApiServiceProvider).getMedicines();
  }
  return ref.watch(pharmacyApiServiceProvider).searchMedicines(query.trim());
});

final medicinesByCategoryProvider =
    FutureProvider.family<List<Medicine>, int>((ref, categoryId) {
  return ref
      .watch(pharmacyApiServiceProvider)
      .getMedicinesByCategory(categoryId);
});

final medicineDetailsProvider = FutureProvider.family<Medicine, int>((ref, id) {
  return ref.watch(pharmacyApiServiceProvider).getMedicineDetails(id);
});

final patientPharmacyOrdersProvider =
    FutureProvider<List<PharmacyOrder>>((ref) {
  final session = ref.watch(authControllerProvider).value;
  final patientId = session?.linkedPatientId;
  if (patientId == null) return Future.value(const <PharmacyOrder>[]);
  return ref.watch(pharmacyApiServiceProvider).getPatientOrders(patientId);
});

final pharmacyOrdersProvider = FutureProvider<List<PharmacyOrder>>((ref) {
  return ref.watch(pharmacyApiServiceProvider).getAllPharmacyOrders();
});

final pharmacyOrderProvider =
    FutureProvider.family<PharmacyOrder, int>((ref, orderId) {
  return ref.watch(pharmacyApiServiceProvider).getPharmacyOrder(orderId);
});

final lowStockMedicinesProvider = FutureProvider<List<Medicine>>((ref) {
  return ref.watch(pharmacyApiServiceProvider).getLowStockMedicines();
});

final pharmacyCartProvider =
    StateNotifierProvider<PharmacyCartController, List<PharmacyCartItem>>(
  (ref) => PharmacyCartController(),
);

final pharmacyCartTotalProvider = Provider<double>((ref) {
  return ref.watch(pharmacyCartProvider).fold<double>(
        0,
        (sum, item) => sum + (item.medicine.price * item.quantity),
      );
});

class PharmacyCartItem {
  PharmacyCartItem({
    required this.medicine,
    required this.quantity,
  });

  final Medicine medicine;
  final int quantity;

  PharmacyCartItem copyWith({Medicine? medicine, int? quantity}) {
    return PharmacyCartItem(
      medicine: medicine ?? this.medicine,
      quantity: quantity ?? this.quantity,
    );
  }
}

class PharmacyCartController extends StateNotifier<List<PharmacyCartItem>> {
  PharmacyCartController() : super(const []);

  void add(Medicine medicine, {int quantity = 1}) {
    if (medicine.stockQuantity <= 0) return;
    final index = state.indexWhere((item) => item.medicine.id == medicine.id);
    if (index == -1) {
      state = [
        ...state,
        PharmacyCartItem(
          medicine: medicine,
          quantity: _bounded(quantity, medicine.stockQuantity),
        ),
      ];
      return;
    }

    final next = [...state];
    final current = next[index];
    next[index] = current.copyWith(
      quantity: _bounded(current.quantity + quantity, medicine.stockQuantity),
    );
    state = next;
  }

  void increment(int medicineId) {
    state = [
      for (final item in state)
        if (item.medicine.id == medicineId)
          item.copyWith(
            quantity: _bounded(item.quantity + 1, item.medicine.stockQuantity),
          )
        else
          item,
    ];
  }

  void decrement(int medicineId) {
    state = [
      for (final item in state)
        if (item.medicine.id == medicineId)
          item.copyWith(
              quantity:
                  _bounded(item.quantity - 1, item.medicine.stockQuantity))
        else
          item,
    ];
  }

  void setQuantity(int medicineId, int quantity) {
    state = [
      for (final item in state)
        if (item.medicine.id == medicineId)
          item.copyWith(
              quantity: _bounded(quantity, item.medicine.stockQuantity))
        else
          item,
    ];
  }

  void remove(int medicineId) {
    state = state.where((item) => item.medicine.id != medicineId).toList();
  }

  void clear() {
    state = const [];
  }

  int _bounded(int quantity, int stockQuantity) {
    if (stockQuantity <= 0) return 1;
    return quantity.clamp(1, stockQuantity).toInt();
  }
}
