// Owner: Rochak

import 'package:flutter/material.dart';
import 'package:resolve/core/app_colors.dart';
import 'package:resolve/view/workout/widgets/round_button.dart';

// Repetitions completed and how hard the set felt (RPE).
class RepsAndEffort extends StatelessWidget {
  final int reps;
  final ValueChanged<int> onRepsChange;
  final int rpe;
  final ValueChanged<int> onRpeSelected;

  const RepsAndEffort({
    super.key,
    required this.reps,
    required this.onRepsChange,
    required this.rpe,
    required this.onRpeSelected,
  });

  // Explains the number in words, for people new to RPE.
  String get _effortHint {
    if (rpe == 7) return '7: you could do about 3 more reps';
    if (rpe == 8) return '8: you could do about 2 more reps';
    if (rpe == 9) return '9: you could do about 1 more rep';
    return '10: you could not do another rep';
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ---------- Repetitions ----------
        const Text(
          'REPETITIONS COMPLETED',
          style: TextStyle(
            color: AppColors.textDark,
            fontSize: 12,
            fontWeight: FontWeight.w800,
          ),
        ),
        const Text(
          'Count only full reps, all the way up and down',
          style: TextStyle(color: AppColors.grey, fontSize: 11),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            SizedBox(
              width: 56,
              child: RoundButton(label: '−', onTap: () => onRepsChange(-1)),
            ),
            Expanded(
              child: Text(
                '$reps REPS',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.textDark,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            SizedBox(
              width: 56,
              child: RoundButton(label: '+', onTap: () => onRepsChange(1)),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // ---------- Effort ----------
        const Text(
          'EFFORT (RPE)',
          style: TextStyle(
            color: AppColors.textDark,
            fontSize: 12,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            for (final int value in [7, 8, 9, 10])
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: ChoiceChip(
                    label: SizedBox(
                      width: double.infinity,
                      child: Text('$value', textAlign: TextAlign.center),
                    ),
                    labelPadding: EdgeInsets.zero,
                    selected: rpe == value,
                    onSelected: (_) => onRpeSelected(value),
                    showCheckmark: false,
                    selectedColor: AppColors.green,
                    backgroundColor: Colors.white,
                    labelStyle: TextStyle(
                      color: rpe == value ? Colors.white : AppColors.textDark,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          _effortHint,
          style: const TextStyle(color: AppColors.grey, fontSize: 11),
        ),
      ],
    );
  }
}
