import 'package:material_ui/material_ui.dart';

import '../../../app/theme/admin_theme.dart';
import 'admin_card.dart';

/// Summary number card for the dashboard. Not in the Figma file, so it is
/// built from the same card, type and spacing rules as the designed screens.
class UserStatisticsCard extends StatelessWidget {
  final String label;
  final int? value;

  const UserStatisticsCard({super.key, required this.label, this.value});

  @override
  Widget build(BuildContext context) {
    return AdminCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AdminText.caption.copyWith(fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 6),
          Text(value?.toString() ?? '–', style: AdminText.title),
        ],
      ),
    );
  }
}
