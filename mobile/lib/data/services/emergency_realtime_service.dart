import 'dart:async';

import 'package:signalr_netcore/signalr_client.dart';

import '../../core/config/app_config.dart';
import '../../core/storage/token_storage.dart';
import '../../domain/enums/enums.dart';
import '../../domain/models/emergency_models.dart';

class EmergencyRealtimeService {
  EmergencyRealtimeService(this._tokenStorage);

  final TokenStorage _tokenStorage;
  final _events = StreamController<EmergencyRealtimeEvent>.broadcast();

  HubConnection? _hub;
  Future<void>? _connecting;

  Stream<EmergencyRealtimeEvent> get events => _events.stream;

  Future<void> connect() {
    final state = _hub?.state;
    if (state == HubConnectionState.Connected ||
        state == HubConnectionState.Connecting ||
        state == HubConnectionState.Reconnecting) {
      return Future.value();
    }

    return _connecting ??= _start().whenComplete(() => _connecting = null);
  }

  Future<EmergencyIncident> triggerEmergency({
    EmergencyTriageLevel triageLevel = EmergencyTriageLevel.red,
    String? reason,
  }) async {
    await connect();
    final result = await _requireHub().invoke(
      'TriggerEmergency',
      args: [
        {
          'triageLevel': triageLevel.wire,
          'reason': reason,
        }
      ],
    );
    return EmergencyIncident.fromDynamic(result);
  }

  Future<EmergencyIncident> acknowledge(String emergencyId) async {
    await connect();
    final result = await _requireHub().invoke(
      'AcknowledgeEmergency',
      args: [emergencyId],
    );
    return EmergencyIncident.fromDynamic(result);
  }

  Future<EmergencyIncident> resolve(String emergencyId, {String? notes}) async {
    await connect();
    final result = await _requireHub().invoke(
      'ResolveEmergency',
      args: [
        emergencyId,
        {'notes': notes},
      ],
    );
    return EmergencyIncident.fromDynamic(result);
  }

  Future<void> disconnect() async {
    final hub = _hub;
    _hub = null;
    _connecting = null;
    if (hub != null && hub.state != HubConnectionState.Disconnected) {
      await hub.stop();
    }
  }

  Future<void> dispose() async {
    await disconnect();
    await _events.close();
  }

  Future<void> _start() async {
    final token = await _tokenStorage.readToken();
    if (token == null || token.isEmpty) return;

    final options = HttpConnectionOptions(
      accessTokenFactory: () async => await _tokenStorage.readToken() ?? '',
      requestTimeout: AppConfig.connectTimeout.inMilliseconds,
    );

    final hub = HubConnectionBuilder()
        .withUrl(AppConfig.emergencyHubUrl, options: options)
        .withAutomaticReconnect(
      retryDelays: [0, 2000, 5000, 10000, 30000],
    ).build();

    hub.on('ReceiveEmergencyAlert', (args) {
      _emit(EmergencyRealtimeEventType.alert, args);
    });
    hub.on('EmergencyStatusChanged', (args) {
      _emit(EmergencyRealtimeEventType.statusChanged, args);
    });
    hub.onclose(({error}) {
      if (_hub == hub) _hub = null;
    });

    _hub = hub;
    final start = hub.start();
    if (start != null) await start;
  }

  HubConnection _requireHub() {
    final hub = _hub;
    if (hub == null || hub.state != HubConnectionState.Connected) {
      throw StateError('Emergency realtime hub is not connected.');
    }
    return hub;
  }

  void _emit(EmergencyRealtimeEventType type, List<Object?>? args) {
    if (args == null || args.isEmpty || args.first == null) return;
    try {
      _events.add(
        EmergencyRealtimeEvent(
          type: type,
          incident: EmergencyIncident.fromDynamic(args.first),
        ),
      );
    } catch (_) {
      // Ignore malformed hub payloads; REST refresh will recover the UI.
    }
  }
}
