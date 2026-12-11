// Owner: Nirajan

import 'package:flutter/material.dart';
import 'package:resolve/core/app_colors.dart';
import 'package:resolve/model/workout_program.dart';
import 'package:resolve/view/dashboard/widgets/info_chip.dart';

// The top of the page: the photo, the name and what the program is for.
class ProgramHeader extends StatelessWidget {
  final WorkoutProgram program;

  const ProgramHeader({super.key, required this.program});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ---------- Photo ----------
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Image.asset(
            program.imagePath,
            width: double.infinity,
            height: 180,
            fit: BoxFit.cover,
          ),
        ),
        const SizedBox(height: 16),

        // ---------- Name ----------
        Text(
          program.name,
          style: const TextStyle(
            color: AppColors.textDark,
            fontSize: 22,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 8),

        // ---------- Goal and level ----------
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            InfoChip(text: program.goal.label),
            InfoChip(text: program.level, isHighlighted: false),
          ],
        ),
        const SizedBox(height: 10),

        // ---------- Description ----------
        Text(
          program.description,
          style: const TextStyle(color: AppColors.grey, fontSize: 13),
        ),
      ],
    );
  }
}
