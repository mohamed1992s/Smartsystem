# Napd

## Project Overview

Napd is a healthcare and hospital management system designed to support communication and digital services between patients, doctors, family members, and hospital service management staff.

The project combines a Flutter mobile application with an ASP.NET Core Web API backend and a SQL Server database. It provides role-based workflows for patient care, doctor operations, medical records, follow-up after discharge, appointments, pharmacy services, blood bank requests, notifications, and related hospital modules.

> Internal project naming still uses `SPFS` in several folders, assemblies, database names, and comments. In this repository, `SPFS` refers to the same Napd / Smart Patient Follow-Up System project.

## Problem Statement

Hospitals and patients often depend on disconnected manual processes for appointments, records, follow-up, medication reminders, and service requests. This creates several problems:

- Patients need easier access to hospital services after discharge and during ongoing treatment.
- Doctors need organized access to patient information, appointments, prescriptions, alerts, and follow-up history.
- Post-discharge follow-up can be difficult to manage manually, especially when patients miss check-ins or medication doses.
- Medical records, appointments, pharmacy orders, blood bank requests, notifications, and support workflows need to be managed digitally.
- Family members may need controlled visibility into a linked patient's status and care activity.

## Proposed Solution

Napd addresses these problems through:

- A Flutter mobile frontend for patient, doctor, family, and service-management workflows.
- An ASP.NET Core / .NET 8 Web API backend for business operations and secure API access.
- SQL Server with Entity Framework Core for persistent clinical and operational data.
- JWT authentication and role-based authorization.
- Hospital service modules for appointments, medical records, follow-up, pharmacy, blood bank, notifications, emergency alerts, and medical content.
- Patient and doctor workflows that connect booking, records, prescriptions, follow-up plans, alerts, and communication features in one system.

## Main Features

Implemented features found in the current project:

- Authentication and role-based authorization with ASP.NET Core Identity and JWT.
- Patient dashboard and patient shell navigation.
- Doctor dashboard and doctor shell navigation.
- Family dashboard for linked patient visibility and family-submitted follow-up status.
- Service-management account creation for doctor, patient, and family accounts.
- Appointment booking and appointment views for patients and doctors.
- Doctor specialties browsing and doctor-by-specialty appointment flow.
- Doctor patient management, patient detail views, condition updates, and QR scanning.
- Digital prescriptions and medication schedules.
- Medication reminders, medication logs, adherence summaries, and missed-medication handling.
- Patient medical records for medical history, lab results, medications, allergies, vital signs, and documents.
- Post-discharge follow-up plans, patient responses, family responses, risk alerts, and follow-up dashboard views.
- In-app notifications and local Flutter notifications.
- Emergency SOS workflow with SignalR real-time emergency updates.
- QR-based patient access.
- Pharmacy module with categories, medicines, medicine details, cart/orders, prescription-based orders, stock adjustment, low-stock view, and order administration.
- Blood bank module with inventory, low-stock visibility, donations, blood requests, request cancellation, and service-management request handling.
- Medical encyclopedia with categories, article browsing, article details, and doctor/service-management article authoring.
- Medical chatbot with stored conversations, Claude API integration when configured, fallback triage logic, and doctor alerts for moderate or critical cases.
- Profile management, payment methods, support tickets, settings, English/Arabic localization, theme mode, and notification preferences.

Partially implemented or in progress:

- ICU / NICU critical care: domain entities, DTOs, EF Core mappings, and `CriticalCareService` are present in the backend, but no API controller or Flutter screens were found. This should be treated as an in-progress backend module rather than a complete user-facing feature.

## User Roles

The current role enum defines four roles:

- **Patient**: Uses the patient dashboard, books appointments, views records and prescriptions, completes follow-up check-ins, manages medication reminders, uses pharmacy and blood bank services, accesses QR, notifications, emergency SOS, and medical chat.
- **Doctor**: Manages assigned patients, appointments, prescriptions, condition updates, follow-up plans, risk alerts, medication adherence, QR scans, medical chat alerts, and medical encyclopedia content.
- **Family**: Views linked patient information, prescriptions, appointments, responses, and submits follow-up status for the linked patient.
- **ServiceManagement**: Administrative hospital/service-management role for creating accounts and managing pharmacy, blood bank, and other service-management workflows.

