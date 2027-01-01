import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:resolve/core/app_routes.dart';
import 'package:resolve/core/app_text_styles.dart';
import 'package:resolve/model/completed_run.dart';
import 'package:resolve/view/profile/profile_colors.dart';
import 'package:resolve/view/run/widgets/run_insight_list.dart';
import 'package:resolve/view/run/widgets/run_map_view.dart';
import 'package:resolve/view/run/widgets/run_pace_chart.dart';
import 'package:resolve/view/run/widgets/run_replay_control.dart';
import 'package:resolve/view/run/widgets/run_split_table.dart';
import 'package:resolve/view/run/widgets/run_summary_header.dart';
import 'package:resolve/viewmodel/run_detail_viewmodel.dart';
import 'package:resolve/viewmodel/run_history_viewmodel.dart';

class RunDetailsScreen extends StatelessWidget {
  final CompletedRun? run;
  final String? runId;

  const RunDetailsScreen({
    super.key,
    this.run,
    this.runId,
  });

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<RunDetailViewModel>(
      create: (ctx) {
        final vm = RunDetailViewModel(
          historyViewModel: ctx.read<RunHistoryViewModel>(),
        );
        if (run != null) {
          vm.initWithRun(run!);
        } else if (runId != null && runId!.isNotEmpty) {
          vm.loadById(runId!);
        }
        return vm;
      },
      child: _RunDetailsBody(runId: runId),
    );
  }
}

class _RunDetailsBody extends StatelessWidget {
  final String? runId;

  const _RunDetailsBody({this.runId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ProfileColors.background,
      appBar: AppBar(
        backgroundColor: ProfileColors.dark,
        foregroundColor: Colors.white,
        elevation: 0,
        title: Text(
          'Run Details',
          style: AppTextStyles.headlineSm.copyWith(color: Colors.white),
        ),
      ),
      body: SafeArea(
        child: Consumer<RunDetailViewModel>(
          builder: (context, vm, _) {
            if (vm.isLoading) {
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const CircularProgressIndicator(color: ProfileColors.dark),
                    const SizedBox(height: 12),
                    Text(
                      'Loading run details...',
                      style: AppTextStyles.bodyMd.copyWith(
                        color: ProfileColors.mid,
                      ),
                    ),
                  ],
                ),
              );
            }

            if (vm.notSignedIn) {
              return _DetailStateCard(
                icon: Icons.lock_outline_rounded,
                title: 'Please log in',
                message: 'Sign in to view your recorded run details.',
                actionLabel: 'Log in',
                onAction: () =>
                    Navigator.of(context).pushNamed(AppRoutes.login),
              );
            }

            final currentRun = vm.run;
            if (currentRun == null) {
              return _DetailStateCard(
                icon: Icons.directions_run_rounded,
                title: 'Run unavailable',
                message: vm.errorMessage ?? 'This run could not be loaded.',
                actionLabel: runId != null ? 'Retry' : null,
                onAction:
                    runId != null ? () => vm.loadById(runId!) : null,
              );
            }

            final mapView = RunMapView(
              run: currentRun,
              selectedKm: vm.selectedKm,
              replayPoint: vm.replayPoint,
              colorForSplit: vm.paceColorForSplit,
              pointsForSplit: vm.pointsForSplit,
              onSelectKm: vm.selectKm,
            );

            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
              children: [
                RunSummaryHeader(run: currentRun),
                const SizedBox(height: 16),
                if (currentRun.id.isNotEmpty)
                  Hero(
                    tag: 'run-route-${currentRun.id}',
                    child: Material(
                      type: MaterialType.transparency,
                      child: mapView,
                    ),
                  )
                else
                  mapView,
                const SizedBox(height: 12),
                RunReplayControl(
                  isPlaying: vm.isReplaying,
                  progress: vm.replayProgress,
                  speed: vm.replaySpeed,
                  elapsedSeconds: vm.replayElapsedSeconds,
                  currentSplit: vm.replayCurrentSplit,
                  onTogglePlay: vm.toggleReplay,
                  onCycleSpeed: vm.cycleReplaySpeed,
                  onSeek: vm.seekReplay,
                ),
                const SizedBox(height: 20),
                Text(
                  'Per-kilometre splits',
                  style: AppTextStyles.headlineSm.copyWith(
                    color: ProfileColors.dark,
                  ),
                ),
                const SizedBox(height: 10),
                RunSplitTable(
                  run: currentRun,
                  selectedKm: vm.selectedKm,
                  onSelectKm: vm.selectKm,
                ),
                if (currentRun.splits.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  RunPaceChart(
                    run: currentRun,
                    selectedKm: vm.selectedKm,
                    onSelectKm: vm.selectKm,
                  ),
                ],
                if (vm.insights.isNotEmpty) ...[
                  const SizedBox(height: 20),
                  Text(
                    'Run insights',
                    style: AppTextStyles.headlineSm.copyWith(
                      color: ProfileColors.dark,
                    ),
                  ),
                  const SizedBox(height: 10),
                  RunInsightList(insights: vm.insights),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}

class _DetailStateCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  const _DetailStateCard({
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: ProfileColors.border),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 36, color: ProfileColors.dark),
              const SizedBox(height: 12),
              Text(
                title,
                style: AppTextStyles.headlineSm.copyWith(
                  color: ProfileColors.dark,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                message,
                textAlign: TextAlign.center,
                style: AppTextStyles.bodyMd.copyWith(color: ProfileColors.mid),
              ),
              if (actionLabel != null && onAction != null) ...[
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: onAction,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: ProfileColors.dark,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    actionLabel!,
                    style: AppTextStyles.labelLg.copyWith(color: Colors.white),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
