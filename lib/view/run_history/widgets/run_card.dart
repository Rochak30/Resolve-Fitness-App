// Owner: Rochak

import 'package:flutter/material.dart';
import 'package:resolve/core/app_colors.dart';
import 'package:resolve/core/run_calculator.dart';
import 'package:resolve/model/completed_run.dart';
import 'package:resolve/view/run/widgets/run_route_preview.dart';
import 'package:resolve/view/run_history/widgets/format_run.dart';
import 'package:resolve/view/workout_history/widgets/history_formatters.dart';

// One saved run in the list, with a small drawing of its route.
class RunCard extends StatelessWidget {
  final CompletedRun run;
  final bool hasRecord;
  final VoidCallback onTap;

  const RunCard({
    super.key,
    required this.run,
    required this.hasRecord,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppColors.border),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              // ---------- Route ----------
              SizedBox(
                width: 68,
                child: RunRoutePreview(
                  points: run.route,
                  height: 68,
                  strokeWidth: 2.5,
                  showEndpoints: false,
                  compact: true,
                ),
              ),
              const SizedBox(width: 12),

              // ---------- Distance, time and pace ----------
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${HistoryFormatters.formatGroupDate(run.startedAt)}, '
                      '${HistoryFormatters.formatTime(run.startedAt)}',
                      style: const TextStyle(
                        color: AppColors.grey,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${formatKm(run.distanceMeters)} km',
                      style: const TextStyle(
                        color: AppColors.textDark,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${formatRunTime(run.durationSeconds)}  •  '
                      '${RunCalculator.formatPace(run.avgPaceSecPerKm)} /km',
                      style: const TextStyle(
                        color: AppColors.slate,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),

              // ---------- Record ----------
              if (hasRecord)
                const Padding(
                  padding: EdgeInsets.only(left: 8),
                  child: Icon(
                    Icons.emoji_events,
                    color: AppColors.green,
                    size: 22,
                    semanticLabel: 'Personal record',
                  ),
                ),
              const Icon(Icons.chevron_right, color: AppColors.grey),
            ],
          ),
        ),
      ),
    );
  }
}
