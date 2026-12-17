// Owner: Rochak

import 'package:flutter/material.dart';
import 'package:resolve/core/app_colors.dart';
import 'package:resolve/model/workout_session.dart';
import 'package:resolve/view/workout/widgets/format_kg.dart';

// A short list of the sets already logged for this exercise.
class LoggedSets extends StatelessWidget {
  final List<SetLog> sets;

  // True for exercises that use body weight instead of a barbell or machine.
  final bool isBodyweight;

  const LoggedSets({super.key, required this.sets, this.isBodyweight = false});

  String _summary(SetLog set) {
    final String repsAndEffort = '${set.reps} reps, RPE ${set.rpe}';
    if (!isBodyweight) {
      return '${formatKg(set.kg)} kg × $repsAndEffort';
    }
    if (set.kg > 0) {
      return 'Bodyweight + ${formatKg(set.kg)} kg × $repsAndEffort';
    }
    return 'Bodyweight × $repsAndEffort';
  }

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
                    'Set ${i + 1}: ${_summary(sets[i])}',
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
