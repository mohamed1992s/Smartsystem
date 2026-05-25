/// Mirror of `SPFS.Domain.Enums.UserRole`. The API serialises enums as their
/// **string name** (because of `JsonStringEnumConverter` registered in
/// Program.cs), so the wire value is "Patient" / "Doctor" / etc.
enum UserRole {
  serviceManagement('ServiceManagement'),
  doctor('Doctor'),
  patient('Patient'),
  family('Family');

  const UserRole(this.wire);
  final String wire;

  static UserRole fromWire(Object? value) {
    final s = value?.toString();
    return UserRole.values.firstWhere(
      (r) => r.wire == s,
      orElse: () => UserRole.patient,
    );
  }
}

enum ConditionLevel {
  stable('Stable'),
  medium('Medium'),
  critical('Critical');

  const ConditionLevel(this.wire);
  final String wire;

  String get label => switch (this) {
        ConditionLevel.stable => 'Stable',
        ConditionLevel.medium => 'Moderate',
        ConditionLevel.critical => 'Critical',
      };

  static ConditionLevel fromWire(Object? value) {
    final s = value?.toString();
    return ConditionLevel.values.firstWhere(
      (e) => e.wire == s,
      orElse: () => ConditionLevel.stable,
    );
  }
}

enum PatientResponseStatus {
  good('Good'),
  notGood('NotGood'),
  emergency('Emergency');

  const PatientResponseStatus(this.wire);
  final String wire;

  String get label => switch (this) {
        PatientResponseStatus.good => 'Good',
        PatientResponseStatus.notGood => 'Not Good',
        PatientResponseStatus.emergency => 'Emergency',
      };

  static PatientResponseStatus fromWire(Object? value) {
    final s = value?.toString();
    return PatientResponseStatus.values.firstWhere(
      (e) => e.wire == s,
      orElse: () => PatientResponseStatus.good,
    );
  }
}

enum NotificationType {
  medicationReminder('MedicationReminder'),
  followUp('FollowUp'),
  emergencyAlert('EmergencyAlert'),
  appointmentReminder('AppointmentReminder'),
  general('General');

  const NotificationType(this.wire);
  final String wire;

  static NotificationType fromWire(Object? value) {
    final s = value?.toString();
    return NotificationType.values.firstWhere(
      (e) => e.wire == s,
      orElse: () => NotificationType.general,
    );
  }
}

enum AppointmentStatus {
  scheduled('Scheduled'),
  completed('Completed'),
  cancelled('Cancelled'),
  noShow('NoShow');

  const AppointmentStatus(this.wire);
  final String wire;

  String get label => switch (this) {
        AppointmentStatus.scheduled => 'Scheduled',
        AppointmentStatus.completed => 'Completed',
        AppointmentStatus.cancelled => 'Cancelled',
        AppointmentStatus.noShow => 'No-show',
      };

  static AppointmentStatus fromWire(Object? value) {
    final s = value?.toString();
    return AppointmentStatus.values.firstWhere(
      (e) => e.wire == s,
      orElse: () => AppointmentStatus.scheduled,
    );
  }
}

enum RiskLevel {
  stable('Stable'),
  moderate('Moderate'),
  critical('Critical');

  const RiskLevel(this.wire);
  final String wire;

  String get label => switch (this) {
        RiskLevel.stable => 'Stable',
        RiskLevel.moderate => 'Moderate',
        RiskLevel.critical => 'Critical',
      };

  static RiskLevel fromWire(Object? value) {
    final s = value?.toString();
    return RiskLevel.values.firstWhere(
      (e) => e.wire == s,
      orElse: () => RiskLevel.stable,
    );
  }
}

enum FollowUpPlanStatus {
  active('Active'),
  paused('Paused'),
  ended('Ended'),
  completed('Completed');

  const FollowUpPlanStatus(this.wire);
  final String wire;

  static FollowUpPlanStatus fromWire(Object? value) {
    final s = value?.toString();
    return FollowUpPlanStatus.values.firstWhere(
      (e) => e.wire == s,
      orElse: () => FollowUpPlanStatus.active,
    );
  }
}

enum AlertSeverity {
  info('Info'),
  warning('Warning'),
  critical('Critical');

  const AlertSeverity(this.wire);
  final String wire;

  static AlertSeverity fromWire(Object? value) {
    final s = value?.toString();
    return AlertSeverity.values.firstWhere(
      (e) => e.wire == s,
      orElse: () => AlertSeverity.info,
    );
  }
}

enum AlertType {
  highRiskScore('HighRiskScore'),
  emergencyResponse('EmergencyResponse'),
  missedFollowUp('MissedFollowUp'),
  missedMedication('MissedMedication'),
  repeatedNotGood('RepeatedNotGood');

  const AlertType(this.wire);
  final String wire;

  static AlertType fromWire(Object? value) {
    final s = value?.toString();
    return AlertType.values.firstWhere(
      (e) => e.wire == s,
      orElse: () => AlertType.highRiskScore,
    );
  }
}

enum EmergencyTriageLevel {
  red('Red'),
  orange('Orange'),
  yellow('Yellow');

  const EmergencyTriageLevel(this.wire);
  final String wire;

  String get label => switch (this) {
        EmergencyTriageLevel.red => 'Red',
        EmergencyTriageLevel.orange => 'Orange',
        EmergencyTriageLevel.yellow => 'Yellow',
      };

  static EmergencyTriageLevel fromWire(Object? value) {
    final s = value?.toString();
    return EmergencyTriageLevel.values.firstWhere(
      (e) => e.wire == s,
      orElse: () => EmergencyTriageLevel.red,
    );
  }
}

enum EmergencyStatus {
  pending('Pending'),
  responding('Responding'),
  resolved('Resolved');

  const EmergencyStatus(this.wire);
  final String wire;

  String get label => switch (this) {
        EmergencyStatus.pending => 'Pending',
        EmergencyStatus.responding => 'Responding',
        EmergencyStatus.resolved => 'Resolved',
      };

  static EmergencyStatus fromWire(Object? value) {
    final s = value?.toString();
    return EmergencyStatus.values.firstWhere(
      (e) => e.wire == s,
      orElse: () => EmergencyStatus.pending,
    );
  }
}

enum MedicationLogStatus {
  pending('Pending'),
  taken('Taken'),
  skipped('Skipped'),
  delayed('Delayed'),
  missed('Missed');

  const MedicationLogStatus(this.wire);
  final String wire;

  String get label => switch (this) {
        MedicationLogStatus.pending => 'Pending',
        MedicationLogStatus.taken => 'Taken',
        MedicationLogStatus.skipped => 'Skipped',
        MedicationLogStatus.delayed => 'Delayed',
        MedicationLogStatus.missed => 'Missed',
      };

  static MedicationLogStatus fromWire(Object? value) {
    final s = value?.toString();
    return MedicationLogStatus.values.firstWhere(
      (e) => e.wire == s,
      orElse: () => MedicationLogStatus.pending,
    );
  }
}

enum YesNo {
  no('No'),
  yes('Yes');

  const YesNo(this.wire);
  final String wire;

  static YesNo fromWire(Object? value) {
    final s = value?.toString();
    return YesNo.values.firstWhere(
      (e) => e.wire == s,
      orElse: () => YesNo.no,
    );
  }
}

enum Gender {
  male('Male'),
  female('Female');

  const Gender(this.wire);
  final String wire;

  static Gender fromWire(Object? value) {
    final s = value?.toString();
    return Gender.values.firstWhere(
      (e) => e.wire == s,
      orElse: () => Gender.male,
    );
  }
}
