import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../domain/models/settings_models.dart';

class SettingsService {
  SettingsService(this._storage);
  final FlutterSecureStorage _storage;

  static const _languageKey = 'spfs.settings.language';
  static const _themeKey = 'spfs.settings.theme';
  static const _notificationsKey = 'spfs.settings.notifications';

  Future<AppSettings> read() async {
    final languageCode = await _storage.read(key: _languageKey);
    final themeMode = await _storage.read(key: _themeKey);
    final notifications = await _storage.read(key: _notificationsKey);

    return AppSettings(
      languageCode: languageCode == 'ar' ? 'ar' : 'en',
      themeMode: AppThemePreference.fromStorage(themeMode),
      notificationsEnabled: notifications == null || notifications == 'true',
    );
  }

  Future<void> save(AppSettings settings) async {
    await Future.wait([
      _storage.write(key: _languageKey, value: settings.languageCode),
      _storage.write(
        key: _themeKey,
        value: settings.themeMode.storageValue,
      ),
      _storage.write(
        key: _notificationsKey,
        value: settings.notificationsEnabled.toString(),
      ),
    ]);
  }
}

class AppSettingsController extends StateNotifier<AsyncValue<AppSettings>> {
  AppSettingsController(this._service) : super(const AsyncValue.loading()) {
    _load();
  }

  final SettingsService _service;

  Future<void> _load() async {
    try {
      state = AsyncValue.data(await _service.read());
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> setLanguage(String languageCode) {
    return _update(
      (settings) => settings.copyWith(
        languageCode: languageCode == 'ar' ? 'ar' : 'en',
      ),
    );
  }

  Future<void> setThemeMode(AppThemePreference themeMode) {
    return _update((settings) => settings.copyWith(themeMode: themeMode));
  }

  Future<void> setNotificationsEnabled(bool enabled) {
    return _update(
      (settings) => settings.copyWith(notificationsEnabled: enabled),
    );
  }

  Future<void> _update(
      AppSettings Function(AppSettings settings) update) async {
    final next = update(state.valueOrNull ?? AppSettings.defaults);
    state = AsyncValue.data(next);
    await _service.save(next);
  }
}
