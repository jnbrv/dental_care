import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router/route_names.dart';
import '../../../app/theme/admin_theme.dart';
import '../../../shared/widgets/app_alert.dart';
import '../../authentication/view_models/auth.dart';
import 'admin_button.dart';

/// Frame shared by every signed-in Admin screen, copied from Figma:
/// a header bar ("DENTAL CARE / Admin workspace" + Sign out), the screen
/// content, and a bottom bar with the account tabs.
///
/// Figma only designed the Patients and Staff tabs. A Dashboard tab was added
/// in front of them because the Admin needs a summary screen.
class AdminShell extends StatelessWidget {
  final String location;
  final Widget child;

  const AdminShell({super.key, required this.location, required this.child});

  static const List<_AdminTab> _tabs = [
    _AdminTab('Dashboard', RouteNames.adminDashboard),
    _AdminTab('Patients', RouteNames.adminPatients),
    _AdminTab('Staff', RouteNames.adminStaff),
  ];

  int get _selectedIndex {
    if (location == RouteNames.adminDashboard) return 0;
    if (location.startsWith(RouteNames.adminPatients)) return 1;
    if (location.startsWith(RouteNames.adminStaff)) return 2;
    return -1;
  }

  Future<void> _signOut(BuildContext context) async {
    final auth = context.read<AuthViewModel>();

    await auth.signOut();

    if (!context.mounted) return;

    final error = auth.errorMessage;

    if (error != null) {
      AppAlert.error(context, title: 'Sign-out failed', message: error);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: AdminTheme.darkTheme,
      child: Scaffold(
        backgroundColor: AdminColors.background,
        body: Column(
          children: [
            _AdminHeader(onSignOut: () => _signOut(context)),
            Expanded(child: child),
            _AdminBottomBar(tabs: _tabs, selectedIndex: _selectedIndex),
          ],
        ),
      ),
    );
  }
}

class _AdminTab {
  final String label;
  final String route;

  const _AdminTab(this.label, this.route);
}

// Figma "Admin navigation header": 18px padding, workspace label on the
// left, "Sign out" button on the right, 10px between them.
class _AdminHeader extends StatelessWidget {
  final VoidCallback onSignOut;

  const _AdminHeader({required this.onSignOut});

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AdminColors.header,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'DENTAL CARE',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        height: 1.38,
                        color: AdminColors.headerEyebrow,
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      'Admin workspace',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        height: 1.38,
                        color: AdminColors.white,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              AdminButton(
                label: 'Sign out',
                onPressed: onSignOut,
                variant: AdminButtonVariant.header,
                expand: false,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Figma "Admin account navigation": 12px padding, equal-width 46px tabs,
// 8px gap. Selected = filled, unselected = bordered.
class _AdminBottomBar extends StatelessWidget {
  final List<_AdminTab> tabs;
  final int selectedIndex;

  const _AdminBottomBar({required this.tabs, required this.selectedIndex});

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AdminColors.header,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              for (var i = 0; i < tabs.length; i++) ...[
                if (i > 0) const SizedBox(width: 8),
                Expanded(
                  child: _AdminTabButton(
                    label: tabs[i].label,
                    isSelected: i == selectedIndex,
                    onTap: () {
                      if (i != selectedIndex) context.go(tabs[i].route);
                    },
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _AdminTabButton extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _AdminTabButton({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isSelected ? AdminColors.accent : AdminColors.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: AdminTheme.controlRadius,
        side: isSelected
            ? BorderSide.none
            : const BorderSide(color: AdminColors.border, width: 1),
      ),
      child: InkWell(
        onTap: onTap,
        child: Container(
          height: 46,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          alignment: Alignment.center,
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AdminText.button.copyWith(
              color: isSelected ? AdminColors.white : AdminColors.accentText,
            ),
          ),
        ),
      ),
    );
  }
}
