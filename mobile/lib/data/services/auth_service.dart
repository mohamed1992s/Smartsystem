import '../../core/network/api_client.dart';
import '../../domain/enums/enums.dart';
import '../../domain/models/auth_models.dart';

/// Wraps `/api/auth` endpoints.
class AuthService {
  AuthService(this._client);
  final ApiClient _client;

  Future<AuthResponse> login({
    required String email,
    required String password,
    required UserRole role,
  }) {
    return _client.postJson<AuthResponse>(
      '/api/auth/login',
      body: {
        'email': email,
        'password': password,
        'role': role.wire,
      },
      fromJson: (data) => AuthResponse.fromJson(data as Map<String, dynamic>),
    );
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) {
    return _client.postJson<void>(
      '/api/auth/change-password',
      body: {
        'currentPassword': currentPassword,
        'newPassword': newPassword,
      },
      fromJson: (_) {},
    );
  }
}
