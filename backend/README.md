# SPFS Backend — Smart Patient Follow-up System

Clean Architecture ASP.NET Core 8 Web API for the SPFS platform.

## Solution layout

```
backend/
├─ SPFS.Domain/          # Entities, enums, common types (no dependencies)
├─ SPFS.Application/     # DTOs, service interfaces, exceptions, pure helpers
├─ SPFS.Infrastructure/  # EF Core, Identity, JWT, service impls, workers, seeder
└─ SPFS.API/             # Controllers, middleware, Program.cs (composition root)
```

## Step 1 — Domain & Persistence (DONE)

Identity & profile entities (`SPFS.Domain/Entities`):

| Entity            | Purpose                                                              |
| ----------------- | -------------------------------------------------------------------- |
| `ApplicationUser` | Identity user. Holds login + `FullName`, `IsActive`, `CreatedAt`.    |
| `Doctor`          | Profile linked 1-1 to a user. Has many `Patients`.                   |
| `Patient`         | Profile linked 1-1 to a user, N-1 to `Doctor`, 1-N to `FamilyMember`.|
| `FamilyMember`    | Read-only relative; bound to one `Patient` at creation.              |
| `FollowUpRecord`  | Doctor's follow-up note with `IsVisibleToFamily` flag.               |
| `SymptomReport`   | Patient-submitted symptom entry.                                     |
| `Message`         | In-app chat message between two users.                               |

Persistence: `AppDbContext : IdentityDbContext<ApplicationUser>` (SQL Server).
Migrations live in `SPFS.Infrastructure/Persistence/Migrations`.

## Step 2 — Authentication (DONE)

- ASP.NET Core Identity (PBKDF2 hashing).
- JWT bearer auth, secret/issuer/audience/expiry from `appsettings.json` → `JwtSettings`.
- `IJwtService.GenerateToken(...)` writes claims: `sub`, `email`, `role`, and `linkedPatientId` (Family only).
- `IAuthService` enforces account active + correct password + correct role.
- `IAdminService` exposes admin-only account creation (Doctor / Patient / Family).
- `DbSeeder` runs at startup: applies migrations, creates the four roles, seeds default admin **`admin@spfs.local` / `Admin@123`**.

## Step 3 — Doctor Module (NEW)

The Doctor module covers appointments, digital prescriptions ("Roshata"),
medication reminders, condition diagnosis, automatic follow-up, patient
response handling and the emergency alert workflow — exactly as described
in the spec.

### New Domain entities

| Entity              | Purpose                                                                          |
| ------------------- | -------------------------------------------------------------------------------- |
| `Appointment`       | Doctor-scheduled appointment for a patient (Date/Time + Notes).                  |
| `Prescription`      | Digital prescription header issued by a doctor.                                  |
| `MedicationSchedule`| One medicine inside a prescription (Name, Dosage, TimesPerDay, Start/End, Notes).|
| `MedicationDose`    | Concrete UTC dose times generated from the schedule. Drives the reminder worker. |
| `Notification`      | Persisted notification (in-app feed; can be re-broadcast to push/SMS/Email).     |
| `PatientResponse`   | Patient's reply to a follow-up: `Good` / `NotGood` / `Emergency`.                |
| `EmergencyAlert`    | Audit row for every emergency raised, surfaced on the hospital dashboard.        |

### New Enums

`ConditionLevel` (Stable / Medium / Critical),
`PatientResponseStatus` (Good / NotGood / Emergency),
`NotificationType` (MedicationReminder / FollowUp / EmergencyAlert / AppointmentReminder / General),
`NotificationChannel`, `AppointmentStatus`.

### Patient changes

`Patient` gained `ConditionLevel`, `LastFollowUpAt`, `NextFollowUpAt`. The
follow-up scheduler keeps `NextFollowUpAt` in sync with the cadence rules:

| ConditionLevel | Cadence       |
| -------------- | ------------- |
| Stable         | every 7 days  |
| Medium         | every 3 days  |
| Critical       | every 1 day   |

### Application services (interfaces in `SPFS.Application/Interfaces`)

| Interface                     | Responsibility                                                                              |
| ----------------------------- | ------------------------------------------------------------------------------------------- |
| `IDoctorService`              | List the doctor's patients, view a patient, set `ConditionLevel` (auto re-schedules cadence)|
| `IAppointmentService`         | CQRS-style `CreateAppointmentCommand` + reads (doctor / patient / by-patient)               |
| `IPrescriptionService`        | `CreatePrescriptionCommand`, expands TimesPerDay × [Start,End] → `MedicationDose` rows      |
| `IPatientFollowUpService`     | Patient submits status, lists / marks notifications read                                    |
| `IFollowUpScheduler`          | Cadence engine. `RescheduleAsync(patientId)` + `ProcessDueFollowUpsAsync()`                 |
| `IEmergencyService`           | Notify hospital + family + assigned doctor, mark patient Critical, persist `EmergencyAlert` |
| `IFamilyService`              | Read the patient profile linked to a family account                                         |
| `INotificationSender`         | Persists every outbound notification + logs (mock for FCM/SMS/Email)                        |
| `IMedicationScheduleExpander` | Pure helper that turns "n times/day × date range" into structured UTC dose times            |

