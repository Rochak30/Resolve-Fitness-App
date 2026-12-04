// Owner: Rochak

import 'package:flutter/material.dart';
import 'package:resolve/core/app_colors.dart';
import 'package:resolve/model/workout_session.dart';
import 'package:resolve/view/workout/widgets/format_kg.dart';

// A short list of the sets already logged for this exercise.
class LoggedSets extends StatelessWidget {
  final List<SetLog> sets;

  const LoggedSets({super.key, required this.sets});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (int i = 0; i < sets.length; i++)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Row(
              children: [
                const Icon(
                  Icons.check_circle,
                  size: 18,
                  color: AppColors.green,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Set ${i + 1}: ${formatKg(sets[i].kg)} kg × '
                    '${sets[i].reps} reps, RPE ${sets[i].rpe}',
                    style: const TextStyle(
                      color: AppColors.textDark,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
