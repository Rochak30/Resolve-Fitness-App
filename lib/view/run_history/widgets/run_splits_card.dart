// Owner: Rochak

import 'package:flutter/material.dart';
import 'package:resolve/core/app_colors.dart';
import 'package:resolve/core/run_calculator.dart';
import 'package:resolve/model/completed_run.dart';
import 'package:resolve/view/run_history/widgets/format_run.dart';

// The pace of every kilometre. The fastest full one is green.
class RunSplitsCard extends StatelessWidget {
  final CompletedRun run;

  const RunSplitsCard({super.key, required this.run});

  @override
  Widget build(BuildContext context) {
    final int? fastestKm = run.fastestSplit?.km;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          for (final RunSplit split in run.splits)
            _buildSplit(split, isFastest: split.km == fastestKm),
        ],
      ),
    );
  }

  // ---------- One kilometre ----------
  Widget _buildSplit(RunSplit split, {required bool isFastest}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              split.isPartial
                  ? 'Last ${formatKm(split.distanceMeters)} km'
                  : 'Kilometre ${split.km}',
              style: const TextStyle(color: AppColors.textDark, fontSize: 14),
            ),
          ),
          if (isFastest)
            const Padding(
              padding: EdgeInsets.only(right: 8),
              child: Icon(
                Icons.bolt,
                color: AppColors.green,
                size: 18,
                semanticLabel: 'Fastest kilometre',
              ),
            ),
          Text(
            '${RunCalculator.formatPace(split.paceSecPerKm)} /km',
            style: TextStyle(
              color: isFastest ? AppColors.green : AppColors.textDark,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
