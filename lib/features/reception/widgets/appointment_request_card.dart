import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../../data/models/appointment.dart';
import '../utils/appointment_formatters.dart';
import 'appointment_status_badge.dart';
import 'reception_button.dart';

/// One booking in the requests list (Figma "Alex Morgan booking"): patient
/// name and status, booking reference, services, schedule and a
/// "View booking details" button.
class AppointmentRequestCard extends StatelessWidget {
  final AppointmentModel appointment;
  final VoidCallback onViewDetails;

  const AppointmentRequestCard({
    super.key,
    required this.appointment,
    required this.onViewDetails,
  });

  @override
  Widget build(BuildContext context) {
    final name = appointment.patientName.trim().isEmpty
        ? 'Unnamed patient'
        : appointment.patientName;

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
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 17,
                    height: 1.45,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              AppointmentStatusBadge(status: appointment.status),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            AppointmentFormatters.displayReference(appointment),
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 11,
              height: 1.45,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            AppointmentFormatters.serviceSummary(appointment),
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 15,
              height: 1.45,
              fontWeight: FontWeight.w500,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            AppointmentFormatters.shortSchedule(appointment),
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 13,
              height: 1.45,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 12),
          ReceptionButton(
            label: 'View booking details',
            variant: ReceptionButtonVariant.outlined,
            onPressed: onViewDetails,
          ),
        ],
      ),
    );
  }
}
