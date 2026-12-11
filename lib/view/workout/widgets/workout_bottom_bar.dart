// Owner: Rochak

import 'package:flutter/material.dart';
import 'package:resolve/core/app_colors.dart';

// The log button, skip button and the name of the next exercise.
class WorkoutBottomBar extends StatelessWidget {
  final int setNumber;
  final int restSeconds;
  final String? nextName; // Null on the last exercise.
  final VoidCallback onLogSet;
  final VoidCallback onSkipExercise;

  const WorkoutBottomBar({
    super.key,
    required this.setNumber,
    required this.restSeconds,
    required this.nextName,
    required this.onLogSet,
    required this.onSkipExercise,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // ---------- Log set ----------
        SizedBox(
          width: double.infinity,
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
