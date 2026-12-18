
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../features/authentication/screens/patient_login_screen.dart';
import '../../features/authentication/screens/patient_register.dart';
import '../../features/authentication/view_models/auth.dart';
import '../../features/patient/screens/patient_dashboard.dart';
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
            location == RouteNames.staffLogin ||
            location == RouteNames.adminLogin;

        final isDashboardPage =
            location == RouteNames.patientDashboard ||
            location == RouteNames.receptionDashboard ||
            location == RouteNames.adminDashboard;

        if (user == null) {
          if (location == RouteNames.patientLogin ||
              location == RouteNames.patientRegister) {
            return null;
          }

          return RouteNames.patientLogin;
        }

        final role = user.role.trim().toLowerCase();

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
          case 'admin':
            destination = RouteNames.adminDashboard;
            break;
          default:
            destination = RouteNames.patientLogin;
        }

        if (isAuthenticationPage ||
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
          path: RouteNames.staffLogin,
          builder: (context, state) =>
              const PlaceholderScreen(title: 'Reception Staff Login'),
        ),
        GoRoute(
          path: RouteNames.adminLogin,
          builder: (context, state) =>
              const PlaceholderScreen(title: 'Admin Login'),
        ),
        GoRoute(
          path: RouteNames.patientDashboard,
          builder: (context, state) => const PatientDashboardScreen(),
        ),
        GoRoute(
          path: RouteNames.receptionDashboard,
          builder: (context, state) =>
              const PlaceholderScreen(title: 'Reception Dashboard'),
        ),
        GoRoute(
          path: RouteNames.adminDashboard,
          builder: (context, state) =>
              const PlaceholderScreen(title: 'Admin Dashboard'),
        ),
      ],
    );
  }
}

class PlaceholderScreen extends StatelessWidget {
  final String title;

  const PlaceholderScreen({
    super.key,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Text('$title Screen'),
      ),
    );
  }
}
