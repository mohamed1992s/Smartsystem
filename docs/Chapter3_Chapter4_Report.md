# Chapter 3: Deliverables and Evaluation

## 3.1 Introduction

This chapter presents the final deliverables of the Napd system and describes an evaluation approach suitable for the implemented application. The project was converted from analysis and design into a working healthcare mobile application supported by a backend API and a relational database. The inspected implementation includes a Flutter mobile frontend, an ASP.NET Core Web API backend, SQL Server persistence through Entity Framework Core, role-based authentication, and several healthcare service modules.

The chapter focuses on what was delivered, how users interact with the system, how testing can be performed, and how the system can be evaluated. The implemented system supports patients, doctors, family members, and service-management users. It includes healthcare workflows such as appointments, prescriptions, medical records, post-discharge follow-up, notifications, emergency alerts, pharmacy services, blood bank services, medical encyclopedia content, and medical chatbot support. Critical care resources for ICU and neonatal incubators are present only as a partial backend module and are therefore treated as partially implemented rather than complete user-facing deliverables.

## 3.2 User Manual

This section provides a practical user manual based on the implemented screens, routes, API services, and backend controllers found in the project. The instructions are written for report documentation and should be supplemented later with screenshots from the running application.

### Patient User Manual

Patient accounts are not created through an open self-registration screen in the inspected Flutter application. The login screen indicates that accounts are issued by Service Management. Therefore, the patient begins by using credentials created by the system administrator or service-management user.

1. Launch the mobile application.

   The patient opens the Napd mobile application. The app displays a splash screen and then redirects the user to the login screen if no valid session exists.

2. Log in as a patient.

   The patient selects the Patient role, enters email and password, and submits the login form. The system sends the credentials to the backend authentication API. If the credentials and role are valid, the backend returns a JWT token and session data. The mobile application stores the token securely and opens the patient section.

3. View the patient dashboard.

   After login, the patient reaches the patient home screen. The dashboard provides access to important patient functions, including appointments, records, prescriptions, follow-up, notifications, emergency SOS, pharmacy, blood bank, medical encyclopedia, and medical chat where available in the user interface.

4. View or update profile information.

   The patient opens the profile area to view personal information and related profile options. The project includes profile and personal information screens, payment methods, help/support, notification preferences, settings, language selection, and theme support. When profile changes are submitted, the app sends the update to the backend profile API and then displays the updated information or an error message.

5. Browse doctors and specialties.

   The patient opens the doctor specialties screen or doctor list. The system displays available specialties and doctors based on data returned by the backend. The patient can choose a specialty and view doctors associated with that specialty.

6. Book or view appointments.

   The patient opens the appointment booking screen, selects a doctor, enters the appointment time and notes if required, and submits the request. The backend stores the appointment, and the mobile app refreshes the appointment list. The patient can also open the appointments screen to view existing appointments and their status.

7. View prescriptions and medication schedule.

   The patient opens the prescriptions screen to view digital prescriptions created by doctors. Each prescription includes medication schedule details. The patient can also open the medication schedule screen to view upcoming or current medication doses.

8. View medical records.

   The patient opens the medical records area. The implemented records screens include medical history, lab results, medications, allergies, vital signs, and documents. The system loads records from backend APIs and displays loading, empty, error, or data states depending on the response.

9. Use follow-up and medication reminders.

   The patient opens the follow-up screen to view active follow-up plans and submit responses. The response may include status and answers to follow-up questions. After submission, the backend stores the response and evaluates the risk level. Medication-related screens allow the patient to view schedules and mark medication doses, while backend workers handle reminders and missed-dose processing.

10. Use emergency SOS.

   The patient can trigger an emergency SOS from the patient interface. The backend creates an emergency record, stores an emergency log, updates the patient condition as needed, and notifies doctors, service-management users, and family members through the implemented notification workflow.

11. Use pharmacy services.

   The patient opens the pharmacy module to browse categories and medicines, search medicines, view medicine details, add items to the cart, create orders, view order details, view previous orders, cancel eligible orders, or create orders based on prescriptions where supported.

12. Use blood bank services.

   The patient opens the blood bank module to view blood inventory, create blood requests, review personal requests, and cancel eligible requests. The backend stores blood requests and exposes request status information.

13. Use the medical encyclopedia.

   The patient opens the medical encyclopedia to browse categories, view article lists, and open article details. The content is managed through doctor/service-management authoring workflows.

