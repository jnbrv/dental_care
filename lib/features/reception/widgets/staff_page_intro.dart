import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';

/// "STAFF WORKSPACE / Appointment requests / ..." block at the top of each
/// Reception screen (Figma "Staff page introduction").
class StaffPageIntro extends StatelessWidget {
  final String eyebrow;
  final String title;
  final String subtitle;

  /// Small line under the subtitle, e.g. the signed-in staff member's name.
  final String? caption;

  const StaffPageIntro({
    super.key,
    required this.eyebrow,
    required this.title,
    required this.subtitle,
    this.caption,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          eyebrow.toUpperCase(),
          style: const TextStyle(
            fontFamily: 'Inter',
            fontSize: 11,
            height: 1.45,
            fontWeight: FontWeight.w600,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          title,
          style: const TextStyle(
            fontFamily: 'Inter',
            fontSize: 28,
            height: 1.45,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          subtitle,
          style: const TextStyle(
            fontFamily: 'Inter',
            fontSize: 14,
            height: 1.45,
            color: AppColors.textSecondary,
          ),
        ),
        if (caption != null && caption!.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(
            caption!,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 12,
              height: 1.45,
              fontWeight: FontWeight.w500,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ],
    );
  }
}
