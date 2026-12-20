import 'package:material_ui/material_ui.dart';

import 'package:go_router/go_router.dart';

import '../../../app/router/route_names.dart';
import '../../../data/models/user.dart';
import '../widgets/account_list_view.dart';
import '../widgets/admin_button.dart';

/// Staff accounts (Figma "Admin · Staff accounts").
class StaffManagementScreen extends StatelessWidget {
  const StaffManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AccountListView(
      role: UserRoles.receptionStaff,
      eyebrow: 'Account management',
      title: 'Staff accounts',
      subtitle: 'Invite clinic staff and manage workspace access.',
      directoryTitle: 'Staff directory',
      searchHint: 'Search name, email or mobile number',
      emptyMessage: 'No reception staff accounts have been created yet.',
      topAction: AdminButton(
        label: '+ Invite staff member',
        onPressed: () => context.go(RouteNames.adminStaffCreate),
      ),
    );
  }
}
