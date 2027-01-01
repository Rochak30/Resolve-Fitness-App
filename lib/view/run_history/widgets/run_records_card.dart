// Owner: Rochak

import 'package:flutter/material.dart';
import 'package:resolve/core/app_colors.dart';
import 'package:resolve/model/completed_run.dart';
import 'package:resolve/model/run_records.dart';
import 'package:resolve/view/run_history/widgets/format_run.dart';
import 'package:resolve/view/workout_history/widgets/history_formatters.dart';

// The personal records. Tapping one opens the run it was set on.
class RunRecordsCard extends StatelessWidget {
  final RunRecords records;
  final ValueChanged<CompletedRun> onOpenRun;

  const RunRecordsCard({
    super.key,
    required this.records,
    required this.onOpenRun,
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
      child: Column(
        children: [
          _buildRecord(
            icon: Icons.route_outlined,
            title: 'Longest run',
            record: records.longestDistance,
            value: (meters) => '${formatKm(meters)} km',
            hint: 'Save a run to set this',
          ),
          const Divider(height: 1, color: AppColors.border),
          _buildRecord(
            icon: Icons.schedule,
            title: 'Longest time',
            record: records.longestTime,
            value: (seconds) => formatRunTime(seconds.round()),
            hint: 'Save a run to set this',
          ),
          const Divider(height: 1, color: AppColors.border),
          _buildRecord(
            icon: Icons.bolt,
            title: 'Fastest 1 km',
            record: records.fastestKm,
            value: (seconds) => formatRunTime(seconds.round()),
            hint: 'Run at least 1 km to set this',
          ),
          const Divider(height: 1, color: AppColors.border),
          _buildRecord(
            icon: Icons.emoji_events_outlined,
            title: 'Fastest 5 km',
            record: records.fastest5Km,
            value: (seconds) => formatRunTime(seconds.round()),
            hint: 'Run at least 5 km to set this',
          ),
        ],
      ),
    );
  }

  // ---------- One record ----------
  Widget _buildRecord({
    required IconData icon,
    required String title,
    required RunRecord? record,
    required String Function(double) value,
    required String hint,
  }) {
    return ListTile(
      onTap: record == null ? null : () => onOpenRun(record.run),
      leading: Icon(icon, color: AppColors.green),
      title: Text(
        title,
        style: const TextStyle(
          color: AppColors.textDark,
          fontSize: 15,
          fontWeight: FontWeight.w700,
        ),
      ),
      subtitle: Text(
        record == null
            ? hint
            : HistoryFormatters.formatGroupDate(record.run.startedAt),
        style: const TextStyle(color: AppColors.grey, fontSize: 12),
      ),
      trailing: record == null
          ? null
          : Text(
              value(record.value),
              style: const TextStyle(
                color: AppColors.green,
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
    );
  }
}
