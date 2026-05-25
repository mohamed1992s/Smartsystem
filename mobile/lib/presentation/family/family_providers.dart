import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../../domain/models/appointment_models.dart';
import '../../domain/models/family_models.dart';
import '../../domain/models/patient_models.dart';
import '../../domain/models/prescription_models.dart';

final familyPatientProvider = FutureProvider<FamilyPatientView>((ref) {
  return ref.watch(familyServiceProvider).getLinkedPatient();
});

final familyPrescriptionsProvider = FutureProvider<List<Prescription>>((ref) {
  return ref.watch(familyServiceProvider).getPrescriptions();
});

final familyAppointmentsProvider = FutureProvider<List<Appointment>>((ref) {
  return ref.watch(familyServiceProvider).getAppointments();
});

final familyResponsesProvider =
    FutureProvider<List<PatientResponseHistory>>((ref) {
  return ref.watch(familyServiceProvider).getResponses();
});
