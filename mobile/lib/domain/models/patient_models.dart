import '../../core/network/backend_url.dart';
import '../enums/enums.dart';
import 'doctor_specialty.dart';

class PatientProfile {
  PatientProfile({
    required this.patientId,
    required this.fullName,
    required this.email,
    required this.phoneNumber,
    this.avatar,
    required this.gender,
    required this.dateOfBirth,
    required this.dischargeDate,
    required this.diagnosis,
    required this.conditionLevel,
    required this.doctorId,
    required this.doctorName,
    required this.doctorSpecialization,
    required this.lastFollowUpAt,
    required this.nextFollowUpAt,
    required this.hasActiveEmergency,
  });

  final int patientId;
  final String fullName;
  final String email;
  final String phoneNumber;
  final String? avatar;
  final Gender gender;
  final DateTime dateOfBirth;
  final DateTime dischargeDate;
  final String diagnosis;
  final ConditionLevel conditionLevel;
  final int doctorId;
  final String doctorName;
  final String doctorSpecialization;
  final DateTime? lastFollowUpAt;
  final DateTime? nextFollowUpAt;
  final bool hasActiveEmergency;

  factory PatientProfile.fromJson(Map<String, dynamic> j) => PatientProfile(
        patientId: j['patientId'] as int,
        fullName: j['fullName'] as String,
        email: j['email'] as String,
        phoneNumber: j['phoneNumber'] as String? ?? '',
        avatar: resolveBackendUrl(
          (j['avatar'] ?? j['avatarUrl'] ?? j['profileImageUrl'])?.toString(),
        ),
        gender: Gender.fromWire(j['gender']),
        dateOfBirth: DateTime.parse(j['dateOfBirth'] as String),
        dischargeDate: DateTime.parse(j['dischargeDate'] as String),
        diagnosis: j['diagnosis'] as String? ?? '',
        conditionLevel: ConditionLevel.fromWire(j['conditionLevel']),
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
        lastFollowUpAt: _date(j['lastFollowUpAt']),
        nextFollowUpAt: _date(j['nextFollowUpAt']),
        hasActiveEmergency: j['hasActiveEmergency'] as bool? ?? false,
      );

  String get doctorDisplaySpecialty =>
      doctorSpecialtyOrGeneral(doctorSpecialization);
}

class DoctorListItem {
  DoctorListItem({
    required this.doctorId,
    required this.fullName,
    this.id,
    this.userId,
    this.email = '',
    this.phoneNumber = '',
    this.avatarUrl,
    String? specialty,
    String? specialization,
  }) : specialty = specialty ?? specialization;

  final int doctorId;
  final String fullName;
  final String? id;
  final String? userId;
  final String email;
  final String phoneNumber;
  final String? avatarUrl;
  final String? specialty;

  String get specialization => specialty ?? '';
  String get displaySpecialty => doctorSpecialtyOrGeneral(specialty);
  String get displayName {
    final name = fullName.trim();
    if (name.isEmpty) return 'Doctor';
    return name.toLowerCase().startsWith('dr.') ? name : 'Dr. $name';
  }

  String get displayLabel => '$displayName - $displaySpecialty';

  factory DoctorListItem.fromJson(Map<String, dynamic> j) => DoctorListItem(
        doctorId: _readInt(j, const ['doctorId', 'doctor_id']) ??
            _readInt(j, const ['id']) ??
            0,
        fullName: _readString(j, const [
          'fullName',
          'name',
          'doctorName',
          'displayName',
        ]),
        id: _readNullableString(j, const ['id']),
        userId: _readNullableString(j, const ['userId', 'user_id']),
        email: _readString(j, const ['email', 'emailAddress']),
        phoneNumber: _readString(j, const [
          'phone',
          'phoneNumber',
          'mobile',
          'mobileNumber',
        ]),
        avatarUrl: resolveBackendUrl(
          _readNullableString(j, const [
            'avatar',
            'avatarUrl',
            'profileImageUrl',
            'imageUrl',
          ]),
        ),
        specialty: readDoctorSpecialty(j, const [
          'specialty',
          'specialization',
          'department',
          'specialtyName',
        ]),
      );
}

class PatientResponseHistory {
  PatientResponseHistory({
    required this.patientResponseId,
    required this.status,
    required this.comment,
    required this.submittedAt,
    required this.processed,
  });

  final int patientResponseId;
  final PatientResponseStatus status;
  final String? comment;
  final DateTime submittedAt;
  final bool processed;

  factory PatientResponseHistory.fromJson(Map<String, dynamic> j) =>
      PatientResponseHistory(
        patientResponseId: j['patientResponseId'] as int,
        status: PatientResponseStatus.fromWire(j['status']),
        comment: j['comment'] as String?,
        submittedAt: DateTime.parse(j['submittedAt'] as String),
        processed: j['processed'] as bool? ?? false,
      );
}

class MedicationScheduleItem {
  MedicationScheduleItem({
    required this.medicationDoseId,
    required this.medicationScheduleId,
    required this.prescriptionId,
    required this.medicineName,
    required this.dosageAmount,
    required this.scheduledAt,
    required this.reminderSent,
    required this.taken,
    this.takenAt,
  });

  final int medicationDoseId;
  final int medicationScheduleId;
  final int prescriptionId;
  final String medicineName;
  final String dosageAmount;
  final DateTime scheduledAt;
  final bool reminderSent;
  final bool taken;
  final DateTime? takenAt;

  factory MedicationScheduleItem.fromJson(Map<String, dynamic> j) =>
      MedicationScheduleItem(
        medicationDoseId: (j['medicationDoseId'] as num).toInt(),
        medicationScheduleId: j['medicationScheduleId'] as int,
        prescriptionId: j['prescriptionId'] as int,
        medicineName: j['medicineName'] as String? ?? '',
        dosageAmount: j['dosageAmount'] as String? ?? '',
        scheduledAt: DateTime.parse(j['scheduledAt'] as String),
        reminderSent: j['reminderSent'] as bool? ?? false,
        taken: j['taken'] as bool? ?? false,
        takenAt: _date(j['takenAt']),
      );
}

DateTime? _date(Object? v) =>
    v == null ? null : DateTime.tryParse(v.toString());

String _readString(Map<String, dynamic> json, List<String> keys) {
  final value = _readNullableString(json, keys);
  return value ?? '';
}

String? _readNullableString(Map<String, dynamic> json, List<String> keys) {
  for (final key in keys) {
    final value = json[key];
    if (value == null) continue;

    final text = value.toString().trim();
    if (text.isNotEmpty) return text;
  }

  return null;
}

int? _readInt(Map<String, dynamic> json, List<String> keys) {
  for (final key in keys) {
    final value = json[key];
    if (value == null) continue;
    if (value is int) return value;
    if (value is num) return value.toInt();

    final parsed = int.tryParse(value.toString());
    if (parsed != null) return parsed;
  }

  return null;
}