All command DTOs (`CreateAppointmentCommand`, `CreatePrescriptionCommand`,
`SetConditionLevelCommand`, `SubmitPatientResponseCommand`) live under
`SPFS.Application/DTOs/...` and are model-validated.

### Background workers

| Worker                     | Tick   | Responsibility                                                                                                        |
| -------------------------- | ------ | --------------------------------------------------------------------------------------------------------------------- |
| `MedicationReminderWorker` | 1 min  | Scans `MedicationDose` rows whose `ScheduledAt <= now` and `!ReminderSent`. Sends "💊 Time for X" notifications.       |
| `FollowUpWorker`           | 5 min  | Calls `IFollowUpScheduler.ProcessDueFollowUpsAsync()` to push "How are you feeling today?" to every due patient.       |

Both are registered via `AddHostedService` in `AddInfrastructure`.

### Patient response & Emergency workflow

`PatientFollowUpService.SubmitResponseAsync`:

1. Persists the `PatientResponse`.
2. If status ∈ {`NotGood`, `Emergency`} → calls `IEmergencyService.RaiseAsync`.
3. `EmergencyService` then:
   - Marks patient `ConditionLevel = Critical`,
   - Inserts an `EmergencyAlert` row (hospital dashboard feed),
   - Sends an `EmergencyAlert` notification to the assigned **Doctor**, every **ServiceManagement** user (the hospital), and every linked **FamilyMember**,
   - Re-runs `IFollowUpScheduler.RescheduleAsync` so future check-ins use the 1-day cadence.

### Endpoints

#### Doctor (`/api/doctor`) — `Roles = Doctor`

| Method | Route                              | Body                         |
| ------ | ---------------------------------- | ---------------------------- |
| GET    | `/api/doctor/patients`             | —                            |
| GET    | `/api/doctor/patients/{id}`        | —                            |
| POST   | `/api/doctor/patients/condition`   | `SetConditionLevelCommand`   |

#### Appointments (`/api/appointments`)

| Method | Route                                | Auth                | Body                       |
| ------ | ------------------------------------ | ------------------- | -------------------------- |
| POST   | `/api/appointments`                  | Doctor              | `CreateAppointmentCommand` |
| GET    | `/api/appointments/mine/doctor`      | Doctor              | —                          |
| GET    | `/api/appointments/mine/patient`     | Patient             | —                          |
| GET    | `/api/appointments/by-patient/{id}`  | Doctor / Family     | —                          |

#### Prescriptions (`/api/prescriptions`)

| Method | Route                                  | Auth                       | Body                         |
| ------ | -------------------------------------- | -------------------------- | ---------------------------- |
| POST   | `/api/prescriptions`                   | **Doctor only**            | `CreatePrescriptionCommand`  |
| GET    | `/api/prescriptions/{id}`              | Any (auth checked in svc)  | —                            |
| GET    | `/api/prescriptions/by-patient/{id}`   | Any (auth checked in svc)  | —                            |
| GET    | `/api/prescriptions/mine`              | Patient                    | —                            |

#### Patient (`/api/patient`)

| Method | Route                                       | Auth     | Body                            |
| ------ | ------------------------------------------- | -------- | ------------------------------- |
| POST   | `/api/patient/response`                     | Patient  | `SubmitPatientResponseCommand`  |
| GET    | `/api/patient/notifications`                | Any      | —                               |
| POST   | `/api/patient/notifications/{id}/read`      | Any      | —                               |

#### Family (`/api/family`) — `Roles = Family`

| Method | Route                | Body |
| ------ | -------------------- | ---- |
| GET    | `/api/family/patient`| —    |

All responses are wrapped in:

```json
{ "success": true, "message": "...", "data": { ... } }
```

## Running locally

1. Update the connection string in `SPFS.API/appsettings.json` if your SQL
   Server isn't the default `localhost`. The default uses Windows auth.
2. Replace the JWT `Secret` with a long random value (≥ 32 bytes).
3. Build & run:

   ```cmd
   dotnet build SPFS.sln
   dotnet run --project backend/SPFS.API
   ```

   On first launch the database is created (migrations applied) and the admin
   account is seeded. Swagger UI is at `https://localhost:<port>/swagger`.

### Quick smoke test

```http
POST /api/auth/login
Content-Type: application/json

{
  "email": "admin@spfs.local",
  "password": "Admin@123",
  "role": "ServiceManagement"
}
```

Use the returned `data.token` as `Authorization: Bearer <token>` for every
admin/doctor/patient/family endpoint.

### Doctor smoke test

```http
POST /api/prescriptions
Authorization: Bearer <doctor-token>
Content-Type: application/json

{
  "patientId": 1,
  "notes": "Take after meals",
  "medications": [
    {
      "medicineName": "Amoxicillin",
      "dosageAmount": "1 tablet",
      "timesPerDay": 2,
      "startDate": "2026-05-01T00:00:00Z",
      "endDate":   "2026-05-07T00:00:00Z",
      "notes": ""
    }
  ]
}
```

The response returns the new `prescriptionId`. Behind the scenes the system
creates 14 `MedicationDose` rows (2 × 7 days) and the `MedicationReminderWorker`
will fire a notification for each one at the right time.

## What's next

- Hospital Dashboard endpoints (read `EmergencyAlert` queue, acknowledge alerts).
- Doctor follow-up notes / chat bridging with the existing `Message` entity.
- Replace the mock `NotificationSender` with FCM + SMS providers.
