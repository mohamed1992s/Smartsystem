import '../enums/enums.dart';
import 'doctor_specialty.dart';

class Appointment {
  Appointment({
    required this.appointmentId,
    required this.doctorId,
    required this.doctorName,
    this.doctorSpecialization,
    required this.patientId,
    required this.patientName,
    required this.scheduledAt,
    required this.notes,
    required this.status,
  });

  final int appointmentId;
  final int doctorId;
  final String doctorName;
  final String? doctorSpecialization;
  final int patientId;
  final String patientName;
  final DateTime scheduledAt;
  final String notes;
  final AppointmentStatus status;

  String get displayDoctorSpecialty =>
      doctorSpecialtyOrGeneral(doctorSpecialization);

  factory Appointment.fromJson(Map<String, dynamic> j) => Appointment(
        appointmentId: j['appointmentId'] as int,
        doctorId: j['doctorId'] as int,
        doctorName: j['doctorName'] as String? ?? '',
        doctorSpecialization: readDoctorSpecialty(j, const [
          'doctorSpecialty',
          'doctorSpecialization',
          'specialty',
          'specialization',
          'department',
          'specialtyName',
        ]),
        patientId: j['patientId'] as int,
        patientName: j['patientName'] as String? ?? '',
        scheduledAt: DateTime.parse(j['scheduledAt'] as String),
        notes: j['notes'] as String? ?? '',
        status: AppointmentStatus.fromWire(j['status']),
      );
}
