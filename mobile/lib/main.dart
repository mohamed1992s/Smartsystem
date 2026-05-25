import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/providers.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'data/services/local_notifications_service.dart';
import 'domain/models/settings_models.dart';
import 'l10n/l10n.dart';
import 'presentation/auth/auth_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Local notifications must be ready BEFORE runApp so cold-start payloads
  // (taps that launched the app) are not lost.
  await LocalNotificationsService.init();

  runApp(const ProviderScope(child: SpfsApp()));
}

class SpfsApp extends ConsumerStatefulWidget {
  const SpfsApp({super.key});

  @override
  ConsumerState<SpfsApp> createState() => _SpfsAppState();
}

class _SpfsAppState extends ConsumerState<SpfsApp> {
  StreamSubscription<String>? _payloadSub;

  @override
  void initState() {
    super.initState();

    // Wire 401 → logout into the API client.
    final api = ref.read(apiClientProvider);
    api.setUnauthorizedHandler(() {
      ref.read(authControllerProvider.notifier).logout();
    });

    // Subscribe to notification taps and deep-link into go_router.
    _payloadSub = LocalNotificationsService.payloadStream.listen(
      _handlePayload,
    );
  }

  @override
  void dispose() {
    _payloadSub?.cancel();
    super.dispose();
  }

  /// Translates a `spfs://...` notification payload into a go_router path.
  void _handlePayload(String payload) {
    final uri = Uri.tryParse(payload);
    if (uri == null) return;

    final router = ref.read(routerProvider);

    // Format: spfs://followup/{planId}  → /patient/follow-up/{planId}
    // Format: spfs://med/{doseId}       → /patient/medications
    final host = uri.host;
    final segments = uri.pathSegments;

    if (host == 'followup' && segments.isNotEmpty) {
      final id = segments.first;
      router.go('/patient/follow-up/$id');
      return;
    }

    if (host == 'med') {
      router.go('/patient/medications');
      return;
    }
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(routerProvider);
    final settings = ref.watch(appSettingsControllerProvider).valueOrNull ??
        AppSettings.defaults;
    return MaterialApp.router(
      title: 'Napd',
      onGenerateTitle: (context) => context.l10n.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: settings.themeMode.materialMode,
      locale: Locale(settings.languageCode),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      routerConfig: router,
    );
  }
}
