import '../enums/enums.dart';

/// `SPFS.Application.DTOs.Auth.AuthResponseDto`.
class AuthResponse {
  AuthResponse({
    required this.token,
    required this.expiresAt,
    required this.userId,
    required this.email,
    required this.fullName,
    required this.role,
    this.linkedPatientId,
  });

  final String token;
  final DateTime expiresAt;
  final String userId;
  final String email;
  final String fullName;
  final UserRole role;
  final int? linkedPatientId;

  factory AuthResponse.fromJson(Map<String, dynamic> json) => AuthResponse(
        token: json['token'] as String,
        expiresAt: DateTime.parse(json['expiresAt'] as String),
        userId: json['userId'] as String,
        email: json['email'] as String,
        fullName: json['fullName'] as String,
        role: UserRole.fromWire(json['role']),
        linkedPatientId: json['linkedPatientId'] as int?,
      );
}
