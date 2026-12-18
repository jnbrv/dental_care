import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_colors.dart';

enum AppAlertType { info, success, warning, error, feature }

class AppAlert {
  AppAlert._();

  static OverlayEntry? _currentEntry;

  static void show(
    BuildContext context, {
    required String title,
    required String message,
    AppAlertType type = AppAlertType.info,
  }) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!context.mounted) return;

      // Remove and insert overlays only after the current build/layout pass.
      final previousEntry = _currentEntry;
      _currentEntry = null;
      if (previousEntry?.mounted == true) {
        previousEntry!.remove();
      }

      final overlay = Overlay.of(context, rootOverlay: true);
      late final OverlayEntry entry;

      entry = OverlayEntry(
        builder: (overlayContext) {
          return _AppAlertOverlay(
            title: title,
            message: message,
            type: type,
            onDismiss: () {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (entry.mounted) {
                  entry.remove();
                }

                if (identical(_currentEntry, entry)) {
                  _currentEntry = null;
                }
              });
            },
          );
        },
      );

      _currentEntry = entry;
      overlay.insert(entry);
    });
  }

  static void info(
    BuildContext context, {
    required String title,
    required String message,
  }) {
    show(context, title: title, message: message, type: AppAlertType.info);
  }

  static void success(
    BuildContext context, {
    required String title,
    required String message,
  }) {
    show(context, title: title, message: message, type: AppAlertType.success);
  }

  static void warning(
    BuildContext context, {
    required String title,
    required String message,
  }) {
    show(context, title: title, message: message, type: AppAlertType.warning);
  }

  static void error(
    BuildContext context, {
    required String title,
    required String message,
  }) {
    show(context, title: title, message: message, type: AppAlertType.error);
  }

  static void feature(
    BuildContext context, {
    required String title,
    required String message,
  }) {
    show(context, title: title, message: message, type: AppAlertType.feature);
  }
}

class _AppAlertOverlay extends StatefulWidget {
  final String title;
  final String message;
  final AppAlertType type;
  final VoidCallback onDismiss;

  const _AppAlertOverlay({
    required this.title,
    required this.message,
    required this.type,
    required this.onDismiss,
  });

  @override
  State<_AppAlertOverlay> createState() => _AppAlertOverlayState();
}

class _AppAlertOverlayState extends State<_AppAlertOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<Offset> _slideAnimation;
  late final Animation<double> _fadeAnimation;

  Timer? _dismissTimer;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 280),
      reverseDuration: const Duration(milliseconds: 220),
    );

    _slideAnimation =
        Tween<Offset>(begin: const Offset(0, -0.35), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _controller,
            curve: Curves.easeOutCubic,
            reverseCurve: Curves.easeInCubic,
          ),
        );

    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOut,
    );

    _controller.forward();

    // Keep the alert visible for four seconds.
    _dismissTimer = Timer(const Duration(seconds: 4), _dismiss);
  }

  Future<void> _dismiss() async {
    if (!mounted) return;

    await _controller.reverse();

    if (mounted) {
      widget.onDismiss();
    }
  }

  @override
  void dispose() {
    _dismissTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  Color get _backgroundColor {
    switch (widget.type) {
      case AppAlertType.info:
        return AppColors.paleCyan;
      case AppAlertType.success:
        return AppColors.paleMint;
      case AppAlertType.warning:
        return AppColors.pendingBackground;
      case AppAlertType.error:
        return AppColors.destructiveBackground;
      case AppAlertType.feature:
        return AppColors.welcomePanel;
    }
  }

  Color get _foregroundColor {
    switch (widget.type) {
      case AppAlertType.info:
        return AppColors.primary;
      case AppAlertType.success:
        return AppColors.success;
      case AppAlertType.warning:
        return AppColors.pendingText;
      case AppAlertType.error:
        return AppColors.error;
      case AppAlertType.feature:
        return AppColors.primary;
    }
  }

  Color get _messageColor {
    return AppColors.textSecondary;
  }

  IconData get _icon {
    switch (widget.type) {
      case AppAlertType.info:
        return Icons.info;
      case AppAlertType.success:
        return Icons.check_circle;
      case AppAlertType.warning:
        return Icons.warning;
      case AppAlertType.error:
        return Icons.cancel;
      case AppAlertType.feature:
        return Icons.auto_awesome;
    }
  }

  @override
  Widget build(BuildContext context) {
    final topPosition = MediaQuery.of(context).padding.top + 64 + 10;

    return Positioned(
      top: topPosition,
      left: 16,
      right: 16,
      child: IgnorePointer(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: SlideTransition(
            position: _slideAnimation,
            child: Material(
              color: Colors.transparent,
              child: Container(
                constraints: const BoxConstraints(minHeight: 54),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: _backgroundColor,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.border, width: 1),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Icon(_icon, color: _foregroundColor, size: 20),

                    const SizedBox(width: 10),

                    Flexible(
                      child: RichText(
                        text: TextSpan(
                          children: [
                            TextSpan(
                              text: '${widget.title}  ',
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: _foregroundColor,
                              ),
                            ),
                            TextSpan(
                              text: widget.message,
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 12,
                                fontWeight: FontWeight.w400,
                                color: _messageColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
