import '../../core/network/backend_url.dart';
import '../enums/enums.dart';
import 'doctor_specialty.dart';

class DoctorProfile {
  DoctorProfile({
    required this.doctorId,
    required this.fullName,
    required this.email,
    required this.phoneNumber,
    required this.specialty,
    this.avatar,
  });

  final int doctorId;
  final String fullName;
  final String email;
  final String phoneNumber;
  final String? specialty;
  final String? avatar;

  String get displaySpecialty => doctorSpecialtyOrGeneral(specialty);

  factory DoctorProfile.fromJson(Map<String, dynamic> j) => DoctorProfile(
        doctorId: j['doctorId'] as int,
        fullName: j['fullName'] as String? ?? '',
        email: j['email'] as String? ?? '',
        phoneNumber: j['phoneNumber'] as String? ?? '',
        specialty: readDoctorSpecialty(j, const [
          'specialty',
          'specialization',
          'department',
          'specialtyName',
        ]),
        avatar: resolveBackendUrl(
          (j['avatar'] ?? j['avatarUrl'] ?? j['profileImageUrl'])?.toString(),
        ),
      );
}

class DoctorPatientSummary {
  DoctorPatientSummary({
    required this.patientId,
    required this.fullName,
    required this.email,
    required this.phoneNumber,
    required this.gender,
    required this.dateOfBirth,
    required this.dischargeDate,
    required this.diagnosis,
    required this.conditionLevel,
    this.nextFollowUpAt,
    this.lastFollowUpAt,
  });

  final int patientId;
  final String fullName;
  final String email;
  final String phoneNumber;
  final Gender gender;
  final DateTime dateOfBirth;
  final DateTime dischargeDate;
  final String diagnosis;
  final ConditionLevel conditionLevel;
  final DateTime? nextFollowUpAt;
  final DateTime? lastFollowUpAt;

  factory DoctorPatientSummary.fromJson(Map<String, dynamic> j) =>
      DoctorPatientSummary(
        patientId: j['patientId'] as int,
        fullName: j['fullName'] as String? ?? '',
        email: j['email'] as String? ?? '',
        phoneNumber: j['phoneNumber'] as String? ?? '',
        gender: Gender.fromWire(j['gender']),
        dateOfBirth: DateTime.parse(j['dateOfBirth'] as String),
        dischargeDate: DateTime.parse(j['dischargeDate'] as String),
        diagnosis: j['diagnosis'] as String? ?? '',
        conditionLevel: ConditionLevel.fromWire(j['conditionLevel']),
        nextFollowUpAt: j['nextFollowUpAt'] == null
            ? null
            : DateTime.parse(j['nextFollowUpAt'] as String),
        lastFollowUpAt: j['lastFollowUpAt'] == null
            ? null
            : DateTime.parse(j['lastFollowUpAt'] as String),
      );
}
