import '../../core/network/api_client.dart';
import '../../domain/enums/enums.dart';
import '../../domain/models/appointment_models.dart';
import '../../domain/models/doctor_specialty.dart';
import '../../domain/models/notification_models.dart';
import '../../domain/models/patient_models.dart';
import '../../domain/models/prescription_models.dart';

/// Maps patient-facing API routes.
class PatientService {
  PatientService(this._client);
  final ApiClient _client;

  Future<PatientProfile> getMyProfile() => _client.getJson(
        '/api/patient/profile',
        fromJson: (d) => PatientProfile.fromJson(d as Map<String, dynamic>),
      );

  Future<List<DoctorListItem>> getAvailableDoctors({String? specialty}) =>
      _client.getJson(
        '/api/patient/doctors',
        query: {
          if (specialty != null && specialty.trim().isNotEmpty)
            'specialty': specialty.trim(),
        },
        fromJson: (d) => (d as List)
            .cast<Map<String, dynamic>>()
            .map(DoctorListItem.fromJson)
            .toList(),
      );

  Future<List<DoctorSpecialty>> getDoctorSpecialties() => _client.getJson(
        '/api/doctors/specialties',
        fromJson: (d) {
          final payload = d is Map<String, dynamic> ? d['specialties'] : d;
          if (payload is! List) return const <DoctorSpecialty>[];

          return payload
              .map(DoctorSpecialty.fromJson)
              .where((specialty) => specialty.name.trim().isNotEmpty)
              .toList();
        },
      );

  Future<List<DoctorListItem>> getDoctorsBySpecialty(String specialty) =>
      _client.getJson(
        '/api/doctors',
        query: {
          if (specialty.trim().isNotEmpty) 'specialty': specialty.trim(),
        },
        fromJson: (d) {
          final payload = d is Map<String, dynamic> ? d['doctors'] : d;
          if (payload is! List) return const <DoctorListItem>[];

          return payload
              .whereType<Map<String, dynamic>>()
              .map(DoctorListItem.fromJson)
              .toList();
        },
      );

  Future<int> bookAppointment({
    required int doctorId,
    required DateTime scheduledAt,
    String? notes,
  }) =>
      _client.postJson<int>(
        '/api/patient/appointments',
        body: {
          'doctorId': doctorId,
          'scheduledAt': scheduledAt.toUtc().toIso8601String(),
          'notes': notes,
        },
        fromJson: (d) => (d as Map<String, dynamic>)['appointmentId'] as int,
      );

  Future<List<Appointment>> getMyAppointments() => _client.getJson(
        '/api/patient/appointments',
        fromJson: (d) => (d as List)
            .cast<Map<String, dynamic>>()
            .map(Appointment.fromJson)
            .toList(),
      );

  Future<List<Prescription>> getMyPrescriptions() => _client.getJson(
        '/api/patient/prescriptions',
        fromJson: (d) => (d as List)
            .cast<Map<String, dynamic>>()
            .map(Prescription.fromJson)
            .toList(),
      );

  Future<List<MedicationScheduleItem>> getMedicationSchedule({
    DateTime? from,
    DateTime? to,
  }) =>
      _client.getJson(
        '/api/patient/medication-schedule',
        query: {
          if (from != null) 'from': from.toUtc().toIso8601String(),
          if (to != null) 'to': to.toUtc().toIso8601String(),
        },
        fromJson: (d) => (d as List)
            .cast<Map<String, dynamic>>()
            .map(MedicationScheduleItem.fromJson)
            .toList(),
      );

  Future<void> submitResponse({
    required PatientResponseStatus status,
    String? comment,
    int? followUpNotificationId,
  }) =>
      _client.postJson<void>(
        '/api/patient/response',
        body: {
          'status': status.wire,
          'comment': comment,
          'followUpNotificationId': followUpNotificationId,
        },
        fromJson: (_) {},
      );

  Future<List<PatientResponseHistory>> getMyResponses({int take = 100}) =>
      _client.getJson(
        '/api/patient/responses',
        query: {'take': take},
        fromJson: (d) => (d as List)
            .cast<Map<String, dynamic>>()
            .map(PatientResponseHistory.fromJson)
            .toList(),
      );

  Future<List<AppNotification>> getNotifications({int take = 50}) =>
      _client.getJson(
        '/api/patient/notifications',
        query: {'take': take},
        fromJson: (d) => (d as List)
            .cast<Map<String, dynamic>>()
            .map(AppNotification.fromJson)
            .toList(),
      );

  Future<void> markNotificationRead(int notificationId) =>
      _client.postJson<void>(
        '/api/patient/notifications/$notificationId/read',
        fromJson: (_) {},
      );
}
