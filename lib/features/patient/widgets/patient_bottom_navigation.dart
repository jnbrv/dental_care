import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';

class PatientBottomNavigation extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onItemSelected;

  const PatientBottomNavigation({
    super.key,
    required this.selectedIndex,
    required this.onItemSelected,
  });

  static const List<_NavigationItem> _items = [
    _NavigationItem(
      icon: Icons.medical_services_outlined,
      label: 'Services',
      destinationIndex: 0,
    ),
    _NavigationItem(
      icon: Icons.event_note_outlined,
      label: 'My Visits',
      destinationIndex: 2,
    ),
    _NavigationItem(
      icon: Icons.notifications_none_outlined,
      label: 'Notifications',
      destinationIndex: 3,
    ),
    _NavigationItem(
      icon: Icons.person_outline,
      label: 'Profile',
      destinationIndex: 4,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 76,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: AppColors.border, width: 1)),
      ),
      child: Row(
        children: List.generate(_items.length, (index) {
          final item = _items[index];
          final isSelected = selectedIndex == item.destinationIndex;

          return Expanded(
            child: Padding(
              padding: EdgeInsets.only(
                right: index == _items.length - 1 ? 0 : 6,
              ),
              child: Material(
                color: isSelected ? AppColors.primary : Colors.transparent,
                borderRadius: BorderRadius.circular(12),
                child: InkWell(
                  onTap: () => onItemSelected(item.destinationIndex),
                  borderRadius: BorderRadius.circular(12),
                  child: SizedBox(
                    height: 48,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          item.icon,
                          size: 19,
                          color: isSelected
                              ? Colors.white
                              : AppColors.textSecondary,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          item.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: isSelected
                                ? Colors.white
                                : AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

class _NavigationItem {
  final IconData icon;
  final String label;
  final int destinationIndex;

  const _NavigationItem({
    required this.icon,
    required this.label,
    required this.destinationIndex,
  });
}
