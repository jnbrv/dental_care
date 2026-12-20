import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router/route_names.dart';
import '../../../app/theme/admin_theme.dart';
import '../../../data/models/user.dart';
import '../../../shared/widgets/app_alert.dart';
import '../view_models/admin_view_model.dart';
import '../view_models/user_management_view_model.dart';
import '../widgets/account_status_badge.dart';
import '../widgets/account_status_dialog.dart';
import '../widgets/admin_button.dart';
import '../widgets/admin_card.dart';
import '../widgets/admin_detail_row.dart';
import '../widgets/admin_screen_intro.dart';

/// Account details, copied from Figma "Admin · Account details" (94:18).
/// Works for both Patient and Reception Staff accounts.
class UserDetailsScreen extends StatefulWidget {
  final String uid;

  /// True when the Admin came from the Staff list (used until the account
  /// has loaded, to choose the right back link).
  final bool fromStaff;

  const UserDetailsScreen({
    super.key,
    required this.uid,
    this.fromStaff = false,
  });

  @override
  State<UserDetailsScreen> createState() => _UserDetailsScreenState();
}

class _UserDetailsScreenState extends State<UserDetailsScreen> {
  UserModel? _user;
  bool _isLoading = true;
  bool _isBusy = false;
  bool _isResetting = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final user = await context.read<UserManagementViewModel>().fetchUser(
      widget.uid,
    );

    if (!mounted) return;

    setState(() {
      _user = user;
      _isLoading = false;
    });
  }

  bool get _isStaff => _user != null
      ? _user!.role == UserRoles.receptionStaff
      : widget.fromStaff;

  String get _listRoute =>
      _isStaff ? RouteNames.adminStaff : RouteNames.adminPatients;

  // Admin accounts are not managed from the app.
  bool get _canManage =>
      _user != null &&
      (_user!.role == UserRoles.patient ||
          _user!.role == UserRoles.receptionStaff);

  String _formatDate(DateTime? date) {
    if (date == null) return 'Not available';

    return DateFormat('MMM d, y · h:mm a').format(date.toLocal());
  }

  Future<void> _sendPasswordReset() async {
    final user = _user;
    if (user == null || _isBusy) return;

    setState(() {
      _isBusy = true;
      _isResetting = true;
    });

    final error = await context
        .read<UserManagementViewModel>()
        .sendPasswordReset(user.email);

    if (!mounted) return;

    setState(() {
      _isBusy = false;
      _isResetting = false;
    });

    if (error == null) {
      AppAlert.success(
        context,
        title: 'Email sent',
        message: 'A password reset link was sent to ${user.email}.',
      );
    } else {
      AppAlert.error(context, title: 'Not sent', message: error);
    }
  }

  Future<void> _toggleStatus() async {
    final user = _user;
    if (user == null || _isBusy) return;

    final deactivate = user.isActive;

    final confirmed = await AccountStatusDialog.confirm(
      context,
      user: user,
      deactivate: deactivate,
    );

    if (!confirmed || !mounted) return;

    setState(() => _isBusy = true);

    final viewModel = context.read<UserManagementViewModel>();

    final error = deactivate
        ? await viewModel.deactivate(user.uid)
        : await viewModel.reactivate(user.uid);

    if (!mounted) return;

    if (error != null) {
      setState(() => _isBusy = false);
      AppAlert.error(context, title: 'Update failed', message: error);
      return;
    }

    await _load();

    if (!mounted) return;

    setState(() => _isBusy = false);

    // Keep the dashboard numbers up to date.
    context.read<AdminViewModel>().loadDashboard();

    AppAlert.success(
      context,
      title: deactivate ? 'Account disabled' : 'Account enabled',
      message: deactivate
          ? '${user.fullName} can no longer sign in.'
          : '${user.fullName} can sign in again.',
    );
  }

  Future<void> _edit() async {
    final user = _user;
    if (user == null) return;

    final saved = await context.push<bool>(
      RouteNames.adminUserEditFor(user.uid, role: user.role),
    );

    if (!mounted) return;

    await _load();

    if (!mounted) return;

    if (saved == true) {
      AppAlert.success(
        context,
        title: 'Profile updated',
        message: 'The account details were saved.',
      );
    }
  }

  Widget _backLink() {
    return GestureDetector(
      onTap: () => context.go(_listRoute),
      child: Text(
        _isStaff ? '← Back to staff accounts' : '← Back to patient accounts',
        style: AdminText.link,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = _user;

    if (_isLoading && user == null) {
      return const Center(
        child: CircularProgressIndicator(color: AdminColors.accentText),
      );
    }

    if (user == null) {
      return ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _backLink(),
          const SizedBox(height: 16),
          const AdminCard(
            child: Text(
              'This account could not be found.',
              style: AdminText.subtitle,
            ),
          ),
        ],
      );
    }

    final name = user.fullName.isEmpty ? 'Unnamed account' : user.fullName;

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        _backLink(),
        const SizedBox(height: 16),
        AdminScreenIntro(
          eyebrow: _isStaff ? 'Staff account' : 'Patient account',
          title: name,
          subtitle: 'Review identity details and control account access.',
        ),
        const SizedBox(height: 16),

        // "Account information" card.
        AdminCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Account information',
                      style: AdminText.sectionTitle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  AccountStatusBadge(status: user.accountStatus),
                ],
              ),
              const SizedBox(height: 14),
              AdminDetailRow(label: 'Email address', value: user.email),
              const SizedBox(height: 14),
              AdminDetailRow(
                label: 'Mobile number',
                value: user.mobileNumber.isEmpty
                    ? 'Not provided'
                    : user.mobileNumber,
              ),
              const SizedBox(height: 14),
              AdminDetailRow(label: 'Role', value: UserRoles.label(user.role)),
              const SizedBox(height: 14),
              AdminDetailRow(label: 'Account ID', value: user.uid),
              const SizedBox(height: 14),
              AdminDetailRow(
                label: 'Registered',
                value: _formatDate(user.createdAt),
              ),
              const SizedBox(height: 14),
              AdminDetailRow(
                label: 'Last updated',
                value: _formatDate(user.updatedAt),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // "Access controls" card.
        if (_canManage)
          AdminCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Access controls', style: AdminText.sectionTitle),
                const SizedBox(height: 12),
                Text(
                  'Reset the password or disable sign-in without deleting '
                  'the account.',
                  style: AdminText.subtitle.copyWith(fontSize: 13),
                ),
                const SizedBox(height: 12),
                AdminButton(
                  label: 'Send password reset',
                  isLoading: _isResetting,
                  onPressed: _isBusy ? null : _sendPasswordReset,
                ),
                const SizedBox(height: 12),
                AdminButton(
                  label: 'Edit profile',
                  variant: AdminButtonVariant.tonal,
                  onPressed: _isBusy ? null : _edit,
                ),
                const SizedBox(height: 12),
                AdminButton(
                  label: user.isActive ? 'Disable account' : 'Enable account',
                  variant: AdminButtonVariant.outlined,
                  onPressed: _isBusy ? null : _toggleStatus,
                ),
              ],
            ),
          ),
      ],
    );
  }
}