No separate `Pharmacist` or generic `HospitalStaff` role was found. Pharmacy and blood bank administration are currently handled through the `ServiceManagement` role.

## System Architecture

```text
Flutter Mobile App
        |
        v
ASP.NET Core Web API
        |
        v
SQL Server Database
```

The Flutter app communicates with the backend through HTTP APIs using Dio. Authentication tokens are stored on the client with Flutter Secure Storage and sent as bearer tokens for protected endpoints. The backend uses ASP.NET Core Identity, JWT bearer authentication, and role-based authorization to control access to patient, doctor, family, and service-management operations.

SignalR is used for real-time emergency updates through the emergency hub:

```text
Flutter SignalR Client -> /hubs/emergencies -> ASP.NET Core SignalR Hub
```

## Tech Stack

### Frontend

- Flutter
- Dart
- Riverpod for state management
- Dio for HTTP API communication
- GoRouter for navigation and role-based routing
- Flutter Secure Storage for token/session storage
- Flutter Local Notifications and `timezone` for local reminders
- `qr_flutter` for QR generation
- `mobile_scanner` for QR scanning
- `signalr_netcore` for emergency real-time updates
- Flutter localization with English and Arabic resources

### Backend

- ASP.NET Core / .NET 8 Web API
- Entity Framework Core 8
- SQL Server
- ASP.NET Core Identity
- JWT bearer authentication
- Swagger/OpenAPI with Swashbuckle
- SignalR emergency hub
- Hosted background workers for follow-up and medication reminders
- Claude API integration for the medical chatbot when configured

### Tools

- Visual Studio or VS Code
- .NET SDK 8
- Flutter SDK and Dart SDK
- Android Studio / Android SDK for Android builds
- SQL Server or SQL Server Express
- Postman or Swagger UI for API testing

## Project Structure

```text
.
|-- SPFS.sln
|-- README.md
|-- backend/
|   |-- README.md
|   |-- SPFS.API/
|   |   |-- Controllers/
|   |   |-- Hubs/
|   |   |-- Middleware/
|   |   |-- Properties/
|   |   |-- Program.cs
|   |   |-- appsettings.json
|   |   `-- SPFS.API.csproj
|   |-- SPFS.Application/
|   |   |-- DTOs/
|   |   |-- Interfaces/
|   |   `-- SPFS.Application.csproj
|   |-- SPFS.Domain/
|   |   |-- Entities/
|   |   |-- Enums/
|   |   `-- SPFS.Domain.csproj
|   `-- SPFS.Infrastructure/
|       |-- Auth/
|       |-- BackgroundServices/
|       |-- Persistence/
|       |   `-- Migrations/
|       |-- Services/
|       `-- SPFS.Infrastructure.csproj
`-- mobile/
    |-- android/
    |-- assets/
    |-- lib/
    |   |-- core/
    |   |-- data/
    |   |-- domain/
    |   |-- l10n/
    |   `-- presentation/
    |       |-- auth/
    |       |-- blood_bank/
    |       |-- doctor/
    |       |-- family/
    |       |-- medical_chat/
    |       |-- medical_encyclopedia/
    |       |-- patient/
    |       |-- pharmacy/
    |       |-- profile/
    |       `-- shared/
    |-- test/
    |-- windows/
    `-- pubspec.yaml
```

## Backend Setup

Prerequisites:

- .NET 8 SDK
- SQL Server or SQL Server Express
- EF Core CLI tools if you want to run migrations manually

From the repository root:

```bash
dotnet restore SPFS.sln
dotnet build SPFS.sln
```

Configure the backend in:

```text
backend/SPFS.API/appsettings.json
```

Important settings:

- `ConnectionStrings:DefaultConnection`
- `JwtSettings:Secret`
- `JwtSettings:Issuer`
- `JwtSettings:Audience`
- `JwtSettings:ExpiryHours`
- `Cors:AllowedOrigins`
- `Chatbot__ApiKey` if the medical chatbot should call Claude instead of fallback triage

Apply migrations manually if needed:

```bash
dotnet tool install --global dotnet-ef
dotnet ef database update --project backend/SPFS.Infrastructure --startup-project backend/SPFS.API
```

