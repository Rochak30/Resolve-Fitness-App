import 'package:flutter/material.dart';
import 'package:resolve/core/app_text_styles.dart';
import 'package:resolve/view/profile/profile_colors.dart';

class SkillProgressRing extends StatelessWidget {
  final int completedSteps;
  final int totalSteps;
  final double size;
  final double strokeWidth;
  final bool darkBackground;

  const SkillProgressRing({
    super.key,
    required this.completedSteps,
    required this.totalSteps,
    this.size = 58,
    this.strokeWidth = 5.5,
    this.darkBackground = false,
  });

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    final targetProgress =
        totalSteps <= 0 ? 0.0 : (completedSteps / totalSteps).clamp(0.0, 1.0);

    final trackColor = darkBackground
        ? Colors.white.withValues(alpha: 0.22)
        : ProfileColors.border;
    final textColor = darkBackground ? Colors.white : ProfileColors.dark;

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0.0, end: targetProgress),
      duration:
          reduceMotion ? Duration.zero : const Duration(milliseconds: 600),
      curve: Curves.easeOutCubic,
      builder: (context, value, _) {
        final animatedValue = reduceMotion ? targetProgress : value;
        return SizedBox(
          width: size,
          height: size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: size,
                height: size,
                child: CircularProgressIndicator(
                  value: animatedValue,
                  strokeWidth: strokeWidth,
                  strokeCap: StrokeCap.round,
                  backgroundColor: trackColor,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    darkBackground ? ProfileColors.accent : ProfileColors.dark,
                  ),
                ),
              ),
              Text(
                '$completedSteps/$totalSteps',
                style: AppTextStyles.labelSm.copyWith(
                  color: textColor,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
