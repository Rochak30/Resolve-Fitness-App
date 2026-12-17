// Owner: Rochak

import 'package:flutter/material.dart';
import 'package:resolve/core/app_colors.dart';
import 'package:resolve/model/workout_template.dart';
import 'package:resolve/view/dashboard/widgets/info_chip.dart';

// A short summary of one saved template, with Start, Edit and Delete.
class TemplateCard extends StatelessWidget {
  final WorkoutTemplate template;
  final VoidCallback onStart;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const TemplateCard({
    super.key,
    required this.template,
    required this.onStart,
    required this.onEdit,
    required this.onDelete,
  });

  // Writes "1 set" or "3 sets".
  String _count(int number, String word) {
    return number == 1 ? '$number $word' : '$number ${word}s';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ---------- Name and facts ----------
          Text(
            template.name,
            style: const TextStyle(
              color: AppColors.textDark,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${_count(template.exercises.length, 'exercise')} • '
            '${_count(template.totalSets, 'set')} • '
            '~${template.estimatedMinutes} min',
            style: const TextStyle(color: AppColors.grey, fontSize: 13),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final String muscle in template.muscles)
                InfoChip(text: muscle),
            ],
          ),
          const SizedBox(height: 12),

          // ---------- Actions ----------
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 44,
                  child: ElevatedButton(
                    onPressed: onStart,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.green,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Start',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                onPressed: onEdit,
                tooltip: 'Edit ${template.name}',
                icon: const Icon(Icons.edit_outlined),
                color: AppColors.green,
              ),
              IconButton(
                onPressed: onDelete,
                tooltip: 'Delete ${template.name}',
                icon: const Icon(Icons.delete_outline),
                color: AppColors.grey,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
