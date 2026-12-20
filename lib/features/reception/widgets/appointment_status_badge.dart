import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../../data/models/appointment.dart';
import '../utils/appointment_formatters.dart';

/// Status pill from Figma: 100px wide, 6px padding, 16px radius, centered
/// 12px semibold label.
class AppointmentStatusBadge extends StatelessWidget {
  final AppointmentStatus status;

  const AppointmentStatusBadge({super.key, required this.status});

  Color get _background {
    switch (status) {
      case AppointmentStatus.pending:
        return AppColors.pendingBackground;
      case AppointmentStatus.confirmed:
        return AppColors.paleCyan;
      case AppointmentStatus.completed:
        return AppColors.paleMint;
      case AppointmentStatus.cancelled:
        return AppColors.destructiveBackground;
    }
  }

  Color get _foreground {
    switch (status) {
      case AppointmentStatus.pending:
        return AppColors.pendingText;
      case AppointmentStatus.confirmed:
        return AppColors.green;
      case AppointmentStatus.completed:
        return AppColors.deepCyan;
      case AppointmentStatus.cancelled:
        return AppColors.error;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 100,
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: _background,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        AppointmentFormatters.statusLabel(status),
        textAlign: TextAlign.center,
        maxLines: 1,
        style: TextStyle(
          fontFamily: 'Inter',
          fontSize: 12,
          height: 1.45,
          fontWeight: FontWeight.w600,
          color: _foreground,
        ),
      ),
    );
  }
}
