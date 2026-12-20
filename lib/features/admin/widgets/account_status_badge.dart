import 'package:material_ui/material_ui.dart';

import '../../../app/theme/admin_theme.dart';
import '../../../data/models/user.dart';

/// Status pill from Figma. "Active" is filled; a deactivated account is
/// shown as an outlined "Disabled" pill.
class AccountStatusBadge extends StatelessWidget {
  final String status;

  const AccountStatusBadge({super.key, required this.status});

  bool get _isActive => status != AccountStatus.deactivated;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: _isActive ? AdminColors.chipActiveBackground : null,
        borderRadius: AdminTheme.chipRadius,
        border: _isActive
            ? null
            : Border.all(color: AdminColors.border, width: 1),
      ),
      child: Text(
        _isActive ? 'Active' : 'Disabled',
        maxLines: 1,
        style: AdminText.chip.copyWith(
          color: _isActive ? AdminColors.chipActiveText : AdminColors.body,
        ),
      ),
    );
  }
}
