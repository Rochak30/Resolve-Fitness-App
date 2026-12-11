// Owner: Rochak

import 'package:flutter/material.dart';
import 'package:resolve/core/app_colors.dart';
import 'package:resolve/model/workout_program.dart';

// Four boxes, one for each goal. The picked one is filled green.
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
                child: Text(
                  goal.label,
                  style: TextStyle(
                    color: color,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Two rows of two boxes.
    return Column(
      children: [
        Row(
          children: [
            _goalBox(ProgramGoal.fatLoss),
            const SizedBox(width: 12),
            _goalBox(ProgramGoal.muscleGain),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            _goalBox(ProgramGoal.strength),
            const SizedBox(width: 12),
            _goalBox(ProgramGoal.endurance),
          ],
        ),
      ],
    );
  }
}
