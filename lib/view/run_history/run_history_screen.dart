// Owner: Rochak
// US-7.3 Run history.

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:resolve/core/app_colors.dart';
import 'package:resolve/core/app_routes.dart';
import 'package:resolve/model/completed_run.dart';
import 'package:resolve/model/run_period.dart';
import 'package:resolve/model/run_records.dart';
import 'package:resolve/view/dashboard/widgets/section_header.dart';
import 'package:resolve/view/run_history/widgets/run_card.dart';
import 'package:resolve/view/run_history/widgets/run_records_card.dart';
import 'package:resolve/view/run_history/widgets/run_totals_card.dart';
import 'package:resolve/view/run_history/widgets/weekly_distance_chart.dart';
import 'package:resolve/viewmodel/run_history_viewmodel.dart';

// Every saved run, with totals, a weekly chart and personal records.
class RunHistoryScreen extends StatefulWidget {
  const RunHistoryScreen({super.key});

  @override
  State<RunHistoryScreen> createState() => _RunHistoryScreenState();
}

class _RunHistoryScreenState extends State<RunHistoryScreen> {
  // ---------- Load the saved runs ----------
  @override
  void initState() {
    super.initState();
    // Waits for the first frame, so the screen is ready to be updated.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<RunHistoryViewModel>().load();
    });
  }

  // ---------- Actions ----------
  Future<void> _startRun() async {
    await Navigator.pushNamed(context, AppRoutes.runTracker);
    if (!mounted) return;
    // A new run may have been saved.
    context.read<RunHistoryViewModel>().load();
  }

  Future<void> _openRun(CompletedRun run) async {
    final Object? delete = await Navigator.pushNamed(
      context,
      AppRoutes.runDetails,
      arguments: run,
    );
    if (delete != true || !mounted) return;
    await _deleteRun(run);
  }

  Future<void> _deleteRun(CompletedRun run) async {
    final RunHistoryViewModel viewModel = context.read<RunHistoryViewModel>();
    await viewModel.deleteRun(run.id);
    if (!mounted) return;

    final bool failed = viewModel.errorMessage != null;
    // The run is back in the list, so only the message is needed.
    if (failed) viewModel.clearError();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(failed ? 'Could not delete the run.' : 'Run deleted'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final RunHistoryViewModel viewModel = context.watch<RunHistoryViewModel>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.textDark,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: const Text(
          'Run history',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _startRun,
        backgroundColor: AppColors.green,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.directions_run),
        label: const Text('Start a run'),
      ),
      body: _buildBody(viewModel),
    );
  }

  // ---------- Page content ----------
  Widget _buildBody(RunHistoryViewModel viewModel) {
    if (viewModel.isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.green),
      );
    }

    if (viewModel.errorMessage != null) {
      return _buildMessage(
        icon: Icons.cloud_off_outlined,
        title: viewModel.notSignedIn
            ? 'Please log in to view your runs.'
            : 'Could not load your runs.',
        action: TextButton(
          onPressed: viewModel.load,
          child: const Text('Try again'),
        ),
      );
    }

    if (viewModel.runs.isEmpty) {
      return _buildMessage(
        icon: Icons.directions_run,
        title: 'No runs yet',
        details: 'Runs you save with the tracker show up here.',
      );
    }

    final List<CompletedRun> runs = viewModel.periodRuns;
    final RunRecords records = viewModel.records;

    return ListView(
      // Leaves room at the bottom for the button.
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
      children: [
        // ---------- Totals ----------
        _buildPeriodChips(viewModel),
        const SizedBox(height: 12),
        RunTotalsCard(
          distanceMeters: viewModel.periodDistanceMeters,
          runCount: runs.length,
          totalSeconds: viewModel.periodSeconds,
          paceSecPerKm: viewModel.periodPaceSecPerKm,
        ),
        const SizedBox(height: 24),

        // ---------- Weekly chart ----------
        const SectionHeader(title: 'Weekly distance', actionText: 'km'),
        const SizedBox(height: 12),
        WeeklyDistanceChart(weeks: viewModel.weeks),
        const SizedBox(height: 24),

        // ---------- Personal records ----------
        const SectionHeader(title: 'Personal records', actionText: 'All time'),
        const SizedBox(height: 12),
        RunRecordsCard(records: records, onOpenRun: _openRun),
        const SizedBox(height: 24),

        // ---------- Runs ----------
        SectionHeader(title: 'Runs', actionText: viewModel.period.label),
        const SizedBox(height: 12),
        if (runs.isEmpty)
          const Text(
            'No runs in this period.',
            style: TextStyle(color: AppColors.grey, fontSize: 13),
          ),
        for (final CompletedRun run in runs)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: RunCard(
              run: run,
              hasRecord: records.heldBy(run).isNotEmpty,
              onTap: () => _openRun(run),
            ),
          ),
      ],
    );
  }

  // ---------- Period ----------
  Widget _buildPeriodChips(RunHistoryViewModel viewModel) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final RunPeriod period in RunPeriod.values)
          ChoiceChip(
            label: Text(period.label),
            selected: period == viewModel.period,
            showCheckmark: false,
            backgroundColor: Colors.white,
            selectedColor: AppColors.green,
            side: BorderSide(
              color: period == viewModel.period
                  ? AppColors.green
                  : AppColors.border,
            ),
            labelStyle: TextStyle(
              color: period == viewModel.period
                  ? Colors.white
                  : AppColors.textDark,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
            onSelected: (_) => viewModel.selectPeriod(period),
          ),
      ],
    );
  }

  // ---------- Empty and error message ----------
  Widget _buildMessage({
    required IconData icon,
    required String title,
    String? details,
    Widget? action,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48, color: AppColors.slate),
            const SizedBox(height: 12),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.textDark,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            if (details != null) ...[
              const SizedBox(height: 4),
              Text(
                details,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.grey, fontSize: 13),
              ),
            ],
            if (action != null) ...[const SizedBox(height: 8), action],
          ],
        ),
      ),
    );
  }
}
