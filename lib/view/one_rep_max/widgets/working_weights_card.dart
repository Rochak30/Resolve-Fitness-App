// Owner: Rochak

import 'package:flutter/material.dart';
import 'package:resolve/core/app_colors.dart';
import 'package:resolve/model/one_rep_max.dart';
import 'package:resolve/view/workout/widgets/format_kg.dart';

// What to load on the bar for each share of the one-rep max.
class WorkingWeightsCard extends StatelessWidget {
  final double oneRepMax;

  const WorkingWeightsCard({super.key, required this.oneRepMax});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Working weights',
            style: TextStyle(
              color: AppColors.textDark,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Rounded to the nearest 2.5 kg.',
            style: TextStyle(color: AppColors.grey, fontSize: 12),
          ),
          const SizedBox(height: 8),
          for (final WorkingZone zone in workingZones) _row(zone),
        ],
      ),
    );
  }

  // ---------- One share of the max ----------
  Widget _row(WorkingZone zone) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Text(
              '${zone.percent}%',
              style: const TextStyle(
                color: AppColors.green,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              '${formatKg(workingWeight(oneRepMax, zone.percent))} kg',
              style: const TextStyle(
                color: AppColors.textDark,
                fontSize: 14,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          Expanded(
            flex: 4,
            child: Text(
              '${zone.reps} reps • ${zone.purpose}',
              textAlign: TextAlign.end,
              style: const TextStyle(color: AppColors.grey, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}