14. Use the medical chatbot.

   The patient opens the medical chat area, creates or selects a conversation, enters a symptom-related message, and submits it. The backend stores the message, uses Claude API if configured, or uses fallback triage logic if the external service is unavailable. The system returns an assistant reply, suggested specialty, severity classification, and follow-up questions where applicable. Moderate or critical cases can create alerts for doctors.

15. Open notifications.

   The patient opens the notifications screen to view in-app notifications. The patient can mark notifications as read. Notifications may relate to follow-up, medications, emergency alerts, medical chat alerts, appointments, or general system messages depending on the workflow.

16. Log out.

   The patient uses the logout action from the interface. The mobile app clears the stored session and returns to the login screen.

### Doctor User Manual

Doctor accounts are created by Service Management or seeded for development. The doctor logs in through the same login screen by selecting the Doctor role.

1. Log in as a doctor.

   The doctor selects the Doctor role, enters credentials, and submits the login form. The backend verifies the identity, password, and role. After a successful login, the app opens the doctor section.

2. View the doctor dashboard.

   The doctor dashboard summarizes clinical and operational information such as patients, appointments, active emergencies, and medical chatbot alerts. The dashboard helps the doctor access the most important workflows quickly.

3. View assigned patients.

   The doctor opens the patients or appointments tab to view assigned patients. Selecting a patient opens the patient detail screen. The displayed information includes patient identity details, diagnosis, condition level, follow-up information, appointments, and prescriptions according to the implemented doctor APIs.

4. Create and view appointments.

   The doctor can create an appointment for a selected patient by choosing a date/time and entering notes. The backend stores the appointment. The doctor can also view personal appointments and schedules from the doctor appointment and schedule screens.

5. Create prescriptions.

   The doctor selects a patient and opens the prescription creation screen. The doctor enters prescription notes and medication details such as medicine name, dosage, frequency, start date, and end date. The backend creates the prescription and expands medication schedules into medication doses.

6. Update patient condition.

   The doctor opens the condition update screen for a selected patient and chooses the condition level, such as stable, medium, or critical. The backend updates the patient condition and reschedules follow-up timing where applicable.

7. Manage follow-up plans.

   The doctor opens the follow-up dashboard or follow-up plan creation screen. The doctor can create follow-up plans, view active plans, and pause, resume, or end plans through the implemented follow-up APIs. The system uses patient and family responses to support risk scoring and alerts.

8. View alerts and medication adherence.

   The doctor opens the alerts screen to review risk alerts, acknowledge alerts, or resolve them. The doctor can also open medication adherence views for a patient to see summary information and current medication status.

9. Scan patient QR code.

   The doctor opens the QR scanning screen and scans the patient's QR code. The mobile app sends the QR payload to the backend, and the backend returns patient information if the code is valid and the doctor is authorized.

10. Review medical chatbot alerts.

   The doctor opens the medical alerts screen to view chatbot-generated alerts for moderate or critical patient messages. The doctor can mark alerts as read or reviewed.

11. Manage medical articles.

   The doctor opens the medical articles area to create, edit, publish, unpublish, or delete encyclopedia articles according to the implemented doctor/service-management permissions.

12. Access supported service modules.

   The doctor can access user-level blood bank workflows and pharmacy workflows where allowed by backend authorization. Pharmacy and blood bank administration remain primarily service-management functions.

13. Log out.

   The doctor uses the logout action. The mobile app clears the token and returns to the login screen.

### Admin / Staff User Manual

The inspected implementation includes a ServiceManagement role rather than separate Admin, Pharmacist, Nurse, or HospitalStaff roles. This role is used for account creation through backend endpoints and for service-management workflows in pharmacy and blood bank modules.

1. Log in as Service Management.

   The staff user selects the Admin or ServiceManagement option on the login screen and enters credentials. After successful authentication, the mobile app routes the user to the pharmacy administration dashboard.

2. Manage users.

   Backend endpoints exist for creating doctor, patient, and family-member accounts. These endpoints are protected by the ServiceManagement role and are available through the API. A dedicated Flutter account-management screen was not found in the inspected routes, so this function is available through backend API access, Swagger, or an external API client rather than through a complete mobile admin interface.

3. Manage pharmacy items and orders.

   The service-management user can open the pharmacy administration dashboard. The interface includes medicine management, pharmacy order management, low-stock views, stock adjustment, category operations, and order status changes. The backend supports category creation/update/deactivation, medicine creation/update/deactivation, stock updates, order listing, order filtering by status, order status updates, and cancellation.

