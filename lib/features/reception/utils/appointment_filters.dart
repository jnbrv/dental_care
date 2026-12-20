import '../../../data/models/appointment.dart';
import 'appointment_formatters.dart';

/// "Upcoming appointments  ↓" menu on the requests screen.
enum RequestDateFilter {
  upcoming('Upcoming appointments'),
  today('Today'),
  past('Past appointments'),
  all('All dates');

  final String label;

  const RequestDateFilter(this.label);
}

/// Status tabs on the requests screen. `status == null` means all requests.
enum RequestStatusFilter {
  all('All requests', null),
  pending('Pending', AppointmentStatus.pending),
  confirmed('Confirmed', AppointmentStatus.confirmed),
  completed('Completed', AppointmentStatus.completed),
  canceled('Canceled', AppointmentStatus.cancelled);

  final String label;
  final AppointmentStatus? status;

  const RequestStatusFilter(this.label, this.status);
}

/// Pure functions that search, filter, sort and count appointments, so the
/// screens stay small and the logic is easy to test.
class AppointmentFilters {
  AppointmentFilters._();

  static DateTime _dayStart(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  static bool isToday(DateTime date, {DateTime? now}) =>
      _dayStart(date) == _dayStart(now ?? DateTime.now());

  // Search by patient name, email, mobile number or booking reference.
  static bool matchesQuery(AppointmentModel appointment, String query) {
    final text = query.trim().toLowerCase();

    if (text.isEmpty) return true;

    final reference = AppointmentFormatters.bookingReference(
      appointment,
    ).toLowerCase();

    // "#BK-A1B2C3", "bk-a1b2c3" and "a1b2c3" all find the same booking.
    final cleaned = text.replaceFirst('#', '');

    return appointment.patientName.toLowerCase().contains(text) ||
        appointment.patientEmail.toLowerCase().contains(text) ||
        appointment.patientMobileNumber.toLowerCase().contains(text) ||
        reference.contains(cleaned);
  }

  static bool matchesDate(
    AppointmentModel appointment,
    RequestDateFilter filter, {
    DateTime? now,
  }) {
    final today = _dayStart(now ?? DateTime.now());
    final day = _dayStart(appointment.appointmentDate);

    switch (filter) {
      case RequestDateFilter.upcoming:
        return !day.isBefore(today);
      case RequestDateFilter.today:
        return day == today;
      case RequestDateFilter.past:
        return day.isBefore(today);
      case RequestDateFilter.all:
        return true;
    }
  }

  // Applies the search and the date filter. The status tab is applied
  // separately so the tabs can show how many requests each one holds.
  static List<AppointmentModel> searchAndDate(
    List<AppointmentModel> appointments, {
    String query = '',
    RequestDateFilter dateFilter = RequestDateFilter.upcoming,
    DateTime? now,
  }) {
    return appointments
        .where(
          (appointment) =>
              matchesQuery(appointment, query) &&
              matchesDate(appointment, dateFilter, now: now),
        )
        .toList();
  }

  static List<AppointmentModel> byStatus(
    List<AppointmentModel> appointments,
    RequestStatusFilter filter,
  ) {
    final status = filter.status;

    if (status == null) return appointments;

    return appointments
        .where((appointment) => appointment.status == status)
        .toList();
  }

  static int count(
    List<AppointmentModel> appointments,
    AppointmentStatus status,
  ) {
    return appointments
        .where((appointment) => appointment.status == status)
        .length;
  }

  // Soonest first for upcoming views, most recent first for history.
  static List<AppointmentModel> sorted(
    List<AppointmentModel> appointments, {
    required bool soonestFirst,
  }) {
    final result = [...appointments];

    int compare(AppointmentModel a, AppointmentModel b) {
      final byDate = _dayStart(
        a.appointmentDate,
      ).compareTo(_dayStart(b.appointmentDate));

      if (byDate != 0) return byDate;

      final timeA = AppointmentFormatters.timeToMinutes(a.appointmentTime) ?? 0;
      final timeB = AppointmentFormatters.timeToMinutes(b.appointmentTime) ?? 0;

      return timeA.compareTo(timeB);
    }

    result.sort((a, b) => soonestFirst ? compare(a, b) : compare(b, a));

    return result;
  }

  // Number of pages for a list, never less than 1.
  static int pageCount(int itemCount, int pageSize) {
    if (itemCount <= 0) return 1;

    return (itemCount + pageSize - 1) ~/ pageSize;
  }
}
