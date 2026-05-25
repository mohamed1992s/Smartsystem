import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../../domain/models/appointment_models.dart';
import '../../domain/models/doctor_models.dart';
import '../../domain/models/emergency_models.dart';
import '../../domain/models/prescription_models.dart';

final doctorProfileProvider = FutureProvider<DoctorProfile>((ref) {
  return ref.watch(doctorServiceProvider).getMyProfile();
});

final doctorPatientsProvider =
    FutureProvider<List<DoctorPatientSummary>>((ref) {
  return ref.watch(doctorServiceProvider).getMyPatients();
});

final doctorPatientProvider =
    FutureProvider.family<DoctorPatientSummary, int>((ref, id) {
  return ref.watch(doctorServiceProvider).getPatient(id);
});

final doctorAppointmentsProvider = FutureProvider<List<Appointment>>((ref) {
  return ref.watch(doctorServiceProvider).getMyAppointments();
});

final activeEmergenciesProvider =
    FutureProvider<List<EmergencyIncident>>((ref) {
  return ref.watch(emergencyServiceProvider).active();
});

final doctorPatientAppointmentsProvider =
    FutureProvider.family<List<Appointment>, int>((ref, patientId) {
  return ref.watch(doctorServiceProvider).getAppointmentsForPatient(patientId);
});

final doctorPatientPrescriptionsProvider =
    FutureProvider.family<List<Prescription>, int>((ref, patientId) {
  return ref.watch(doctorServiceProvider).getPrescriptionsForPatient(patientId);
});