4. Manage blood bank inventory and requests.

   The service-management user can open the blood bank administration screens. The implemented workflows include inventory viewing, low-stock visibility, inventory adjustment, donation records, request listing, request details, and request status updates.

5. Manage medical encyclopedia content.

   Doctor and ServiceManagement roles can manage medical encyclopedia categories and articles. The staff user can create categories, create articles, update content, publish or unpublish articles, deactivate categories, and delete articles where supported by the backend.

6. Manage emergency response status.

   The backend allows doctors and service-management users to view active emergencies, view logs, acknowledge emergencies, and resolve emergencies. This supports hospital response workflows, although the primary real-time user interface found in the Flutter project is oriented around emergency updates and dashboards rather than a complete command-center interface.

7. Critical care resources.

   ICU and neonatal incubator entities, DTOs, EF Core configuration, and service logic exist in the backend. However, no API controller, Flutter screen, or route was found for this module. Therefore, critical care resource management should be treated as partially implemented or planned for future completion.

## 3.3 Deliverables

The following deliverables were identified from the inspected project implementation.

| Deliverable | Description | Main Users |
|---|---|---|
| Flutter mobile application | A mobile application built with Flutter and Dart, using Riverpod for state management, GoRouter for navigation, Dio for API communication, secure storage for tokens, localization, and local notifications. | Patients, doctors, family members, service-management users |
| ASP.NET Core Web API | A .NET backend API containing controllers for authentication, profile, patient, doctor, family, appointments, prescriptions, records, follow-ups, medication logs, alerts, notifications, emergencies, pharmacy, blood bank, medical chat, medical encyclopedia, payment methods, support tickets, and QR workflows. | All roles |
| SQL Server database schema | Entity Framework Core database model with tables for identity users, roles, doctors, patients, family members, appointments, prescriptions, medication schedules/doses, records, follow-up data, notifications, pharmacy, blood bank, medical chat, medical encyclopedia, and related modules. | Backend system, administrators |
| Authentication and role-based access | ASP.NET Core Identity and JWT authentication with role-based authorization for Patient, Doctor, Family, and ServiceManagement users. | All roles |
| Patient dashboard and navigation | Patient shell and dashboard screens that provide access to patient workflows. | Patients |
| Doctor dashboard and navigation | Doctor shell and dashboard screens for patient monitoring, appointments, schedules, alerts, and clinical actions. | Doctors |
| Family dashboard | A linked-patient overview with appointments, prescriptions, responses, notifications, and status submission. | Family members |
| Appointment module | Appointment creation and appointment viewing for patients and doctors. | Patients, doctors, family members |
| Prescription and medication schedule module | Doctor-created prescriptions, medication schedules, expanded medication doses, medication reminders, medication logs, adherence summaries, and missed-dose handling. | Patients, doctors, family members, service-management users |
| Medical records module | Patient medical history, lab results, medications, allergies, vital signs, and documents. | Patients |
| Profile and settings module | Profile viewing/updating, personal information, payment methods, help/support, settings, language selection, theme mode, and notification preferences. | All roles, mainly patients and doctors |
| Notifications module | In-app notification storage, unread counts, read status, local Flutter notifications, and notification polling. | All roles |
| Post-discharge follow-up module | Follow-up plans, follow-up questions, patient responses, family responses, risk scoring, risk alerts, schedule sync, and follow-up dashboard workflows. | Patients, doctors, family members, service-management users |
| Emergency module | Patient SOS trigger, emergency records, emergency logs, acknowledge/resolve workflow, notifications, and SignalR emergency hub. | Patients, doctors, service-management users, family members |
| QR module | Patient QR generation/retrieval, doctor QR scanning, and service-management QR revocation endpoint. | Patients, doctors, service-management users |
| Pharmacy module | Medicine categories, medicine browsing/search/details, cart, patient/doctor/service orders, prescription-based orders, stock adjustment, low-stock view, and order management. | Patients, doctors, service-management users |
| Blood bank module | Blood inventory, low-stock view, donations, blood requests, request cancellation, request status updates, and administration screens. | Patients, doctors, service-management users |
| Medical encyclopedia | Category browsing, article listing/details, and article/category authoring by doctor or service-management users. | Patients, doctors, service-management users |
| Medical chatbot | Stored patient conversations and messages, Claude integration when configured, fallback triage, specialty suggestion, severity classification, and doctor alerts for moderate/critical cases. | Patients, doctors, service-management users |
| Swagger/OpenAPI documentation | Swagger is configured in development mode with JWT support for backend API exploration and manual testing. | Developers, testers, supervisors |
| Critical care backend prototype | Backend entities, DTOs, EF Core mappings, and service logic for ICU rooms, ICU bookings, neonatal incubators, and incubator bookings. No exposed controller or Flutter UI was found. | Planned for service-management and clinical staff |

