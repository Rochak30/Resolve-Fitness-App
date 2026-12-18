import 'package:flutter/material.dart';
import 'package:resolve/view/authentication/auth_colors.dart';

class PrimaryButton extends StatelessWidget {
  final String text;

  /// Pass null to show the button in its disabled state.
  final VoidCallback? onPressed;

  const PrimaryButton({super.key, required this.text, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AuthColors.primaryContainer,
          foregroundColor: AuthColors.onPrimaryContainer,
          disabledBackgroundColor: AuthColors.primaryContainer.withValues(
            alpha: 0.5,
          ),
          disabledForegroundColor: AuthColors.onPrimaryContainer.withValues(
            alpha: 0.7,
          ),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        child: Text(
          text,
          style: const TextStyle(
            color: AuthColors.onPrimaryContainer,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
