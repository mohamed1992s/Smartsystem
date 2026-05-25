import '../../core/network/api_client.dart';
import '../../domain/enums/enums.dart';
import '../../domain/models/appointment_models.dart';
import '../../domain/models/doctor_models.dart';
import '../../domain/models/prescription_models.dart';

/// Combines DoctorController + AppointmentController + PrescriptionController.
class DoctorService {
  DoctorService(this._client);
  final ApiClient _client;

  Future<DoctorProfile> getMyProfile() => _client.getJson(
        '/api/doctor/profile',
        fromJson: (d) => DoctorProfile.fromJson(d as Map<String, dynamic>),
      );

  Future<List<DoctorPatientSummary>> getMyPatients() => _client.getJson(
        '/api/doctor/patients',
        fromJson: (d) => (d as List)
            .cast<Map<String, dynamic>>()
            .map(DoctorPatientSummary.fromJson)
            .toList(),
      );

  Future<DoctorPatientSummary> getPatient(int patientId) => _client.getJson(
        '/api/doctor/patients/$patientId',
        fromJson: (d) =>
            DoctorPatientSummary.fromJson(d as Map<String, dynamic>),
      );

  Future<void> setCondition({
    required int patientId,
    required ConditionLevel level,
    String? notes,
  }) =>
      _client.postJson<void>(
        '/api/doctor/patients/condition',
        body: {
          'patientId': patientId,
          'conditionLevel': level.wire,
          'notes': notes,
        },
        fromJson: (_) {},
      );

  Future<int> createAppointment({
    required int patientId,
    required DateTime scheduledAt,
    String notes = '',
  }) =>
      _client.postJson<int>(
        '/api/appointments',
        body: {
          'patientId': patientId,
          'scheduledAt': scheduledAt.toUtc().toIso8601String(),
          'notes': notes,
        },
        fromJson: (d) => (d as Map<String, dynamic>)['appointmentId'] as int,
      );

  Future<List<Appointment>> getMyAppointments() => _client.getJson(
        '/api/appointments/mine/doctor',
        fromJson: (d) => (d as List)
            .cast<Map<String, dynamic>>()
            .map(Appointment.fromJson)
            .toList(),
      );

  Future<List<Appointment>> getAppointmentsForPatient(int patientId) =>
      _client.getJson(
        '/api/appointments/by-patient/$patientId',
        fromJson: (d) => (d as List)
            .cast<Map<String, dynamic>>()
            .map(Appointment.fromJson)
            .toList(),
      );

  Future<int> createPrescription(CreatePrescriptionRequest request) =>
      _client.postJson<int>(
        '/api/prescriptions',
        body: request.toJson(),
        fromJson: (d) => (d as Map<String, dynamic>)['prescriptionId'] as int,
      );

  Future<List<Prescription>> getPrescriptionsForPatient(int patientId) =>
      _client.getJson(
        '/api/prescriptions/by-patient/$patientId',
        fromJson: (d) => (d as List)
            .cast<Map<String, dynamic>>()
            .map(Prescription.fromJson)
            .toList(),
      );
}
