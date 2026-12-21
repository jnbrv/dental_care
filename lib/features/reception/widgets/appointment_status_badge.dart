import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../../data/models/appointment.dart';
import '../utils/appointment_formatters.dart';

/// Compact status pill, the same look as the status pills on the patient's
/// My Visits screen.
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
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: _background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        AppointmentFormatters.statusLabel(status),
        textAlign: TextAlign.center,
        maxLines: 1,
        style: TextStyle(
          fontFamily: 'Inter',
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: _foreground,
        ),
      ),
    );
  }
}
