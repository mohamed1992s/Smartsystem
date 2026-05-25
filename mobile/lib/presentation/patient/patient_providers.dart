import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../../domain/models/appointment_models.dart';
import '../../domain/models/allergy_record_model.dart';
import '../../domain/models/doctor_specialty.dart';
import '../../domain/models/lab_result_model.dart';
import '../../domain/models/medical_history_model.dart';
import '../../domain/models/medical_chat_session_model.dart';
import '../../domain/models/medication_record_model.dart';
import '../../domain/models/notification_models.dart';
import '../../domain/models/patient_document_model.dart';
import '../../domain/models/patient_models.dart';
import '../../domain/models/prescription_models.dart';
import '../../domain/models/vital_sign_record_model.dart';

/// Live patient profile (refresh by invalidating).
final patientProfileProvider = FutureProvider<PatientProfile>((ref) {
  return ref.watch(patientServiceProvider).getMyProfile();
});

final patientPrescriptionsProvider = FutureProvider<List<Prescription>>((ref) {
  return ref.watch(patientServiceProvider).getMyPrescriptions();
});

final patientAppointmentsProvider = FutureProvider<List<Appointment>>((ref) {
  return ref.watch(patientServiceProvider).getMyAppointments();
});

final availableDoctorsProvider = FutureProvider<List<DoctorListItem>>((ref) {
  return ref.watch(patientServiceProvider).getAvailableDoctors();
});

final doctorSpecialtiesProvider = FutureProvider<List<DoctorSpecialty>>((ref) {
  return ref.watch(patientServiceProvider).getDoctorSpecialties();
});

final doctorsBySpecialtyProvider =
    FutureProvider.family<List<DoctorListItem>, String>((ref, specialty) async {
  return ref.watch(patientServiceProvider).getDoctorsBySpecialty(specialty);
});

final patientResponsesProvider =
    FutureProvider<List<PatientResponseHistory>>((ref) {
  return ref.watch(patientServiceProvider).getMyResponses();
});

final medicationScheduleProvider =
    FutureProvider<List<MedicationScheduleItem>>((ref) {
  return ref.watch(patientServiceProvider).getMedicationSchedule();
});

final medicalChatSessionsProvider =
    FutureProvider.autoDispose<List<MedicalChatSession>>((ref) {
  return ref.watch(medicalChatServiceProvider).getMedicalChatSessions();
});

final medicalChatConversationProvider =
    FutureProvider.autoDispose.family<MedicalChatConversation, int>(
  (ref, sessionId) {
    return ref
        .watch(medicalChatServiceProvider)
        .getMedicalChatSession(sessionId);
  },
);

final medicalHistoryRecordsProvider =
    FutureProvider<List<MedicalHistoryRecord>>((ref) {
  return ref.watch(recordsServiceProvider).getMedicalHistory();
});

final labResultsProvider = FutureProvider<List<LabResult>>((ref) {
  return ref.watch(recordsServiceProvider).getLabResults();
});

final medicationRecordsProvider = FutureProvider<List<MedicationRecord>>((ref) {
  return ref.watch(recordsServiceProvider).getMedications();
});

final allergyRecordsProvider = FutureProvider<List<AllergyRecord>>((ref) {
  return ref.watch(recordsServiceProvider).getAllergies();
});

final vitalSignRecordsProvider = FutureProvider<List<VitalSignRecord>>((ref) {
  return ref.watch(recordsServiceProvider).getVitalSigns();
});

final patientDocumentsProvider = FutureProvider<List<PatientDocument>>((ref) {
  return ref.watch(recordsServiceProvider).getDocuments();
});

/// Notifications inbox – polled every 30s.
final notificationsProvider =
    StreamProvider<List<AppNotification>>((ref) async* {
  final svc = ref.watch(notificationServiceProvider);
  // First fetch immediately, then poll.
  yield await svc.list();
  while (true) {
    await Future<void>.delayed(const Duration(seconds: 30));
    try {
      yield await svc.list();
    } catch (_) {
      // Keep last value if a poll fails (offline). Don't break the stream.
    }
  }
});
