import 'package:material_ui/material_ui.dart';

import '../../../app/theme/admin_theme.dart';
import '../../../data/models/user.dart';
import 'account_status_badge.dart';
import 'admin_card.dart';

/// Account card from Figma: name + status pill, email, "View account  →".
class UserCard extends StatelessWidget {
  final UserModel user;
  final VoidCallback? onTap;

  const UserCard({super.key, required this.user, this.onTap});

  @override
  Widget build(BuildContext context) {
    final name = user.fullName.isEmpty ? 'Unnamed account' : user.fullName;

    return AdminCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AdminText.cardTitle,
                ),
              ),
              const SizedBox(width: 8),
              AccountStatusBadge(status: user.accountStatus),
            ],
          ),
          const SizedBox(height: 5),
          Text(
            user.email,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AdminText.caption,
          ),
          const SizedBox(height: 5),
          const Text('View account  →', style: AdminText.link),
        ],
      ),
    );
  }
}
