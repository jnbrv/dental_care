import 'package:material_ui/material_ui.dart';

import '../../../app/theme/admin_theme.dart';

enum AdminButtonVariant {
  /// Solid accent button, e.g. "Sign in as admin".
  primary,

  /// Bordered button on a card, e.g. "Disable account".
  outlined,

  /// Soft filled button, e.g. the "All statuses" filter.
  tonal,

  /// Dark button used inside the header bar, e.g. "Sign out".
  header,

  /// Red button for destructive confirmations, e.g. "Disable account".
  danger,
}

/// Button copied from the Figma Admin frames: 46px high, 8px radius,
/// 14px horizontal padding, 13px semibold label.
class AdminButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final AdminButtonVariant variant;
  final bool isLoading;

  /// Fill the available width (default). Set to false for the header button.
  final bool expand;

  const AdminButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AdminButtonVariant.primary,
    this.isLoading = false,
    this.expand = true,
  });

  Color get _background {
    switch (variant) {
      case AdminButtonVariant.primary:
        return AdminColors.accent;
      case AdminButtonVariant.outlined:
        return AdminColors.surface;
      case AdminButtonVariant.tonal:
        return AdminColors.filterBackground;
      case AdminButtonVariant.header:
        return AdminColors.headerButton;
      case AdminButtonVariant.danger:
        return AdminColors.dangerButton;
    }
  }

  Color get _foreground {
    switch (variant) {
      case AdminButtonVariant.primary:
      case AdminButtonVariant.header:
      case AdminButtonVariant.danger:
        return AdminColors.white;
      case AdminButtonVariant.outlined:
      case AdminButtonVariant.tonal:
        return AdminColors.chipActiveText;
    }
  }

  BorderSide get _side {
    if (variant == AdminButtonVariant.outlined) {
      return const BorderSide(color: AdminColors.border, width: 1);
    }

    return BorderSide.none;
  }

  @override
  Widget build(BuildContext context) {
    final isEnabled = onPressed != null && !isLoading;

    final button = Material(
      color: _background,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: AdminTheme.controlRadius,
        side: _side,
      ),
      child: InkWell(
        onTap: isEnabled ? onPressed : null,
        child: Container(
          height: 46,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          alignment: Alignment.center,
          child: isLoading
              ? SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: _foreground,
                  ),
                )
              : Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AdminText.button.copyWith(color: _foreground),
                ),
        ),
      ),
    );

    // Dim the button while it is disabled, but not while it is loading.
    final content = Opacity(
      opacity: onPressed == null && !isLoading ? 0.5 : 1,
      child: button,
    );

    if (expand) {
      return SizedBox(width: double.infinity, child: content);
    }

    return content;
  }
}
