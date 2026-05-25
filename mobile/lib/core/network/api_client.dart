import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';

import '../config/app_config.dart';
import '../error/api_exception.dart';
import '../storage/token_storage.dart';

/// Thin Dio wrapper that:
///   • injects the JWT on every request
///   • unwraps the unified `ApiResponse<T>` envelope when present
///   • raises [ApiException] on non-2xx (incl. 401) so the UI never sees Dio
///   • exposes a hook to clear the session when the token is rejected
class ApiClient {
  ApiClient(this._tokenStorage, {Dio? dio}) : _dio = dio ?? _build() {
    _dio.options
      ..baseUrl = AppConfig.apiBaseUrl
      ..connectTimeout = AppConfig.connectTimeout
      ..receiveTimeout = AppConfig.receiveTimeout
      ..headers['Accept'] = 'application/json';

    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await _tokenStorage.readToken();
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          if (kDebugMode) {
            _debugPrint('HTTP request: ${options.method} ${options.uri}');
            _debugPrint(
              'HTTP content-type: ${options.contentType ?? options.headers[Headers.contentTypeHeader] ?? '(default)'}',
            );
            _debugPrint(
                'HTTP headers: ${_formatForLog(_redactHeaders(options.headers))}');
            _debugPrint('HTTP body: ${_formatForLog(options.data)}');
          }
          handler.next(options);
        },
        onResponse: (response, handler) {
          if (kDebugMode) {
            _debugPrint(
              'HTTP response: ${response.statusCode} ${response.requestOptions.uri}',
            );
            _debugPrint('HTTP raw response: ${_formatForLog(response.data)}');
          }
          handler.next(response);
        },
        onError: (e, handler) async {
          if (kDebugMode) {
            _debugPrint(
              'HTTP exception: ${e.requestOptions.method} ${e.requestOptions.uri} '
              'failed with ${e.response?.statusCode ?? e.type}; message=${e.message}',
            );
            _debugPrint(
                'HTTP failed request body: ${_formatForLog(e.requestOptions.data)}');
            _debugPrint(
                'HTTP error response: ${_formatForLog(e.response?.data)}');
            _debugPrint('HTTP stack trace: ${e.stackTrace}');
          }
          if (e.response?.statusCode == 401) {
            await _tokenStorage.clear();
            _onUnauthorized?.call();
          }
          handler.next(e);
        },
      ),
    );
  }

  static Dio _build() => Dio();

  final Dio _dio;
  final TokenStorage _tokenStorage;
  void Function()? _onUnauthorized;

  /// Register a callback fired when any request returns 401. The router uses
  /// this to bounce the user back to the login screen.
  void setUnauthorizedHandler(void Function() handler) {
    _onUnauthorized = handler;
  }

  /// GET that auto-unwraps `{ success, message, data }` when present, while
  /// also accepting raw endpoint payloads.
  Future<T> getJson<T>(
    String path, {
    Map<String, dynamic>? query,
    required T Function(Object? data) fromJson,
  }) async {
    try {
      final res = await _dio.get<dynamic>(path, queryParameters: query);
      return _unwrap<T>(res.data, fromJson);
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<T> postJson<T>(
    String path, {
    Object? body,
    Map<String, dynamic>? query,
    required T Function(Object? data) fromJson,
  }) async {
    try {
      final res = await _dio.post<dynamic>(
        path,
        data: body,
        queryParameters: query,
        options: Options(contentType: Headers.jsonContentType),
      );
      return _unwrap<T>(res.data, fromJson);
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<T> postMultipart<T>(
    String path, {
    required FormData formData,
    Map<String, dynamic>? query,
    required T Function(Object? data) fromJson,
  }) async {
    try {
      final res = await _dio.post<dynamic>(
        path,
        data: formData,
        queryParameters: query,
      );
      return _unwrap<T>(res.data, fromJson);
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<T> putJson<T>(
    String path, {
    Object? body,
    Map<String, dynamic>? query,
    required T Function(Object? data) fromJson,
  }) async {
    try {
      final res = await _dio.put<dynamic>(
        path,
        data: body,
        queryParameters: query,
        options: Options(contentType: Headers.jsonContentType),
      );
      return _unwrap<T>(res.data, fromJson);
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<T> patchJson<T>(
    String path, {
    Object? body,
    Map<String, dynamic>? query,
    required T Function(Object? data) fromJson,
  }) async {
    try {
      final res = await _dio.patch<dynamic>(
        path,
        data: body,
        queryParameters: query,
        options: Options(contentType: Headers.jsonContentType),
      );
      return _unwrap<T>(res.data, fromJson);
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<T> deleteJson<T>(
    String path, {
    Object? body,
    Map<String, dynamic>? query,
    required T Function(Object? data) fromJson,
  }) async {
    try {
      final res = await _dio.delete<dynamic>(
        path,
        data: body,
        queryParameters: query,
        options: Options(contentType: Headers.jsonContentType),
      );
      return _unwrap<T>(res.data, fromJson);
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  T _unwrap<T>(Object? raw, T Function(Object? data) fromJson) {
    if (raw is Map<String, dynamic>) {
      if (raw.containsKey('success')) {
        final ok = raw['success'] == true;
        if (!ok) {
          throw ApiException(
            (raw['message'] as String?) ?? 'Request failed.',
          );
        }
        return fromJson(raw['data']);
      }

      return fromJson(raw);
    }
    return fromJson(raw);
  }

  static void _debugPrint(String message) {
    debugPrint('[ApiClient] $message');
  }

  static Map<String, dynamic> _redactHeaders(Map<String, dynamic> headers) {
    final redacted = <String, dynamic>{};
    for (final entry in headers.entries) {
      final key = entry.key;
      final lower = key.toLowerCase();
      redacted[key] = lower == 'authorization' ? '[REDACTED]' : entry.value;
    }
    return redacted;
  }

  static String _formatForLog(Object? value) {
    const maxLength = 2000;
    if (value == null) return 'null';

    if (value is FormData) {
      final fields = value.fields.map((field) => field.key).join(', ');
      final files = value.files.map((file) => file.key).join(', ');
      return 'FormData(fields: [$fields], files: [$files])';
    }

    String text;
    try {
      text = value is String
          ? value
          : const JsonEncoder.withIndent('  ').convert(value);
    } catch (_) {
      text = value.toString();
    }

    if (text.length <= maxLength) return text;
    return '${text.substring(0, maxLength)}...<truncated>';
  }
}
