import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router/route_names.dart';
import '../../../app/theme/admin_theme.dart';
import '../../authentication/view_models/auth.dart';
import '../view_models/admin_view_model.dart';
import '../widgets/admin_button.dart';
import '../widgets/admin_card.dart';
import '../widgets/admin_screen_intro.dart';
import '../widgets/user_card.dart';
import '../widgets/user_statistics_card.dart';

/// Admin dashboard: user statistics, quick navigation and the newest
/// accounts. Figma has no dashboard frame, so it is built from the same
/// cards, buttons, type and spacing as the designed Admin screens.
class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  String _welcomeTitle(String firstName) {
    final name = firstName.trim();

    return name.isEmpty ? 'Welcome back' : 'Welcome, $name';
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<AdminViewModel>();
    final firstName = context.select<AuthViewModel, String>(
      (auth) => auth.currentUser?.firstName ?? '',
    );

    final stats = viewModel.stats;

    return RefreshIndicator(
      color: AdminColors.accentText,
      backgroundColor: AdminColors.surface,
      onRefresh: viewModel.loadDashboard,
      child: ListView(
        // Always scrollable so pull-to-refresh works on short screens.
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),
        children: [
          AdminScreenIntro(
            eyebrow: 'Dashboard',
            title: _welcomeTitle(firstName),
            subtitle: 'Monitor registered accounts and manage clinic access.',
          ),
          const SizedBox(height: 16),

          if (viewModel.errorMessage != null) ...[
            _ErrorCard(
              message: viewModel.errorMessage!,
              onRetry: viewModel.loadDashboard,
            ),
            const SizedBox(height: 16),
          ],

          // User statistics
          const _SectionHeading(
            title: 'User statistics',
            caption: 'Patient and Reception Staff accounts',
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: UserStatisticsCard(
                  label: 'Registered patients',
                  value: stats?.patients,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: UserStatisticsCard(
                  label: 'Reception staff',
                  value: stats?.receptionStaff,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: UserStatisticsCard(
                  label: 'Active accounts',
                  value: stats?.active,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: UserStatisticsCard(
                  label: 'Deactivated accounts',
                  value: stats?.deactivated,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Account activity overview
          AdminCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Account activity', style: AdminText.sectionTitle),
                const SizedBox(height: 14),
                _ActivityRow(
                  label: 'New registrations in the last 7 days',
                  value: stats?.newThisWeek,
                ),
                const SizedBox(height: 14),
                _ActivityRow(
                  label: 'Total managed accounts',
                  value: stats?.totalAccounts,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Quick navigation
          AdminButton(
            label: 'Manage patient accounts',
            onPressed: () => context.go(RouteNames.adminPatients),
          ),
          const SizedBox(height: 10),
          AdminButton(
            label: 'Manage staff accounts',
            variant: AdminButtonVariant.outlined,
            onPressed: () => context.go(RouteNames.adminStaff),
          ),
          const SizedBox(height: 16),

          // Recently registered users
          const _SectionHeading(
            title: 'Recently registered',
            caption: 'Newest patient and staff accounts',
          ),
          const SizedBox(height: 10),
          _RecentUsers(viewModel: viewModel),
        ],
      ),
    );
  }
}

class _SectionHeading extends StatelessWidget {
  final String title;
  final String caption;

  const _SectionHeading({required this.title, required this.caption});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: AdminText.sectionTitle),
        const SizedBox(height: 4),
        Text(caption, style: AdminText.caption),
      ],
    );
  }
}

// Label above value, like the rows in the Figma "Account information" card.
class _ActivityRow extends StatelessWidget {
  final String label;
  final int? value;

  const _ActivityRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AdminText.caption.copyWith(fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 4),
        Text(
          value?.toString() ?? '–',
          style: const TextStyle(
            fontFamily: 'Inter',
            fontSize: 14,
            fontWeight: FontWeight.w600,
            height: 1.38,
            color: AdminColors.heading,
          ),
        ),
      ],
    );
  }
}

class _RecentUsers extends StatelessWidget {
  final AdminViewModel viewModel;

  const _RecentUsers({required this.viewModel});

  @override
  Widget build(BuildContext context) {
    final users = viewModel.recentUsers;

    // Loading state (first load only).
    if (viewModel.isLoading && users.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 24),
        child: Center(
          child: CircularProgressIndicator(color: AdminColors.accentText),
        ),
      );
    }

    // Empty state.
    if (users.isEmpty) {
      return const AdminCard(
        child: Text(
          'No recent registrations yet.',
          style: AdminText.subtitle,
        ),
      );
    }

    return Column(
      children: [
        for (var i = 0; i < users.length; i++) ...[
          if (i > 0) const SizedBox(height: 10),
          UserCard(
            user: users[i],
            onTap: () => context.go(
              RouteNames.adminUserDetailsFor(
                users[i].uid,
                role: users[i].role,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _ErrorCard extends StatelessWidget {
  final String message;
  final Future<void> Function() onRetry;

  const _ErrorCard({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return AdminCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            message,
            style: AdminText.subtitle.copyWith(color: AdminColors.error),
          ),
          const SizedBox(height: 12),
          AdminButton(
            label: 'Try again',
            variant: AdminButtonVariant.tonal,
            onPressed: onRetry,
          ),
        ],
      ),
    );
  }
}
