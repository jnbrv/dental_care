
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../features/admin/screens/admin_dashboard_screen.dart';
import '../../features/admin/screens/admin_login_screen.dart';
import '../../features/admin/screens/create_staff_screen.dart';
import '../../features/admin/screens/edit_user_screen.dart';
import '../../features/admin/screens/staff_management_screen.dart';
import '../../features/admin/screens/user_details_screen.dart';
import '../../features/admin/screens/user_management_screen.dart';
import '../../features/admin/view_models/admin_view_model.dart';
import '../../features/admin/view_models/user_management_view_model.dart';
import '../../features/admin/widgets/admin_shell.dart';
import '../../features/authentication/screens/patient_login_screen.dart';
import '../../features/authentication/screens/patient_register.dart';
import '../../features/authentication/view_models/auth.dart';
import '../../features/patient/screens/patient_dashboard.dart';
import '../../features/reception/screens/reception_dashboard.dart';
import '../theme/admin_theme.dart';
import 'route_names.dart';

class AppRouter {
  AppRouter._();

  static GoRouter createRouter(AuthViewModel authViewModel) {
    return GoRouter(
      initialLocation: '/',
      refreshListenable: authViewModel,
      redirect: (context, state) {
        final location = state.matchedLocation;

        // Wait until Firebase finishes checking the saved session.
        if (authViewModel.isInitializing) {
          return location == '/' ? null : '/';
        }

        final user = authViewModel.currentUser;

        final isAuthenticationPage =
            location == RouteNames.patientLogin ||
            location == RouteNames.patientRegister ||
            location == RouteNames.adminLogin;

        final isDashboardPage =
            location == RouteNames.patientDashboard ||
            location == RouteNames.receptionDashboard ||
            location == RouteNames.adminDashboard;

        // Admin login and every page behind it.
        final isAdminArea = location.startsWith(RouteNames.adminPrefix);

        if (user == null) {
          // Signed-out visitors may open any of the login pages.
          if (isAuthenticationPage) {
            return null;
          }

          // An Admin who signs out (or opens an Admin link while signed out)
          // lands on the Admin login instead of the patient login.
          if (isAdminArea) {
            return RouteNames.adminLogin;
          }

          return RouteNames.patientLogin;
        }

        final role = user.role.trim().toLowerCase();

        // Admins can only use the Admin area. This is a convenience for the
        // UI; the real protection is in firestore.rules.
        if (role == 'admin') {
          if (!isAdminArea || location == RouteNames.adminLogin) {
            return RouteNames.adminDashboard;
          }

          return null;
        }

        final String destination;

        switch (role) {
          case 'patient':
            destination = RouteNames.patientDashboard;
            break;
          case 'reception':
          case 'reception_staff':
          case 'staff':
            destination = RouteNames.receptionDashboard;
            break;
          default:
            destination = RouteNames.patientLogin;
        }

        if (destination == location) {
          return null;
        }

        // Patients and Reception Staff can never open an Admin page.
        if (isAdminArea ||
            isAuthenticationPage ||
            location == '/' ||
            (isDashboardPage && location != destination)) {
          return destination;
        }

        return null;
      },
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          ),
        ),
        GoRoute(
          path: RouteNames.patientLogin,
          builder: (context, state) => const PatientLoginScreen(),
        ),
        GoRoute(
          path: RouteNames.patientRegister,
          builder: (context, state) => const PatientRegisterScreen(),
        ),
        GoRoute(
          path: RouteNames.adminLogin,
          builder: (context, state) => Theme(
            data: AdminTheme.darkTheme,
            child: const AdminLoginScreen(),
          ),
        ),
        GoRoute(
          path: RouteNames.patientDashboard,
          builder: (context, state) => const PatientDashboardScreen(),
        ),
        GoRoute(
          path: RouteNames.receptionDashboard,
          builder: (context, state) => const ReceptionDashboardScreen(),
        ),

        // Signed-in Admin pages share one header, bottom bar and view models.
        ShellRoute(
          builder: (context, state, child) {
            // Account pages keep the Patients or Staff tab highlighted.
            final path = state.uri.path;

            final shellLocation = path.startsWith('/admin-users')
                ? (state.uri.queryParameters['from'] == 'staff'
                      ? RouteNames.adminStaff
                      : RouteNames.adminPatients)
                : path;

            return MultiProvider(
              providers: [
                ChangeNotifierProvider<AdminViewModel>(
                  create: (_) => AdminViewModel()..loadDashboard(),
                ),
                ChangeNotifierProvider<UserManagementViewModel>(
                  create: (_) => UserManagementViewModel(),
                ),
              ],
              child: AdminShell(location: shellLocation, child: child),
            );
          },
          routes: [
            GoRoute(
              path: RouteNames.adminDashboard,
              builder: (context, state) => const AdminDashboardScreen(),
            ),
            GoRoute(
              path: RouteNames.adminPatients,
              builder: (context, state) => const UserManagementScreen(),
            ),
            GoRoute(
              path: RouteNames.adminStaff,
              builder: (context, state) => const StaffManagementScreen(),
            ),
            GoRoute(
              path: RouteNames.adminStaffCreate,
              builder: (context, state) => const CreateStaffScreen(),
            ),
            GoRoute(
              path: RouteNames.adminUserDetails,
              builder: (context, state) => UserDetailsScreen(
                // The key makes a new account load fresh data.
                key: ValueKey(state.pathParameters['uid']),
                uid: state.pathParameters['uid']!,
                fromStaff: state.uri.queryParameters['from'] == 'staff',
              ),
            ),
            GoRoute(
              path: RouteNames.adminUserEdit,
              builder: (context, state) => EditUserScreen(
                key: ValueKey(state.pathParameters['uid']),
                uid: state.pathParameters['uid']!,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
