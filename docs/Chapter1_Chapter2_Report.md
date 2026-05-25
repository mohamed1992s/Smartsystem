# Chapter 1: Introduction and Background

## 1.1 Introduction

Healthcare institutions increasingly depend on digital systems to organize clinical communication, appointments, medical records, follow-up, and hospital service operations. In traditional settings, patients may need to contact hospitals manually, visit several departments, or search independently for medical guidance before reaching the correct service. These processes can delay care, reduce continuity after discharge, and make it difficult for doctors to monitor patient status outside direct visits.

Napd is a healthcare and hospital service system implemented as a Flutter mobile application connected to an ASP.NET Core Web API backend and a SQL Server database through Entity Framework Core. The inspected project shows role-based workflows for patients, doctors, family members, and service-management users. The system supports authentication, patient and doctor dashboards, appointment management, patient profiles, prescriptions, medication schedules, medical records, notifications, post-discharge follow-up, emergency alerts, pharmacy services, blood bank services, medical encyclopedia content, and a medical chatbot. These functions show that Napd is designed as an integrated mobile healthcare platform rather than a single-purpose appointment tool.

The mobile application is an important part of the system because it provides direct access to healthcare functions for different users. Patients can use the app to view appointments, records, prescriptions, follow-up tasks, pharmacy orders, blood bank requests, notifications, and medical chat conversations. Doctors can use the app to view patients, appointments, follow-up risk alerts, prescriptions, QR scans, chatbot alerts, and medical encyclopedia content. Family members can view linked patient information and submit follow-up status updates. Service-management users can manage pharmacy and blood bank workflows through administrative screens.

## 1.2 Problem Definition

The problem addressed by Napd is the fragmentation of healthcare service access and patient monitoring. Patients often face difficulty finding organized digital access to appointments, doctors, prescriptions, follow-up, and hospital services. They may not know the suitable specialty for their symptoms, and their medical information may be distributed across paper files, separate hospital departments, phone calls, or manual follow-up records.

The actual project implementation indicates several specific problem areas:

- Patients need a structured way to authenticate, view their profile, book appointments, browse doctors and specialties, view prescriptions, and access personal medical records.
- Doctors need a digital workspace to view assigned patients, appointment schedules, patient condition levels, prescriptions, follow-up plans, medication adherence, QR scans, risk alerts, emergency events, and chatbot escalation alerts.
- Post-discharge follow-up can be weak when it depends only on manual calls or irregular patient reporting. Napd includes follow-up plans, patient and family responses, risk scoring, medication adherence tracking, and missed-medication handling.
- Hospital service modules such as pharmacy and blood bank require organized inventory, orders, requests, and status tracking.
- Notifications and emergency alerts require reliable storage and delivery inside the application, with SignalR support for emergency updates.
- Patients may search unreliable online sources for symptom interpretation. The project includes a medical chatbot that provides triage support, suggests specialties, classifies urgency, and alerts doctors for moderate or critical cases.

The ICU/NICU critical care module is present only as a partial backend implementation. Entities, DTOs, EF Core mappings, and a service exist for ICU rooms, ICU bookings, neonatal incubators, and incubator bookings, but no API controller, Flutter route, Flutter screen, or migration file was found during inspection. Therefore, this module should be considered planned or partially implemented rather than a complete user-facing feature.

## 1.3 Importance of the Problem

This problem is important because healthcare systems directly affect patient safety, treatment continuity, and the speed of care delivery. Delayed appointment booking, incomplete medical records, missed follow-up, or weak communication between patients and doctors can result in late intervention and increased clinical risk.

A digital healthcare system can improve patient safety by organizing medical data and making patient status easier to review. It can reduce delays by allowing patients to book appointments, receive reminders, submit follow-up responses, and access hospital services from a mobile device. It can also improve doctor-patient communication by giving doctors access to patient summaries, prescriptions, follow-up plans, risk alerts, emergency events, and medication adherence information.

Napd is also important from an administrative perspective. Pharmacy orders, blood bank requests, support tickets, payment methods, notifications, and service-management workflows reduce manual work and create more traceable service operations. For post-discharge patients, structured follow-up and medication monitoring can support earlier detection of deterioration, especially when patient or family responses indicate risk.

