// Owner: Rochak

import 'package:flutter/material.dart';
import 'package:resolve/core/app_colors.dart';
import 'package:resolve/model/workout_program.dart';

// Six boxes, one for each goal. The picked one is filled green.
class GoalSelector extends StatelessWidget {
  final ProgramGoal selected;
  final ValueChanged<ProgramGoal> onSelected;

  const GoalSelector({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  IconData _icon(ProgramGoal goal) {
    switch (goal) {
      case ProgramGoal.fatLoss:
        return Icons.local_fire_department_outlined;
      case ProgramGoal.muscleGain:
        return Icons.fitness_center;
      case ProgramGoal.strength:
        return Icons.bolt;
      case ProgramGoal.endurance:
        return Icons.directions_run;
      case ProgramGoal.powerlifting:
        return Icons.emoji_events_outlined;
      case ProgramGoal.bodybuilding:
        return Icons.accessibility_new;
    }
  }

  // ---------- One box ----------
  Widget _goalBox(ProgramGoal goal) {
    final bool isSelected = goal == selected;
    final Color color = isSelected ? Colors.white : AppColors.textDark;

    return Expanded(
      child: GestureDetector(
        onTap: () => onSelected(goal),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.green : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected ? AppColors.green : AppColors.border,
            ),
          ),
          child: Row(
            children: [
              Icon(_icon(goal), size: 20, color: color),
              const SizedBox(width: 8),
              Expanded(
                // Shrinks a long name on a narrow phone, so it is never
                // broken in the middle of the word.
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    goal.label,
                    style: TextStyle(
                      color: color,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ---------- One row ----------
  // Both boxes are as tall as each other, even when one name is shrunk.
  Widget _goalRow(ProgramGoal left, ProgramGoal right) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _goalBox(left),
          const SizedBox(width: 12),
          _goalBox(right),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Three rows of two boxes.
    return Column(
      children: [
        _goalRow(ProgramGoal.fatLoss, ProgramGoal.muscleGain),
        const SizedBox(height: 12),
        _goalRow(ProgramGoal.strength, ProgramGoal.endurance),
        const SizedBox(height: 12),
        _goalRow(ProgramGoal.powerlifting, ProgramGoal.bodybuilding),
      ],
    );
  }
}
