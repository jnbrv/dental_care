import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../../data/models/appointment.dart';
import '../utils/appointment_filters.dart';
import 'booking_metric_card.dart';

/// The 2 x 2 "Booking metrics" grid from Figma: total bookings, awaiting
/// confirmation, confirmed and canceled.
class BookingMetrics extends StatelessWidget {
  final List<AppointmentModel> appointments;

  const BookingMetrics({super.key, required this.appointments});

  @override
  Widget build(BuildContext context) {
    final pending = AppointmentFilters.count(
      appointments,
      AppointmentStatus.pending,
    );
    final confirmed = AppointmentFilters.count(
      appointments,
      AppointmentStatus.confirmed,
    );
    final canceled = AppointmentFilters.count(
      appointments,
      AppointmentStatus.cancelled,
    );

    return Column(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: BookingMetricCard(
                value: appointments.length,
                label: 'Total bookings',
                color: AppColors.primary,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: BookingMetricCard(
                value: pending,
                label: 'Awaiting confirmation',
                color: AppColors.pendingText,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: BookingMetricCard(
                value: confirmed,
                label: 'Confirmed appointments',
                color: AppColors.green,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: BookingMetricCard(
                value: canceled,
                label: 'Canceled appointments',
                color: AppColors.error,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