## 1.4 Current Solutions

Current or traditional healthcare solutions often depend on disconnected manual methods. Patients may book appointments through phone calls, visit the hospital directly, or depend on separate clinic systems. Medical records may be stored as paper files or as isolated digital records within one department. Follow-up after discharge may depend on manual calls, informal messaging, or the patient's initiative to return to the hospital.

Patients also commonly use public internet search engines or non-specialized medical websites to understand symptoms. This can lead to confusion, anxiety, or inaccurate self-assessment because information is not connected to the patient's doctor, appointment history, prescriptions, or follow-up plan.

The limitations of these traditional approaches include:

- Fragmentation between appointments, records, prescriptions, pharmacy, blood bank, and follow-up.
- Delays caused by phone-based booking or direct visits without knowing the correct specialty.
- Missing or incomplete data when records are stored separately.
- Poor follow-up after discharge, especially when patient status is not reported regularly.
- Limited visibility for doctors and family members.
- Lack of integrated notifications, risk alerts, emergency status, and service request tracking.

## 1.5 Proposed Solution and Novelty

Napd proposes an integrated healthcare platform that combines a Flutter mobile application with a centralized ASP.NET Core Web API and SQL Server database. The backend uses ASP.NET Core Identity, JWT authentication, role-based authorization, Entity Framework Core, background workers, and SignalR emergency updates. The Flutter client uses Riverpod, GoRouter, Dio, secure token storage, local notifications, QR features, and SignalR client support.

The implemented modules found in the project include:

- Role-based authentication for Patient, Doctor, Family, and ServiceManagement users.
- Patient mobile workflows for dashboard access, profile, doctor browsing, specialties, appointment booking, appointments, prescriptions, medication schedule, notifications, medical records, QR code, health status history, follow-up responses, emergency SOS, pharmacy, blood bank, medical encyclopedia, and medical chat.
- Doctor workflows for dashboard access, patient list, patient details, appointments, prescriptions, condition updates, follow-up plans, follow-up dashboard, risk alerts, medication adherence, QR scanning, notifications, medical encyclopedia authoring, and medical chatbot alerts.
- Family workflows for linked patient overview, appointments, prescriptions, previous responses, notifications, and family-submitted status updates.
- Service-management workflows for account creation through backend APIs and administrative pharmacy and blood bank screens in the Flutter app.
- Pharmacy workflows for categories, medicines, medicine search/details, orders, prescription-based orders, stock adjustment, low-stock visibility, and order management.
- Blood bank workflows for inventory, low-stock visibility, donations, blood requests, cancellation, status updates, and administrative handling.
- Medical records for medical history, lab results, medication records, allergies, vital signs, and documents.
- Medical encyclopedia workflows for categories, article browsing, article details, and doctor/service-management article authoring.
- Medical chatbot workflows with stored conversations, assistant messages, Claude API integration when configured, fallback triage logic, severity classification, specialty suggestion, and doctor alerts for moderate or critical cases.
- Emergency SOS and emergency handling through backend APIs, database logs, in-app notifications, and SignalR real-time updates.

The novelty of Napd is its integrated and patient-centered design. Instead of separating appointment booking, medical records, follow-up, prescriptions, medication monitoring, emergency alerts, pharmacy, blood bank, medical education, and triage chat into unrelated tools, the system connects them through shared users, roles, APIs, and database records. The post-discharge follow-up module is especially important because it combines patient responses, family responses, risk scoring, medication logs, missed-dose detection, and doctor alerts.

## 1.6 Scope

The current project scope includes both frontend and backend implementation for a healthcare mobile platform. The main included areas are:

