import 'package:flutter/material.dart';
import 'package:resolve/core/app_text_styles.dart';
import 'package:resolve/model/completed_workout.dart';
import 'package:resolve/view/profile/profile_colors.dart';
import 'package:resolve/view/workout_history/widgets/history_formatters.dart';

class HistoryWorkoutCard extends StatefulWidget {
  final CompletedWorkout workout;
  final VoidCallback onTap;

  const HistoryWorkoutCard({
    super.key,
    required this.workout,
    required this.onTap,
  });

  @override
  State<HistoryWorkoutCard> createState() => _HistoryWorkoutCardState();
}

class _HistoryWorkoutCardState extends State<HistoryWorkoutCard> {
  bool _isPressed = false;

  void _setPressed(bool value) {
    if (_isPressed == value) return;
    setState(() => _isPressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final workout = widget.workout;
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    final heroTag = HistoryFormatters.heroTagForWorkout(
      workout.id,
      workout.date,
    );

    return AnimatedScale(
      scale: (!reduceMotion && _isPressed) ? 0.97 : 1.0,
      duration:
          reduceMotion ? Duration.zero : const Duration(milliseconds: 120),
      curve: Curves.easeOutCubic,
      child: GestureDetector(
        onTapDown: (_) => _setPressed(true),
        onTapUp: (_) => _setPressed(false),
        onTapCancel: () => _setPressed(false),
        onTap: widget.onTap,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: ProfileColors.border),
            boxShadow: [
              BoxShadow(
                color: ProfileColors.dark.withValues(alpha: 0.06),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Hero(
                    tag: heroTag,
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: ProfileColors.accent.withValues(alpha: 0.22),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        HistoryFormatters.trainingTypeIcon(
                          workout.trainingType,
                        ),
                        color: ProfileColors.dark,
                        size: 22,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          workout.title,
                          style: AppTextStyles.headlineSm.copyWith(
                            color: ProfileColors.dark,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${HistoryFormatters.formatShortDate(workout.date)} • '
                          '${HistoryFormatters.formatTime(workout.date)}',
                          style: AppTextStyles.bodySm.copyWith(
                            color: ProfileColors.mid,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: ProfileColors.background,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: ProfileColors.border),
                    ),
                    child: Text(
                      HistoryFormatters.trainingTypeLabel(workout.trainingType),
                      style: AppTextStyles.labelSm.copyWith(
                        color: ProfileColors.mid,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              const Divider(height: 1, color: ProfileColors.border),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Wrap(
                      spacing: 12,
                      runSpacing: 6,
                      children: [
                        _MetaItem(
                          icon: Icons.schedule_outlined,
                          label: HistoryFormatters.formatDuration(
                            workout.durationSeconds,
                          ),
                        ),
                        _MetaItem(
                          icon: Icons.fitness_center_outlined,
                          label:
                              '${workout.exerciseCount} ${workout.exerciseCount == 1 ? 'exercise' : 'exercises'}',
                        ),
                        _MetaItem(
                          icon: Icons.layers_outlined,
                          label:
                              '${workout.totalSets} ${workout.totalSets == 1 ? 'set' : 'sets'}',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'View Details',
                        style: AppTextStyles.labelMd.copyWith(
                          color: ProfileColors.dark,
                        ),
                      ),
                      const SizedBox(width: 2),
                      const Icon(
                        Icons.chevron_right_rounded,
                        size: 18,
                        color: ProfileColors.dark,
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MetaItem extends StatelessWidget {
  final IconData icon;
  final String label;

  const _MetaItem({
    required this.icon,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: ProfileColors.mid),
        const SizedBox(width: 4),
        Text(
          label,
          style: AppTextStyles.bodySm.copyWith(
            color: ProfileColors.mid,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
