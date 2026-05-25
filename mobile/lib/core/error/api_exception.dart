import 'package:dio/dio.dart';

/// Domain-level exception that wraps any failure from the SPFS backend so
/// the UI layer can show a friendly message without depending on Dio.
class ApiException implements Exception {
  ApiException(
    this.message, {
    this.statusCode,
    this.isUnauthorized = false,
    this.requestUrl,
  });

  final String message;
  final int? statusCode;
  final bool isUnauthorized;
  final String? requestUrl;

  factory ApiException.fromDio(DioException e) {
    final response = e.response;
    final status = response?.statusCode;

    String message;
    final data = response?.data;
    if (status == 404) {
      message =
          'This service endpoint was not found. Please make sure the app is connected to the latest backend.';
    } else if (data is Map<String, dynamic>) {
      message = (data['message'] as String?) ??
          (data['title'] as String?) ??
          'Request failed.';
    } else if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        e.type == DioExceptionType.sendTimeout) {
      message = 'Connection timed out. Please check your network.';
    } else if (e.type == DioExceptionType.connectionError) {
      message = 'Unable to reach the server. Please check your network.';
    } else {
      message = e.message ?? 'Network error.';
    }

    return ApiException(
      message,
      statusCode: status,
      isUnauthorized: status == 401,
      requestUrl: e.requestOptions.uri.toString(),
    );
  }

  @override
  String toString() => message;
}
