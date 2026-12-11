// Owner: Nirajan

import 'package:flutter/material.dart';
import 'package:resolve/core/app_colors.dart';
import 'package:resolve/model/workout_program.dart';

// Three small boxes: how long the program is, how often and for how long.
class ProgramFacts extends StatelessWidget {
  final WorkoutProgram program;

  const ProgramFacts({super.key, required this.program});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _FactBox(value: '${program.weeks}', label: 'weeks'),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _FactBox(
            value: '${program.daysPerWeek}',
            label: 'days a week',
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _FactBox(value: '${program.minutes}', label: 'min a workout'),
        ),
      ],
    );
  }
}

// One box with a big number and a small label under it.
class _FactBox extends StatelessWidget {
  final String value;
  final String label;

  const _FactBox({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(
              color: AppColors.textDark,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.grey, fontSize: 12),
          ),
        ],
      ),
    );
  }
}
