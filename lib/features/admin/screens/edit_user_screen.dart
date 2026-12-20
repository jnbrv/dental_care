import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/admin_theme.dart';
import '../../../data/models/user.dart';
import '../../../shared/widgets/app_alert.dart';
import '../view_models/user_management_view_model.dart';
import '../widgets/admin_button.dart';
import '../widgets/admin_card.dart';
import '../widgets/admin_detail_row.dart';
import '../widgets/admin_screen_intro.dart';
import '../widgets/admin_text_field.dart';

/// Edit an account's name and mobile number. Email, role and password cannot
/// be changed here. Pops with `true` after a successful save.
class EditUserScreen extends StatefulWidget {
  final String uid;

  const EditUserScreen({super.key, required this.uid});

  @override
  State<EditUserScreen> createState() => _EditUserScreenState();
}

class _EditUserScreenState extends State<EditUserScreen> {
  final _formKey = GlobalKey<FormState>();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _mobileController = TextEditingController();

  UserModel? _user;
  bool _isLoading = true;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _mobileController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final user = await context.read<UserManagementViewModel>().fetchUser(
      widget.uid,
    );

    if (!mounted) return;

    if (user != null) {
      _firstNameController.text = user.firstName;
      _lastNameController.text = user.lastName;
      _mobileController.text = user.mobileNumber;
    }

    setState(() {
      _user = user;
      _isLoading = false;
    });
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

  // Optional, because accounts created with Google sign-in have no mobile
  // number. When one is entered it must look valid.
  String? _validateMobile(String? value) {
    final text = value?.trim() ?? '';

    if (text.isEmpty) return null;

    final digits = text.replaceAll(RegExp(r'\D'), '');

    if (digits.length < 7 || digits.length > 15) {
      return 'Please enter a valid mobile number.';
    }

    return null;
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate() || _isSaving) return;

    setState(() => _isSaving = true);

    final error = await context.read<UserManagementViewModel>().updateProfile(
      uid: widget.uid,
      firstName: _firstNameController.text,
      lastName: _lastNameController.text,
      mobileNumber: _mobileController.text,
    );

    if (!mounted) return;

    setState(() => _isSaving = false);

    if (error != null) {
      AppAlert.error(context, title: 'Save failed', message: error);
      return;
    }

    // The details screen shows the "Profile updated" message.
    context.pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final user = _user;

    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AdminColors.accentText),
      );
    }

    if (user == null) {
      return ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const AdminCard(
            child: Text(
              'This account could not be found.',
              style: AdminText.subtitle,
            ),
          ),
          const SizedBox(height: 16),
          AdminButton(
            label: 'Go back',
            variant: AdminButtonVariant.outlined,
            onPressed: () => context.pop(),
          ),
        ],
      );
    }

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        AdminScreenIntro(
          eyebrow: 'Edit account',
          title: 'Edit profile',
          subtitle: 'Update the name and mobile number for this account.',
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
                  label: 'Mobile number',
                  hint: 'Enter mobile number',
                  controller: _mobileController,
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.done,
                  validator: _validateMobile,
                  enabled: !_isSaving,
                ),
                const SizedBox(height: 16),
                AdminDetailRow(label: 'Email address', value: user.email),
                const SizedBox(height: 4),
                const Text(
                  'The email address is tied to the account sign-in and '
                  'cannot be changed here.',
                  style: AdminText.caption,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        AdminButton(
          label: 'Save changes',
          isLoading: _isSaving,
          onPressed: _save,
        ),
        const SizedBox(height: 12),
        AdminButton(
          label: 'Cancel',
          variant: AdminButtonVariant.outlined,
          onPressed: _isSaving ? null : () => context.pop(),
        ),
      ],
    );
  }
}
