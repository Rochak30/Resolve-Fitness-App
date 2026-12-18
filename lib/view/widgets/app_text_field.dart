import 'package:flutter/material.dart';
import 'package:resolve/view/authentication/auth_colors.dart';

class AppTextField extends StatelessWidget {
  final String hint;
  final bool obscureText;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final TextEditingController? controller;

  // ---------- Optional extras (existing usages are unaffected) ----------
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onChanged;
  final Iterable<String>? autofillHints;
  final String? errorText;

  const AppTextField({
    super.key,
    required this.hint,
    this.obscureText = false,
    this.prefixIcon,
    this.suffixIcon,
    this.controller,
    this.keyboardType,
    this.textInputAction,
    this.onChanged,
    this.autofillHints,
    this.errorText,
  });

  @override
  Widget build(BuildContext context) {
    OutlineInputBorder border(Color color, [double width = 1]) {
      return OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: color, width: width),
      );
    }

    final borderless = OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide.none,
    );

    return TextField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      onChanged: onChanged,
      autofillHints: autofillHints,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(
          color: AuthColors.onSurfaceVariant.withValues(alpha: 0.6),
          fontSize: 14,
        ),
        prefixIcon: prefixIcon,
        suffixIcon: suffixIcon,
        errorText: errorText,
        errorStyle: const TextStyle(fontSize: 12, height: 1.3),

        // ---------- Look: soft filled surface, no border ----------
        filled: true,
        fillColor: AuthColors.surfaceContainer,
        border: borderless,
        enabledBorder: borderless,
        focusedBorder: border(AuthColors.primary.withValues(alpha: 0.45), 1.5),
        errorBorder: border(AuthColors.error),
        focusedErrorBorder: border(AuthColors.error, 1.5),
      ),
    );
  }
}
