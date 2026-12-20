import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../../data/models/appointment.dart';
import '../../../data/models/user.dart';
import '../utils/appointment_formatters.dart';
import 'appointment_status_badge.dart';

/// Bottom sheet with a patient's contact details and appointment history.
///
/// The history is the list of appointments already loaded by the dashboard,
/// so no extra Firestore query (or index) is needed.
class PatientRecordSheet extends StatelessWidget {
  final UserModel patient;
  final List<AppointmentModel> appointments;
  final ValueChanged<AppointmentModel> onOpenBooking;

  const PatientRecordSheet({
    super.key,
    required this.patient,
    required this.appointments,
    required this.onOpenBooking,
  });

  static Future<void> show(
    BuildContext context, {
    required UserModel patient,
    required List<AppointmentModel> appointments,
    required ValueChanged<AppointmentModel> onOpenBooking,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (sheetContext) {
        return PatientRecordSheet(
          patient: patient,
          appointments: appointments,
          onOpenBooking: (appointment) {
            Navigator.of(sheetContext).pop();
            onOpenBooking(appointment);
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final name = patient.fullName.isEmpty ? 'Unnamed patient' : patient.fullName;

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.75,
      minChildSize: 0.4,
      maxChildSize: 0.95,
      builder: (context, scrollController) {
        return ListView(
          controller: scrollController,
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
          children: [
            const Text(
              'PATIENT RECORD',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              name,
              style: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 24,
                height: 1.3,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              patient.email,
              style: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 14,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              patient.mobileNumber.isEmpty
                  ? 'No mobile number'
                  : patient.mobileNumber,
              style: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 14,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Appointment history',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            if (appointments.isEmpty)
              const Text(
                'This patient has no bookings yet.',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 14,
                  color: AppColors.textSecondary,
                ),
              )
            else
              for (final appointment in appointments)
                _HistoryTile(
                  appointment: appointment,
                  onTap: () => onOpenBooking(appointment),
                ),
          ],
        );
      },
    );
  }
}

class _HistoryTile extends StatelessWidget {
  final AppointmentModel appointment;
  final VoidCallback onTap;

  const _HistoryTile({required this.appointment, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: AppColors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: AppColors.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppointmentFormatters.serviceSummary(appointment),
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        AppointmentFormatters.shortSchedule(appointment),
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                AppointmentStatusBadge(status: appointment.status),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
