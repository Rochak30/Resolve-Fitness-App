// Owner: Rochak

import 'package:flutter/material.dart';
import 'package:resolve/core/app_colors.dart';

// The log button, skip button, interval timer shortcut and the next exercise.
class WorkoutBottomBar extends StatelessWidget {
  final int setNumber;
  final int restSeconds;
  final String? nextName; // Null on the last exercise.
  final VoidCallback onLogSet;
  final VoidCallback onSkipExercise;
  final VoidCallback onIntervalTimer;

  const WorkoutBottomBar({
    super.key,
    required this.setNumber,
    required this.restSeconds,
    required this.nextName,
    required this.onLogSet,
    required this.onSkipExercise,
    required this.onIntervalTimer,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // ---------- Log set and interval timer ----------
        Row(
          children: [
            Expanded(
              child: SizedBox(
                height: 52,
                child: ElevatedButton.icon(
                  onPressed: onLogSet,
                  icon: const Icon(Icons.check),
                  label: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      restSeconds > 0
                          ? 'LOG SET $setNumber & REST (${restSeconds}S) →'
                          : 'LOG SET $setNumber →',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.green,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            IconButton.outlined(
              onPressed: onIntervalTimer,
              tooltip: 'Interval timer',
              icon: const Icon(Icons.timer_outlined),
              style: IconButton.styleFrom(
                foregroundColor: AppColors.green,
                backgroundColor: Colors.white,
                side: const BorderSide(color: AppColors.border),
                fixedSize: const Size(52, 52),
                padding: EdgeInsets.zero,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),

        // ---------- Skip and up next ----------
        Row(
          children: [
            TextButton.icon(
              onPressed: onSkipExercise,
              icon: const Icon(Icons.skip_next, size: 18),
              label: const Text('Skip Exercise'),
              style: TextButton.styleFrom(foregroundColor: AppColors.grey),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Text(
                    'UP NEXT',
                    style: TextStyle(color: AppColors.grey, fontSize: 10),
                  ),
                  Text(
                    nextName ?? 'Finish',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.textDark,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}
