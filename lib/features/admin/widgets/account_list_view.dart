import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router/route_names.dart';
import '../../../app/theme/admin_theme.dart';
import '../view_models/user_management_view_model.dart';
import 'admin_button.dart';
import 'admin_card.dart';
import 'admin_screen_intro.dart';
import 'user_card.dart';
import 'user_filter_tabs.dart';
import 'user_search_field.dart';

/// Account list copied from Figma "Admin · Patient accounts": intro, search
/// and filter card, directory label with a count, then the account cards.
/// Used for both Patients and Reception Staff.
class AccountListView extends StatefulWidget {
  final String role;
  final String eyebrow;
  final String title;
  final String subtitle;
  final String directoryTitle;
  final String searchHint;
  final String emptyMessage;

  /// Shown between the intro and the search card (the Staff screen puts
  /// "+ Invite staff member" here).
  final Widget? topAction;

  const AccountListView({
    super.key,
    required this.role,
    required this.eyebrow,
    required this.title,
    required this.subtitle,
    required this.directoryTitle,
    required this.searchHint,
    required this.emptyMessage,
    this.topAction,
  });

  @override
  State<AccountListView> createState() => _AccountListViewState();
}

class _AccountListViewState extends State<AccountListView> {
  final _searchController = TextEditingController();

  String _query = '';
  AccountStatusFilter _status = AccountStatusFilter.all;

  @override
  void initState() {
    super.initState();

    // Refresh every time the screen opens so statuses are current.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      context.read<UserManagementViewModel>().loadUsers(widget.role);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<UserManagementViewModel>();
    final role = widget.role;

    final all = viewModel.usersFor(role);
    final shown = UserManagementViewModel.filter(
      all,
      query: _query,
      status: _status,
    );

    final isFirstLoad = viewModel.isLoading(role) && !viewModel.hasLoaded(role);
    final error = viewModel.errorFor(role);

    return RefreshIndicator(
      color: AdminColors.accentText,
      backgroundColor: AdminColors.surface,
      onRefresh: () => viewModel.loadUsers(role),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),
        children: [
          AdminScreenIntro(
            eyebrow: widget.eyebrow,
            title: widget.title,
            subtitle: widget.subtitle,
          ),
          const SizedBox(height: 16),

          if (widget.topAction != null) ...[
            widget.topAction!,
            const SizedBox(height: 16),
          ],

          // "Search and filter accounts" card.
          AdminCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                UserSearchField(
                  controller: _searchController,
                  hint: widget.searchHint,
                  onChanged: (value) => setState(() => _query = value),
                ),
                const SizedBox(height: 10),
                UserFilterTabs(
                  selected: _status,
                  onChanged: (value) => setState(() => _status = value),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          if (error != null) ...[
            AdminCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    error,
                    style: AdminText.subtitle.copyWith(
                      color: AdminColors.error,
                    ),
                  ),
                  const SizedBox(height: 12),
                  AdminButton(
                    label: 'Try again',
                    variant: AdminButtonVariant.tonal,
                    onPressed: () => viewModel.loadUsers(role),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],

          // "Account list label": title and count.
          Text(widget.directoryTitle, style: AdminText.sectionTitle),
          const SizedBox(height: 4),
          Text(
            '${shown.length} ${shown.length == 1 ? 'account' : 'accounts'}',
            style: AdminText.caption,
          ),
          const SizedBox(height: 16),

          if (isFirstLoad)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(
                child: CircularProgressIndicator(
                  color: AdminColors.accentText,
                ),
              ),
            )
          else if (shown.isEmpty)
            AdminCard(
              child: Text(
                all.isEmpty
                    ? widget.emptyMessage
                    : 'No accounts match your search or filter.',
                style: AdminText.subtitle,
              ),
            )
          else
            for (var i = 0; i < shown.length; i++) ...[
              if (i > 0) const SizedBox(height: 10),
              UserCard(
                user: shown[i],
                onTap: () => context.go(
                  RouteNames.adminUserDetailsFor(
                    shown[i].uid,
                    role: shown[i].role,
                  ),
                ),
              ),
            ],
        ],
      ),
    );
  }
}
