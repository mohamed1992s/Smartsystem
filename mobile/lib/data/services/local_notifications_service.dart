import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../../domain/models/medication_log_models.dart';

/// Local (device-side) notification scheduler used to remind the patient
/// about upcoming follow-up check-ins and medication doses.
///
/// Backend pushes the canonical schedule via `PatientScheduleSync` and this
/// service materialises it as exact zoned local notifications. Tapping a
/// notification produces a `spfs://...` payload that is forwarded through
/// [payloadStream] for `main.dart` to deep-link into go_router.
class LocalNotificationsService {
  LocalNotificationsService._();

  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static const String _channelId = 'spfs_default';
  static const String _channelName = 'Napd Reminders';
  static const String _channelDescription =
      'Follow-up check-ins and medication reminders.';

  static final StreamController<String> _payloadController =
      StreamController<String>.broadcast();

  /// Stream of notification payloads (`spfs://med/{id}`, `spfs://followup/{id}`).
  static Stream<String> get payloadStream => _payloadController.stream;

  static bool _initialized = false;

  /// Must be awaited from `main()` BEFORE `runApp`.
  static Future<void> init() async {
    if (_initialized) return;

    // 1. Time zone database for zonedSchedule.
    tzdata.initializeTimeZones();
    try {
      // Best-effort local zone detection. Falls back to UTC if unavailable.
      tz.setLocalLocation(tz.local);
    } catch (_) {
      tz.setLocalLocation(tz.getLocation('UTC'));
    }

    // 2. Plugin init (Android + iOS).
    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const darwinInit = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    const initSettings = InitializationSettings(
      android: androidInit,
      iOS: darwinInit,
      macOS: darwinInit,
    );

    await _plugin.initialize(
      initSettings,
      onDidReceiveNotificationResponse: (response) {
        final payload = response.payload;
        if (payload != null && payload.isNotEmpty) {
          _payloadController.add(payload);
        }
      },
    );

    // 3. Cold-start: handle a notification that launched the app.
    final launchDetails = await _plugin.getNotificationAppLaunchDetails();
    if (launchDetails?.didNotificationLaunchApp ?? false) {
      final payload = launchDetails?.notificationResponse?.payload;
      if (payload != null && payload.isNotEmpty) {
        // Defer until a listener is attached.
        scheduleMicrotask(() => _payloadController.add(payload));
      }
    }

    // 4. Ensure the high-importance channel exists.
    final androidImpl = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (androidImpl != null) {
      await androidImpl.createNotificationChannel(
        const AndroidNotificationChannel(
          _channelId,
          _channelName,
          description: _channelDescription,
          importance: Importance.max,
        ),
      );
    }

    // 5. Permissions (Android 13+ POST_NOTIFICATIONS, iOS alert/sound/badge).
    await _requestPermissions();

    _initialized = true;
  }

  static Future<void> _requestPermissions() async {
    if (Platform.isAndroid) {
      // Android 13+ runtime permission.
      final status = await Permission.notification.status;
      if (status.isDenied || status.isRestricted) {
        await Permission.notification.request();
      }

      final androidImpl = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      // Plugin-level helper (no-op on older Android).
      try {
        await androidImpl?.requestNotificationsPermission();
      } catch (_) {/* older plugin versions */}
      try {
        await androidImpl?.requestExactAlarmsPermission();
      } catch (_) {/* not available everywhere */}
    } else if (Platform.isIOS || Platform.isMacOS) {
      await _plugin
          .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin>()
          ?.requestPermissions(alert: true, badge: true, sound: true);
    }
  }

  /// Wipes every previously scheduled local notification then re-creates the
  /// full set described by [sync] (idempotent, safe to call repeatedly).
  static Future<void> schedulePatientPlan(PatientScheduleSync sync) async {
    if (!_initialized) {
      await init();
    }

    await _plugin.cancelAll();

    final now = DateTime.now();
    var idCounter = 1;

    // -- Follow-up check-ins ---------------------------------------------
    for (final f in sync.followUps) {
      if (!f.scheduledAt.isAfter(now)) continue;
      await _zonedSchedule(
        id: idCounter++,
        title: f.title.isEmpty ? 'Follow-up check-in' : f.title,
        body: f.body.isEmpty ? 'Please complete your daily check-in.' : f.body,
        when: f.scheduledAt,
        payload: 'spfs://followup/${f.followUpPlanId}',
      );
    }

    // -- Medication doses ------------------------------------------------
    for (final m in sync.medications) {
      if (!m.scheduledAt.isAfter(now)) continue;
      final title = 'Time to take ${m.medicineName}';
      final body = m.dosageAmount.isEmpty
          ? 'Tap to confirm your dose.'
          : 'Dose: ${m.dosageAmount}. Tap to confirm.';
      await _zonedSchedule(
        id: idCounter++,
        title: title,
        body: body,
        when: m.scheduledAt,
        payload: 'spfs://med/${m.medicationDoseId}',
      );
    }
  }

  /// Cancels every scheduled local notification.
  static Future<void> cancelAll() => _plugin.cancelAll();

  static Future<void> _zonedSchedule({
    required int id,
    required String title,
    required String body,
    required DateTime when,
    required String payload,
  }) async {
    final tzWhen = tz.TZDateTime.from(when, tz.local);

    const androidDetails = AndroidNotificationDetails(
      _channelId,
      _channelName,
      channelDescription: _channelDescription,
      importance: Importance.max,
      priority: Priority.high,
      category: AndroidNotificationCategory.reminder,
    );
    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );
    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
      macOS: iosDetails,
    );

    await _plugin.zonedSchedule(
      id,
      title,
      body,
      tzWhen,
      details,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      payload: payload,
    );
  }
}
