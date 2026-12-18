import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../widgets/patient_header.dart';

enum PatientNotificationType { appointment, reminder, success, information }

class _PatientNotification {
  final String title;
  final String message;
  final String time;
  final PatientNotificationType type;
  final bool isToday;
  bool isRead;

  _PatientNotification({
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
  final List<_PatientNotification> _notifications = [
    _PatientNotification(
      title: 'Appointment request received',
      message:
          'Your appointment request has been submitted successfully. '
          'We will notify you once it is reviewed.',
      time: '10 min ago',
      type: PatientNotificationType.appointment,
      isToday: true,
    ),
    _PatientNotification(
      title: 'Appointment reminder',
      message:
          'You have an upcoming dental appointment. '
          'Please remember to arrive on time.',
      time: '2 hours ago',
      type: PatientNotificationType.reminder,
      isToday: true,
    ),
    _PatientNotification(
      title: 'Profile updated',
      message: 'Your personal information has been updated successfully.',
      time: 'Yesterday',
      type: PatientNotificationType.success,
      isToday: false,
      isRead: true,
    ),
    _PatientNotification(
      title: 'Welcome to DentalCare!',
      message:
          'Thank you for choosing DentalCare. '
          'We are happy to help you take care of your smile.',
      time: '2 days ago',
      type: PatientNotificationType.information,
      isToday: false,
      isRead: true,
    ),
  ];

  int get _unreadCount =>
      _notifications.where((notification) => !notification.isRead).length;

  void _markAllAsRead() {
    setState(() {
      for (final notification in _notifications) {
        notification.isRead = true;
      }
    });
  }

  void _markAsRead(_PatientNotification notification) {
    if (!notification.isRead) {
      setState(() {
        notification.isRead = true;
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
    final todayNotifications = _notifications
        .where((notification) => notification.isToday)
        .toList();

    final earlierNotifications = _notifications
        .where((notification) => !notification.isToday)
        .toList();

    return ListView(
      padding: EdgeInsets.zero,
      children: [
        PatientHeader(onProfilePressed: () => widget.onNavigate?.call(4)),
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

              if (_notifications.isEmpty)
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

  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 42),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: const Column(
        children: [
          Icon(
            Icons.notifications_none_rounded,
            color: AppColors.primary,
            size: 48,
          ),
          SizedBox(height: 14),
          Text(
            'No notifications yet',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          SizedBox(height: 6),
          Text(
            'You will see appointment updates and '
            'important announcements here.',
            textAlign: TextAlign.center,
            style: TextStyle(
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
