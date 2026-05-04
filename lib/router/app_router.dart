import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../screens/auth/splash_screen.dart';
import '../screens/auth/phone_login_screen.dart';
import '../screens/auth/otp_verification_screen.dart';
import '../screens/auth/role_selection_screen.dart';
import '../screens/donor/donor_home_screen.dart';
import '../screens/donor/requests_list_screen.dart';
import '../screens/donor/donation_history_screen.dart';
import '../screens/donor/donor_profile_screen.dart';
import '../screens/donor/donor_registration_screen.dart';
import '../screens/donor/request_details_screen.dart';
import '../screens/donor/accept_request_confirmation_screen.dart';
import '../screens/donor/donation_appointment_screen.dart';
import '../screens/donor/donation_completion_screen.dart';
import '../screens/donor/donation_history_detail_screen.dart';
import '../screens/patient/patient_home_screen.dart';
import '../screens/patient/patient_requests_screen.dart';
import '../screens/patient/ai_matching_screen.dart';
import '../screens/patient/request_status_screen.dart';
import '../screens/patient/patient_history_screen.dart';
import '../screens/patient/patient_profile_detail_screen.dart';
import '../screens/patient/active_request_detail_screen.dart';
import '../screens/patient/donor_tracking_screen.dart';
import '../screens/patient/request_completion_screen.dart';
import '../screens/patient/thalassemia_care_plan_screen.dart';
import '../screens/hospital/hospital_dashboard_screen.dart';
import '../screens/hospital/manage_requests_screen.dart';
import '../screens/hospital/hospital_profile_screen.dart';
import '../screens/hospital/hospital_inventory_screen.dart';
import '../screens/hospital/create_request_screen.dart';
import '../screens/hospital/hospital_request_detail_screen.dart';
import '../screens/hospital/update_request_status_screen.dart';
import '../screens/hospital/donor_pool_screen.dart';
import '../screens/hospital/inventory_stock_movement_screen.dart';
import '../screens/hospital/emergency_broadcast_screen.dart';
import '../screens/hospital/staff_management_screen.dart';
import '../screens/hospital/edit_hospital_profile_screen.dart';
import '../screens/notifications/notification_center_screen.dart';
import '../screens/main_navigation_screen.dart';
import '../providers/user_provider.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();

final appRouter = GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: '/',
  routes: [
    GoRoute(path: '/', builder: (context, state) => const SplashScreen()),
    GoRoute(
      path: '/login',
      builder: (context, state) => const PhoneLoginScreen(),
    ),
    GoRoute(
      path: '/otp',
      builder: (context, state) => const OtpVerificationScreen(),
    ),
    GoRoute(
      path: '/role-selection',
      builder: (context, state) => const RoleSelectionScreen(),
    ),

    // Main App Navigation Shell
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) {
        return MainNavigationScreen(navigationShell: navigationShell);
      },
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/home',
              builder: (context, state) => Consumer(
                builder: (context, ref, child) {
                  final role = ref.watch(userRoleProvider);
                  if (role == UserRole.hospital)
                    return const HospitalDashboardScreen();
                  return role == UserRole.donor
                      ? const DonorHomeScreen()
                      : const PatientHomeScreen();
                },
              ),
              routes: [
                GoRoute(
                  path: 'request-details',
                  builder: (context, state) => const RequestDetailsScreen(),
                ),
              ],
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/requests',
              builder: (context, state) => Consumer(
                builder: (context, ref, child) {
                  final role = ref.watch(userRoleProvider);
                  if (role == UserRole.hospital)
                    return const ManageRequestsScreen();
                  return role == UserRole.donor
                      ? const RequestsListScreen()
                      : const PatientRequestsScreen();
                },
              ),
            ),
            GoRoute(
              path: '/ai-matching',
              builder: (context, state) => const AiMatchingScreen(),
            ),
            GoRoute(
              path: '/request-status',
              builder: (context, state) => const RequestStatusScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/history',
              builder: (context, state) => Consumer(
                builder: (context, ref, child) {
                  final role = ref.watch(userRoleProvider);
                  if (role == UserRole.hospital)
                    return const HospitalInventoryScreen();
                  return role == UserRole.donor
                      ? const DonationHistoryScreen()
                      : const PatientHistoryScreen();
                },
              ),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/profile',
              builder: (context, state) => Consumer(
                builder: (context, ref, child) {
                  final role = ref.watch(userRoleProvider);
                  if (role == UserRole.hospital)
                    return const HospitalProfileScreen();
                  return role == UserRole.donor
                      ? const DonorProfileScreen()
                      : const PatientProfileScreen();
                },
              ),
            ),
          ],
        ),
      ],
    ),
    GoRoute(
      path: '/donor/register',
      builder: (context, state) => const DonorRegistrationScreen(),
    ),
    GoRoute(
      path: '/donor/accept-confirmation',
      builder: (context, state) => const DonorAcceptConfirmationScreen(),
    ),
    GoRoute(
      path: '/donor/appointment',
      builder: (context, state) => const DonorAppointmentScreen(),
    ),
    GoRoute(
      path: '/donor/completion',
      builder: (context, state) => const DonorCompletionScreen(),
    ),
    GoRoute(
      path: '/donor/history-detail',
      builder: (context, state) => const DonorHistoryDetailScreen(),
    ),
    GoRoute(
      path: '/patient/active-request',
      builder: (context, state) => const PatientActiveRequestDetailScreen(),
    ),
    GoRoute(
      path: '/patient/donor-tracking',
      builder: (context, state) => const PatientDonorTrackingScreen(),
    ),
    GoRoute(
      path: '/patient/complete-request',
      builder: (context, state) => const PatientRequestCompletionScreen(),
    ),
    GoRoute(
      path: '/patient/thalassemia-care',
      builder: (context, state) => const PatientThalassemiaCarePlanScreen(),
    ),
    GoRoute(
      path: '/hospital/create-request',
      builder: (context, state) => const HospitalCreateRequestScreen(),
    ),
    GoRoute(
      path: '/hospital/request-detail',
      builder: (context, state) => HospitalRequestDetailScreen(
        requestId: state.uri.queryParameters['id'],
      ),
    ),
    GoRoute(
      path: '/hospital/update-request',
      builder: (context, state) => HospitalUpdateRequestStatusScreen(
        requestId: state.uri.queryParameters['id'],
      ),
    ),
    GoRoute(
      path: '/hospital/donor-pool',
      builder: (context, state) => const HospitalDonorPoolScreen(),
    ),
    GoRoute(
      path: '/hospital/inventory-movement',
      builder: (context, state) => const HospitalInventoryMovementScreen(),
    ),
    GoRoute(
      path: '/hospital/emergency-broadcast',
      builder: (context, state) => const HospitalEmergencyBroadcastScreen(),
    ),
    GoRoute(
      path: '/hospital/staff',
      builder: (context, state) => const HospitalStaffManagementScreen(),
    ),
    GoRoute(
      path: '/hospital/edit-profile',
      builder: (context, state) => const HospitalEditProfileScreen(),
    ),
    GoRoute(
      path: '/notifications',
      builder: (context, state) => const NotificationCenterScreen(),
    ),
  ],
);
