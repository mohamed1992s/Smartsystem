import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../domain/enums/enums.dart';
import '../../presentation/blood_bank/blood_bank_admin_dashboard_screen.dart';
import '../../presentation/blood_bank/blood_bank_home_screen.dart';
import '../../presentation/blood_bank/blood_donations_screen.dart';
import '../../presentation/blood_bank/blood_inventory_management_screen.dart';
import '../../presentation/blood_bank/blood_requests_management_screen.dart';
import '../../presentation/blood_bank/create_blood_request_screen.dart';
import '../../presentation/blood_bank/my_blood_requests_screen.dart';
import '../../presentation/auth/auth_controller.dart';
import '../../presentation/auth/login_screen.dart';
import '../../presentation/doctor/alerts_screen.dart';
import '../../presentation/doctor/create_follow_up_plan_screen.dart';
import '../../presentation/doctor/doctor_patient_detail_screen.dart';
import '../../presentation/doctor/doctor_shell.dart';
import '../../presentation/doctor/create_appointment_screen.dart';
import '../../presentation/doctor/create_prescription_screen.dart';
import '../../presentation/doctor/follow_up_dashboard_screen.dart';
import '../../presentation/doctor/medication_adherence_screen.dart';
import '../../presentation/doctor/scan_qr_screen.dart';
import '../../presentation/doctor/update_condition_screen.dart';
import '../../presentation/family/family_dashboard_screen.dart';
import '../../presentation/family/family_submit_status_screen.dart';
import '../../presentation/medical_encyclopedia/create_edit_medical_article_screen.dart';
import '../../presentation/medical_encyclopedia/doctor_medical_articles_screen.dart';
import '../../presentation/medical_encyclopedia/medical_article_details_screen.dart';
import '../../presentation/medical_encyclopedia/medical_encyclopedia_home_screen.dart';
import '../../presentation/patient/book_appointment_screen.dart';
import '../../presentation/patient/doctor_specialties_screen.dart';
import '../../presentation/patient/follow_up_check_screen.dart';
import '../../presentation/patient/health_status_history_screen.dart';
import '../../presentation/patient/medical_chat_screen.dart';
import '../../presentation/patient/medical_chat_sessions_screen.dart';
import '../../presentation/patient/my_qr_screen.dart';
import '../../presentation/patient/patient_shell.dart';
import '../../presentation/patient/medication_schedule_screen.dart';
import '../../presentation/patient/notifications_screen.dart';
import '../../presentation/patient/prescriptions_screen.dart';
import '../../presentation/patient/records/allergies_screen.dart';
import '../../presentation/patient/records/documents_screen.dart';
import '../../presentation/patient/records/lab_results_screen.dart';
import '../../presentation/patient/records/medical_history_screen.dart';
import '../../presentation/patient/records/medications_screen.dart';
import '../../presentation/patient/records/vital_signs_screen.dart';
import '../../presentation/patient/submit_response_screen.dart';
import '../../presentation/pharmacy/low_stock_screen.dart';
import '../../presentation/pharmacy/manage_medicines_screen.dart';
import '../../presentation/pharmacy/medicine_details_screen.dart';
import '../../presentation/pharmacy/medicines_list_screen.dart';
import '../../presentation/pharmacy/my_pharmacy_orders_screen.dart';
import '../../presentation/pharmacy/pharmacy_admin_dashboard_screen.dart';
import '../../presentation/pharmacy/pharmacy_cart_screen.dart';
import '../../presentation/pharmacy/pharmacy_home_screen.dart';
import '../../presentation/pharmacy/pharmacy_order_details_screen.dart';
import '../../presentation/pharmacy/pharmacy_orders_management_screen.dart';
import '../../presentation/profile/help_support_screen.dart';
import '../../presentation/profile/language_selection_screen.dart';
import '../../presentation/profile/payment_methods_screen.dart';
import '../../presentation/profile/personal_information_screen.dart';
import '../../presentation/profile/settings_screen.dart';
import '../../presentation/shared/splash_screen.dart';
import '../../domain/models/pharmacy_order_model.dart';

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/',
    refreshListenable: _AuthRefresh(ref),
    redirect: (context, state) {
      final asyncSession = ref.read(authControllerProvider);

      // Bootstrap phase (very first read of secure storage on cold start).
      // We only force the splash if the user is already at '/'. For any
      // other location we return `null` to avoid yanking the user away
      // mid-render – `_AuthRefresh` will fire `notifyListeners()` again
      // as soon as bootstrap completes (a few milliseconds later) and the
      // redirect will be re-evaluated with concrete data.
      if (asyncSession.isLoading) {
        return state.matchedLocation == '/' ? null : null;
      }

      final session = asyncSession.value;
      final loggingIn = state.matchedLocation == '/login';
      final atSplash = state.matchedLocation == '/';

      if (session == null) {
        // Logged out: only redirect if not already on /login.
        return loggingIn ? null : '/login';
      }

      // Expired tokens are treated as "no session" by the controller, so
      // reaching here means we have a valid, non-expired session.
      if (atSplash || loggingIn) {
        return _homeFor(session.role);
      }
      return null;
    },
    routes: [
      GoRoute(path: '/', builder: (_, __) => const SplashScreen()),
      GoRoute(path: '/login', builder: (_, __) => const LoginScreen()),
      GoRoute(
        path: '/profile/personal-info',
        builder: (_, __) => const PersonalInformationScreen(),
      ),
      GoRoute(
        path: '/profile/payment-methods',
        builder: (_, __) => const PaymentMethodsScreen(),
      ),
      GoRoute(
        path: '/profile/notifications',
        builder: (_, __) => const NotificationsScreen(),
      ),
      GoRoute(
        path: '/profile/settings',
        builder: (_, __) => const SettingsScreen(),
      ),
      GoRoute(
        path: '/profile/settings/language',
        builder: (_, __) => const LanguageSelectionScreen(),
      ),
      GoRoute(
        path: '/profile/help-support',
        builder: (_, __) => const HelpSupportScreen(),
      ),
      GoRoute(
        path: '/records/medical-history',
        builder: (_, __) => const MedicalHistoryScreen(),
      ),
      GoRoute(
        path: '/records/lab-results',
        builder: (_, __) => const LabResultsScreen(),
      ),
      GoRoute(
        path: '/records/medications',
        builder: (_, __) => const MedicationsScreen(),
      ),
      GoRoute(
        path: '/records/allergies',
        builder: (_, __) => const AllergiesScreen(),
      ),
      GoRoute(
        path: '/records/vital-signs',
        builder: (_, __) => const VitalSignsScreen(),
      ),
      GoRoute(
        path: '/records/documents',
        builder: (_, __) => const DocumentsScreen(),
      ),
      GoRoute(
        path: '/medical-encyclopedia',
        builder: (_, __) => const MedicalEncyclopediaHomeScreen(),
      ),
      GoRoute(
        path: '/medical-encyclopedia/articles/:id',
        builder: (_, state) => MedicalArticleDetailsScreen(
          articleId: int.parse(state.pathParameters['id']!),
        ),
      ),
      GoRoute(
        path: '/doctor/medical-articles',
        builder: (_, __) => const DoctorMedicalArticlesScreen(),
      ),
      GoRoute(
        path: '/doctor/medical-articles/create',
        builder: (_, __) => const CreateEditMedicalArticleScreen(),
      ),
      GoRoute(
        path: '/doctor/medical-articles/:id/edit',
        builder: (_, state) => CreateEditMedicalArticleScreen(
          articleId: int.parse(state.pathParameters['id']!),
        ),
      ),
      GoRoute(
        path: '/blood-bank',
        builder: (_, __) => const BloodBankHomeScreen(),
      ),
      GoRoute(
        path: '/blood-bank/request',
        builder: (_, state) => CreateBloodRequestScreen(
          initialBloodType: state.uri.queryParameters['bloodType'],
        ),
      ),
      GoRoute(
        path: '/blood-bank/my-requests',
        builder: (_, __) => const MyBloodRequestsScreen(),
      ),
      GoRoute(
        path: '/blood-bank/admin',
        builder: (_, __) => const BloodBankAdminDashboardScreen(),
      ),
      GoRoute(
        path: '/blood-bank/admin/inventory',
        builder: (_, __) => const BloodInventoryManagementScreen(),
      ),
      GoRoute(
        path: '/blood-bank/admin/donations',
        builder: (_, __) => const BloodDonationsScreen(),
      ),
      GoRoute(
        path: '/blood-bank/admin/requests',
        builder: (_, __) => const BloodRequestsManagementScreen(),
      ),

      // Patient
      GoRoute(
        path: '/patient',
        builder: (_, __) => const PatientShell(),
        routes: [
          GoRoute(
            path: 'book',
            builder: (_, __) => const BookAppointmentScreen(),
          ),
          GoRoute(
            path: 'specialties',
            builder: (_, __) => const DoctorSpecialtiesPage(),
          ),
          GoRoute(
            path: 'specialties/:specialty/doctors',
            builder: (_, state) => DoctorsBySpecialtyPage(
              specialtyName: Uri.decodeComponent(
                state.pathParameters['specialty'] ?? '',
              ),
            ),
          ),
          GoRoute(
            path: 'prescriptions',
            builder: (_, __) => const PrescriptionsScreen(),
          ),
          GoRoute(
            path: 'medications',
            builder: (_, __) => const MedicationScheduleScreen(),
          ),
          GoRoute(
            path: 'notifications',
            builder: (_, __) => const NotificationsScreen(),
          ),
          GoRoute(
            path: 'response',
            builder: (_, state) => SubmitResponseScreen(
              followUpNotificationId:
                  int.tryParse(state.uri.queryParameters['nid'] ?? ''),
            ),
          ),
          GoRoute(
            path: 'follow-up',
            builder: (_, __) => const FollowUpCheckScreen(),
            routes: [
              GoRoute(
                path: ':id',
                builder: (_, state) => FollowUpCheckScreen(
                  planId: int.tryParse(state.pathParameters['id'] ?? ''),
                ),
              ),
            ],
          ),
          GoRoute(
            path: 'qr',
            builder: (_, __) => const MyQrScreen(),
          ),
          GoRoute(
            path: 'history',
            builder: (_, __) => const HealthStatusHistoryScreen(),
          ),
          GoRoute(
            path: 'medical-chat',
            redirect: (_, __) => _patientOnlyRedirect(ref),
            builder: (_, __) => const MedicalChatSessionsScreen(),
            routes: [
              GoRoute(
                path: ':id',
                redirect: (_, __) => _patientOnlyRedirect(ref),
                builder: (_, state) => MedicalChatScreen(
                  sessionId: int.parse(state.pathParameters['id']!),
                ),
              ),
            ],
          ),
        ],
      ),

      // Doctor
      GoRoute(
        path: '/doctor',
        builder: (_, __) => const DoctorShell(),
        routes: [
          GoRoute(
            path: 'patients/:id',
            builder: (_, state) => DoctorPatientDetailScreen(
              patientId: int.parse(state.pathParameters['id']!),
            ),
          ),
          GoRoute(
            path: 'appointment/new',
            builder: (_, state) => CreateAppointmentScreen(
              patientId:
                  int.tryParse(state.uri.queryParameters['pid'] ?? '') ?? 0,
            ),
          ),
          GoRoute(
            path: 'prescription/new',
            builder: (_, state) => CreatePrescriptionScreen(
              patientId:
                  int.tryParse(state.uri.queryParameters['pid'] ?? '') ?? 0,
            ),
          ),
          GoRoute(
            path: 'condition/new',
            builder: (_, state) => UpdateConditionScreen(
              patientId:
                  int.tryParse(state.uri.queryParameters['pid'] ?? '') ?? 0,
            ),
          ),
          GoRoute(
            path: 'notifications',
            builder: (_, __) => const NotificationsScreen(),
          ),
          GoRoute(
            path: 'follow-up',
            builder: (_, __) => const FollowUpDashboardScreen(),
          ),
          GoRoute(
            path: 'follow-up/new',
            builder: (_, state) => CreateFollowUpPlanScreen(
              patientId: int.tryParse(state.uri.queryParameters['pid'] ?? ''),
            ),
          ),
          GoRoute(
            path: 'scan',
            builder: (_, __) => const ScanQrScreen(),
          ),
          GoRoute(
            path: 'alerts',
            builder: (_, __) => const AlertsScreen(),
          ),
          GoRoute(
            path: 'patients/:id/medications',
            builder: (_, state) => MedicationAdherenceScreen(
              patientId: int.parse(state.pathParameters['id']!),
            ),
          ),
        ],
      ),

      // Pharmacy
      GoRoute(
        path: '/pharmacy',
        builder: (_, __) => const PharmacyHomeScreen(),
        routes: [
          GoRoute(
            path: 'medicines',
            builder: (_, state) => MedicinesListScreen(
              initialCategoryId: int.tryParse(
                state.uri.queryParameters['categoryId'] ?? '',
              ),
              initialQuery: state.uri.queryParameters['query'] ?? '',
            ),
          ),
          GoRoute(
            path: 'medicines/:id',
            builder: (_, state) => MedicineDetailsScreen(
              medicineId: int.parse(state.pathParameters['id']!),
            ),
          ),
          GoRoute(
            path: 'cart',
            builder: (_, __) => const PharmacyCartScreen(),
          ),
          GoRoute(
            path: 'orders',
            builder: (_, __) => const MyPharmacyOrdersScreen(),
          ),
          GoRoute(
            path: 'orders/:id',
            builder: (_, state) => PharmacyOrderDetailsScreen(
              orderId: int.parse(state.pathParameters['id']!),
            ),
          ),
          GoRoute(
            path: 'admin',
            builder: (_, __) => const PharmacyAdminDashboardScreen(),
            routes: [
              GoRoute(
                path: 'medicines',
                builder: (_, __) => const ManageMedicinesScreen(),
              ),
              GoRoute(
                path: 'orders',
                builder: (_, state) => PharmacyOrdersManagementScreen(
                  initialStatus: _pharmacyStatusFromWire(
                    state.uri.queryParameters['status'],
                  ),
                ),
              ),
              GoRoute(
                path: 'low-stock',
                builder: (_, __) => const LowStockScreen(),
              ),
            ],
          ),
        ],
      ),

      // Family
      GoRoute(
        path: '/family',
        builder: (_, __) => const FamilyDashboardScreen(),
        routes: [
          GoRoute(
            path: 'response',
            builder: (_, __) => const FamilySubmitStatusScreen(),
          ),
          GoRoute(
            path: 'notifications',
            builder: (_, __) => const NotificationsScreen(),
          ),
        ],
      ),
    ],
    errorBuilder: (_, state) => Scaffold(
      body: Center(child: Text('Route not found: ${state.uri}')),
    ),
  );
});

String _homeFor(UserRole role) {
  switch (role) {
    case UserRole.doctor:
      return '/doctor';
    case UserRole.family:
      return '/family';
    case UserRole.patient:
      return '/patient';
    case UserRole.serviceManagement:
      return '/pharmacy/admin';
  }
}

String? _patientOnlyRedirect(Ref ref) {
  final session = ref.read(authControllerProvider).value;
  if (session == null) return '/login';
  return session.role == UserRole.patient ? null : _homeFor(session.role);
}

PharmacyOrderStatus? _pharmacyStatusFromWire(String? value) {
  if (value == null || value.isEmpty) return null;
  for (final status in PharmacyOrderStatus.values) {
    if (status.wire == value) return status;
  }
  return null;
}

/// Bridges Riverpod auth changes into go_router via [Listenable].
class _AuthRefresh extends ChangeNotifier {
  _AuthRefresh(this._ref) {
    _sub = _ref.listen(authControllerProvider, (_, __) => notifyListeners());
  }
  // ignore: unused_field
  final Ref _ref;
  late final ProviderSubscription _sub;

  @override
  void dispose() {
    _sub.close();
    super.dispose();
  }
}
