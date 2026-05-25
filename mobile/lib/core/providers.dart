import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../data/services/alert_service.dart';
import '../data/services/auth_service.dart';
import '../data/services/blood_bank_service.dart';
import '../data/services/doctor_service.dart';
import '../data/services/emergency_realtime_service.dart';
import '../data/services/emergency_service.dart';
import '../data/services/family_service.dart';
import '../data/services/follow_up_service.dart';
import '../data/services/local_notifications_service.dart';
import '../data/services/medication_log_service.dart';
import '../data/services/medical_chat_service.dart';
import '../data/services/medical_encyclopedia_service.dart';
import '../data/services/notification_service.dart';
import '../data/services/payment_methods_service.dart';
import '../data/services/patient_qr_service.dart';
import '../data/services/patient_service.dart';
import '../data/services/pharmacy_api_service.dart';
import '../data/services/profile_service.dart';
import '../data/services/records_service.dart';
import '../data/services/schedule_sync_service.dart';
import '../data/services/settings_service.dart';
import '../data/services/support_service.dart';
import '../domain/models/medication_log_models.dart';
import '../domain/models/emergency_models.dart';
import '../domain/models/settings_models.dart';
import 'network/api_client.dart';
import 'storage/token_storage.dart';

/// Wires the singleton infrastructure objects into Riverpod so every screen
/// can locate them with a single `ref.read(...)` call.
final secureStorageProvider = Provider<FlutterSecureStorage>((ref) {
  return const FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );
});

final tokenStorageProvider = Provider<TokenStorage>((ref) {
  return TokenStorage(ref.watch(secureStorageProvider));
});

final apiClientProvider = Provider<ApiClient>((ref) {
  return ApiClient(ref.watch(tokenStorageProvider));
});

// ───────────────────────── Domain services ─────────────────────────

final authServiceProvider = Provider<AuthService>(
  (ref) => AuthService(ref.watch(apiClientProvider)),
);
final patientServiceProvider = Provider<PatientService>(
  (ref) => PatientService(ref.watch(apiClientProvider)),
);
final doctorServiceProvider = Provider<DoctorService>(
  (ref) => DoctorService(ref.watch(apiClientProvider)),
);
final familyServiceProvider = Provider<FamilyService>(
  (ref) => FamilyService(ref.watch(apiClientProvider)),
);
final notificationServiceProvider = Provider<NotificationService>(
  (ref) => NotificationService(ref.watch(apiClientProvider)),
);
final medicalEncyclopediaServiceProvider = Provider<MedicalEncyclopediaService>(
  (ref) => MedicalEncyclopediaService(ref.watch(apiClientProvider)),
);
final medicalChatServiceProvider = Provider<MedicalChatService>(
  (ref) => MedicalChatService(ref.watch(apiClientProvider)),
);
final profileServiceProvider = Provider<ProfileService>(
  (ref) => ProfileService(ref.watch(apiClientProvider)),
);
final paymentMethodsServiceProvider = Provider<PaymentMethodsService>(
  (ref) => PaymentMethodsService(ref.watch(apiClientProvider)),
);
final supportServiceProvider = Provider<SupportService>(
  (ref) => SupportService(ref.watch(apiClientProvider)),
);
final recordsServiceProvider = Provider<RecordsService>(
  (ref) => RecordsService(ref.watch(apiClientProvider)),
);
final settingsServiceProvider = Provider<SettingsService>(
  (ref) => SettingsService(ref.watch(secureStorageProvider)),
);
final appSettingsControllerProvider =
    StateNotifierProvider<AppSettingsController, AsyncValue<AppSettings>>(
  (ref) => AppSettingsController(ref.watch(settingsServiceProvider)),
);
final pharmacyApiServiceProvider = Provider<PharmacyApiService>(
  (ref) => PharmacyApiService(ref.watch(apiClientProvider)),
);
final bloodBankServiceProvider = Provider<BloodBankService>(
  (ref) => BloodBankService(ref.watch(apiClientProvider)),
);

// Post-Discharge Follow-up module services.
final followUpServiceProvider = Provider<FollowUpService>(
  (ref) => FollowUpService(ref.watch(apiClientProvider)),
);
final alertServiceProvider = Provider<AlertService>(
  (ref) => AlertService(ref.watch(apiClientProvider)),
);
final emergencyServiceProvider = Provider<EmergencyService>(
  (ref) => EmergencyService(ref.watch(apiClientProvider)),
);
final emergencyRealtimeServiceProvider = Provider<EmergencyRealtimeService>(
  (ref) {
    final service = EmergencyRealtimeService(ref.watch(tokenStorageProvider));
    ref.onDispose(() {
      service.dispose();
    });
    return service;
  },
);
final emergencyRealtimeEventsProvider =
    StreamProvider<EmergencyRealtimeEvent>((ref) {
  final service = ref.watch(emergencyRealtimeServiceProvider);
  Future.microtask(service.connect);
  return service.events;
});
final medicationLogServiceProvider = Provider<MedicationLogService>(
  (ref) => MedicationLogService(ref.watch(apiClientProvider)),
);
final patientQrServiceProvider = Provider<PatientQrService>(
  (ref) => PatientQrService(ref.watch(apiClientProvider)),
);
final scheduleSyncServiceProvider = Provider<ScheduleSyncService>(
  (ref) => ScheduleSyncService(ref.watch(apiClientProvider)),
);

/// `LocalNotificationsService` is fully static (singleton plugin). The
/// provider exposes a typed token so call-sites can `ref.read` it for
/// symmetry with the other services; the actual work is done via the
/// static methods on `LocalNotificationsService` itself.
final localNotificationsServiceProvider = Provider<LocalNotificationsHandle>(
  (ref) => const LocalNotificationsHandle(),
);

/// Lightweight facade over the static `LocalNotificationsService`.
class LocalNotificationsHandle {
  const LocalNotificationsHandle();

  Future<void> init() => LocalNotificationsService.init();
  Future<void> cancelAll() => LocalNotificationsService.cancelAll();
  Stream<String> get payloadStream => LocalNotificationsService.payloadStream;

  Future<void> schedulePatientPlan(PatientScheduleSync sync) =>
      LocalNotificationsService.schedulePatientPlan(sync);
}
