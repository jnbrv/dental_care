import 'package:intl/intl.dart';

import '../../../data/models/appointment.dart';

/// Text shown for an appointment on the Reception screens, in the formats
/// used by the Figma designs.
class AppointmentFormatters {
  AppointmentFormatters._();

  // Appointments are stored with a random Firestore document ID, so the
  // short reference is built from the last 6 characters of that ID.
  // Example: "BK-A1B2C3".
  static String bookingReference(AppointmentModel appointment) {
    final id = appointment.id.toUpperCase();
    final tail = id.length > 6 ? id.substring(id.length - 6) : id;

    return 'BK-$tail';
  }

  // "#BK-A1B2C3"
  static String displayReference(AppointmentModel appointment) =>
      '#${bookingReference(appointment)}';

  // "Cleaning & polishing, Tooth restoration"
  static String serviceSummary(AppointmentModel appointment) {
    if (appointment.serviceNames.isEmpty) return 'No service selected';

    return appointment.serviceNames.join(', ');
  }

  // "Jun 18, 2026  ·  10:30 AM"
  static String shortSchedule(AppointmentModel appointment) {
    final date = DateFormat('MMM d, y').format(appointment.appointmentDate);

    return '$date  ·  ${appointment.appointmentTime}';
  }

  // "Thursday, June 18, 2026"
  static String longDate(AppointmentModel appointment) =>
      DateFormat('EEEE, MMMM d, y').format(appointment.appointmentDate);

  // "Jun 18, 2026"
  static String shortDate(DateTime date) => DateFormat('MMM d, y').format(date);

  static String statusLabel(AppointmentStatus status) {
    switch (status) {
      case AppointmentStatus.pending:
        return 'Pending';
      case AppointmentStatus.confirmed:
        return 'Confirmed';
      case AppointmentStatus.completed:
        return 'Completed';
      case AppointmentStatus.cancelled:
        // Spelling used in the Figma design.
        return 'Canceled';
    }
  }

  // Minutes after midnight for "08:00 AM", or null when it cannot be read.
  static int? timeToMinutes(String time) {
    final match = RegExp(
      r'^\s*(\d{1,2}):(\d{2})\s*([AaPp][Mm])\s*$',
    ).firstMatch(time);

    if (match == null) return null;

    var hour = int.parse(match.group(1)!);
    final minute = int.parse(match.group(2)!);
    final isPm = match.group(3)!.toUpperCase() == 'PM';

    if (hour < 1 || hour > 12 || minute > 59) return null;

    if (hour == 12) hour = 0;
    if (isPm) hour += 12;

    return hour * 60 + minute;
  }

  static String _minutesToTime(int minutes) {
    final normalized = minutes % (24 * 60);
    final hour24 = normalized ~/ 60;
    final minute = normalized % 60;
    final period = hour24 >= 12 ? 'PM' : 'AM';

    var hour12 = hour24 % 12;
    if (hour12 == 0) hour12 = 12;

    return '${hour12.toString().padLeft(2, '0')}:'
        '${minute.toString().padLeft(2, '0')} $period';
  }

  // Reads a service duration such as "45 min", "1 hour", "1 hour 30 min" or
  // "30-45 minutes" (a range counts as its upper end). Returns null when no
  // number can be found.
  static int? parseDurationMinutes(String text) {
    final lower = text.toLowerCase();

    final hours = RegExp(r'(\d+(?:\.\d+)?)\s*(?:hours?|hrs?|h)\b');
    final minutes = RegExp(r'(\d+(?:\.\d+)?)\s*(?:minutes?|mins?|m)\b');

    var total = 0.0;
    var found = false;

    for (final match in hours.allMatches(lower)) {
      total += double.parse(match.group(1)!) * 60;
      found = true;
    }

    for (final match in minutes.allMatches(lower)) {
      total += double.parse(match.group(1)!);
      found = true;
    }

    if (found) return total.round();

    final numbers = RegExp(r'\d+(?:\.\d+)?')
        .allMatches(lower)
        .map((match) => double.parse(match.group(0)!))
        .toList();

    if (numbers.isEmpty) return null;

    // A bare number is read as minutes; a range uses its upper end.
    numbers.sort();

    return numbers.last.round();
  }

  // Total length of all selected services, or null if any is unreadable.
  static int? totalMinutes(AppointmentModel appointment) {
    if (appointment.serviceDurations.isEmpty) return null;

    var total = 0;

    for (final duration in appointment.serviceDurations) {
      final minutes = parseDurationMinutes(duration);

      if (minutes == null) return null;

      total += minutes;
    }

    return total;
  }

  // "10:30 AM – 11:15 AM  ·  45 min". Falls back to the start time alone when
  // the service durations cannot be read.
  static String timeRange(AppointmentModel appointment) {
    final start = timeToMinutes(appointment.appointmentTime);
    final total = totalMinutes(appointment);

    if (start == null || total == null || total <= 0) {
      return appointment.appointmentTime;
    }

    final end = _minutesToTime(start + total);

    return '${appointment.appointmentTime} – $end  ·  ${formatMinutes(total)}';
  }

  // 45 -> "45 min", 90 -> "1 hr 30 min", 120 -> "2 hr"
  static String formatMinutes(int minutes) {
    if (minutes < 60) return '$minutes min';

    final hours = minutes ~/ 60;
    final rest = minutes % 60;

    return rest == 0 ? '$hours hr' : '$hours hr $rest min';
  }
}
