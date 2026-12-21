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
        _MetricRow(
          left: BookingMetricCard(
            value: appointments.length,
            label: 'Total bookings',
            color: AppColors.primary,
          ),
          right: BookingMetricCard(
            value: pending,
            label: 'Awaiting confirmation',
            color: AppColors.pendingText,
          ),
        ),
        const SizedBox(height: 12),
        _MetricRow(
          left: BookingMetricCard(
            value: confirmed,
            label: 'Confirmed appointments',
            color: AppColors.green,
          ),
          right: BookingMetricCard(
            value: canceled,
            label: 'Canceled appointments',
            color: AppColors.error,
          ),
        ),
      ],
    );
  }
}

/// Two equal-height cards side by side. IntrinsicHeight is required because
/// "stretch" needs a bounded height, and this sits inside a ListView.
class _MetricRow extends StatelessWidget {
  final Widget left;
  final Widget right;

  const _MetricRow({required this.left, required this.right});

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: left),
          const SizedBox(width: 12),
          Expanded(child: right),
        ],
      ),
    );
  }
}
