import 'package:flutter/material.dart';
import 'package:resolve/core/app_text_styles.dart';
import 'package:resolve/model/exercise.dart';
import 'package:resolve/view/profile/profile_colors.dart';
import 'package:resolve/viewmodel/daily_workout_viewmodel.dart';

/// Displays one exercise in today's workout with muscle icon, sets x reps, and check animation.
class DailyExerciseTile extends StatelessWidget {
  final DailyWorkoutExercise item;
  final bool isChecked;
  final VoidCallback? onToggle;

  const DailyExerciseTile({
    super.key,
    required this.item,
    this.isChecked = false,
    this.onToggle,
  });

  static IconData _muscleIcon(MuscleGroup muscle) {
    switch (muscle) {
      case MuscleGroup.chest:
        return Icons.fitness_center_rounded;
      case MuscleGroup.back:
        return Icons.rowing_rounded;
      case MuscleGroup.shoulders:
        return Icons.accessibility_new_rounded;
      case MuscleGroup.arms:
        return Icons.sports_martial_arts_rounded;
      case MuscleGroup.legs:
        return Icons.directions_run_rounded;
      case MuscleGroup.core:
        return Icons.self_improvement_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onToggle,
        borderRadius: BorderRadius.circular(14),
        splashColor: ProfileColors.accent.withAlpha(45),
        highlightColor: ProfileColors.accent.withAlpha(20),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isChecked ? ProfileColors.accent : ProfileColors.border,
              width: isChecked ? 1.5 : 1.0,
            ),
            boxShadow: [
              BoxShadow(
                color: ProfileColors.dark.withAlpha(12),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: ProfileColors.accent.withAlpha(45),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: ProfileColors.border),
                ),
                child: Icon(
                  _muscleIcon(item.muscleGroup),
                  color: ProfileColors.dark,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.labelLg.copyWith(
                        color: ProfileColors.dark,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          '${item.sets} sets x ${item.reps} reps',
                          style: AppTextStyles.bodyMd.copyWith(
                            color: ProfileColors.mid,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: ProfileColors.background,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: ProfileColors.border),
                          ),
                          child: Text(
                            item.muscleGroup.label,
                            style: AppTextStyles.labelSm.copyWith(
                              color: ProfileColors.mid,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              if (onToggle != null) ...[
                const SizedBox(width: 10),
                _TileCheckmarkIndicator(isChecked: isChecked),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _TileCheckmarkIndicator extends StatelessWidget {
  final bool isChecked;

  const _TileCheckmarkIndicator({required this.isChecked});

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOut,
      width: 26,
      height: 26,
      decoration: BoxDecoration(
        color: isChecked ? ProfileColors.accent : ProfileColors.background,
        shape: BoxShape.circle,
        border: Border.all(
          color: isChecked ? ProfileColors.accent : ProfileColors.border,
          width: 1.5,
        ),
      ),
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 220),
        switchInCurve: Curves.easeOutBack,
        switchOutCurve: Curves.easeIn,
        transitionBuilder: (child, anim) => ScaleTransition(
          scale: anim,
          child: FadeTransition(opacity: anim, child: child),
        ),
        child: isChecked
            ? const Icon(
                Icons.check_rounded,
                key: ValueKey('checked'),
                size: 16,
                color: ProfileColors.dark,
              )
            : const SizedBox.shrink(key: ValueKey('unchecked')),
      ),
    );
  }
}
