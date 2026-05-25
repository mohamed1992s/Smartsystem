import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../../domain/models/profile_menu_models.dart';

final currentUserProfileProvider = FutureProvider<UserProfile>((ref) {
  return ref.watch(profileServiceProvider).getProfile();
});

final paymentMethodsProvider = FutureProvider<List<PaymentMethod>>((ref) {
  return ref.watch(paymentMethodsServiceProvider).list();
});

final supportTicketsProvider = FutureProvider<List<SupportTicket>>((ref) {
  return ref.watch(supportServiceProvider).myTickets();
});
