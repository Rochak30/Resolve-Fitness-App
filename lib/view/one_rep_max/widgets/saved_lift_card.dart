// Owner: Rochak

import 'package:flutter/material.dart';
import 'package:resolve/core/app_colors.dart';
import 'package:resolve/model/one_rep_max.dart';
import 'package:resolve/view/workout/widgets/format_kg.dart';

// One saved lift. Tapping it shows its working weights again.
class SavedLiftCard extends StatelessWidget {
  final OneRepMaxRecord record;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const SavedLiftCard({
    super.key,
    required this.record,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 8, 4, 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            // ---------- Lift and set ----------
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    record.lift.label,
                    style: const TextStyle(
                      color: AppColors.textDark,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${formatKg(record.kg)} kg × ${record.reps}',
                    style: const TextStyle(color: AppColors.grey, fontSize: 12),
                  ),
                ],
              ),
            ),

            // ---------- One-rep max ----------
            Text(
              '${formatKg(double.parse(record.oneRepMax.toStringAsFixed(1)))} kg',
              style: const TextStyle(
                color: AppColors.green,
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
            IconButton(
              onPressed: onDelete,
              tooltip: 'Remove ${record.lift.label}',
              icon: const Icon(Icons.delete_outline, size: 20),
              color: AppColors.grey,
            ),
          ],
        ),
      ),
    );
  }
}
