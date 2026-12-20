import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router/route_names.dart';
import '../../../app/theme/admin_theme.dart';
import '../../../data/models/user.dart';
import '../../../shared/widgets/app_alert.dart';
import '../../authentication/view_models/auth.dart';
import '../widgets/admin_button.dart';
import '../widgets/admin_card.dart';
import '../widgets/admin_text_field.dart';

/// Admin sign-in, copied from Figma frame "Admin · Sign in" (94:8).
/// Only accounts with the admin role can sign in here.
class AdminLoginScreen extends StatefulWidget {
  const AdminLoginScreen({super.key});

  @override
  State<AdminLoginScreen> createState() => _AdminLoginScreenState();
}

class _AdminLoginScreenState extends State<AdminLoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  String? _validateEmail(String? value) {
    final email = value?.trim() ?? '';

    if (email.isEmpty) return 'Please enter your email address.';
    if (!email.contains('@') || !email.contains('.')) {
      return 'Please enter a valid email address.';
    }

    return null;
  }

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) return 'Please enter your password.';

    return null;
  }

  Future<void> _signIn() async {
    if (!_formKey.currentState!.validate()) return;

    final auth = context.read<AuthViewModel>();

    final user = await auth.signIn(
      email: _emailController.text.trim(),
      password: _passwordController.text,
      expectedRole: UserRoles.admin,
    );

    if (!mounted) return;

    if (user != null) {
      context.go(RouteNames.adminDashboard);
    } else {
      AppAlert.error(
        context,
        title: 'Sign-in failed',
        message: auth.errorMessage ?? 'Unable to sign in.',
      );
    }
  }

  Future<void> _forgotPassword() async {
    final email = _emailController.text.trim();

    if (_validateEmail(email) != null) {
      AppAlert.warning(
        context,
        title: 'Enter your email',
        message: 'Type your admin email first, then tap Forgot password.',
      );
      return;
    }

    final auth = context.read<AuthViewModel>();
    final sent = await auth.sendPasswordResetEmail(email);

    if (!mounted) return;

    if (sent) {
      AppAlert.success(
        context,
        title: 'Email sent',
        message: 'Check your inbox for the password reset link.',
      );
    } else {
      AppAlert.error(
        context,
        title: 'Could not send email',
        message: auth.errorMessage ?? 'Please try again.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = context.watch<AuthViewModel>().isLoading;

    return Scaffold(
      backgroundColor: AdminColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          // Figma: 20px sides, 20px bottom, 24px between the three blocks.
          padding: const EdgeInsets.fromLTRB(20, 32, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const _AdminWelcomeBanner(),
              const SizedBox(height: 24),
              AdminCard(
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Welcome back',
                        style: AdminText.sectionTitle.copyWith(fontSize: 20),
                      ),
                      const SizedBox(height: 16),
                      AdminTextField(
                        label: 'Admin email',
                        hint: 'Enter your work email',
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        validator: _validateEmail,
                        enabled: !isLoading,
                      ),
                      const SizedBox(height: 16),
                      AdminTextField(
                        label: 'Password',
                        hint: 'Enter your password',
                        controller: _passwordController,
                        obscureText: true,
                        textInputAction: TextInputAction.done,
                        validator: _validatePassword,
                        onSubmitted: (_) => isLoading ? null : _signIn(),
                        enabled: !isLoading,
                      ),
                      const SizedBox(height: 16),
                      Align(
                        alignment: Alignment.centerRight,
                        child: GestureDetector(
                          onTap: isLoading ? null : _forgotPassword,
                          child: const Text(
                            'Forgot password?',
                            style: AdminText.link,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      AdminButton(
                        label: 'Sign in as admin',
                        onPressed: _signIn,
                        isLoading: isLoading,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              const AdminCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Authorized administrators only',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        height: 1.38,
                        color: AdminColors.eyebrow,
                      ),
                    ),
                    SizedBox(height: 12),
                    Text(
                      'Use your clinic-issued account. This workspace is for '
                      'account administration only.',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 13,
                        fontWeight: FontWeight.w400,
                        height: 1.38,
                        color: AdminColors.body,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Figma "Admin welcome": 22px padding, 16px radius, 12px between lines.
class _AdminWelcomeBanner extends StatelessWidget {
  const _AdminWelcomeBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: const BoxDecoration(
        color: AdminColors.heroBackground,
        borderRadius: AdminTheme.heroRadius,
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'DENTAL CARE  /  ADMIN',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 11,
              fontWeight: FontWeight.w700,
              height: 1.38,
              color: AdminColors.headerEyebrow,
            ),
          ),
          SizedBox(height: 12),
          Text(
            'Admin sign in',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 30,
              fontWeight: FontWeight.w700,
              height: 1.22,
              color: AdminColors.white,
            ),
          ),
          SizedBox(height: 12),
          Text(
            'Manage patient and staff access from one workspace.',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 14,
              fontWeight: FontWeight.w400,
              height: 1.38,
              color: AdminColors.headerEyebrow,
            ),
          ),
        ],
      ),
    );
  }
}
