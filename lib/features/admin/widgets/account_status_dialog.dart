import 'package:material_ui/material_ui.dart';

import '../../../app/theme/admin_theme.dart';
import '../../../data/models/user.dart';
import 'admin_button.dart';

/// Confirmation shown before an account is disabled or enabled. It names the
/// account and explains what will happen.
class AccountStatusDialog {
  AccountStatusDialog._();

  /// Returns true when the Admin confirms.
  static Future<bool> confirm(
    BuildContext context, {
    required UserModel user,
    required bool deactivate,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        final name = user.fullName.isEmpty ? 'this account' : user.fullName;

        final title = deactivate ? 'Disable this account?' : 'Enable this account?';

        final message = deactivate
            ? '$name will lose access to DentalCare and will be signed out '
                  'right away. Their account details and appointment records '
                  'are kept, and you can enable the account again at any time.'
            : '$name will be able to sign in and use DentalCare again.';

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
                Text(title, style: AdminText.sectionTitle),
                const SizedBox(height: 12),

                // Who is being changed.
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
                      Text(
                        user.fullName.isEmpty ? 'Unnamed account' : user.fullName,
                        style: AdminText.cardTitle,
                      ),
                      const SizedBox(height: 2),
                      Text(user.email, style: AdminText.caption),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Text(message, style: AdminText.subtitle),
                const SizedBox(height: 20),
                AdminButton(
                  label: deactivate ? 'Disable account' : 'Enable account',
                  variant: deactivate
                      ? AdminButtonVariant.danger
                      : AdminButtonVariant.primary,
                  onPressed: () => Navigator.of(dialogContext).pop(true),
                ),
                const SizedBox(height: 10),
                AdminButton(
                  label: 'Cancel',
                  variant: AdminButtonVariant.outlined,
                  onPressed: () => Navigator.of(dialogContext).pop(false),
                ),
              ],
            ),
          ),
        );
      },
    );

    return result ?? false;
  }
}
