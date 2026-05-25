import 'dart:io';

import 'package:dio/dio.dart';

import '../../core/network/api_client.dart';
import '../../core/network/backend_url.dart';
import '../../domain/models/profile_menu_models.dart';

class ProfileService {
  ProfileService(this._client);
  final ApiClient _client;

  Future<UserProfile> getProfile() => _client.getJson(
        '/api/profile',
        fromJson: (data) => UserProfile.fromJson(data as Map<String, dynamic>),
      );

  Future<UserProfile> updateProfile(UpdateProfileRequest request) =>
      _client.putJson(
        '/api/profile',
        body: request.toJson(),
        fromJson: (data) => UserProfile.fromJson(data as Map<String, dynamic>),
      );

  Future<String> uploadProfileAvatar(File image) async {
    final fileName = image.uri.pathSegments.isEmpty
        ? 'avatar.jpg'
        : image.uri.pathSegments.last;

    return _client.postMultipart(
      '/api/profile/avatar',
      formData: FormData.fromMap({
        'avatar': await MultipartFile.fromFile(
          image.path,
          filename: fileName,
        ),
      }),
      fromJson: (data) {
        final map = data as Map<String, dynamic>;
        return resolveBackendUrl(
              (map['avatarUrl'] ?? map['avatar'] ?? map['profileImageUrl'])
                  ?.toString(),
            ) ??
            '';
      },
    );
  }
}