- Patient-side features: login, profile viewing and editing, appointment booking, doctor and specialty browsing, appointments, prescriptions, medication schedules, medical records, notifications, follow-up check-ins, health status history, QR code access, emergency SOS, pharmacy ordering, blood bank requests, medical encyclopedia, medical chat, support tickets, payment method management, settings, theme mode, and English/Arabic localization.
- Doctor-side features: login, dashboard, assigned patient list, patient details, appointment management, prescription creation, condition updates, follow-up plan creation, follow-up dashboard, risk alerts, medication adherence views, QR scanning, notifications, medical chatbot alerts, medical encyclopedia authoring, pharmacy access, and blood bank request access.
- Family-side features: login, linked patient dashboard, patient condition view, appointments, prescriptions, previous responses, notifications, and family follow-up response submission.
- Service-management features: backend account creation for doctors, patients, and family members; pharmacy administration; blood bank administration; medical encyclopedia administration through shared doctor/admin article endpoints.
- Backend services: ASP.NET Core Web API, Identity authentication, JWT authorization, EF Core persistence, SQL Server database access, SignalR emergency hub, notification services, background workers, and service-layer business logic.
- Database modules: users and roles, doctors, patients, family members, appointments, prescriptions, medication schedules and doses, notifications, payment methods, support tickets, patient responses, emergency alerts and logs, medical records, follow-up plans and responses, risk alerts, medication logs, QR codes, pharmacy tables, medical chat tables, medical encyclopedia tables, and blood bank tables.

The following areas are outside the verified current scope or are only partial:

- A real payment gateway was not found. Payment-method screens and APIs exist, but the database stores card brand and last four digits only.
- Full production deployment, regulatory certification, medical compliance auditing, and formal privacy certification were not found.
- The medical chatbot is triage support only and is not a legal medical diagnosis system.
- Real-time emergency dispatch to ambulance or external emergency authorities was not found. The implemented emergency module notifies doctors, service-management users, and family members inside the system.
- Production push notifications through FCM or APNs were not found. The backend stores notifications, and the Flutter app uses local notifications and polling.
- ICU/NICU critical care is partial: backend artifacts exist, but no exposed controller, Flutter UI, or migration file was found.

## 1.7 Summary

This chapter introduced Napd as an integrated healthcare and hospital service platform. The system addresses fragmented healthcare access, weak follow-up, scattered medical data, and manual service workflows by combining a Flutter mobile app, an ASP.NET Core backend, and a SQL Server database. The inspected implementation confirms support for patient, doctor, family, and service-management workflows across appointments, records, prescriptions, follow-up, notifications, emergency alerts, pharmacy, blood bank, medical encyclopedia, and medical chat. The next chapter analyzes the system requirements and describes the design of the implemented solution.

# Chapter 2: Analysis and Design

## 2.1 Introduction

This chapter analyzes the functional and non-functional requirements of Napd based on the inspected project implementation. It also presents the main stakeholders and describes the system design using textual explanation and optional diagram references. The analysis focuses on implemented modules found in the backend controllers, services, entities, DTOs, database context, migrations, Flutter routes, screens, models, and API service classes.

## 2.2 User and System Requirements

### 2.2.1 Functional Requirements

Patient requirements:

- The patient shall log in using email, password, and the Patient role.
- The patient shall view profile information, including assigned doctor, diagnosis, condition level, discharge date, and follow-up dates.
- The patient shall browse available doctors and specialties.
- The patient shall book appointments and view patient appointments.
- The patient shall view prescriptions and medication schedules.
- The patient shall receive and read notifications.
- The patient shall view medical records, including medical history, lab results, medication records, allergies, vital signs, and documents.
- The patient shall submit follow-up responses and view health status history.
- The patient shall mark medication doses and view medication log summaries.
- The patient shall access a personal QR code for doctor scanning.
- The patient shall trigger an emergency SOS request.
- The patient shall use pharmacy services, including medicine browsing, cart/orders, order details, and prescription-based orders.
- The patient shall use blood bank services, including inventory viewing, blood request creation, request history, and request cancellation.
- The patient shall browse medical encyclopedia categories and articles.
- The patient shall create and use medical chatbot conversations.
- The patient shall manage payment methods, settings, language, support tickets, and profile information.

Doctor requirements:

