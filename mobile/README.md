# SPFS Mobile

Production-ready Flutter client for the **Smart Patient Follow-Up System** ASP.NET Core backend.

## Stack

- **Flutter 3.41+** / **Dart 3.11+**
- **Riverpod** (state)
- **Dio** (HTTP) with JWT interceptor + automatic logout on 401
- **go_router** (role-based navigation)
- **flutter_secure_storage** (encrypted JWT/session storage)
- **intl** (formatting)

## Architecture

Clean Architecture in 4 layers:

```
lib/
├─ core/               # config, network, storage, error, theme, providers, router, widgets
├─ domain/             # enums + immutable models (no Flutter dependency)
├─ data/services/      # service classes that wrap each backend controller
└─ presentation/       # auth + role-specific screens (patient, doctor, family)
```

## Running

1. Start the backend (`dotnet run --project backend/SPFS.API`). Default URL is `http://localhost:5194`.
2. Get packages:
   ```
   flutter pub get
   ```
3. Run on Android emulator (default base URL `http://10.0.2.2:5194` already targets host loopback):
   ```
   flutter run
   ```
   or override the API URL on any platform:
   ```
   flutter run --dart-define=SPFS_API_BASE_URL=http://192.168.1.10:5194
   ```

## Roles supported

| Role  | Home route   | Capabilities                                                                |
|-------|--------------|-----------------------------------------------------------------------------|
| Patient | `/patient` | Dashboard, book appointments, view prescriptions, daily medication schedule, submit Good/NotGood/Emergency response, notifications |
| Doctor  | `/doctor`  | Dashboard with assigned patients, patient detail, create appointment, create prescription with multi-medication schedules, update condition (Stable/Moderate/Critical) |
| Family  | `/family`  | Linked-patient overview, recent prescriptions/appointments/responses, submit status update |

## Real-time

Notifications are polled every 30 seconds via a `StreamProvider` (`notificationsProvider`) and a per-screen unread badge is shown on the bell icon. Polls that fail keep the last successful value so a brief disconnect doesn't break the inbox.

## Emergency UX

A red `EmergencyBanner` is rendered on the patient/doctor/family dashboards whenever `hasActiveEmergency` or `conditionLevel == Critical`. The banner deep-links to the role-appropriate notifications screen.

## Security

- JWT, role, userId, expiresAt and linkedPatientId are persisted via `flutter_secure_storage` with `encryptedSharedPreferences` on Android.
- The Dio interceptor injects `Authorization: Bearer …`. On 401 the storage is cleared and the auth controller logs the user out, sending them back to `/login` via `go_router`'s redirect.
- Expired tokens detected on app launch are dropped during bootstrap.