## 3.4 Testing

### 3.4.1 Testing Strategy

The testing strategy for Napd should combine functional testing, API testing, UI testing, integration testing, and manual user-flow testing. Because the inspected repository does not contain a dedicated backend test project and no real test-execution report was found, this section describes a realistic validation approach rather than claiming completed formal results.

Functional testing should verify that each module performs its intended task, such as login, appointment booking, prescription creation, record viewing, follow-up response submission, notification viewing, pharmacy ordering, and blood bank request handling. API testing should validate backend endpoints through Swagger or Postman. UI testing should confirm navigation, form validation, loading states, empty states, and error states in the Flutter app. Integration testing should confirm that the Flutter app, backend API, authentication layer, and database operate correctly together.

Manual user-flow testing is especially important because Napd contains multiple roles. Each role should be tested separately using development accounts or accounts created by ServiceManagement. The patient, doctor, family, and service-management flows should be validated from login to logout.

### 3.4.2 Backend Testing

Backend testing should focus on API correctness, authentication, authorization, data validation, database connectivity, and error handling. Swagger is enabled in development mode, and the README describes Swagger as the primary API exploration interface. Postman can also be used to execute repeatable manual API test cases.

Recommended backend test areas include:

- Authentication endpoint testing with valid and invalid credentials.
- Role validation testing by attempting to log in with the wrong role.
- Protected endpoint testing with and without JWT tokens.
- Patient profile retrieval through patient endpoints.
- Doctor profile and patient-list retrieval through doctor endpoints.
- Appointment creation and retrieval.
- Prescription creation and retrieval.
- Medical record retrieval for patient users.
- Follow-up plan creation, patient response submission, and risk alert generation.
- Medication log marking and adherence summary retrieval.
- Notification listing and read-status updates.
- Emergency SOS trigger, active emergency retrieval, acknowledgement, and resolution.
- Pharmacy category, medicine, stock, and order operations.
- Blood bank inventory, donation, request, and status operations.
- Medical encyclopedia category and article operations.
- Medical chatbot conversation, message, alert, and review-status operations.
- Database connection and migration validation.
- Error responses for invalid IDs, missing permissions, invalid model data, and unauthorized access.

The API should also be tested for role separation. For example, a patient should not be able to access doctor-only follow-up plan creation, and a doctor should not be able to access service-management pharmacy stock adjustment unless explicitly authorized.

### 3.4.3 Flutter Testing

Flutter testing should verify that the mobile application behaves correctly from the user's perspective. The inspected project includes Flutter test dependencies and a Flutter UI architecture, but no completed formal UI test report was found.

Recommended Flutter testing areas include:

- Login screen validation for email, password, and selected role.
- Correct routing after login based on user role.
- Navigation between patient screens such as dashboard, appointments, records, profile, prescriptions, follow-up, notifications, QR, pharmacy, blood bank, medical encyclopedia, and medical chat.
- Navigation between doctor screens such as dashboard, patients, appointments, schedule, profile, follow-up dashboard, QR scan, alerts, medical alerts, and article management.
- Navigation between family dashboard, notifications, and status submission.
- Navigation within service-management pharmacy and blood bank administration screens.
- Loading, error, and empty states when API responses are slow, fail, or return no records.
- Form validation for appointments, prescriptions, follow-up responses, pharmacy orders, blood requests, profile updates, support tickets, and medical chat messages.
- Token handling and automatic return to the login screen after unauthorized responses.
- Mobile layout checks on target Android screen sizes.
- Localization checks for English and Arabic resources.
- Theme mode behavior for light and dark themes.

### 3.4.4 Integration Testing

Integration testing should confirm that the Flutter app, backend API, and SQL Server database work as one system. A typical integration path begins when the user submits a request from the mobile app. The Flutter API client attaches the JWT token, sends the request to the backend, and unwraps the response. The backend validates the token, checks role permissions, executes service logic, reads or writes database records through EF Core, and returns a structured response. The Flutter interface then updates the screen based on the returned data.

Integration testing should also cover failure paths. If the backend returns an unauthorized response, the Flutter API client should clear the stored token and trigger logout behavior. If a network or validation error occurs, the interface should display an appropriate error state. For emergency and notification workflows, integration testing should verify that backend events result in visible notifications or updated dashboards.

