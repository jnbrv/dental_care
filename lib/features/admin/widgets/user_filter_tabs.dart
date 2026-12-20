import 'package:material_ui/material_ui.dart';

import '../../../app/theme/admin_theme.dart';
import '../view_models/user_management_view_model.dart';
import 'admin_button.dart';

/// The "All statuses  ↓" button from Figma. Tapping it opens a sheet to pick
/// All statuses, Active only or Disabled only.
class UserFilterTabs extends StatelessWidget {
  final AccountStatusFilter selected;
  final ValueChanged<AccountStatusFilter> onChanged;

  const UserFilterTabs({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  Future<void> _openSheet(BuildContext context) async {
    final choice = await showModalBottomSheet<AccountStatusFilter>(
      context: context,
      backgroundColor: AdminColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Filter by status', style: AdminText.sectionTitle),
                const SizedBox(height: 12),
                for (final option in AccountStatusFilter.values)
                  InkWell(
                    onTap: () => Navigator.of(sheetContext).pop(option),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              option.label,
                              style: AdminText.input.copyWith(
                                fontWeight: option == selected
                                    ? FontWeight.w700
                                    : FontWeight.w400,
                              ),
                            ),
                          ),
                          if (option == selected)
                            const Icon(
                              Icons.check,
                              size: 20,
                              color: AdminColors.accentText,
                            ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );

    if (choice != null) onChanged(choice);
  }

  @override
  Widget build(BuildContext context) {
    return AdminButton(
      label: '${selected.label}  ↓',
      variant: AdminButtonVariant.tonal,
      onPressed: () => _openSheet(context),
    );
  }
}
