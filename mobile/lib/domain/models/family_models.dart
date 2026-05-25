import '../enums/enums.dart';
import 'doctor_specialty.dart';

class FamilyPatientView {
  FamilyPatientView({
    required this.patientId,
    required this.fullName,
    required this.phoneNumber,
    required this.doctorName,
    required this.doctorSpecialization,
    required this.diagnosis,
    required this.conditionLevel,
    required this.lastFollowUpAt,
    required this.nextFollowUpAt,
    required this.hasActiveEmergency,
  });

  final int patientId;
  final String fullName;
  final String phoneNumber;
  final String doctorName;
  final String doctorSpecialization;
  final String diagnosis;
  final ConditionLevel conditionLevel;
  final DateTime? lastFollowUpAt;
  final DateTime? nextFollowUpAt;
  final bool hasActiveEmergency;

  factory FamilyPatientView.fromJson(Map<String, dynamic> j) =>
      FamilyPatientView(
        patientId: j['patientId'] as int,
        fullName: j['fullName'] as String? ?? '',
        phoneNumber: j['phoneNumber'] as String? ?? '',
        doctorName: j['doctorName'] as String? ?? '',
        doctorSpecialization: readDoctorSpecialty(j, const [
          'doctorSpecialty',
          'doctorSpecialization',
          'specialty',
          'specialization',
          'department',
          'specialtyName',
        ]),
        diagnosis: j['diagnosis'] as String? ?? '',
        conditionLevel: ConditionLevel.fromWire(j['conditionLevel']),
        lastFollowUpAt: j['lastFollowUpAt'] == null
            ? null
            : DateTime.parse(j['lastFollowUpAt'] as String),
        nextFollowUpAt: j['nextFollowUpAt'] == null
            ? null
            : DateTime.parse(j['nextFollowUpAt'] as String),
        hasActiveEmergency: j['hasActiveEmergency'] as bool? ?? false,
      );

  String get doctorDisplaySpecialty =>
      doctorSpecialtyOrGeneral(doctorSpecialization);
}
