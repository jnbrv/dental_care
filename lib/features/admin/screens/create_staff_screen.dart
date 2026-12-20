import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router/route_names.dart';
import '../../../app/theme/admin_theme.dart';
import '../../../shared/widgets/app_alert.dart';
import '../view_models/admin_view_model.dart';
import '../view_models/user_management_view_model.dart';
import '../widgets/admin_button.dart';
import '../widgets/admin_card.dart';
import '../widgets/admin_screen_intro.dart';
import '../widgets/admin_text_field.dart';

/// Create a Reception Staff account. Only reachable by an Admin (router) and
/// only allowed by an Admin (firestore.rules). The Admin stays signed in.
class CreateStaffScreen extends StatefulWidget {
  const CreateStaffScreen({super.key});

  @override
  State<CreateStaffScreen> createState() => _CreateStaffScreenState();
}

class _CreateStaffScreenState extends State<CreateStaffScreen> {
  final _formKey = GlobalKey<FormState>();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _mobileController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _obscurePassword = true;
  bool _isSaving = false;

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _mobileController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  String? _validateName(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter the $fieldName.';
    }

    if (RegExp(r'\d').hasMatch(value)) {
      return 'Please enter a valid $fieldName.';
    }

    return null;
  }

  String? _validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter the email address.';
    }

    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value.trim())) {
      return 'Please enter a valid email address.';
    }

    return null;
  }

  String? _validateMobile(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter the mobile number.';
    }

    final digits = value.replaceAll(RegExp(r'\D'), '');

    if (digits.length < 7 || digits.length > 15) {
      return 'Please enter a valid mobile number.';
    }

    return null;
  }

  // Same password rules as patient registration.
  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter a temporary password.';
    }

    if (value.length < 8) {
      return 'Password must contain at least 8 characters.';
    }

    if (!RegExp(r'\d').hasMatch(value)) {
      return 'Password must contain at least one number.';
    }

    if (!RegExp(r'[!@#$%^&*(),.?":{}|<>_\-+=\\/\[\];]').hasMatch(value)) {
      return 'Password must contain at least one symbol.';
    }

    return null;
  }

  // 12 characters, no look-alike letters, always with numbers and symbols.
  void _generatePassword() {
    const letters = 'abcdefghijkmnpqrstuvwxyzABCDEFGHJKLMNPQRSTUVWXYZ';
    const digits = '23456789';
    const symbols = '!@#\$%&*?-_+=';

    final random = Random.secure();

    String pick(String source, int count) => List.generate(
      count,
      (_) => source[random.nextInt(source.length)],
    ).join();

    final characters = (pick(letters, 8) + pick(digits, 2) + pick(symbols, 2))
        .split('')
      ..shuffle(random);

    setState(() {
      _passwordController.text = characters.join();
      _obscurePassword = false;
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate() || _isSaving) return;

    setState(() => _isSaving = true);

    final error = await context.read<UserManagementViewModel>().createStaff(
      firstName: _firstNameController.text,
      lastName: _lastNameController.text,
      email: _emailController.text,
      mobileNumber: _mobileController.text,
      temporaryPassword: _passwordController.text,
    );

    if (!mounted) return;

    setState(() => _isSaving = false);

    if (error != null) {
      AppAlert.error(context, title: 'Account not created', message: error);
      return;
    }

    // Keep the dashboard numbers up to date.
    context.read<AdminViewModel>().loadDashboard();

    await _showCreatedDialog();

    if (!mounted) return;

    context.go(RouteNames.adminStaff);
  }

  Future<void> _showCreatedDialog() {
    final name =
        '${_firstNameController.text.trim()} ${_lastNameController.text.trim()}'
            .trim();
    final email = _emailController.text.trim();

    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: AdminColors.surface,
          insetPadding: const EdgeInsets.symmetric(horizontal: 20),
          shape: const RoundedRectangleBorder(
            borderRadius: AdminTheme.cardRadius,
            side: BorderSide(color: AdminColors.border, width: 1),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Staff account created',
                  style: AdminText.sectionTitle,
                ),
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AdminColors.inputFill,
                    borderRadius: AdminTheme.controlRadius,
                    border: Border.all(color: AdminColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name, style: AdminText.cardTitle),
                      const SizedBox(height: 2),
                      Text(email, style: AdminText.caption),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Share the temporary password with this person in a secure '
                  'way. They can also use "Forgot password" on the sign-in '
                  'screen to choose their own.',
                  style: AdminText.subtitle,
                ),
                const SizedBox(height: 20),
                AdminButton(
                  label: 'Done',
                  onPressed: () => Navigator.of(dialogContext).pop(),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        GestureDetector(
          onTap: () => context.go(RouteNames.adminStaff),
          child: const Text('← Back to staff accounts', style: AdminText.link),
        ),
        const SizedBox(height: 16),
        const AdminScreenIntro(
          eyebrow: 'Staff accounts',
          title: 'Create staff account',
          subtitle:
              'Add a Reception Staff member. They sign in with this email and '
              'the temporary password.',
        ),
        const SizedBox(height: 16),
        AdminCard(
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AdminTextField(
                  label: 'First name',
                  hint: 'Enter first name',
                  controller: _firstNameController,
                  textInputAction: TextInputAction.next,
                  validator: (value) => _validateName(value, 'first name'),
                  enabled: !_isSaving,
                ),
                const SizedBox(height: 16),
                AdminTextField(
                  label: 'Last name',
                  hint: 'Enter last name',
                  controller: _lastNameController,
                  textInputAction: TextInputAction.next,
                  validator: (value) => _validateName(value, 'last name'),
                  enabled: !_isSaving,
                ),
                const SizedBox(height: 16),
                AdminTextField(
                  label: 'Email address',
                  hint: 'Enter work email',
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  validator: _validateEmail,
                  enabled: !_isSaving,
                ),
                const SizedBox(height: 16),
                AdminTextField(
                  label: 'Mobile number',
                  hint: 'Enter mobile number',
                  controller: _mobileController,
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.next,
                  validator: _validateMobile,
                  enabled: !_isSaving,
                ),
                const SizedBox(height: 16),
                AdminTextField(
                  label: 'Temporary password',
                  hint: 'Enter temporary password',
                  controller: _passwordController,
                  obscureText: _obscurePassword,
                  textInputAction: TextInputAction.done,
                  validator: _validatePassword,
                  enabled: !_isSaving,
                  suffix: IconButton(
                    onPressed: () =>
                        setState(() => _obscurePassword = !_obscurePassword),
                    tooltip: _obscurePassword ? 'Show password' : 'Hide password',
                    icon: Icon(
                      _obscurePassword
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      size: 20,
                      color: AdminColors.placeholder,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                GestureDetector(
                  onTap: _isSaving ? null : _generatePassword,
                  child: const Text('Generate a password', style: AdminText.link),
                ),
                const SizedBox(height: 8),
                const Text(
                  'At least 8 characters with a number and a symbol. The '
                  'password is sent to Firebase Authentication only and is '
                  'never saved in the database.',
                  style: AdminText.caption,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        AdminButton(
          label: 'Create staff account',
          isLoading: _isSaving,
          onPressed: _submit,
        ),
        const SizedBox(height: 12),
        AdminButton(
          label: 'Cancel',
          variant: AdminButtonVariant.outlined,
          onPressed: _isSaving ? null : () => context.go(RouteNames.adminStaff),
        ),
      ],
    );
  }
}
