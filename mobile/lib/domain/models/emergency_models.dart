import '../enums/enums.dart';

class EmergencyIncident {
  const EmergencyIncident({
    required this.emergencyId,
    required this.patientId,
    required this.patientName,
    required this.triageLevel,
    required this.status,
    required this.reason,
    required this.triggeredAt,
    required this.respondingAt,
    required this.resolvedAt,
    required this.updatedAt,
    required this.assignedDoctorId,
    required this.assignedDoctorName,
  });

  final String emergencyId;
  final int patientId;
  final String patientName;
  final EmergencyTriageLevel triageLevel;
  final EmergencyStatus status;
  final String reason;
  final DateTime triggeredAt;
  final DateTime? respondingAt;
  final DateTime? resolvedAt;
  final DateTime updatedAt;
  final int? assignedDoctorId;
  final String? assignedDoctorName;

  factory EmergencyIncident.fromJson(Map<String, dynamic> json) {
    return EmergencyIncident(
      emergencyId: json['emergencyId']?.toString() ?? '',
      patientId: (json['patientId'] as num).toInt(),
      patientName: json['patientName'] as String? ?? '',
      triageLevel: EmergencyTriageLevel.fromWire(json['triageLevel']),
      status: EmergencyStatus.fromWire(json['status']),
      reason: json['reason'] as String? ?? '',
      triggeredAt: DateTime.parse(json['triggeredAt'] as String).toLocal(),
      respondingAt: _dateOrNull(json['respondingAt']),
      resolvedAt: _dateOrNull(json['resolvedAt']),
      updatedAt: DateTime.parse(json['updatedAt'] as String).toLocal(),
      assignedDoctorId: (json['assignedDoctorId'] as num?)?.toInt(),
      assignedDoctorName: json['assignedDoctorName'] as String?,
    );
  }

  factory EmergencyIncident.fromDynamic(Object? value) {
    if (value is Map<String, dynamic>) {
      return EmergencyIncident.fromJson(value);
    }
    if (value is Map) {
      return EmergencyIncident.fromJson(
        value.map((key, val) => MapEntry(key.toString(), val)),
      );
    }
    throw ArgumentError('Invalid emergency payload.');
  }

  static DateTime? _dateOrNull(Object? value) {
    if (value == null) return null;
    return DateTime.parse(value as String).toLocal();
  }
}

enum EmergencyRealtimeEventType { alert, statusChanged }

class EmergencyRealtimeEvent {
  const EmergencyRealtimeEvent({
    required this.type,
    required this.incident,
  });

  final EmergencyRealtimeEventType type;
  final EmergencyIncident incident;
}