The backend also applies pending migrations and seeds roles on startup through `DbSeeder`.

Run the backend:

```bash
dotnet run --project backend/SPFS.API --launch-profile http
```

Default development URLs:

- API: `http://localhost:5194`
- Swagger: `http://localhost:5194/swagger`
- SignalR emergency hub: `http://localhost:5194/hubs/emergencies`

## Flutter Mobile Setup

Prerequisites:

- Flutter SDK
- Dart SDK from the Flutter installation
- Android SDK for Android builds
- Windows desktop tooling if running the Windows target

Install packages:

```bash
cd mobile
flutter pub get
```

Run the app:

```bash
flutter run
```

The app reads the backend URL from the `SPFS_API_BASE_URL` Dart define. Override it when needed:

```bash
flutter run --dart-define=SPFS_API_BASE_URL=http://YOUR_BACKEND_HOST:5194
```

Useful local backend URLs:

- Android emulator: `http://10.0.2.2:5194`
- Windows on the same PC: `http://localhost:5194`
- Physical Android phone: `http://YOUR_PC_LAN_IP:5194`

The current Flutter project includes Android and Windows host projects. No web host folder was found.

## API Documentation

Swagger is enabled in Development mode:

```text
http://localhost:5194/swagger
```

Main API areas found in the backend:

- `api/auth` - login, password change, and service-management account creation
- `api/profile` - profile menu and profile updates
- `api/patient` - patient profile, doctors, appointments, prescriptions, responses, and notifications
- `api/doctor` - doctor profile, assigned patients, patient details, and condition updates
- `api/family` - linked patient overview, prescriptions, appointments, responses, and status submission
- `api/appointments` - doctor-created appointments and patient/doctor appointment views
- `api/prescriptions` - doctor prescriptions and patient prescription views
- `api/records` - medical history, lab results, medications, allergies, vital signs, and documents
- `api/followups` - follow-up plans, active plans, patient responses, and family responses
- `api/medicationlogs` - medication marking, history, summaries, and adherence views
- `api/schedules` - medication and follow-up schedule sync
- `api/alerts` - doctor risk alerts and dashboard alert data
- `api/notifications` - in-app notification feed and read status
- `api/patientsqr` - patient QR retrieval, scan, and revoke
- `api/emergencies` - emergency trigger, active emergencies, logs, acknowledge, and resolve
- `api/medical-chat` - chatbot conversations, messages, and doctor medical alerts
- `api/medical-encyclopedia` - article categories, articles, publishing, and authoring workflows
- `api/pharmacy` - medicine categories, medicines, stock, orders, and order status
- `api/blood-bank` - blood inventory, donations, blood requests, and request status
- `api/payment-methods` - user payment methods
- `api/support/tickets` - support ticket creation and user ticket list
- `hubs/emergencies` - SignalR emergency hub

## Development Seed Accounts

`DbSeeder` seeds roles and development accounts on startup. These accounts are for local development only and should be changed or removed before any shared deployment.

| Role | Email | Password |
| --- | --- | --- |
| ServiceManagement | `admin@spfs.local` | `Admin@123` |
| Doctor | `doctor1@napd.com` | `Doctor@12345` |
| Doctor | `doctor2@napd.com` | `Doctor@12345` |
| Doctor | `doctor3@napd.com` | `Doctor@12345` |
| Patient | `patient1@napd.com` | `Patient@12345` |
| Patient | `patient2@napd.com` | `Patient@12345` |
| Patient | `patient3@napd.com` | `Patient@12345` |

## Configuration Notes

Do not commit real production secrets. Use placeholders, environment variables, user secrets, or secure deployment configuration.

Backend configuration examples:

```bash
ConnectionStrings__DefaultConnection="Server=YOUR_SERVER;Database=SPFS_DB;Trusted_Connection=True;TrustServerCertificate=True;"
JwtSettings__Secret="YOUR_LONG_RANDOM_JWT_SECRET_AT_LEAST_32_BYTES"
JwtSettings__Issuer="SPFS.API"
JwtSettings__Audience="SPFS.Client"
JwtSettings__ExpiryHours="24"
Chatbot__ApiKey="YOUR_CLAUDE_API_KEY"
Chatbot__Provider="Claude"
Chatbot__Model="claude-sonnet-4-5-20250929"
ASPNETCORE_ENVIRONMENT="Development"
```

