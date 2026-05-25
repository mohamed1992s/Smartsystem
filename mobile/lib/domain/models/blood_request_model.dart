enum BloodRequestUrgency {
  normal('Normal'),
  urgent('Urgent'),
  critical('Critical');

  const BloodRequestUrgency(this.wire);
  final String wire;

  static BloodRequestUrgency fromWire(Object? value) {
    final raw = value?.toString();
    return BloodRequestUrgency.values.firstWhere(
      (item) => item.wire == raw,
      orElse: () => BloodRequestUrgency.normal,
    );
  }
}

enum BloodRequestStatus {
  pending('Pending'),
  approved('Approved'),
  rejected('Rejected'),
  fulfilled('Fulfilled'),
  cancelled('Cancelled');

  const BloodRequestStatus(this.wire);
  final String wire;

  static BloodRequestStatus fromWire(Object? value) {
    final raw = value?.toString();
    return BloodRequestStatus.values.firstWhere(
      (item) => item.wire == raw,
      orElse: () => BloodRequestStatus.pending,
    );
  }
}

class BloodRequest {
  BloodRequest({
    required this.id,
    required this.patientId,
    required this.patientName,
    this.doctorId,
    this.doctorName,
    required this.requestedBloodType,
    required this.unitsRequested,
    required this.reason,
    required this.urgency,
    required this.status,
    this.rejectionReason,
    required this.createdAt,
    this.updatedAt,
    this.fulfilledAt,
  });

  final int id;
  final int patientId;
  final String patientName;
  final int? doctorId;
  final String? doctorName;
  final String requestedBloodType;
  final int unitsRequested;
  final String reason;
  final BloodRequestUrgency urgency;
  final BloodRequestStatus status;
  final String? rejectionReason;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final DateTime? fulfilledAt;

  factory BloodRequest.fromJson(Map<String, dynamic> json) {
    return BloodRequest(
      id: _asInt(json['id']),
      patientId: _asInt(json['patientId']),
      patientName: json['patientName'] as String? ?? '',
      doctorId: _asNullableInt(json['doctorId']),
      doctorName: json['doctorName'] as String?,
      requestedBloodType: json['requestedBloodType'] as String? ?? '',
      unitsRequested: _asInt(json['unitsRequested']),
      reason: json['reason'] as String? ?? '',
      urgency: BloodRequestUrgency.fromWire(json['urgency']),
      status: BloodRequestStatus.fromWire(json['status']),
      rejectionReason: json['rejectionReason'] as String?,
      createdAt: _asDate(json['createdAt']) ?? DateTime.now(),
      updatedAt: _asDate(json['updatedAt']),
      fulfilledAt: _asDate(json['fulfilledAt']),
    );
  }
}

class CreateBloodRequestRequest {
  CreateBloodRequestRequest({
    this.patientId,
    required this.requestedBloodType,
    required this.unitsRequested,
    required this.reason,
    required this.urgency,
  });

  final int? patientId;
  final String requestedBloodType;
  final int unitsRequested;
  final String reason;
  final BloodRequestUrgency urgency;

  Map<String, dynamic> toJson() => {
        'patientId': patientId,
        'requestedBloodType': requestedBloodType,
        'unitsRequested': unitsRequested,
        'reason': reason,
        'urgency': urgency.wire,
      };
}

class UpdateBloodRequestStatusRequest {
  UpdateBloodRequestStatusRequest({
    required this.status,
    this.rejectionReason,
  });

  final BloodRequestStatus status;
  final String? rejectionReason;

  Map<String, dynamic> toJson() => {
        'status': status.wire,
        'rejectionReason': _nullIfBlank(rejectionReason),
      };
}

int _asInt(Object? value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value?.toString() ?? '') ?? 0;
}

int? _asNullableInt(Object? value) {
  if (value == null) return null;
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value.toString());
}

DateTime? _asDate(Object? value) {
  final raw = value?.toString();
  if (raw == null || raw.isEmpty) return null;
  return DateTime.tryParse(raw);
}

String? _nullIfBlank(String? value) {
  final trimmed = value?.trim();
  return trimmed == null || trimmed.isEmpty ? null : trimmed;
}
