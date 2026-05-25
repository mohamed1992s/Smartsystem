import '../config/app_config.dart';

String? resolveBackendUrl(String? value) {
  final raw = value?.trim();
  if (raw == null || raw.isEmpty) return null;

  final uri = Uri.tryParse(raw);
  if (uri != null && uri.hasScheme) return raw;

  final base = Uri.parse(AppConfig.apiBaseUrl);
  final path = raw.startsWith('/') ? raw : '/$raw';
  return base.resolve(path).toString();
}
