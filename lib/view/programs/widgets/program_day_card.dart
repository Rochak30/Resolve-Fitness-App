// Owner: Nirajan

import 'package:flutter/material.dart';
import 'package:resolve/core/app_colors.dart';
import 'package:resolve/model/workout_program.dart';
import 'package:resolve/model/workout_session.dart';

// One day of the week: the workout and its exercises, or a rest day.
class ProgramDayCard extends StatelessWidget {
  final ProgramDay day;
  final VoidCallback? onOpen; // Empty when the day cannot be opened.

  const ProgramDayCard({super.key, required this.day, this.onOpen});

  @override
  Widget build(BuildContext context) {
    final WorkoutSession? workout = day.workout;

    return GestureDetector(
      onTap: onOpen,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            // ---------- Day ----------
            Container(
              width: 48,
              height: 48,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: workout == null ? AppColors.background : AppColors.mint,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                day.day,
                style: TextStyle(
                  color: workout == null ? AppColors.grey : AppColors.green,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(width: 12),

            // ---------- Workout ----------
            Expanded(
              child: workout == null
                  ? const Text(
                      'Rest day',
                      style: TextStyle(color: AppColors.grey, fontSize: 13),
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          workout.title,
                          style: const TextStyle(
                            color: AppColors.textDark,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          workout.exercises
                              .map((exercise) => exercise.name)
                              .join(', '),
                          style: const TextStyle(
                            color: AppColors.grey,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
            ),

            // ---------- Open ----------
            if (onOpen != null) ...[
              const SizedBox(width: 8),
              const Icon(
                Icons.play_circle_fill,
                size: 32,
                color: AppColors.green,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
