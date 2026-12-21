import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../../data/models/appointment.dart';
import '../utils/appointment_formatters.dart';
import '../widgets/appointment_action_dialog.dart';
import '../widgets/appointment_status_badge.dart';
import '../widgets/reception_button.dart';

/// Booking details (Figma "06 · Mobile booking details"): patient contact
/// details, visit details and the actions that fit the booking's status.
class BookingDetailsScreen extends StatelessWidget {
  /// Null when the booking no longer exists.
  final AppointmentModel? appointment;
  final VoidCallback onBack;

  const BookingDetailsScreen({
    super.key,
    required this.appointment,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    final booking = appointment;

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 20, 18, 24),
      children: [
        ReceptionButton(
          label: '← Back to appointment requests',
          variant: ReceptionButtonVariant.outlined,
          onPressed: onBack,
        ),
        const SizedBox(height: 20),
        if (booking == null)
          const _BookingMissing()
        else
          _BookingContent(appointment: booking),
      ],
    );
  }
}

class _BookingContent extends StatelessWidget {
  final AppointmentModel appointment;

  const _BookingContent({required this.appointment});

  Future<void> _run(BuildContext context, AppointmentAction action) {
    return AppointmentActionDialog.show(
      context,
      appointment: appointment,
      action: action,
    );
  }

  @override
  Widget build(BuildContext context) {
    final name = appointment.patientName.trim().isEmpty
        ? 'Unnamed patient'
        : appointment.patientName;
    final note = (appointment.staffNote ?? '').trim();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Booking details',
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 25,
            height: 1.25,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          AppointmentFormatters.displayReference(appointment),
          style: const TextStyle(
            fontFamily: 'Inter',
            fontSize: 13,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 20),

        // Patient card
        Container(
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
              AppointmentStatusBadge(status: appointment.status),
              const SizedBox(height: 14),
              Text(
                name,
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 22,
                  height: 1.3,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                appointment.patientEmail,
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 14,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                appointment.patientMobileNumber,
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 14,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 16),

              // Visit details
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Visit details',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      AppointmentFormatters.serviceSummary(appointment),
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 18,
                        height: 1.35,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      AppointmentFormatters.longDate(appointment),
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 14,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      AppointmentFormatters.timeRange(appointment),
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 14,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // Staff note (the Figma "Patient note" slot; bookings have no patient
        // note field, so the note staff saved is shown here instead).
        const Text(
          'Staff note',
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          note.isEmpty ? 'No note has been added to this booking.' : note,
          style: const TextStyle(
            fontFamily: 'Inter',
            fontSize: 14,
            height: 1.5,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 24),

        ..._buildActions(context),
      ],
    );
  }

  List<Widget> _buildActions(BuildContext context) {
    switch (appointment.status) {
      case AppointmentStatus.pending:
        return [
          ReceptionButton(
            label: 'Confirm appointment',
            onPressed: () => _run(context, AppointmentAction.confirm),
          ),
          const SizedBox(height: 12),
          ReceptionButton(
            label: 'Cancel booking',
            variant: ReceptionButtonVariant.destructive,
            onPressed: () => _run(context, AppointmentAction.cancel),
          ),
        ];

      case AppointmentStatus.confirmed:
        return [
          ReceptionButton(
            label: 'Mark as completed',
            onPressed: () => _run(context, AppointmentAction.complete),
          ),
          const SizedBox(height: 12),
          ReceptionButton(
            label: 'Cancel booking',
            variant: ReceptionButtonVariant.destructive,
            onPressed: () => _run(context, AppointmentAction.cancel),
          ),
        ];

      case AppointmentStatus.completed:
      case AppointmentStatus.cancelled:
        return [
          Text(
            appointment.status == AppointmentStatus.completed
                ? 'This visit is completed. No further changes can be made.'
                : 'This booking was canceled. No further changes can be made.',
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 13,
              height: 1.5,
              color: AppColors.textSecondary,
            ),
          ),
        ];
    }
  }
}

class _BookingMissing extends StatelessWidget {
  const _BookingMissing();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: const Text(
        'This booking is no longer available.',
        textAlign: TextAlign.center,
        style: TextStyle(
          fontFamily: 'Inter',
          fontSize: 14,
          color: AppColors.textSecondary,
        ),
      ),
    );
  }
}
