import 'package:material_ui/material_ui.dart';

import 'app_theme.dart';

/// Dark palette for the Admin workspace.
///
/// The Figma Admin frames use a light-blue palette. The layout, spacing and
/// type are copied exactly; only the colors are mapped to dark equivalents:
///
///   Figma #E0EFF9 page        -> background
///   Figma #FFFFFF card        -> surface
///   Figma #AECFE4 border      -> border
///   Figma #126E9F bars        -> header
///   Figma #15486D button      -> headerButton
///   Figma #126E9F button      -> accent
///   Figma #126E9F link        -> accentText
///   Figma #133451 heading     -> heading
///   Figma #365D78 body        -> body
///   Figma #15486D label       -> eyebrow
///   Figma #CFE8F9 chip/filter -> chipActive / filter
class AdminColors {
  AdminColors._();

  static const Color background = Color(0xFF0B1A22);
  static const Color surface = Color(0xFF122733);
  static const Color inputFill = Color(0xFF0D1F29);
  static const Color border = Color(0xFF264A5C);

  static const Color header = Color(0xFF0F3042);
  static const Color headerButton = Color(0xFF0A2230);
  static const Color headerEyebrow = Color(0xFF9ED6EE);

  static const Color accent = Color(0xFF0F76A6);
  static const Color accentText = Color(0xFF5CC0EC);

  static const Color heading = Color(0xFFE8F4FA);
  static const Color body = Color(0xFFA6C2D0);
  static const Color eyebrow = Color(0xFF8FD0EC);
  static const Color placeholder = Color(0xFF7E9CAB);

  static const Color chipActiveBackground = Color(0xFF164860);
  static const Color chipActiveText = Color(0xFFCFEAF8);
  static const Color filterBackground = Color(0xFF1A3C4E);

  static const Color heroBackground = Color(0xFF123A50);

  static const Color white = Color(0xFFFFFFFF);
  static const Color error = Color(0xFFFF8A9B);
  static const Color dangerButton = Color(0xFFA32A42);
}

/// Dark theme applied only to the Admin area. Patient screens keep
/// [AppTheme.lightTheme].
class AdminTheme {
  AdminTheme._();

  static const BorderRadius controlRadius = BorderRadius.all(
    Radius.circular(8),
  );

  static const BorderRadius cardRadius = BorderRadius.all(Radius.circular(14));

  static const BorderRadius heroRadius = BorderRadius.all(Radius.circular(16));

  static const BorderRadius chipRadius = BorderRadius.all(Radius.circular(20));

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      fontFamily: AppTheme.fontFamily,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AdminColors.background,
      colorScheme: const ColorScheme.dark(
        primary: AdminColors.accent,
        secondary: AdminColors.accentText,
        surface: AdminColors.surface,
        error: AdminColors.error,
        onPrimary: AdminColors.white,
        onSurface: AdminColors.heading,
      ),
      dividerTheme: const DividerThemeData(
        color: AdminColors.border,
        thickness: 1,
        space: 1,
      ),
    );
  }
}

/// Text styles measured from the Figma Admin frames
/// (Inter, sizes / weights / line heights as designed).
class AdminText {
  AdminText._();

  static const String _font = AppTheme.fontFamily;

  // "ACCOUNT MANAGEMENT" style label above a title.
  static const TextStyle eyebrow = TextStyle(
    fontFamily: _font,
    fontSize: 11,
    fontWeight: FontWeight.w700,
    height: 1.38,
    color: AdminColors.eyebrow,
  );

  // Screen title, e.g. "Patient accounts".
  static const TextStyle title = TextStyle(
    fontFamily: _font,
    fontSize: 28,
    fontWeight: FontWeight.w700,
    height: 1.22,
    color: AdminColors.heading,
  );

  // Screen subtitle and the hero paragraph.
  static const TextStyle subtitle = TextStyle(
    fontFamily: _font,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 1.38,
    color: AdminColors.body,
  );

  // Section heading, e.g. "Patient directory".
  static const TextStyle sectionTitle = TextStyle(
    fontFamily: _font,
    fontSize: 18,
    fontWeight: FontWeight.w700,
    height: 1.38,
    color: AdminColors.heading,
  );

  // Field label, e.g. "Search accounts".
  static const TextStyle fieldLabel = TextStyle(
    fontFamily: _font,
    fontSize: 13,
    fontWeight: FontWeight.w600,
    height: 1.38,
    color: AdminColors.eyebrow,
  );

  // Text typed into an input.
  static const TextStyle input = TextStyle(
    fontFamily: _font,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 1.38,
    color: AdminColors.heading,
  );

  static const TextStyle placeholder = TextStyle(
    fontFamily: _font,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 1.38,
    color: AdminColors.placeholder,
  );

  // Name inside an account card.
  static const TextStyle cardTitle = TextStyle(
    fontFamily: _font,
    fontSize: 16,
    fontWeight: FontWeight.w700,
    height: 1.38,
    color: AdminColors.heading,
  );

  // Small secondary line, e.g. an email address or "3 accounts".
  static const TextStyle caption = TextStyle(
    fontFamily: _font,
    fontSize: 12,
    fontWeight: FontWeight.w400,
    height: 1.38,
    color: AdminColors.body,
  );

  // "View account  →" and other text links.
  static const TextStyle link = TextStyle(
    fontFamily: _font,
    fontSize: 13,
    fontWeight: FontWeight.w600,
    height: 1.38,
    color: AdminColors.accentText,
  );

  static const TextStyle button = TextStyle(
    fontFamily: _font,
    fontSize: 13,
    fontWeight: FontWeight.w600,
    height: 1.38,
    color: AdminColors.white,
  );

  static const TextStyle chip = TextStyle(
    fontFamily: _font,
    fontSize: 11,
    fontWeight: FontWeight.w600,
    height: 1.38,
    color: AdminColors.chipActiveText,
  );
}
