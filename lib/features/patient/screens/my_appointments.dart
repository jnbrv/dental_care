import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../app/theme/app_colors.dart';
import '../../authentication/view_models/auth.dart';
import '../widgets/patient_header.dart';

/// Patient's appointment and visit-history tab.
///
/// The shared PatientHeader and PatientBottomNavigation are intentionally
/// provided by PatientDashboardScreen, so this widget only builds its content.
class MyAppointmentsProfileScreen extends StatelessWidget {
  final ValueChanged<int> onNavigate;
  final VoidCallback onSignOut;

  const MyAppointmentsProfileScreen({
    super.key,
    required this.onNavigate,
    required this.onSignOut,
  });

  @override
  Widget build(BuildContext context) {
    // ignore: unused_local_variable
    final user = context.watch<AuthViewModel>().currentUser;

    return ListView(
      padding: EdgeInsets.zero,
      children: [
        PatientHeader(onProfilePressed: () => onNavigate(4)),
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 20, 18, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'My Visits',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 25,
                  height: 1.25,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 7),
              const Text(
                'Keep track of your upcoming appointments and dental visit history.',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 13,
                  height: 1.45,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 18),
              SizedBox(
                height: 48,
                child: ElevatedButton.icon(
                  onPressed: () => onNavigate(1),
                  icon: const Icon(Icons.add, size: 19),
                  label: const Text(
                    'Book an appointment',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.secondary,
                    foregroundColor: AppColors.deepTeal,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(25),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              _sectionCard(
                title: 'Upcoming appointment',
                child: _emptyState(
                  icon: Icons.calendar_today_outlined,
                  title: 'No upcoming appointments',
                  description: 'Your appointment requests and confirmed visits will appear here.',
                ),
              ),
              const SizedBox(height: 18),
              _sectionCard(
                title: 'Booking history',
                child: _emptyState(
                  icon: Icons.event_available_outlined,
                  title: 'You have not visited yet',
                  description: 'Your completed dental visits will appear here after your appointments.',
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Need help with an appointment? Contact the clinic team.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 12,
                  height: 1.45,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _sectionCard({required String title, required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }

  Widget _emptyState({
    required IconData icon,
    required String title,
    required String description,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      decoration: BoxDecoration(
        color: AppColors.paleCyan,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(icon, size: 34, color: AppColors.primary),
          const SizedBox(height: 11),
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 14,
              height: 1.4,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            description,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 12,
              height: 1.5,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