### 3.4.5 Sample Test Cases

The following table presents sample test cases suitable for manual validation. The status is written as "To be validated" because no formal test-execution evidence was found in the repository.

| Test Case | Input / Action | Expected Result | Status |
|---|---|---|---|
| Patient login | Enter valid patient email, password, and Patient role | The system authenticates the patient and opens the patient dashboard. | To be validated |
| Invalid login | Enter incorrect password or wrong selected role | The system rejects the login and displays an error message. | To be validated |
| Doctor login | Enter valid doctor credentials and Doctor role | The system opens the doctor dashboard. | To be validated |
| Service-management login | Enter valid service-management credentials | The system opens the service-management pharmacy administration area. | To be validated |
| View patient dashboard | Log in as patient and open the home screen | The dashboard displays patient-related actions and summary information. | To be validated |
| Book appointment | Patient selects doctor, date/time, and submits appointment request | Backend stores the appointment and the app updates appointment list. | To be validated |
| View appointments | Patient or doctor opens appointment screen | Existing appointments are loaded from the backend and displayed. | To be validated |
| Create doctor appointment | Doctor selects a patient and creates an appointment | Appointment is stored and becomes visible in relevant appointment views. | To be validated |
| Create prescription | Doctor enters medication details for a patient | Prescription and medication schedule are stored in the backend. | To be validated |
| View prescriptions | Patient opens prescriptions screen | Patient prescriptions and medication items are displayed. | To be validated |
| View records | Patient opens records screens | Medical history, lab results, medications, allergies, vital signs, or documents are displayed when available. | To be validated |
| Submit follow-up response | Patient submits follow-up answers | Backend stores response and applies risk-scoring workflow. | To be validated |
| Family status update | Family user submits linked-patient status | Backend stores family response for the linked patient. | To be validated |
| View doctor risk alerts | Doctor opens alerts screen | Open alerts are displayed and can be acknowledged or resolved. | To be validated |
| Mark medication dose | Patient marks a medication dose as taken | Medication log is stored and adherence summary can update. | To be validated |
| Open notifications | User opens notification screen | Notifications are listed and can be marked as read. | To be validated |
| Trigger emergency SOS | Patient presses SOS and submits reason | Emergency record is created and authorized staff can view/acknowledge it. | To be validated |
| Scan patient QR | Doctor scans patient QR code | Backend validates QR and returns authorized patient data. | To be validated |
| Pharmacy order | Patient adds medicine to cart and submits order | Pharmacy order is created and visible in order history. | To be validated |
| Pharmacy stock update | Service-management user updates medicine stock | Stock value changes and stock log is created. | To be validated |
| Blood request | Patient or doctor creates a blood request | Request is stored and appears in request history/management screens. | To be validated |
| Blood bank administration | Service-management user updates request status | Request status changes and inventory workflow remains consistent. | To be validated |
| Medical encyclopedia browsing | User opens article category and article details | Categories and published articles are displayed. | To be validated |
| Medical article management | Doctor or service-management user creates/updates an article | Article is stored and can be published or unpublished. | To be validated |
| Medical chatbot message | Patient sends a symptom message | Assistant response is returned; moderate/critical cases can create doctor alerts. | To be validated |
| Unauthorized API request | Use missing or invalid token | Backend rejects request and Flutter clears invalid session when applicable. | To be validated |

## 3.5 Evaluation (User Experiment)

### 3.5.1 Evaluation Objective

The evaluation objective is to measure whether Napd is usable, useful, and reliable for its intended healthcare workflows. The evaluation should focus on ease of use, clarity of interface, usefulness of features, speed of task completion, user satisfaction, system reliability, and the degree to which the system improves organization of patient-doctor communication and hospital services.

The evaluation should not attempt to prove clinical effectiveness without a real clinical study. Instead, it should assess the implemented software as an academic healthcare application prototype.

### 3.5.2 Participants

No documented real user experiment was found in the inspected project files. Therefore, a small user experiment can be conducted with patients, doctors, and student testers. If real healthcare professionals are not available during the academic evaluation, student testers can simulate patient and service-management scenarios, while supervisors or medically informed reviewers can assess the clarity and appropriateness of doctor-side workflows.

The participant group should ideally include:

- Patient-like users to test appointment, records, follow-up, pharmacy, blood bank, notification, and chatbot flows.
- Doctor-like users to test dashboard, patient details, appointments, prescriptions, follow-up plans, risk alerts, QR scanning, and medical article workflows.
- Service-management testers to test pharmacy and blood bank administration.
- Academic supervisors or evaluators to review completeness, usability, and report accuracy.