- The doctor shall log in using email, password, and the Doctor role.
- The doctor shall view a dashboard containing patient, appointment, emergency, and alert information.
- The doctor shall view assigned patients and patient details.
- The doctor shall create appointments for patients and view doctor appointments.
- The doctor shall create prescriptions and medication schedules.
- The doctor shall update patient condition levels.
- The doctor shall create, pause, resume, and end follow-up plans.
- The doctor shall view follow-up dashboard data and risk alerts.
- The doctor shall acknowledge and resolve risk alerts.
- The doctor shall view medication adherence summaries for patients.
- The doctor shall scan patient QR codes.
- The doctor shall receive emergency and medical chatbot alerts.
- The doctor shall view and manage medical chat alert review status.
- The doctor shall create and manage medical encyclopedia articles.
- The doctor shall access pharmacy and blood bank user workflows where allowed by the API.

Family requirements:

- The family member shall log in using email, password, and the Family role.
- The family member shall view the linked patient's overview, doctor information, condition level, and next follow-up date.
- The family member shall view the linked patient's appointments, prescriptions, and follow-up responses.
- The family member shall submit a follow-up status update for the linked patient.
- The family member shall receive and view notifications.

Service-management requirements:

- The service-management user shall log in using email, password, and the ServiceManagement role.
- The service-management user shall create doctor accounts, patient accounts, and family-member accounts through protected backend endpoints.
- The service-management user shall manage pharmacy categories, medicines, stock levels, low-stock medicines, pharmacy orders, order statuses, and cancellations where authorized.
- The service-management user shall manage blood bank inventory, inventory adjustments, donations, low-stock visibility, blood requests, and request statuses.
- The service-management user shall manage or author medical encyclopedia categories and articles through the shared doctor/admin endpoints.
- The service-management user shall view active emergency events and update emergency response status where authorized.

System requirements:

- The system shall authenticate users through ASP.NET Core Identity and JWT tokens.
- The system shall enforce role-based authorization for Patient, Doctor, Family, and ServiceManagement users.
- The system shall store persistent data in a SQL Server database through Entity Framework Core.
- The system shall provide REST API endpoints for authentication, profile, patient, doctor, family, appointments, prescriptions, records, follow-ups, medication logs, schedules, alerts, notifications, QR codes, emergencies, medical chat, medical encyclopedia, pharmacy, blood bank, payment methods, and support tickets.
- The system shall send or store in-app notifications for follow-up, medication reminders, emergencies, and chatbot alerts.
- The system shall use background workers for medication reminders, follow-up processing, patient follow-up processing, and missed-medication detection.
- The system shall provide SignalR real-time updates for emergency workflows.
- The system shall integrate with Claude for medical chat triage when the backend API key is configured, and shall fall back to local triage logic when it is not configured.
- The system shall support English and Arabic localization in the Flutter application.

Partially implemented requirements:

- The system contains backend entities, DTOs, EF Core configuration, and service logic for ICU and neonatal incubator booking, but no exposed controller, migration, or Flutter interface was found. This requirement is therefore partial and should be completed before being considered user-facing.

### 2.2.2 Non-Functional Requirements

Usability:

- The mobile application should provide clear role-based navigation for patients, doctors, family members, and service-management users.
- Common workflows such as login, appointment booking, prescription viewing, follow-up submission, notifications, pharmacy orders, and blood requests should be accessible with minimal navigation complexity.
- The application should remain usable in both English and Arabic, as localization resources are present.

Reliability:

- The backend should handle API errors consistently through middleware and structured API responses.
- Background workers should process reminders, follow-ups, and missed medications at regular intervals.
- Emergency and notification workflows should store data persistently so events can be reviewed later.

Security:

- Authentication should use secure password hashing through ASP.NET Core Identity.
- API access should require JWT bearer tokens for protected endpoints.
- Role-based authorization should prevent users from accessing functions outside their role.
- Tokens should be stored securely on the Flutter client through secure storage.
- Production deployment should replace development secrets, seeded credentials, permissive CORS, and development JWT settings.

Performance:

- API endpoints should use efficient database queries, indexes, and pagination or limiting where needed.
- Mobile screens should load data asynchronously and avoid blocking the interface.
- Notification polling and background processing should use reasonable intervals to avoid excessive load.

Maintainability:

- The backend should keep the current layered architecture of Domain, Application, Infrastructure, and API projects.
- DTOs, services, controllers, and entities should remain separated to support testing and future extension.
- Flutter code should continue separating core configuration, data services, domain models, and presentation screens.

