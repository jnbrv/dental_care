import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import 'reception_button.dart';

/// Menu opened by the header's menu button: who is signed in, the three
/// Reception sections and Sign out.
class ReceptionDrawer extends StatelessWidget {
  final String staffName;
  final String staffEmail;
  final int selectedIndex;
  final ValueChanged<int> onNavigate;
  final VoidCallback onSignOut;

  const ReceptionDrawer({
    super.key,
    required this.staffName,
    required this.staffEmail,
    required this.selectedIndex,
    required this.onNavigate,
    required this.onSignOut,
  });

  static const List<_DrawerItem> _items = [
    _DrawerItem(Icons.dashboard_outlined, 'Overview'),
    _DrawerItem(Icons.event_note_outlined, 'Appointment requests'),
    _DrawerItem(Icons.people_outline, 'Patients'),
  ];

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: AppColors.surface,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'STAFF WORKSPACE',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                staffName.isEmpty ? 'Reception team' : staffName,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 20,
                  height: 1.3,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                staffEmail,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 24),
              const Divider(),
              const SizedBox(height: 12),
              for (var i = 0; i < _items.length; i++)
                _DrawerTile(
                  item: _items[i],
                  isSelected: i == selectedIndex,
                  onTap: () => onNavigate(i),
                ),
              const Spacer(),
              ReceptionButton(
                label: 'Sign out',
                variant: ReceptionButtonVariant.outlined,
                onPressed: onSignOut,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DrawerItem {
  final IconData icon;
  final String label;

  const _DrawerItem(this.icon, this.label);
}

class _DrawerTile extends StatelessWidget {
  final _DrawerItem item;
  final bool isSelected;
  final VoidCallback onTap;

  const _DrawerTile({
    required this.item,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Material(
        color: isSelected
            ? AppColors.drawerIconHighlighted
            : AppColors.transparent,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
            child: Row(
              children: [
                Icon(
                  item.icon,
                  size: 20,
                  color: isSelected
                      ? AppColors.deepCyan
                      : AppColors.textSecondary,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    item.label,
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: isSelected
                          ? AppColors.deepCyan
                          : AppColors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