### 3.5.3 Evaluation Tasks

The proposed evaluation should ask participants to complete realistic tasks. Suggested tasks include:

- Log in with an assigned role.
- Navigate to the role-specific dashboard.
- View or update profile information.
- Book or view an appointment.
- Open prescriptions and medication schedules.
- Open medical records.
- Submit a follow-up response.
- Mark a medication dose if test data is available.
- Open notifications and mark one as read.
- Use pharmacy browsing and create a test order.
- Create or view a blood bank request.
- Browse medical encyclopedia articles.
- Send a medical chatbot message and review the response.
- As a doctor, view assigned patients and patient details.
- As a doctor, create an appointment or prescription.
- As a doctor, view alerts or chatbot alerts.
- As a service-management user, manage pharmacy orders or low-stock medicines.
- As a service-management user, review blood bank requests.

### 3.5.4 Evaluation Metrics

The following metrics are suitable for the evaluation:

- Task completion rate: whether the participant completed each assigned task.
- Number of errors: validation errors, navigation mistakes, failed submissions, or misunderstood screens.
- Time needed to complete the task: measured from task start to successful completion.
- User satisfaction rating: collected using a simple rating scale after each task or after the session.
- UI clarity: participant rating of labels, navigation, forms, and feedback messages.
- Perceived usefulness: participant rating of whether the feature would help in a healthcare context.
- System reliability: whether the app remained responsive and whether API errors were handled clearly.
- Role appropriateness: whether each role saw the correct screens and actions.

### 3.5.5 Evaluation Summary

Based on the implemented modules, Napd is expected to improve the organization of healthcare services by centralizing patient, doctor, family, and service-management workflows in one mobile application connected to a backend API. The mobile UI helps users access core functions without relying only on manual phone calls, paper records, or separate systems. Backend integration supports centralized data storage and consistent role-based access control.

However, a cautious academic evaluation is required. Real-world testing with actual patients, doctors, and hospital staff has not been documented in the project files. Therefore, the system should be evaluated first as an educational prototype. Further real-user testing, clinical review, security assessment, privacy review, and production readiness testing are necessary before any real hospital deployment.

## 3.6 Summary

This chapter presented the main deliverables and evaluation approach for Napd. The project delivered a Flutter mobile application, ASP.NET Core backend API, SQL Server database model, role-based authentication, patient and doctor workflows, family support, appointment management, medical records, prescriptions, post-discharge follow-up, notifications, emergency alerts, pharmacy, blood bank, medical encyclopedia, and medical chatbot features. It also includes a partially implemented critical care backend prototype.

The chapter provided a role-based user manual, described the delivered system components, proposed a testing strategy, and introduced a cautious evaluation plan. Because no formal user experiment or completed QA report was found, the testing and evaluation sections are written as recommended validation plans rather than invented results.

# Chapter 4: Discussion and Conclusion

## 4.1 Introduction

This chapter discusses the results and significance of the Napd project. It explains the main findings from implementation, the importance of the project, the practical implementation approach, limitations, future recommendations, and final conclusion. The discussion is based on the inspected source code and documentation rather than assumed features.

## 4.2 Main Findings

The first main finding is that a mobile application can centralize several patient-doctor interaction workflows in one environment. The implemented Flutter application includes role-based navigation and screens for patients, doctors, family members, and service-management users. This allows different users to access healthcare functions through a shared mobile platform while still receiving role-specific screens and permissions.

The second finding is that role-based dashboards improve separation of responsibility. Patients access appointments, records, prescriptions, follow-up, notifications, emergency SOS, pharmacy, blood bank, encyclopedia, and medical chat features. Doctors access patients, appointments, prescriptions, condition updates, follow-up plans, risk alerts, QR scanning, medical chatbot alerts, and article management. Family members access linked patient information and status submission. Service-management users handle pharmacy and blood bank administration and backend account creation.

The third finding is that backend APIs provide an organized method for data exchange. The ASP.NET Core Web API separates business workflows into controllers and services. Entity Framework Core connects the backend to SQL Server, while Identity and JWT authentication protect access to role-specific data. This design makes the system more maintainable than a purely local mobile application.

The fourth finding is that digital records, appointments, prescriptions, and notifications improve accessibility. The patient can view structured records and schedules from the app, while doctors can manage patient-related clinical actions through backend-supported workflows. This reduces dependence on scattered manual processes.

