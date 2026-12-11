import 'package:flutter/material.dart';
import 'package:resolve/core/app_text_styles.dart';
import 'package:resolve/view/profile/profile_colors.dart';

/// Prominent Start Workout CTA with a subtle press-scale animation.
class DailyStartButton extends StatefulWidget {
  final VoidCallback? onPressed;

  const DailyStartButton({super.key, required this.onPressed});

  @override
  State<DailyStartButton> createState() => _DailyStartButtonState();
}

class _DailyStartButtonState extends State<DailyStartButton> {
  bool _isPressed = false;

  void _setPressed(bool value) {
    if (_isPressed == value) return;
    setState(() => _isPressed = value);
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: (_) {
        if (widget.onPressed != null) _setPressed(true);
      },
      onPointerUp: (_) => _setPressed(false),
      onPointerCancel: (_) => _setPressed(false),
      child: AnimatedScale(
        scale: _isPressed ? 0.97 : 1.0,
        duration: const Duration(milliseconds: 110),
        curve: Curves.easeOut,
        child: SizedBox(
          width: double.infinity,
          height: 54,
          child: ElevatedButton.icon(
            onPressed: widget.onPressed,
            icon: const Icon(Icons.play_arrow_rounded, size: 24),
            label: Text(
              'Start Workout',
              style: AppTextStyles.labelLg.copyWith(
                color: ProfileColors.dark,
                fontWeight: FontWeight.w700,
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: ProfileColors.accent,
              foregroundColor: ProfileColors.dark,
              disabledBackgroundColor: ProfileColors.border,
              disabledForegroundColor: ProfileColors.mid,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
