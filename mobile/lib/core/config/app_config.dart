/// Application-wide configuration.
///
/// In production these values should come from --dart-define or a flavor
/// file. For local development we hard-code the SPFS .NET API base URL.
class AppConfig {
  AppConfig._();

  /// HTTP base URL of the ASP.NET Core backend (api/ is intentionally part of
  /// every endpoint path so it stays explicit at the call site).
  ///
  /// Local development defaults to this workstation's Wi-Fi IP so a physical
  /// Android phone can reach the ASP.NET Core API. Override with:
  /// --dart-define=SPFS_API_BASE_URL=http://<host>:5194
  /// Android emulator: http://10.0.2.2:5194
  /// Windows/web on the same PC: http://localhost:5194
  static const String apiBaseUrl = String.fromEnvironment(
    'SPFS_API_BASE_URL',
    defaultValue: 'http://192.168.1.8:5194',
  );

  static String get emergencyHubUrl => '$apiBaseUrl/hubs/emergencies';

  /// Default request timeout for non-streaming endpoints.
  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 20);

  /// Polling interval for the in-app notifications inbox.
  static const Duration notificationPollInterval = Duration(seconds: 30);
}
