import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../authentication/view_models/auth.dart';
import '../../../app/theme/app_colors.dart';
import '../../../shared/widgets/app_alert.dart';

import 'appointment_booking.dart';
import 'my_appointments.dart';
import 'notifications.dart';
import 'services.dart';
import 'profile.dart';

import '../widgets/patient_bottom_navigation.dart';

class PatientDashboardScreen extends StatefulWidget {
  const PatientDashboardScreen({super.key});

  @override
  State<PatientDashboardScreen> createState() => _PatientDashboardScreenState();
}

class _PatientDashboardScreenState extends State<PatientDashboardScreen> {
  int _selectedIndex = 0;

  void _navigateTo(int index) {
    if (index < 0 || index > 4) return;

    setState(() {
      _selectedIndex = index;
    });
  }

  Future<void> _logOut() async {
    await context.read<AuthViewModel>().signOut();

    if (!mounted) return;

    final errorMessage = context.read<AuthViewModel>().errorMessage;

    if (errorMessage != null) {
      AppAlert.error(context, title: 'Sign-out failed', message: errorMessage);
    }
  }

  Widget _buildSelectedScreen() {
    switch (_selectedIndex) {
      case 0:
        return PatientServicesScreen(
          onNavigate: _navigateTo,
          onSignOut: _logOut,
        );

      case 1:
        return AppointmentBookingScreen(
          onNavigate: _navigateTo,
          onSignOut: _logOut,
        );

      case 2:
        return MyAppointmentsProfileScreen(
          onNavigate: _navigateTo,
          onSignOut: _logOut,
        );

      case 3:
        return PatientNotificationsScreen(onNavigate: _navigateTo);

      case 4:
        return PatientProfileScreen(onSignOut: _logOut);

      default:
        return const SizedBox.shrink();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: _buildSelectedScreen(),
      bottomNavigationBar: PatientBottomNavigation(
        selectedIndex: _selectedIndex,
        onItemSelected: _navigateTo,
      ),
    );
  }
}
