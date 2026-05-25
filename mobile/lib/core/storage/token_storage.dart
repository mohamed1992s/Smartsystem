import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Persists the authenticated user's JWT and a small profile snapshot in
/// platform-secure storage (Keychain / Keystore / DPAPI).
class TokenStorage {
  TokenStorage(this._storage);

  static const _kToken = 'spfs.jwt';
  static const _kRole = 'spfs.role';
  static const _kUserId = 'spfs.userId';
  static const _kEmail = 'spfs.email';
  static const _kFullName = 'spfs.fullName';
  static const _kLinkedPatientId = 'spfs.linkedPatientId';
  static const _kExpiresAt = 'spfs.expiresAt';

  final FlutterSecureStorage _storage;

  Future<void> save({
    required String token,
    required String role,
    required String userId,
    required String email,
    required String fullName,
    required DateTime expiresAt,
    int? linkedPatientId,
  }) async {
    await Future.wait([
      _storage.write(key: _kToken, value: token),
      _storage.write(key: _kRole, value: role),
      _storage.write(key: _kUserId, value: userId),
      _storage.write(key: _kEmail, value: email),
      _storage.write(key: _kFullName, value: fullName),
      _storage.write(key: _kExpiresAt, value: expiresAt.toIso8601String()),
      _storage.write(
        key: _kLinkedPatientId,
        value: linkedPatientId?.toString(),
      ),
    ]);
  }

  Future<String?> readToken() => _storage.read(key: _kToken);
  Future<String?> readRole() => _storage.read(key: _kRole);
  Future<String?> readUserId() => _storage.read(key: _kUserId);
  Future<String?> readEmail() => _storage.read(key: _kEmail);
  Future<String?> readFullName() => _storage.read(key: _kFullName);

  Future<int?> readLinkedPatientId() async {
    final raw = await _storage.read(key: _kLinkedPatientId);
    return raw == null ? null : int.tryParse(raw);
  }

  Future<DateTime?> readExpiresAt() async {
    final raw = await _storage.read(key: _kExpiresAt);
    return raw == null ? null : DateTime.tryParse(raw);
  }

  Future<void> clear() => _storage.deleteAll();
}
