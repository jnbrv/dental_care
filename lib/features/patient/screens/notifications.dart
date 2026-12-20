import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../app/theme/app_colors.dart';
import '../../../data/models/appointment.dart';
import '../../../data/repositories/appointment_repository.dart';
import '../../authentication/view_models/auth.dart';
import '../widgets/patient_header.dart';

enum PatientNotificationType { appointment, reminder, success, information }

class _PatientNotification {
  // Stable key such as "<appointmentId>:confirmed", used to remember which
  // notifications were opened.
  final String id;
  final DateTime sortTime;
  final String title;
  final String message;
  final String time;
  final PatientNotificationType type;
  final bool isToday;
  bool isRead;

  _PatientNotification({
    required this.id,
    required this.sortTime,
    required this.title,
    required this.message,
    required this.time,
    required this.type,
    required this.isToday,
    this.isRead = false,
  });
}

class PatientNotificationsScreen extends StatefulWidget {
  final ValueChanged<int>? onNavigate;

  const PatientNotificationsScreen({super.key, this.onNavigate});

  @override
  State<PatientNotificationsScreen> createState() =>
      _PatientNotificationsScreenState();
}

class _PatientNotificationsScreenState
    extends State<PatientNotificationsScreen> {
  final AppointmentRepository _appointmentRepository = AppointmentRepository();

  Stream<List<AppointmentModel>>? _appointments;

  // Notifications are built from the patient's appointments, so they update
  // by themselves when Reception Staff confirm, complete, or cancel a booking.
  List<_PatientNotification> _notifications = [];

  // Ids of notifications the patient has opened (kept while the app runs).
  final Set<String> _readIds = {};

  bool _isLoading = true;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();

    final patientId = context.read<AuthViewModel>().currentUser?.uid;

    if (patientId != null) {
      _appointments = _appointmentRepository.getPatientAppointments(patientId);
    } else {
      _isLoading = false;
    }
  }

  // ------------------------------------------------------------
  // BUILD NOTIFICATIONS FROM APPOINTMENTS
  // ------------------------------------------------------------

  List<_PatientNotification> _buildNotifications(
    List<AppointmentModel> appointments, {
    DateTime? now,
  }) {
    final current = now ?? DateTime.now();
    final today = DateTime(current.year, current.month, current.day);
    final result = <_PatientNotification>[];

    _PatientNotification create({
      required String id,
      required DateTime time,
      required String title,
      required String message,
      required PatientNotificationType type,
      String? timeLabel,
    }) {
      final day = DateTime(time.year, time.month, time.day);

      return _PatientNotification(
        id: id,
        sortTime: time,
        title: title,
        message: message,
        time: timeLabel ?? _relativeTime(time, current),
        type: type,
        isToday: day == today,
        isRead: _readIds.contains(id),
      );
    }

    for (final appointment in appointments) {
      final summary = _appointmentSummary(appointment);
      final changedAt =
          appointment.updatedAt ??
          appointment.createdAt ??
          appointment.appointmentDate;
      final note = (appointment.staffNote ?? '').trim();
      final noteText = note.isEmpty ? '' : '\n\nNote from the clinic: $note';

      // The request itself.
      result.add(
        create(
          id: '${appointment.id}:created',
          time: appointment.createdAt ?? changedAt,
          title: 'Appointment request received',
          message:
              'Your request for $summary has been submitted. '
              'We will notify you once it is reviewed.',
          type: PatientNotificationType.appointment,
        ),
      );

      // What Reception Staff did with it.
      switch (appointment.status) {
        case AppointmentStatus.pending:
          break;

        case AppointmentStatus.confirmed:
          result.add(
            create(
              id: '${appointment.id}:confirmed',
              time: changedAt,
              title: 'Appointment confirmed',
              message:
                  'Good news! Your appointment for $summary is confirmed. '
                  'Please arrive a few minutes early.$noteText',
              type: PatientNotificationType.success,
            ),
          );

          // Reminder for confirmed visits happening today or tomorrow.
          final visitDay = DateTime(
            appointment.appointmentDate.year,
            appointment.appointmentDate.month,
            appointment.appointmentDate.day,
          );
          final daysAway = visitDay.difference(today).inDays;

          if (daysAway == 0 || daysAway == 1) {
            result.add(
              create(
                id: '${appointment.id}:reminder',
                time: daysAway == 0 ? current : today,
                title: 'Appointment reminder',
                message:
                    'You have an upcoming dental appointment for $summary. '
                    'Please remember to arrive on time.',
                type: PatientNotificationType.reminder,
                timeLabel: daysAway == 0
                    ? 'Today · ${appointment.appointmentTime}'
                    : 'Tomorrow · ${appointment.appointmentTime}',
              ),
            );
          }
          break;

        case AppointmentStatus.completed:
          result.add(
            create(
              id: '${appointment.id}:completed',
              time: changedAt,
              title: 'Visit completed',
              message:
                  'Your visit for $summary is complete. '
                  'Thank you for choosing DentalCare!$noteText',
              type: PatientNotificationType.success,
            ),
          );
          break;

        case AppointmentStatus.cancelled:
          result.add(
            create(
              id: '${appointment.id}:cancelled',
              time: changedAt,
              title: 'Appointment canceled',
              message:
                  'Your appointment for $summary was canceled. '
                  'You can book a new schedule anytime.$noteText',
              type: PatientNotificationType.appointment,
            ),
          );
          break;
      }
    }

    // Newest first, and keep the list a reasonable length.
    result.sort((a, b) => b.sortTime.compareTo(a.sortTime));

    return result.take(40).toList();
  }

  String _appointmentSummary(AppointmentModel appointment) {
    final services = appointment.serviceNames.isEmpty
        ? 'your visit'
        : appointment.serviceNames.join(', ');
    final date = DateFormat('MMM d, y').format(appointment.appointmentDate);

    return '$services on $date at ${appointment.appointmentTime}';
  }

  String _relativeTime(DateTime time, DateTime now) {
    final difference = now.difference(time);

    if (difference.inMinutes < 1) return 'Just now';
    if (difference.inMinutes < 60) return '${difference.inMinutes} min ago';
    if (difference.inHours < 24 && time.day == now.day) {
      final hours = difference.inHours;
      return '$hours ${hours == 1 ? 'hour' : 'hours'} ago';
    }

    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(time.year, time.month, time.day);
    final daysAgo = today.difference(day).inDays;

    if (daysAgo == 1) return 'Yesterday';
    if (daysAgo < 7) return '$daysAgo days ago';

    return DateFormat('MMM d, y').format(time);
  }

  int get _unreadCount =>
      _notifications.where((notification) => !notification.isRead).length;

  void _markAllAsRead() {
    setState(() {
      for (final notification in _notifications) {
        notification.isRead = true;
        _readIds.add(notification.id);
      }
    });
  }

  void _markAsRead(_PatientNotification notification) {
    if (!notification.isRead) {
      setState(() {
        notification.isRead = true;
        _readIds.add(notification.id);
      });
    }
  }

  IconData _notificationIcon(PatientNotificationType type) {
    switch (type) {
      case PatientNotificationType.appointment:
        return Icons.calendar_month_outlined;
      case PatientNotificationType.reminder:
        return Icons.notifications_active_outlined;
      case PatientNotificationType.success:
        return Icons.check_circle_outline;
      case PatientNotificationType.information:
        return Icons.campaign_outlined;
    }
  }

  Color _notificationIconColor(PatientNotificationType type) {
    switch (type) {
      case PatientNotificationType.appointment:
        return AppColors.primary;
      case PatientNotificationType.reminder:
        return const Color(0xFF956318);
      case PatientNotificationType.success:
        return AppColors.green;
      case PatientNotificationType.information:
        return AppColors.deepCyan;
    }
  }

  Color _notificationIconBackground(PatientNotificationType type) {
    switch (type) {
      case PatientNotificationType.appointment:
        return AppColors.paleCyan;
      case PatientNotificationType.reminder:
        return const Color(0xFFFFF5DE);
      case PatientNotificationType.success:
        return AppColors.paleMint;
      case PatientNotificationType.information:
        return AppColors.headerBackground;
    }
  }

  String _notificationTypeLabel(PatientNotificationType type) {
    switch (type) {
      case PatientNotificationType.appointment:
        return 'APPOINTMENT UPDATE';
      case PatientNotificationType.reminder:
        return 'REMINDER';
      case PatientNotificationType.success:
        return 'SUCCESS';
      case PatientNotificationType.information:
        return 'INFORMATION';
    }
  }

  // OPEN NOTIFICATION DETAILS MODAL
  void _showNotificationDetails(_PatientNotification notification) {
    _markAsRead(notification);

    showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (_) {
        return Dialog(
          backgroundColor: AppColors.surface,
          elevation: 0,
          insetPadding: const EdgeInsets.symmetric(horizontal: 24),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ICON AND TYPE
                Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: _notificationIconBackground(notification.type),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(
                        _notificationIcon(notification.type),
                        color: _notificationIconColor(notification.type),
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _notificationTypeLabel(notification.type),
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 22),

                // NOTIFICATION TITLE
                Text(
                  notification.title,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),

                const SizedBox(height: 8),

                // NOTIFICATION TIME
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 13,
                    vertical: 11,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.paleCyan,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.access_time_rounded,
                        size: 16,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        notification.time,
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // FULL NOTIFICATION MESSAGE
                Text(
                  notification.message,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 13,
                    height: 1.6,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final stream = _appointments;

    if (stream == null) {
      _notifications = [];
      return _buildContent();
    }

    return StreamBuilder<List<AppointmentModel>>(
      stream: stream,
      builder: (context, snapshot) {
        _hasError = snapshot.hasError;
        _isLoading =
            !snapshot.hasData &&
            !snapshot.hasError &&
            snapshot.connectionState == ConnectionState.waiting;
        _notifications = snapshot.hasData
            ? _buildNotifications(snapshot.data!)
            : [];

        return _buildContent();
      },
    );
  }

  Widget _buildContent() {
    final todayNotifications = _notifications
        .where((notification) => notification.isToday)
        .toList();

    final earlierNotifications = _notifications
        .where((notification) => !notification.isToday)
        .toList();

    return ListView(
      padding: EdgeInsets.zero,
      children: [
        const PatientHeader(),
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 22, 18, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const Expanded(
                    child: Text(
                      'Notifications',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  if (_unreadCount > 0)
                    TextButton(
                      onPressed: _markAllAsRead,
                      child: const Text(
                        'Mark all as read',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                ],
              ),

              const SizedBox(height: 6),

              Text(
                _unreadCount == 0
                    ? 'You are all caught up.'
                    : 'You have $_unreadCount unread '
                          '${_unreadCount == 1 ? 'notification' : 'notifications'}.',
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 13,
                  color: AppColors.textSecondary,
                ),
              ),

              const SizedBox(height: 22),

              if (_isLoading)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 40),
                  child: Center(
                    child: CircularProgressIndicator(color: AppColors.primary),
                  ),
                )
              else if (_hasError)
                _buildEmptyState(
                  title: 'Could not load notifications',
                  message: 'Please check your connection and try again later.',
                )
              else if (_notifications.isEmpty)
                _buildEmptyState()
              else ...[
                if (todayNotifications.isNotEmpty) ...[
                  _buildSectionTitle('TODAY'),
                  const SizedBox(height: 10),
                  ...todayNotifications.map(_buildNotificationCard),
                  const SizedBox(height: 22),
                ],

                if (earlierNotifications.isNotEmpty) ...[
                  _buildSectionTitle('EARLIER'),
                  const SizedBox(height: 10),
                  ...earlierNotifications.map(_buildNotificationCard),
                ],
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontFamily: 'Inter',
        fontSize: 11,
        fontWeight: FontWeight.w700,
        letterSpacing: 1,
        color: AppColors.textSecondary,
      ),
    );
  }

  Widget _buildNotificationCard(_PatientNotification notification) {
    final unread = !notification.isRead;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: unread ? AppColors.paleCyan : AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () => _showNotificationDetails(notification),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: unread ? const Color(0xFFC2E2EB) : AppColors.border,
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: _notificationIconBackground(notification.type),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    _notificationIcon(notification.type),
                    color: _notificationIconColor(notification.type),
                    size: 21,
                  ),
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              notification.title,
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 13,
                                fontWeight: unread
                                    ? FontWeight.w700
                                    : FontWeight.w600,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                          if (unread) ...[
                            const SizedBox(width: 8),
                            Container(
                              width: 8,
                              height: 8,
                              margin: const EdgeInsets.only(top: 4),
                              decoration: const BoxDecoration(
                                color: AppColors.primary,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ],
                        ],
                      ),

                      const SizedBox(height: 4),

                      Text(
                        notification.time,
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: AppColors.primary,
                        ),
                      ),

                      const SizedBox(height: 6),

                      Text(
                        notification.message,
                        style: const TextStyle(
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
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState({
    String title = 'No notifications yet',
    String message =
        'You will see appointment updates and '
        'important announcements here.',
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 42),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.notifications_none_rounded,
            color: AppColors.primary,
            size: 48,
          ),
          const SizedBox(height: 14),
          Text(
            title,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 12,
              height: 1.45,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
