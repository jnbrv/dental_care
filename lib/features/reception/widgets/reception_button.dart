import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';

enum ReceptionButtonVariant {
  /// Teal button, e.g. "Confirm appointment".
  primary,

  /// Solid cyan button, e.g. "Sign in".
  solid,

  /// White button with a cyan border, e.g. "View booking details".
  outlined,

  /// Soft red button, e.g. "Cancel booking".
  destructive,
}

/// Same button shape as the patient screens: 48px high, fully rounded (25px
/// radius), 14px semibold label, centered.
class ReceptionButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final ReceptionButtonVariant variant;
  final bool isLoading;

  const ReceptionButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = ReceptionButtonVariant.primary,
    this.isLoading = false,
  });

  Color get _background {
    switch (variant) {
      case ReceptionButtonVariant.primary:
        return AppColors.secondary;
      case ReceptionButtonVariant.solid:
        return AppColors.primary;
      case ReceptionButtonVariant.outlined:
        return AppColors.transparent;
      case ReceptionButtonVariant.destructive:
        return const Color(0xFFFFF1F2);
    }
  }

  Color get _foreground {
    switch (variant) {
      case ReceptionButtonVariant.primary:
        return AppColors.deepTeal;
      case ReceptionButtonVariant.solid:
        return AppColors.white;
      case ReceptionButtonVariant.outlined:
        return AppColors.deepCyan;
      case ReceptionButtonVariant.destructive:
        return const Color(0xFF9F253B);
    }
  }

  BorderSide get _side {
    switch (variant) {
      case ReceptionButtonVariant.outlined:
        return const BorderSide(color: AppColors.primary, width: 1.5);
      case ReceptionButtonVariant.destructive:
        return const BorderSide(color: Color(0xFFFECDD3), width: 1);
      case ReceptionButtonVariant.primary:
      case ReceptionButtonVariant.solid:
        return BorderSide.none;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEnabled = onPressed != null && !isLoading;

    return Opacity(
      opacity: onPressed == null && !isLoading ? 0.5 : 1,
      child: Material(
        color: _background,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(25),
          side: _side,
        ),
        child: InkWell(
          onTap: isEnabled ? onPressed : null,
          child: Container(
            height: 48,
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            alignment: Alignment.center,
            child: isLoading
                ? SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: _foreground,
                    ),
                  )
                : Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 14,
                      height: 1.45,
                      fontWeight: FontWeight.w600,
                      color: _foreground,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}
