// Owner: Rochak

import 'package:flutter/material.dart';
import 'package:resolve/core/app_colors.dart';
import 'package:resolve/model/one_rep_max.dart';
import 'package:resolve/view/workout/widgets/format_kg.dart';

// The estimate, the set it came from, and a button to keep it.
class OneRepMaxResultCard extends StatelessWidget {
  final OneRepMaxRecord record;
  final bool isSaved;
  final VoidCallback? onSave; // Empty while saving.

  const OneRepMaxResultCard({
    super.key,
    required this.record,
    required this.isSaved,
    required this.onSave,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.mint,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Text(
            'Estimated one-rep max • ${record.lift.label}',
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.textDark, fontSize: 13),
          ),
          const SizedBox(height: 4),
          Text(
            '${formatKg(double.parse(record.oneRepMax.toStringAsFixed(1)))} kg',
            style: const TextStyle(
              color: AppColors.green,
              fontSize: 36,
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(
            'From ${formatKg(record.kg)} kg × ${record.reps} '
            '${record.reps == 1 ? 'rep' : 'reps'}',
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.grey, fontSize: 12),
          ),
          const SizedBox(height: 10),
          TextButton.icon(
            onPressed: isSaved ? null : onSave,
            icon: Icon(isSaved ? Icons.check : Icons.bookmark_add_outlined),
            label: Text(isSaved ? 'Saved' : 'Save to my lifts'),
            style: TextButton.styleFrom(
              foregroundColor: AppColors.green,
              disabledForegroundColor: AppColors.green,
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