Scalability:

- The API should be able to add modules without merging unrelated business logic.
- Database tables and indexes should support growing numbers of users, appointments, records, alerts, orders, and messages.
- Notification, chatbot, and emergency features may require external providers or queues for larger deployment.

Availability:

- The backend API and SQL Server database should remain available for time-sensitive functions such as emergency alerts, medication reminders, and follow-up responses.
- Critical features should degrade safely when optional services are unavailable, as the medical chat module does through fallback triage.

Data privacy:

- Patient data should be accessible only to authorized roles.
- Sensitive clinical records, follow-up responses, emergency events, and medical chat messages should be protected by authentication and role validation.
- Production use should include audit logging, data retention rules, encrypted transport, backup procedures, and compliance review.

Compatibility:

- The Flutter project targets mobile use and includes Android support. A Windows host project is also present, but no web host folder was found.
- API communication should remain compatible with the configured backend base URL for emulator, physical device, and local development environments.

API reliability:

- The backend should return predictable response envelopes.
- The Flutter API client should handle token injection, response unwrapping, non-success responses, and unauthorized-session cleanup.

## 2.3 Stakeholders

Patients are primary users of Napd. They use the system to access appointments, prescriptions, records, follow-up tasks, notifications, pharmacy services, blood bank requests, medical encyclopedia content, medical chat, and emergency SOS.

Doctors are clinical users who monitor assigned patients, manage appointments, create prescriptions, update condition levels, create follow-up plans, review risk and chatbot alerts, scan patient QR codes, and author medical content.

Family members are supporting users linked to a patient. They can view selected patient information, appointments, prescriptions, responses, and notifications, and they can submit follow-up status updates.

Hospital administrators and service-management users are operational users who create accounts and manage pharmacy, blood bank, encyclopedia, and emergency workflows. The implementation uses the ServiceManagement role rather than a separate generic administrator role.

Pharmacy staff are relevant operational stakeholders because the project includes pharmacy inventory, medicines, categories, stock adjustments, low-stock views, and order management. In the current implementation, these activities are handled by the ServiceManagement role rather than a separate Pharmacist role.

Blood bank staff are relevant stakeholders because the system includes blood inventory, donations, requests, cancellations, low-stock views, and request status management. These activities are also handled through the ServiceManagement role.

Nurses and hospital staff are indirect stakeholders. Although no separate Nurse role was found, hospital staff may benefit from the follow-up, emergency, records, pharmacy, and blood bank workflows if mapped to service-management or future roles.

System administrators are responsible for deployment, configuration, database setup, JWT settings, CORS settings, seeded credentials, external service configuration, monitoring, backups, and production security.

Project developers maintain the Flutter frontend, ASP.NET Core backend, EF Core database model, background workers, and integration logic.

Supervisors and evaluators are academic stakeholders who assess the system design, implementation completeness, documentation quality, and suitability for a graduation or educational project.

## 2.4 System Design

### 2.4.1 Block Diagram & Data Flow Diagram

The inspected system follows a client-server architecture. The Flutter application is the user-facing layer for patients, doctors, family members, and service-management users. The app communicates with the ASP.NET Core Web API using HTTP requests through the Dio client. The API validates requests through Identity and JWT authentication, applies role-based authorization, executes business logic in application services, and stores data in SQL Server using Entity Framework Core.

The backend also includes background workers for medication reminders, follow-up processing, patient follow-up processing, and missed-medication detection. SignalR is used for emergency real-time updates. The medical chatbot can call the Claude API when configured, while preserving a local fallback triage path when the external service is unavailable or not configured. Notifications are stored as in-app notifications; Flutter also uses local notifications for device reminders and deep links.

Optional Diagram Reference 1 shows the high-level block structure of the system. In a Word report, this diagram may be redrawn as a simple architecture figure showing the Flutter mobile application, backend API, services, database, notification flow, chatbot integration, and emergency hub.

