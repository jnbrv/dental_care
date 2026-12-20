import 'package:material_ui/material_ui.dart';

import 'admin_text_field.dart';

/// "Search accounts" field from the Figma search card. Searches by full name,
/// email address and mobile number (the filtering is in
/// UserManagementViewModel.filter).
class UserSearchField extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final String hint;

  const UserSearchField({
    super.key,
    required this.controller,
    required this.onChanged,
    this.hint = 'Search name, email or mobile number',
  });

  @override
  Widget build(BuildContext context) {
    return AdminTextField(
      label: 'Search accounts',
      hint: hint,
      controller: controller,
      onChanged: onChanged,
      textInputAction: TextInputAction.search,
    );
  }
}
