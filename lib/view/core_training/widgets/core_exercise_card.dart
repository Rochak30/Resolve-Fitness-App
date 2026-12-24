// Owner: Aayusha

import 'package:flutter/material.dart';
import 'package:resolve/model/core_exercise.dart';
import 'package:resolve/view/core_training/core_theme.dart';

class CoreExerciseCard extends StatelessWidget {
  final CoreExercise exercise;
  final VoidCallback onTap;

  const CoreExerciseCard({
    super.key,
    required this.exercise,
    required this.onTap,
  });

  String get _subtitle => exercise.isTimed
      ? 'Hold ${exercise.seconds}s'
      : '${exercise.sets} x ${exercise.reps} reps';

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: CoreTheme.border),
        ),
        child: Row(
          children: [
            Container(
              height: 56,
              width: 56,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [CoreTheme.primary, CoreTheme.primaryLight],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                exercise.isTimed ? Icons.timer_outlined : Icons.fitness_center,
                color: Colors.white,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: CoreTheme.soft,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      exercise.level.toUpperCase(),
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: CoreTheme.primary,
                        letterSpacing: 0.6,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    exercise.name,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: CoreTheme.text,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _subtitle,
                    style: const TextStyle(
                      fontSize: 12,
                      color: CoreTheme.muted,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              height: 40,
              width: 40,
              decoration: BoxDecoration(
                color: exercise.isTimed ? CoreTheme.primary : CoreTheme.soft,
                shape: BoxShape.circle,
              ),
              child: Icon(
                exercise.isTimed
                    ? Icons.play_arrow_rounded
                    : Icons.chevron_right,
                color: exercise.isTimed ? Colors.white : CoreTheme.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}