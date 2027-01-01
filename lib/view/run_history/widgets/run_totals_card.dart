// Owner: Rochak

import 'package:flutter/material.dart';
import 'package:resolve/core/app_colors.dart';
import 'package:resolve/core/run_calculator.dart';
import 'package:resolve/view/run_history/widgets/format_run.dart';
import 'package:resolve/view/run_history/widgets/run_stat.dart';

// The totals of the chosen period: distance, runs, time and average pace.
class RunTotalsCard extends StatelessWidget {
  final double distanceMeters;
  final int runCount;
  final int totalSeconds;
  final double paceSecPerKm;

  const RunTotalsCard({
    super.key,
    required this.distanceMeters,
    required this.runCount,
    required this.totalSeconds,
    required this.paceSecPerKm,
  });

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
        children: [
          // ---------- Distance ----------
          Text(
            '${formatKm(distanceMeters)} km',
            style: const TextStyle(
              color: AppColors.green,
              fontSize: 32,
              fontWeight: FontWeight.w800,
            ),
          ),
          const Text(
            'Total distance',
            style: TextStyle(color: AppColors.grey, fontSize: 13),
          ),
          const SizedBox(height: 16),

          // ---------- Runs, time and pace ----------
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: RunStat(value: '$runCount', label: 'Runs')),
              Expanded(
                child: RunStat(
                  value: formatRunTime(totalSeconds),
                  label: 'Time',
                ),
              ),
              Expanded(
                child: RunStat(
                  value: RunCalculator.formatPace(paceSecPerKm),
                  label: 'Avg pace /km',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