Flutter configuration:

```bash
flutter run --dart-define=SPFS_API_BASE_URL=http://YOUR_BACKEND_HOST:5194
```

## Medical Chatbot

The medical chatbot is implemented in the backend and exposed through `api/medical-chat`.

- Patient conversations and messages are stored in SQL Server through EF Core entities.
- The backend calls Claude when `Chatbot:Provider` is `Claude` and `Chatbot__ApiKey` is configured.
- The Claude API key remains on the backend and is not exposed to the Flutter app.
- The latest conversation messages are sent as context for analysis.
- The assistant can suggest medical specialties and classify severity.
- Moderate and critical cases create medical chat alerts and in-app notifications for doctors when a doctor can be resolved.
- If the Claude API key is missing or the Claude request fails, the backend falls back to local triage logic.

The chatbot is a triage-support feature. It is not a substitute for professional medical advice, diagnosis, or treatment.

## Testing

Run Flutter tests:

```bash
cd mobile
flutter test
```

Run static analysis for the Flutter app:

```bash
cd mobile
flutter analyze
```

Build the backend:

```bash
dotnet build SPFS.sln
```

No dedicated backend test project was found in the current repository structure.

## Suggested Manual Validation

1. Start SQL Server.
2. Run the backend.
3. Open Swagger at `http://localhost:5194/swagger`.
4. Log in with a development account.
5. Run the Flutter app with the correct `SPFS_API_BASE_URL`.
6. Validate patient flows: dashboard, appointments, records, prescriptions, follow-up check-in, medication schedule, QR, notifications, pharmacy, blood bank, and medical chat.
7. Validate doctor flows: dashboard, patient details, appointment creation, prescription creation, condition update, follow-up plan, alerts, QR scanning, and medical encyclopedia content.
8. Validate family flows if a linked family account exists.
9. Validate service-management flows for account creation, pharmacy management, blood bank management, and low-stock views.
10. Validate emergency SOS and SignalR emergency updates.

## Troubleshooting

### Flutter cannot reach the backend

- Use `http://10.0.2.2:5194` for the Android emulator.
- Use the PC LAN IP for a physical Android phone.
- Confirm the phone and backend machine are on the same network.
- Confirm the backend is running on a reachable host and port.
- Check firewall or antivirus network rules.
- Pass the backend URL explicitly:

```bash
flutter run --dart-define=SPFS_API_BASE_URL=http://YOUR_PC_LAN_IP:5194
```

### Database connection failed

- Check `ConnectionStrings:DefaultConnection`.
- Confirm SQL Server or SQL Server Express is running.
- Confirm the database user has permission to create and update the database.
- Apply migrations manually if startup migration fails:

```bash
dotnet ef database update --project backend/SPFS.Infrastructure --startup-project backend/SPFS.API
```

### `dotnet build` errors

- Restore packages first:

```bash
dotnet restore SPFS.sln
```

- Confirm the installed SDK supports .NET 8:

```bash
dotnet --version
```

### `flutter pub get` errors

- Run the command from the `mobile` folder.
- Check `mobile/pubspec.yaml` indentation and dependency versions.

```bash
cd mobile
flutter pub get
```

## Important Notes

- This project appears to be intended for educational or graduation-project purposes.
- Do not use real patient data without proper security, privacy, consent, audit logging, backup, and regulatory review.
- Replace development secrets and seeded development credentials before using any shared or deployed environment.
- Review CORS, HTTPS, JWT lifetime, password policy, database permissions, and logging before production deployment.
- The medical chatbot should be treated as decision support only, not as a clinical authority.

## Future Improvements

- Complete the ICU / NICU critical care module with API controllers and Flutter screens.
- Add a full web or desktop admin portal for service-management workflows.
- Expand real-time notifications beyond emergency events.
- Add production push notifications through FCM/APNs.
- Add backend integration tests and broader Flutter widget tests.
- Improve audit logging, analytics, and deployment automation.

## License

This project is for academic purposes unless a separate license is added.
