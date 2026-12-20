import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../app/theme/app_colors.dart';
import '../../../data/models/appointment.dart';
import '../../../data/repositories/appointment_repository.dart';
import '../../authentication/view_models/auth.dart';
import '../widgets/patient_header.dart';

/// Patient's appointment and visit-history tab.
///
/// The shared PatientHeader and PatientBottomNavigation are intentionally
/// provided by PatientDashboardScreen, so this widget only builds its content.
class MyAppointmentsProfileScreen extends StatefulWidget {
  final ValueChanged<int> onNavigate;
  final VoidCallback onSignOut;

  const MyAppointmentsProfileScreen({
    super.key,
    required this.onNavigate,
    required this.onSignOut,
  });

  @override
  State<MyAppointmentsProfileScreen> createState() =>
      _MyAppointmentsProfileScreenState();
}

class _MyAppointmentsProfileScreenState
    extends State<MyAppointmentsProfileScreen> {
  final AppointmentRepository _appointmentRepository = AppointmentRepository();

  // One live stream of this patient's appointments. Reception Staff changes
  // (confirm, complete, cancel) appear here without refreshing.
  Stream<List<AppointmentModel>>? _appointments;

  @override
  void initState() {
    super.initState();

    final patientId = context.read<AuthViewModel>().currentUser?.uid;

    if (patientId != null) {
      _appointments = _appointmentRepository.getPatientAppointments(patientId);
    }
  }

  // Upcoming = still pending or confirmed, and not in the past.
  bool _isUpcoming(AppointmentModel appointment) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final date = appointment.appointmentDate;
    final day = DateTime(date.year, date.month, date.day);

    final isOpen =
        appointment.status == AppointmentStatus.pending ||
        appointment.status == AppointmentStatus.confirmed;

    return isOpen && !day.isBefore(today);
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        const PatientHeader(),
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
                  onPressed: () => widget.onNavigate(1),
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
              _buildAppointmentSections(),
              const SizedBox(height: 20),
              const Text(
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

  Widget _buildAppointmentSections() {
    final stream = _appointments;

    if (stream == null) {
      return _sectionCard(
        title: 'Upcoming appointment',
        child: _emptyState(
          icon: Icons.error_outline,
          title: 'Unable to load your visits',
          description: 'Please sign in again.',
        ),
      );
    }

    return StreamBuilder<List<AppointmentModel>>(
      stream: stream,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return _sectionCard(
            title: 'Upcoming appointment',
            child: _emptyState(
              icon: Icons.error_outline,
              title: 'Unable to load your visits',
              description: 'Please check your connection and try again later.',
            ),
          );
        }

        if (!snapshot.hasData) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 40),
            child: Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            ),
          );
        }

        final all = snapshot.data!;

        final upcoming = all.where(_isUpcoming).toList()
          ..sort((a, b) => a.appointmentDate.compareTo(b.appointmentDate));

        final history = all.where((a) => !_isUpcoming(a)).toList()
          ..sort((a, b) => b.appointmentDate.compareTo(a.appointmentDate));

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _sectionCard(
              title: 'Upcoming appointment',
              child: upcoming.isEmpty
                  ? _emptyState(
                      icon: Icons.calendar_today_outlined,
                      title: 'No upcoming appointments',
                      description:
                          'Your appointment requests and confirmed visits will appear here.',
                    )
                  : _appointmentList(upcoming),
            ),
            const SizedBox(height: 18),
            _sectionCard(
              title: 'Booking history',
              child: history.isEmpty
                  ? _emptyState(
                      icon: Icons.event_available_outlined,
                      title: 'You have not visited yet',
                      description:
                          'Your completed dental visits will appear here after your appointments.',
                    )
                  : _appointmentList(history),
            ),
          ],
        );
      },
    );
  }

  Widget _appointmentList(List<AppointmentModel> appointments) {
    return Column(
      children: [
        for (var i = 0; i < appointments.length; i++) ...[
          _AppointmentTile(appointment: appointments[i]),
          if (i != appointments.length - 1) const SizedBox(height: 10),
        ],
      ],
    );
  }

  Widget _sectionCard({required String title, required Widget child}) {
    return Container(
      width: double.infinity,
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
            style: const TextStyle(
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
            style: const TextStyle(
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

/// One booking: services, date and time, status, and the clinic's note.
class _AppointmentTile extends StatelessWidget {
  final AppointmentModel appointment;

  const _AppointmentTile({required this.appointment});

  String get _statusLabel {
    switch (appointment.status) {
      case AppointmentStatus.pending:
        return 'Pending';
      case AppointmentStatus.confirmed:
        return 'Confirmed';
      case AppointmentStatus.completed:
        return 'Completed';
      case AppointmentStatus.cancelled:
        return 'Canceled';
    }
  }

  Color get _statusBackground {
    switch (appointment.status) {
      case AppointmentStatus.pending:
        return AppColors.pendingBackground;
      case AppointmentStatus.confirmed:
        return AppColors.paleCyan;
      case AppointmentStatus.completed:
        return AppColors.paleMint;
      case AppointmentStatus.cancelled:
        return AppColors.destructiveBackground;
    }
  }

  Color get _statusColor {
    switch (appointment.status) {
      case AppointmentStatus.pending:
        return AppColors.pendingText;
      case AppointmentStatus.confirmed:
        return AppColors.green;
      case AppointmentStatus.completed:
        return AppColors.deepCyan;
      case AppointmentStatus.cancelled:
        return AppColors.error;
    }
  }

  @override
  Widget build(BuildContext context) {
    final services = appointment.serviceNames.isEmpty
        ? 'Dental appointment'
        : appointment.serviceNames.join(', ');
    final date = DateFormat(
      'EEEE, MMM d, y',
    ).format(appointment.appointmentDate);
    final note = (appointment.staffNote ?? '').trim();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  services,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 14,
                    height: 1.35,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: _statusBackground,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  _statusLabel,
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: _statusColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '$date  ·  ${appointment.appointmentTime}',
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
          if (note.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              'Note from the clinic: $note',
              style: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 12,
                height: 1.45,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
