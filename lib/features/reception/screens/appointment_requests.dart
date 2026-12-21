import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../../data/models/appointment.dart';
import '../utils/appointment_filters.dart';
import '../widgets/appointment_request_card.dart';
import '../widgets/booking_metrics.dart';
import '../widgets/reception_button.dart';
import '../widgets/request_filter_bar.dart';
import '../widgets/staff_page_intro.dart';
import 'booking_details.dart';

/// "Requests" tab (Figma "05 · Mobile staff requests"): metrics, filters and
/// a paged list of bookings. Opening a booking shows [BookingDetailsScreen].
class AppointmentRequestsScreen extends StatefulWidget {
  final List<AppointmentModel> appointments;
  final String? openAppointmentId;
  final ValueChanged<AppointmentModel> onOpenBooking;
  final VoidCallback onCloseBooking;

  const AppointmentRequestsScreen({
    super.key,
    required this.appointments,
    required this.openAppointmentId,
    required this.onOpenBooking,
    required this.onCloseBooking,
  });

  @override
  State<AppointmentRequestsScreen> createState() =>
      _AppointmentRequestsScreenState();
}

class _AppointmentRequestsScreenState extends State<AppointmentRequestsScreen> {
  static const int _pageSize = 5;

  final TextEditingController _searchController = TextEditingController();

  String _query = '';
  RequestDateFilter _dateFilter = RequestDateFilter.upcoming;
  RequestStatusFilter _statusFilter = RequestStatusFilter.all;
  int _page = 0;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // Any filter change goes back to the first page.
  void _update(VoidCallback change) {
    setState(() {
      change();
      _page = 0;
    });
  }

  AppointmentModel? _findOpenBooking() {
    final id = widget.openAppointmentId;

    if (id == null) return null;

    for (final appointment in widget.appointments) {
      if (appointment.id == id) return appointment;
    }

    return null;
  }

  @override
  Widget build(BuildContext context) {
    if (widget.openAppointmentId != null) {
      return BookingDetailsScreen(
        appointment: _findOpenBooking(),
        onBack: widget.onCloseBooking,
      );
    }

    final matching = AppointmentFilters.searchAndDate(
      widget.appointments,
      query: _query,
      dateFilter: _dateFilter,
    );

    final counts = {
      for (final filter in RequestStatusFilter.values)
        filter: AppointmentFilters.byStatus(matching, filter).length,
    };

    final visible = AppointmentFilters.sorted(
      AppointmentFilters.byStatus(matching, _statusFilter),
      soonestFirst: _dateFilter != RequestDateFilter.past,
    );

    final pageCount = AppointmentFilters.pageCount(visible.length, _pageSize);
    final page = _page.clamp(0, pageCount - 1).toInt();
    final start = page * _pageSize;
    final end = (start + _pageSize).clamp(0, visible.length).toInt();
    final pageItems = visible.sublist(start, end);

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 20, 18, 24),
      children: [
        const StaffPageIntro(
          eyebrow: 'STAFF WORKSPACE',
          title: 'Appointment requests',
          subtitle:
              'Review new bookings, confirm visits and keep the schedule '
              'moving.',
          caption: 'Reception team',
        ),
        const SizedBox(height: 20),
        BookingMetrics(appointments: widget.appointments),
        const SizedBox(height: 20),
        RequestFilterBar(
          searchController: _searchController,
          onSearchChanged: (value) => _update(() => _query = value),
          dateFilter: _dateFilter,
          onDateFilterChanged: (value) => _update(() => _dateFilter = value),
          statusFilter: _statusFilter,
          onStatusFilterChanged: (value) => _update(() => _statusFilter = value),
          counts: counts,
        ),
        const SizedBox(height: 20),
        if (visible.isEmpty)
          const _EmptyRequests()
        else ...[
          for (final appointment in pageItems) ...[
            AppointmentRequestCard(
              appointment: appointment,
              onViewDetails: () => widget.onOpenBooking(appointment),
            ),
            const SizedBox(height: 16),
          ],
          Text(
            'Showing ${start + 1}–$end of ${visible.length} bookings',
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: ReceptionButton(
                  label: 'Previous',
                  variant: ReceptionButtonVariant.outlined,
                  onPressed: page > 0
                      ? () => setState(() => _page = page - 1)
                      : null,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ReceptionButton(
                  label: 'Next',
                  variant: ReceptionButtonVariant.outlined,
                  onPressed: page < pageCount - 1
                      ? () => setState(() => _page = page + 1)
                      : null,
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _EmptyRequests extends StatelessWidget {
  const _EmptyRequests();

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
      child: const Column(
        children: [
          Text(
            'No bookings found',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          SizedBox(height: 6),
          Text(
            'Try a different search, date range or status.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