The fifth finding is that post-discharge follow-up can be supported through structured plans, patient and family responses, medication logs, risk scoring, and alerts. The implemented follow-up module is one of the strongest parts of the system because it connects patient status, family support, doctor monitoring, background workers, and notification logic.

The sixth finding is that hospital service modules can extend the system beyond basic doctor-patient communication. Pharmacy and blood bank modules are implemented with backend APIs, data models, and Flutter screens. The medical encyclopedia and medical chatbot add educational and triage-support dimensions. The critical care module is present only as a backend prototype, indicating that the architecture can be extended but that this module requires further completion.

## 4.3 Why This Project Is Important

Napd is important because it addresses common organizational problems in healthcare service delivery. Patients often need easier access to appointments, records, prescriptions, follow-up, hospital services, and reliable guidance. Doctors need organized access to patient information, alerts, schedules, and follow-up history. Hospital service teams need better tools for pharmacy, blood bank, and administrative operations.

The project improves patient access to healthcare services by placing multiple workflows in a mobile application. It reduces fragmentation by connecting authentication, appointments, medical records, prescriptions, follow-up, notifications, emergency alerts, pharmacy, blood bank, encyclopedia content, and chatbot triage through one backend system. It helps doctors monitor patient information by providing dashboards, patient details, prescriptions, follow-up plans, risk alerts, medication adherence views, QR scanning, and chatbot escalation alerts.

The project also supports digital transformation in healthcare. Although it is an academic prototype, it demonstrates how a hospital-oriented system can be structured using modern full-stack technologies. For students, it provides practical experience in Flutter development, backend API design, database modeling, authentication, role-based authorization, healthcare workflow analysis, and integration between frontend and backend systems.

## 4.4 Practical Implementations

Napd was practically implemented using a Flutter mobile application, an ASP.NET Core / .NET backend API, and a SQL Server database accessed through Entity Framework Core. The project follows a layered backend structure with Domain, Application, Infrastructure, and API projects. The Domain layer contains entities and enums. The Application layer contains DTOs, interfaces, exceptions, and helper logic. The Infrastructure layer contains EF Core persistence, authentication services, business service implementations, external chatbot integration, and background workers. The API layer contains controllers, middleware, SignalR hub configuration, Swagger configuration, and endpoint routing.

The mobile application is implemented with Flutter and Dart. It uses Riverpod for state management, GoRouter for navigation, Dio for HTTP communication, Flutter Secure Storage for token persistence, Flutter Local Notifications and timezone support for reminders, QR packages for patient QR workflows, mobile scanner support for doctor QR scanning, SignalR client support for emergency updates, and localization resources for English and Arabic.

Authentication is implemented through ASP.NET Core Identity and JWT bearer authentication. Users log in by selecting a role. The backend validates the selected role against the user's actual role and returns a token. The Flutter API client attaches this token to protected requests. If a request returns unauthorized, the client clears the stored session and triggers logout behavior.

The modules work together through API communication. The Flutter UI sends requests to backend endpoints. The backend validates the token, applies role-based authorization, processes business logic through services, reads or writes data in SQL Server through EF Core, and returns structured responses. The Flutter app then updates the displayed screen.

Notifications and background workers support time-based workflows. Medication reminders, follow-up processing, patient follow-up processing, and missed-dose detection are handled by hosted background services. Emergency updates are supported through a SignalR hub. Medical chatbot processing uses the Claude API when configured and falls back to local triage logic when the external API key is missing or the request fails.

The practical implementation therefore demonstrates a connected healthcare system where mobile screens, REST APIs, database models, role permissions, notifications, background workers, and external AI integration cooperate to deliver healthcare-oriented workflows.

## 4.5 Limitations

The project has several realistic limitations that should be considered before any production use.

- The system was not found to be deployed in a real hospital environment.
- No formal real-user experiment results were found in the project files.
- No dedicated backend automated test project was found.
- Some workflows may depend on seeded or development data rather than real hospital data.
- The ServiceManagement role includes important administrative backend endpoints, but a complete mobile account-management interface was not found.
- ICU/NICU critical care is partially implemented at backend service/model level only; no API controller or Flutter UI was found.
- Payment-method support appears to store basic card metadata only. A real payment gateway was not found.
- Notifications are implemented as in-app notifications and Flutter local notifications. Full production push notification integration through services such as FCM or APNs was not found.
- The medical chatbot is a triage-support feature and is not a substitute for professional diagnosis, treatment, or emergency medical care.
- Claude API integration depends on backend configuration and external service availability.
- Security and privacy require further hardening before production, including audit logs, stricter secret management, HTTPS-only deployment, access review, backup policies, data retention policies, and compliance assessment.
- Scalability and load testing were not found, so high-traffic hospital usage has not been verified.
- The project contains development seed accounts that must be removed or changed before any shared deployment.
- Regulatory and legal medical compliance certification was not found.

