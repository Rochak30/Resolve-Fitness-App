// Owner: Rochak

import 'package:flutter/material.dart';
import 'package:resolve/core/app_colors.dart';
import 'package:resolve/model/workout_exercise.dart';
import 'package:resolve/view/workout/widgets/format_kg.dart';
import 'package:resolve/view/workout/widgets/reps_and_effort.dart';
import 'package:resolve/view/workout/widgets/round_button.dart';

// The set being done now: its target and what was actually lifted.
class SetCard extends StatelessWidget {
  final WorkoutExercise exercise;
  final int currentSet;
  final double kg;
  final ValueChanged<double> onKgChange;
  final int reps;
  final ValueChanged<int> onRepsChange;
  final int rpe;
  final ValueChanged<int> onRpeSelected;

  const SetCard({
    super.key,
    required this.exercise,
    required this.currentSet,
    required this.kg,
    required this.onKgChange,
    required this.reps,
    required this.onRepsChange,
    required this.rpe,
    required this.onRpeSelected,
  });

  // Exercises such as dips use your own body, so the target has no weight.
  bool get _isBodyweight => exercise.targetKg == 0;

  String get _target => _isBodyweight
      ? 'Body weight × ${exercise.targetReps} reps'
      : '${formatKg(exercise.targetKg)} kg × ${exercise.targetReps} reps';

  String get _benchmark {
    if (_isBodyweight) return 'Body weight × ${exercise.benchmarkReps}';

    final String last =
        '${formatKg(exercise.benchmarkKg)} kg × ${exercise.benchmarkReps}';
    final double gain = exercise.targetKg - exercise.benchmarkKg;
    return gain > 0 ? '$last (+${formatKg(gain)} kg)' : last;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.teal, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ---------- Set number and circles ----------
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: AppColors.mint,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.fitness_center,
                      size: 14,
                      color: AppColors.green,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      'SET $currentSet OF ${exercise.sets}',
                      style: const TextStyle(
                        color: AppColors.green,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'ACTIVE FOCUS',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: AppColors.grey,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              Flexible(
                fit: FlexFit.loose,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (int set = 1; set <= exercise.sets; set++)
                        Padding(
                          padding: const EdgeInsets.only(left: 5),
                          child: CircleAvatar(
                            radius: 12,
                            backgroundColor: set <= currentSet
                                ? AppColors.green
                                : AppColors.background,
                            // Finished sets show a tick instead of their number.
                            child: set < currentSet
                                ? const Icon(
                                    Icons.check,
                                    size: 14,
                                    color: Colors.white,
                                  )
                                : Text(
                                    '$set',
                                    style: TextStyle(
                                      color: set == currentSet
                                          ? Colors.white
                                          : AppColors.grey,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // ---------- Target and benchmark ----------
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'TARGET PERFORMANCE',
                        style: TextStyle(color: AppColors.grey, fontSize: 10),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _target,
                        style: const TextStyle(
                          color: AppColors.textDark,
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const Text(
                        'BENCHMARK',
                        style: TextStyle(color: AppColors.grey, fontSize: 10),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _benchmark,
                        textAlign: TextAlign.end,
                        style: const TextStyle(
                          color: AppColors.green,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // ---------- Actual load ----------
          Text(
            _isBodyweight ? 'ADDED WEIGHT (KG)' : 'ACTUAL LOAD (KG)',
            style: const TextStyle(
              color: AppColors.textDark,
              fontSize: 12,
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(
            _isBodyweight
                ? 'Leave at 0 if you add no weight'
                : 'Total weight for ${exercise.equipment.toLowerCase()}',
            style: const TextStyle(color: AppColors.grey, fontSize: 11),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: RoundButton(label: '-5', onTap: () => onKgChange(-5)),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: RoundButton(
                  label: '-1.25',
                  onTap: () => onKgChange(-1.25),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                flex: 2,
                child: Container(
                  height: 48,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.mint,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      '${formatKg(kg)} KG',
                      style: const TextStyle(
                        color: AppColors.green,
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: RoundButton(
                  label: '+1.25',
                  onTap: () => onKgChange(1.25),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: RoundButton(label: '+5', onTap: () => onKgChange(5)),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // ---------- Repetitions and effort ----------
          RepsAndEffort(
            reps: reps,
            onRepsChange: onRepsChange,
            rpe: rpe,
            onRpeSelected: onRpeSelected,
          ),
        ],
      ),
    );
  }
}
