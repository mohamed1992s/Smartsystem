import '../../core/network/api_client.dart';
import '../../domain/models/notification_models.dart';

/// Notifications inbox for the currently signed-in user.
class NotificationService {
  NotificationService(this._client);
  final ApiClient _client;

  Future<List<AppNotification>> list({int take = 50}) => _client.getJson(
        '/api/notifications',
        query: {'take': take},
        fromJson: (d) => (d as List)
            .cast<Map<String, dynamic>>()
            .map(AppNotification.fromJson)
            .toList(),
      );

  Future<List<InAppNotificationModel>> getUnreadNotifications({
    int take = 50,
  }) {
    return _client.getJson<List<InAppNotificationModel>>(
      '/api/notifications/unread',
      query: {'take': take},
      fromJson: (data) {
        final map = _asMap(data);
        return _asList(map['notifications'])
            .map(InAppNotificationModel.fromJson)
            .toList();
      },
    );
  }

  Future<List<InAppNotificationModel>> getNotifications({int take = 50}) {
    return _client.getJson<List<InAppNotificationModel>>(
      '/api/notifications',
      query: {'take': take},
      fromJson: (data) {
        if (data is List) {
          return _asList(data).map(InAppNotificationModel.fromJson).toList();
        }
        final map = _asMap(data);
        return _asList(map['notifications'])
            .map(InAppNotificationModel.fromJson)
            .toList();
      },
    );
  }

  Future<void> markRead(int notificationId) => _client.patchJson<void>(
        '/api/notifications/$notificationId/read',
        fromJson: (_) {},
      );

  Future<void> markNotificationRead(int notificationId) {
    return markRead(notificationId);
  }

  Future<void> markAllRead() => _client.patchJson<void>(
        '/api/notifications/read-all',
        fromJson: (_) {},
      );
}

Map<String, dynamic> _asMap(Object? value) {
  if (value is Map<String, dynamic>) return value;
  if (value is Map) {
    return value.map((key, val) => MapEntry(key.toString(), val));
  }
  return const <String, dynamic>{};
}

List<Map<String, dynamic>> _asList(Object? value) {
  if (value is! List) return const <Map<String, dynamic>>[];
  return value.map(_asMap).toList();
}
