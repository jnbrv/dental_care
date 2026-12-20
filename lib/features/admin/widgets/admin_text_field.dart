import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/admin_theme.dart';

/// Label above an input, copied from Figma: 13px semibold label, 6px gap,
/// 8px radius input with 12px padding and 14px text.
class AdminTextField extends StatelessWidget {
  final String label;
  final String hint;
  final TextEditingController? controller;
  final bool obscureText;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final String? Function(String?)? validator;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final List<TextInputFormatter>? inputFormatters;
  final Iterable<String>? autofillHints;
  final bool enabled;

  /// Optional widget at the end of the input, e.g. a show/hide icon.
  final Widget? suffix;

  const AdminTextField({
    super.key,
    required this.label,
    required this.hint,
    this.controller,
    this.obscureText = false,
    this.keyboardType,
    this.textInputAction,
    this.validator,
    this.onChanged,
    this.onSubmitted,
    this.inputFormatters,
    this.autofillHints,
    this.enabled = true,
    this.suffix,
  });

  static OutlineInputBorder _border(Color color, double width) {
    return OutlineInputBorder(
      borderRadius: AdminTheme.controlRadius,
      borderSide: BorderSide(color: color, width: width),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AdminText.fieldLabel),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          obscureText: obscureText,
          keyboardType: keyboardType,
          textInputAction: textInputAction,
          validator: validator,
          onChanged: onChanged,
          onFieldSubmitted: onSubmitted,
          inputFormatters: inputFormatters,
          autofillHints: autofillHints,
          enabled: enabled,
          style: AdminText.input,
          cursorColor: AdminColors.accentText,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: AdminText.placeholder,
            filled: true,
            fillColor: AdminColors.inputFill,
            isDense: true,
            contentPadding: const EdgeInsets.all(12),
            suffixIcon: suffix,
            errorStyle: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 12,
              color: AdminColors.error,
            ),
            enabledBorder: _border(AdminColors.border, 1),
            disabledBorder: _border(AdminColors.border, 1),
            focusedBorder: _border(AdminColors.accentText, 1.5),
            errorBorder: _border(AdminColors.error, 1),
            focusedErrorBorder: _border(AdminColors.error, 1.5),
          ),
        ),
      ],
    );
  }
}
