import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../../domain/enums/enums.dart';

/// Snapshot of the authenticated user persisted in secure storage and held
/// in memory by [AuthController]. Treat instances as immutable.
class AuthSession {
  AuthSession({
    required this.token,
    required this.role,
    required this.userId,
    required this.email,
    required this.fullName,
    required this.expiresAt,
    this.linkedPatientId,
  });

  final String token;
  final UserRole role;
  final String userId;
  final String email;
  final String fullName;
  final DateTime expiresAt;
  final int? linkedPatientId;

  bool get isExpired => DateTime.now().isAfter(expiresAt);
}

/// Owns the authenticated session.
///
/// Important state-machine contract (consumed by `app_router.dart`):
///   • `AsyncValue.loading()`  -> ONLY during the initial bootstrap read of
///                                 secure storage on app start. The router
///                                 keeps the splash up while this is the
///                                 case.
///   • `AsyncValue.data(null)` -> No session (logged out). Router sends user
///                                 to /login.
///   • `AsyncValue.data(s)`    -> Logged in. Router sends user to the
///                                 role-specific home.
///
/// `login()` deliberately does NOT flip the controller into the `loading`
/// state, because doing so would cause `go_router`'s redirect to bounce the
/// user back to the splash screen mid-request and produce the visible
/// "reload / flicker" loop. The login button has its own local spinner –
/// the controller only needs to publish the *result*.
///
/// `login()` rethrows on failure so [LoginScreen._submit] can show the
/// error inline. The session itself stays at `data(null)`, which means the
/// form remains mounted and the router does not navigate.
class AuthController extends StateNotifier<AsyncValue<AuthSession?>> {
  AuthController(this._ref) : super(const AsyncValue.loading()) {
    _bootstrap();
  }

  final Ref _ref;

  Future<void> _bootstrap() async {
    try {
      final session = await _readPersisted();
      state = AsyncValue.data(session);
    } catch (_) {
      // A storage failure on cold start should not strand the user on the
      // splash screen forever; treat it as "no session" so the router sends
      // them to /login.
      state = const AsyncValue.data(null);
    }
  }

  Future<AuthSession?> _readPersisted() async {
    final s = _ref.read(tokenStorageProvider);

    final token = await s.readToken();
    final role = await s.readRole();
    final userId = await s.readUserId();
    final email = await s.readEmail();
    final fullName = await s.readFullName();
    final expiresAt = await s.readExpiresAt();
    final linkedPatientId = await s.readLinkedPatientId();

    if (token == null ||
        role == null ||
        userId == null ||
        email == null ||
        fullName == null ||
        expiresAt == null) {
      return null;
    }

    final session = AuthSession(
      token: token,
      role: UserRole.fromWire(role),
      userId: userId,
      email: email,
      fullName: fullName,
      expiresAt: expiresAt,
      linkedPatientId: linkedPatientId,
    );

    if (session.isExpired) {
      await s.clear();
      return null;
    }

    return session;
  }

  /// Performs an interactive login. The UI shows its own spinner while this
  /// future is in flight; we do NOT publish a `loading` state here because
  /// the router treats `loading` as "still bootstrapping" and would yank
  /// the user off the login form.
  Future<void> login({
    required String email,
    required String password,
    required UserRole role,
  }) async {
    final auth = _ref.read(authServiceProvider);
    final storage = _ref.read(tokenStorageProvider);

    // Let exceptions propagate to the caller. We deliberately do NOT mutate
    // `state` on failure: the user stays logged out (data(null)) and the
    // login screen remains mounted to display the error.
    final result = await auth.login(
      email: email,
      password: password,
      role: role,
    );

    await storage.save(
      token: result.token,
      role: result.role.wire,
      userId: result.userId,
      email: result.email,
      fullName: result.fullName,
      expiresAt: result.expiresAt,
      linkedPatientId: result.linkedPatientId,
    );

    final session = AuthSession(
      token: result.token,
      role: result.role,
      userId: result.userId,
      email: result.email,
      fullName: result.fullName,
      expiresAt: result.expiresAt,
      linkedPatientId: result.linkedPatientId,
    );

    // Single atomic flip from data(null) -> data(session). This causes
    // `_AuthRefresh` to notify go_router exactly once, which evaluates the
    // redirect and pushes the role-specific home.
    if (mounted) {
      state = AsyncValue.data(session);
    }
  }

  Future<void> logout() async {
    await _ref.read(tokenStorageProvider).clear();
    if (mounted) {
      state = const AsyncValue.data(null);
    }
  }
}

final authControllerProvider =
    StateNotifierProvider<AuthController, AsyncValue<AuthSession?>>(
  (ref) => AuthController(ref),
);
