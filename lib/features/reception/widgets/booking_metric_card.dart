import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';

/// One number card from the Figma "Booking metrics" block: 16px padding,
/// 14px radius, 28px bold number over a 12px label.
class BookingMetricCard extends StatelessWidget {
  final int value;
  final String label;
  final Color color;

  const BookingMetricCard({
    super.key,
    required this.value,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            // Two digits, like the design ("03", "08", "12").
            value.toString().padLeft(2, '0'),
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 28,
              height: 1.45,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            label,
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
