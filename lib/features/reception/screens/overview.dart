import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../../data/models/appointment.dart';
import '../utils/appointment_filters.dart';
import '../widgets/appointment_request_card.dart';
import '../widgets/booking_metrics.dart';
import '../widgets/reception_button.dart';
import '../widgets/staff_page_intro.dart';

/// "Overview" tab: the key numbers, how many requests need a decision and
/// today's appointments. (No Figma frame exists for this tab; it reuses the
/// styles of the Requests frames.)
class ReceptionOverviewScreen extends StatelessWidget {
  final List<AppointmentModel> appointments;
  final VoidCallback onReviewRequests;
  final ValueChanged<AppointmentModel> onOpenBooking;

  const ReceptionOverviewScreen({
    super.key,
    required this.appointments,
    required this.onReviewRequests,
    required this.onOpenBooking,
  });

  @override
  Widget build(BuildContext context) {
    final pending = AppointmentFilters.count(
      appointments,
      AppointmentStatus.pending,
    );

    final today = AppointmentFilters.sorted(
      appointments
          .where(
            (appointment) =>
                AppointmentFilters.isToday(appointment.appointmentDate) &&
                appointment.status != AppointmentStatus.cancelled,
          )
          .toList(),
      soonestFirst: true,
    );

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 20, 18, 24),
      children: [
        const StaffPageIntro(
          eyebrow: 'STAFF WORKSPACE',
          title: 'Overview',
          subtitle: 'A quick look at today\'s clinic schedule and new requests.',
          caption: 'Reception team',
        ),
        const SizedBox(height: 20),
        BookingMetrics(appointments: appointments),
        const SizedBox(height: 20),

        // Pending requests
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
              Text(
                pending == 0
                    ? 'No requests are waiting'
                    : pending == 1
                    ? '1 request is waiting for confirmation'
                    : '$pending requests are waiting for confirmation',
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 17,
                  height: 1.35,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 16),
              ReceptionButton(
                label: 'Review requests',
                onPressed: onReviewRequests,
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),

        const Text(
          'Today\'s appointments',
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 12),
        if (today.isEmpty)
          const Text(
            'There are no appointments scheduled for today.',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 14,
              color: AppColors.textSecondary,
            ),
          )
        else
          for (final appointment in today) ...[
            AppointmentRequestCard(
              appointment: appointment,
              onViewDetails: () => onOpenBooking(appointment),
            ),
            const SizedBox(height: 16),
          ],
      ],
    );
  }
}
