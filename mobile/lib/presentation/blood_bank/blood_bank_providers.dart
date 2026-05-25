import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../../domain/models/blood_donation_model.dart';
import '../../domain/models/blood_inventory_model.dart';
import '../../domain/models/blood_request_model.dart';

final bloodInventoryProvider =
    FutureProvider.autoDispose<List<BloodInventory>>((ref) {
  return ref.watch(bloodBankServiceProvider).getBloodInventory();
});

final lowStockBloodTypesProvider =
    FutureProvider.autoDispose<List<BloodInventory>>((ref) {
  return ref.watch(bloodBankServiceProvider).getLowStockBloodTypes();
});

final bloodDonationsProvider =
    FutureProvider.autoDispose<List<BloodDonation>>((ref) {
  return ref.watch(bloodBankServiceProvider).getBloodDonations();
});

final myBloodRequestsProvider =
    FutureProvider.autoDispose<List<BloodRequest>>((ref) {
  return ref.watch(bloodBankServiceProvider).getMyBloodRequests();
});

final allBloodRequestsProvider =
    FutureProvider.autoDispose<List<BloodRequest>>((ref) {
  return ref.watch(bloodBankServiceProvider).getAllBloodRequests();
});
