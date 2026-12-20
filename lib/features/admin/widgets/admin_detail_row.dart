import 'package:material_ui/material_ui.dart';

import '../../../app/theme/admin_theme.dart';

/// Label above value, as in the Figma "Account information" card
/// (12px medium label, 14px semibold value, 4px gap).
class AdminDetailRow extends StatelessWidget {
  final String label;
  final String value;

  const AdminDetailRow({super.key, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AdminText.caption.copyWith(fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 4),
        SelectableText(
          value,
          style: const TextStyle(
            fontFamily: 'Inter',
            fontSize: 14,
            fontWeight: FontWeight.w600,
            height: 1.38,
            color: AdminColors.heading,
          ),
        ),
      ],
    );
  }
}
