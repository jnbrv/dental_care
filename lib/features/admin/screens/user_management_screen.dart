import 'package:material_ui/material_ui.dart';

import '../../../data/models/user.dart';
import '../widgets/account_list_view.dart';

/// Patient accounts (Figma "Admin · Patient accounts").
class UserManagementScreen extends StatelessWidget {
  const UserManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const AccountListView(
      role: UserRoles.patient,
      eyebrow: 'Account management',
      title: 'Patient accounts',
      subtitle: 'Find patient accounts and manage sign-in access.',
      directoryTitle: 'Patient directory',
      searchHint: 'Search name, email or mobile number',
      emptyMessage: 'No patient accounts have been registered yet.',
    );
  }
}