## 4.6 Future Recommendations

Several future improvements are recommended to strengthen Napd:

- Complete the ICU/NICU critical care module by adding database migration coverage if missing, API controllers, Flutter screens, validation, authorization rules, and testing.
- Add a full service-management dashboard for account creation, user management, staff permissions, audit review, and hospital operations.
- Add production push notifications using a suitable mobile notification provider while preserving in-app notification history.
- Expand SignalR or real-time capabilities beyond emergency updates where appropriate, such as live alerts and service status updates.
- Improve security by adding audit logging, stricter role policies, encrypted transport enforcement, secret management, and regular access review.
- Add backend automated tests, integration tests, and Flutter widget tests for major workflows.
- Conduct real user testing with doctors, patients, family members, and service-management staff.
- Add analytics and reporting for appointments, follow-up adherence, medication adherence, pharmacy orders, blood bank inventory, and emergency response.
- Integrate with hospital information systems, laboratory systems, or electronic health record platforms where possible.
- Add backup, disaster recovery, monitoring, and deployment automation.
- Improve accessibility, screen-reader support, color contrast, font scaling behavior, and Arabic localization quality.
- Improve chatbot safety by adding stronger disclaimers, escalation rules, medical review, rate limiting, and clinical governance.
- Replace development credentials and sample data with secure production setup processes.
- Add a web or desktop administrative portal if hospital staff require larger screens and more complex management workflows.

## 4.7 Conclusion Summary

Napd demonstrates a practical digital healthcare platform that connects patients, doctors, family members, and hospital service-management users through a mobile application and backend services. The project organizes several important healthcare workflows, including authentication, appointments, patient profiles, prescriptions, medical records, follow-up, notifications, emergency alerts, pharmacy services, blood bank services, medical encyclopedia content, and medical chatbot support.

The implementation shows that a Flutter mobile frontend and ASP.NET Core backend can be combined effectively for a graduation-level healthcare system. The SQL Server and EF Core database model provides persistent storage for clinical and operational data, while role-based authorization helps separate patient, doctor, family, and service-management responsibilities.

At the same time, Napd should be treated as an academic and prototype-stage system unless further real-world validation is completed. Production use would require formal testing, security hardening, privacy review, clinical governance, deployment planning, and real hospital feedback. With these improvements, Napd can be extended into a larger hospital management and patient follow-up platform.

# References

[1] Flutter Documentation, "Flutter: Build apps for any screen," Google. Available: https://docs.flutter.dev/

[2] Dart Documentation, "Dart documentation." Available: https://dart.dev/docs

[3] Microsoft, "ASP.NET Core documentation." Available: https://learn.microsoft.com/en-us/aspnet/core/

[4] Microsoft, "Entity Framework Core documentation." Available: https://learn.microsoft.com/en-us/ef/core/

[5] Microsoft, "SQL Server technical documentation." Available: https://learn.microsoft.com/en-us/sql/sql-server/

[6] Microsoft, "Overview of ASP.NET Core authentication." Available: https://learn.microsoft.com/en-us/aspnet/core/security/authentication/

[7] M. Jones, J. Bradley, and N. Sakimura, "JSON Web Token (JWT)," RFC 7519, Internet Engineering Task Force, 2015. Available: https://www.rfc-editor.org/rfc/rfc7519

[8] OpenAPI Initiative, "OpenAPI Specification." Available: https://spec.openapis.org/oas/

[9] Microsoft, "Get started with Swashbuckle and ASP.NET Core." Available: https://learn.microsoft.com/en-us/aspnet/core/tutorials/getting-started-with-swashbuckle

[10] Microsoft, "Overview of ASP.NET Core SignalR." Available: https://learn.microsoft.com/en-us/aspnet/core/signalr/introduction

[11] Riverpod Documentation, "Getting started." Available: https://riverpod.dev/docs/introduction/getting_started

[12] Dio Package Documentation, "dio." Available: https://pub.dev/packages/dio

[13] Flutter Team, "go_router package." Available: https://pub.dev/packages/go_router

[14] Anthropic, "Claude API overview." Available: https://platform.claude.com/docs/en/api/overview

[15] Postman, "Postman API Platform." Available: https://www.postman.com/product/