```mermaid
flowchart TD
    Patient[Patient Flutter App] --> API[ASP.NET Core Web API]
    Doctor[Doctor Flutter App] --> API
    Family[Family Flutter App] --> API
    Admin[ServiceManagement Flutter App] --> API

    API --> Auth[Identity, JWT, Role Authorization]
    API --> Services[Application and Infrastructure Services]
    Services --> DB[(SQL Server Database)]

    Services --> Notifications[In-App Notification Store]
    Services --> Workers[Background Workers]
    Services --> Chatbot[Medical Chat Service]
    Chatbot --> Claude[Claude API when configured]
    Chatbot --> Fallback[Local Fallback Triage]

    API --> Hub[SignalR Emergency Hub]
    Hub --> Doctor
    Hub --> Admin
```

The general request and response flow is described below.

1. The user logs in from the Flutter app by selecting a role and entering credentials.
2. Flutter sends the login request to the backend authentication endpoint.
3. The backend validates the user through ASP.NET Core Identity and confirms that the selected role matches the account role.
4. The backend returns a JWT token and role/session details.
5. Flutter stores the token in secure storage.
6. For protected features, Flutter sends API requests with the bearer token.
7. The backend validates the token and role authorization.
8. The backend service reads or writes data through EF Core and SQL Server.
9. The backend returns a structured API response.
10. Flutter unwraps the response and displays the result in the appropriate screen.

Optional Diagram Reference 2 represents the same process as a sequence diagram and can be converted into a Word figure if the report requires visual notation.

```mermaid
sequenceDiagram
    actor User
    participant Flutter as Flutter Mobile App
    participant API as ASP.NET Core Web API
    participant Auth as Identity and JWT
    participant Service as Application Service
    participant DB as SQL Server Database

    User->>Flutter: Enter credentials and select role
    Flutter->>API: POST /api/auth/login
    API->>Auth: Validate user, password, and role
    Auth-->>API: Valid identity and claims
    API-->>Flutter: JWT token and session data
    Flutter->>Flutter: Store token securely
    User->>Flutter: Open protected feature
    Flutter->>API: API request with bearer token
    API->>Auth: Validate token and role policy
    API->>Service: Execute business operation
    Service->>DB: Read or write persistent data
    DB-->>Service: Query result
    Service-->>API: DTO/result
    API-->>Flutter: Structured response
    Flutter-->>User: Render screen result
```

For follow-up and alert workflows, the data flow is extended by background workers and notification storage. A doctor creates a follow-up plan or prescription. The backend stores the plan, questions, prescription, medication schedules, and medication doses. Background workers detect due follow-ups, medication reminders, and missed doses. Patient and family responses are scored by the risk-scoring service. Moderate or critical outcomes create alerts and notifications for doctors and other authorized users.

Optional Diagram Reference 3 summarizes the follow-up and alert workflow. It is included as a diagram reference only; for a Word submission, it can be replaced with a manually drawn flowchart.

```mermaid
flowchart LR
    Doctor[Doctor] --> Plan[Create Follow-Up Plan or Prescription]
    Plan --> API[Backend API]
    API --> DB[(SQL Server)]
    Worker[Background Workers] --> DB
    Worker --> Notify[Notification Records]
    Patient[Patient or Family] --> Response[Submit Follow-Up Response]
    Response --> API
    API --> Risk[Risk Scoring Service]
    Risk --> Alert[Risk Alert or Emergency]
    Alert --> Notify
    Notify --> Doctor
```

The database design is organized around identity users and role-linked profiles. `ApplicationUser` stores identity information. `Doctor`, `Patient`, and `FamilyMember` connect identity accounts to healthcare profiles. Other modules connect to these profiles through foreign keys, including appointments, prescriptions, medication schedules, medication logs, medical records, follow-up plans, follow-up responses, notifications, emergency events, pharmacy orders, blood bank requests, medical chat conversations, and medical articles.

The design separates concerns across the project structure. The Domain project contains entities and enums. The Application project contains DTOs, interfaces, exceptions, and pure helper services. The Infrastructure project contains EF Core persistence, authentication services, business service implementations, external chatbot integration, and background workers. The API project contains controllers, middleware, SignalR hubs, startup configuration, Swagger, and endpoint routing. The Flutter project separates core configuration, data services, domain models, localization, routing, and presentation screens.
