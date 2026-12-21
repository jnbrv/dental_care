import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../app/theme/app_colors.dart';
import '../../../data/models/appointment.dart';
import '../../../data/repositories/appointment_repository.dart';
import '../../../shared/widgets/app_alert.dart';
import '../../authentication/view_models/auth.dart';
import '../widgets/reception_bottom_navigation.dart';
import '../widgets/reception_header.dart';
import 'account.dart';
import 'appointment_requests.dart';
import 'overview.dart';
import 'patients.dart';
import 'services.dart';

/// Home of the Reception Staff area (same idea as PatientDashboardScreen).
///
/// It owns the header, menu, bottom navigation and ONE live appointment
/// stream that every tab reads from, so the tabs always agree with each
/// other and Firestore is only listened to once.
class ReceptionDashboardScreen extends StatefulWidget {
  const ReceptionDashboardScreen({super.key});

  @override
  State<ReceptionDashboardScreen> createState() =>
      _ReceptionDashboardScreenState();
}

class _ReceptionDashboardScreenState extends State<ReceptionDashboardScreen> {
  static const int _overviewTab = 0;
  static const int _requestsTab = 1;
  static const int _patientsTab = 2;
  static const int _servicesTab = 3;
  static const int _accountTab = 4;

  final AppointmentRepository _appointmentRepository = AppointmentRepository();

  late final Stream<List<AppointmentModel>> _appointments;

  int _selectedIndex = _overviewTab;

  // When set, the Requests tab shows this booking's details.
  String? _openAppointmentId;

  @override
  void initState() {
    super.initState();
    _appointments = _appointmentRepository.getAllAppointments();
  }

  void _navigateTo(int index) {
    if (index < 0 || index > _accountTab) return;

    setState(() {
      _selectedIndex = index;
      // Tapping "Requests" always returns to the list.
      _openAppointmentId = null;
    });
  }

  void _openBooking(AppointmentModel appointment) {
    setState(() {
      _selectedIndex = _requestsTab;
      _openAppointmentId = appointment.id;
    });
  }

  void _closeBooking() {
    setState(() => _openAppointmentId = null);
  }

  Future<void> _signOut() async {
    await context.read<AuthViewModel>().signOut();

    if (!mounted) return;

    final errorMessage = context.read<AuthViewModel>().errorMessage;

    if (errorMessage != null) {
      AppAlert.error(context, title: 'Sign-out failed', message: errorMessage);
    }
  }

  Widget _buildSelectedTab(List<AppointmentModel> appointments) {
    switch (_selectedIndex) {
      case _overviewTab:
        return ReceptionOverviewScreen(
          appointments: appointments,
          onReviewRequests: () => _navigateTo(_requestsTab),
          onOpenBooking: _openBooking,
        );

      case _requestsTab:
        return AppointmentRequestsScreen(
          appointments: appointments,
          openAppointmentId: _openAppointmentId,
          onOpenBooking: _openBooking,
          onCloseBooking: _closeBooking,
        );

      case _patientsTab:
        return ReceptionPatientsScreen(
          appointments: appointments,
          onOpenBooking: _openBooking,
        );

      default:
        return const SizedBox.shrink();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          const ReceptionHeader(),
          Expanded(
            // The Account tab does not need appointments, so Sign out is
            // always reachable, even if appointments fail to load.
            child: _selectedIndex == _accountTab
                ? ReceptionAccountScreen(onSignOut: _signOut)
                : _selectedIndex == _servicesTab
                ? const ReceptionServicesScreen()
                : StreamBuilder<List<AppointmentModel>>(
                    stream: _appointments,
                    builder: (context, snapshot) {
                      if (snapshot.hasError) {
                        return const _MessageView(
                          title: 'Could not load appointments',
                          message:
                              'Please check your connection and your staff '
                              'permissions, then try again.',
                        );
                      }

                      if (!snapshot.hasData) {
                        return const Center(
                          child: CircularProgressIndicator(
                            color: AppColors.primary,
                          ),
                        );
                      }

                      return _buildSelectedTab(snapshot.data!);
                    },
                  ),
          ),
        ],
      ),
      bottomNavigationBar: ReceptionBottomNavigation(
        selectedIndex: _selectedIndex,
        onItemSelected: _navigateTo,
      ),
    );
  }
}

class _MessageView extends StatelessWidget {
  final String title;
  final String message;

  const _MessageView({required this.title, required this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 14,
                height: 1.5,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
