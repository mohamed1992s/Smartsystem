import 'package:flutter/material.dart';

enum AppThemePreference {
  system('system', 'System default'),
  light('light', 'Light'),
  dark('dark', 'Dark');

  const AppThemePreference(this.storageValue, this.label);
  final String storageValue;
  final String label;

  ThemeMode get materialMode => switch (this) {
        AppThemePreference.system => ThemeMode.system,
        AppThemePreference.light => ThemeMode.light,
        AppThemePreference.dark => ThemeMode.dark,
      };

  static AppThemePreference fromStorage(Object? value) {
    final raw = value?.toString();
    return AppThemePreference.values.firstWhere(
      (mode) => mode.storageValue == raw,
      orElse: () => AppThemePreference.system,
    );
  }
}

class AppSettings {
  const AppSettings({
    required this.languageCode,
    required this.themeMode,
    required this.notificationsEnabled,
  });

  static const defaults = AppSettings(
    languageCode: 'en',
    themeMode: AppThemePreference.system,
    notificationsEnabled: true,
  );

  final String languageCode;
  final AppThemePreference themeMode;
  final bool notificationsEnabled;

  String get languageLabel => languageCode == 'ar' ? 'Arabic' : 'English';

  AppSettings copyWith({
    String? languageCode,
    AppThemePreference? themeMode,
    bool? notificationsEnabled,
  }) {
    return AppSettings(
      languageCode: languageCode ?? this.languageCode,
      themeMode: themeMode ?? this.themeMode,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
    );
  }
}
