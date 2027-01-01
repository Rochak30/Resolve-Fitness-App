// Owner: Rochak
// US-7.3 Run history.

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:resolve/core/app_colors.dart';
import 'package:resolve/core/run_calculator.dart';
import 'package:resolve/model/completed_run.dart';
import 'package:resolve/view/run/widgets/run_route_preview.dart';
import 'package:resolve/view/run_history/widgets/format_run.dart';
import 'package:resolve/view/run_history/widgets/run_splits_card.dart';
import 'package:resolve/view/run_history/widgets/run_stat.dart';
import 'package:resolve/view/workout_history/widgets/history_formatters.dart';
import 'package:resolve/viewmodel/run_history_viewmodel.dart';

// One saved run: its route, numbers, records and kilometres.
// Closes with true when the user wants the run deleted.
class RunDetailsScreen extends StatelessWidget {
  final CompletedRun run;

  const RunDetailsScreen({super.key, required this.run});

  // ---------- Ask before deleting ----------
  Future<void> _confirmDelete(BuildContext context) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete this run?'),
        content: const Text(
          'It is removed from your totals and personal records.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Keep'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final RunHistoryViewModel viewModel = context.watch<RunHistoryViewModel>();
    final List<String> held = viewModel.records.heldBy(run);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.textDark,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: const Text(
          'Run details',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
        actions: [
          IconButton(
            onPressed: () => _confirmDelete(context),
            tooltip: 'Delete run',
            icon: const Icon(Icons.delete_outline),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ---------- Distance and date ----------
            Text(
              '${formatKm(run.distanceMeters)} km',
              style: const TextStyle(
                color: AppColors.textDark,
                fontSize: 28,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              '${HistoryFormatters.formatShortDate(run.startedAt)}, '
              '${HistoryFormatters.formatTime(run.startedAt)}',
              style: const TextStyle(color: AppColors.grey, fontSize: 13),
            ),
            const SizedBox(height: 16),

            // ---------- Route ----------
            if (run.route.length < 2)
              const Text(
                'No route was saved for this run.',
                style: TextStyle(color: AppColors.grey, fontSize: 13),
              )
            else
              RunRoutePreview(points: run.route, height: 240),
            const SizedBox(height: 16),

            // ---------- Numbers ----------
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: RunStat(
                      value: formatRunTime(run.durationSeconds),
                      label: 'Time',
                    ),
                  ),
                  Expanded(
                    child: RunStat(
                      value: RunCalculator.formatPace(run.avgPaceSecPerKm),
                      label: 'Avg pace /km',
                    ),
                  ),
                ],
              ),
            ),

            // ---------- Records ----------
            if (held.isNotEmpty) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.mint,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.emoji_events, color: AppColors.green),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Personal record: ${held.join(', ')}',
                        style: const TextStyle(
                          color: AppColors.green,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            // ---------- Kilometres ----------
            if (run.splits.isNotEmpty) ...[
              const SizedBox(height: 24),
              const Text(
                'Pace per kilometre',
                style: TextStyle(
                  color: AppColors.textDark,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              RunSplitsCard(run: run),
            ],
          ],
        ),
      ),
    );
  }
}
