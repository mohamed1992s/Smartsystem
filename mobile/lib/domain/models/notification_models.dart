import '../enums/enums.dart';

class AppNotification {
  AppNotification({
    required this.notificationId,
    required this.type,
    required this.title,
    required this.body,
    required this.payloadJson,
    required this.createdAt,
    required this.readAt,
  });

  final int notificationId;
  final NotificationType type;
  final String title;
  final String body;
  final String? payloadJson;
  final DateTime createdAt;
  final DateTime? readAt;

  bool get isRead => readAt != null;
  bool get isEmergency => type == NotificationType.emergencyAlert;

  factory AppNotification.fromJson(Map<String, dynamic> j) => AppNotification(
        notificationId: (j['notificationId'] as num).toInt(),
        type: NotificationType.fromWire(j['type']),
        title: j['title'] as String? ?? '',
        body: j['body'] as String? ?? '',
        payloadJson: j['payloadJson'] as String?,
        createdAt: DateTime.parse(j['createdAt'] as String),
        readAt:
            j['readAt'] == null ? null : DateTime.parse(j['readAt'] as String),
      );
}

class InAppNotificationModel {
  const InAppNotificationModel({
    required this.id,
    required this.title,
    required this.body,
    required this.type,
    required this.relatedEntityId,
    required this.isRead,
    required this.createdAt,
  });

  final int id;
  final String title;
  final String body;
  final String type;
  final String? relatedEntityId;
  final bool isRead;
  final DateTime? createdAt;

  factory InAppNotificationModel.fromJson(Map<String, dynamic> json) {
    return InAppNotificationModel(
      id: _readInt(json['id'] ?? json['notificationId']),
      title: _readString(json['title']),
      body: _readString(json['body']),
      type: _readString(json['type'], fallback: 'General'),
      relatedEntityId: _readNullableString(json['relatedEntityId']) ??
          _extractRelatedEntityId(_readNullableString(json['payloadJson'])),
      isRead: _readBool(json['isRead']) || json['readAt'] != null,
      createdAt: _readDate(json['createdAt']),
    );
  }
}

int _readInt(Object? value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value) ?? 0;
  return 0;
}

bool _readBool(Object? value) {
  if (value is bool) return value;
  if (value is String) return value.toLowerCase() == 'true';
  if (value is num) return value != 0;
  return false;
}

String _readString(Object? value, {String fallback = ''}) {
  final text = value?.toString().trim();
  return text == null || text.isEmpty ? fallback : text;
}

String? _readNullableString(Object? value) {
  final text = value?.toString().trim();
  return text == null || text.isEmpty ? null : text;
}

DateTime? _readDate(Object? value) {
  final text = _readNullableString(value);
  if (text == null) return null;
  return DateTime.tryParse(text)?.toLocal();
}

String? _extractRelatedEntityId(String? payloadJson) {
  if (payloadJson == null || payloadJson.isEmpty) return null;
  final keys = [
    'riskAlertId',
    'appointmentId',
    'patientId',
  ];
  for (final key in keys) {
    final match = RegExp('"$key"\\s*:\\s*"?([^",}]+)"?').firstMatch(
      payloadJson,
    );
    final value = match?.group(1)?.trim();
    if (value != null && value.isNotEmpty) return value;
  }
  return null;
}
