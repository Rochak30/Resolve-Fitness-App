import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:resolve/core/app_routes.dart';
import 'package:resolve/core/app_text_styles.dart';
import 'package:resolve/core/run_calculator.dart';
import 'package:resolve/model/completed_run.dart';
import 'package:resolve/view/profile/profile_colors.dart';
import 'package:resolve/view/run/widgets/run_controls.dart';
import 'package:resolve/view/run/widgets/run_gps_badge.dart';
import 'package:resolve/view/run/widgets/run_live_stats.dart';
import 'package:resolve/view/run/widgets/run_permission_gate.dart';
import 'package:resolve/view/run/widgets/run_route_preview.dart';
import 'package:resolve/viewmodel/run_tracker_viewmodel.dart';

class RunTrackerScreen extends StatefulWidget {
  const RunTrackerScreen({super.key});

  @override
  State<RunTrackerScreen> createState() => _RunTrackerScreenState();
}

class _RunTrackerScreenState extends State<RunTrackerScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<RunTrackerViewModel>().prepare();
    });
  }

  String _formatClock(int totalSeconds) {
    final hours = totalSeconds ~/ 3600;
    final minutes = (totalSeconds % 3600) ~/ 60;
    final seconds = totalSeconds % 60;
    final mm = minutes.toString().padLeft(2, '0');
    final ss = seconds.toString().padLeft(2, '0');
    if (hours > 0) return '$hours:$mm:$ss';
    return '$mm:$ss';
  }

  Future<void> _handleFinish(RunTrackerViewModel vm) async {
    final saved = await vm.finish();
    if (!mounted || saved == null) return;
    await _showRunSavedSheet(saved);
  }

  Future<void> _showRunSavedSheet(CompletedRun run) {
    final distanceKm = (run.distanceMeters / 1000.0).toStringAsFixed(2);
    final durationText = _formatClock(run.durationSeconds);
    final paceText = RunCalculator.formatPace(run.avgPaceSecPerKm);

    return showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: ProfileColors.accent.withValues(alpha: 0.25),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check_rounded,
                    size: 26,
                    color: ProfileColors.dark,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Run saved',
                  style: AppTextStyles.headlineSm.copyWith(
                    color: ProfileColors.dark,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Your route and per-kilometre splits have been recorded.',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.bodySm.copyWith(
                    color: ProfileColors.mid,
                  ),
                ),
                const SizedBox(height: 18),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    color: ProfileColors.background,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: ProfileColors.border),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: _SavedMetric(
                          label: 'DISTANCE',
                          value: '$distanceKm km',
                        ),
                      ),
                      Container(
                        width: 1,
                        height: 32,
                        color: ProfileColors.border,
                      ),
                      Expanded(
                        child: _SavedMetric(
                          label: 'TIME',
                          value: durationText,
                        ),
                      ),
                      Container(
                        width: 1,
                        height: 32,
                        color: ProfileColors.border,
                      ),
                      Expanded(
                        child: _SavedMetric(
                          label: 'AVG PACE',
                          value: '$paceText /km',
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: () => Navigator.of(sheetContext).pop(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: ProfileColors.dark,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: Text(
                      'Close',
                      style: AppTextStyles.labelLg.copyWith(
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () => _openHistory(sheetContext),
                  child: Text(
                    'View run history',
                    style: AppTextStyles.labelLg.copyWith(
                      color: ProfileColors.dark,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // Opens the history in place of the tracker (Rochak, US-7.3).
  void _openHistory(BuildContext sheetContext) {
    Navigator.of(sheetContext).pop();
    Navigator.of(context).pushNamedAndRemoveUntil(
      AppRoutes.runHistory,
      (route) =>
          route.settings.name != AppRoutes.runTracker &&
          route.settings.name != AppRoutes.runHistory,
    );
  }

  bool _isGateState(RunTrackerState state) {
    return state == RunTrackerState.needsRationale ||
        state == RunTrackerState.permissionDenied ||
        state == RunTrackerState.permissionDeniedForever ||
        state == RunTrackerState.locationServicesOff ||
        state == RunTrackerState.notSignedIn;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ProfileColors.background,
      appBar: AppBar(
        backgroundColor: ProfileColors.dark,
        foregroundColor: Colors.white,
        elevation: 0,
        title: Text(
          'Run Tracker',
          style: AppTextStyles.headlineSm.copyWith(color: Colors.white),
        ),
      ),
      body: SafeArea(
        child: Consumer<RunTrackerViewModel>(
          builder: (context, vm, _) {
            if (vm.state == RunTrackerState.idle) {
              return const Center(
                child: CircularProgressIndicator(color: ProfileColors.dark),
              );
            }

            if (_isGateState(vm.state)) {
              return RunPermissionGate(
                state: vm.state,
                onAllow: vm.requestPermission,
                onOpenSettings: () {
                  if (vm.state == RunTrackerState.locationServicesOff) {
                    vm.openLocationSettings();
                  } else {
                    vm.openAppSettings();
                  }
                },
                onRetryCheck: vm.prepare,
                onLogin: () => Navigator.of(context).pushNamed(AppRoutes.login),
              );
            }

            final statusLabel = switch (vm.state) {
              RunTrackerState.tracking => 'Recording run',
              RunTrackerState.paused => 'Run paused',
              RunTrackerState.saving => 'Saving run',
              _ => 'Ready to run',
            };

            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (vm.hasRecoverableRun) ...[
                    _RecoverableRunCard(
                      movingSeconds: vm.recoverableRun!.movingSeconds,
                      pointCount: vm.recoverableRun!.points.length,
                      onResume: vm.recoverUnfinished,
                      onDiscard: vm.dismissRecoverable,
                    ),
                    const SizedBox(height: 16),
                  ],
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          statusLabel,
                          style: AppTextStyles.headlineSm.copyWith(
                            color: ProfileColors.dark,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      RunGpsBadge(quality: vm.gpsQuality),
                    ],
                  ),
                  const SizedBox(height: 14),
                  RunRoutePreview(
                    points: vm.points,
                    height: 190,
                  ),
                  const SizedBox(height: 16),
                  RunLiveStats(
                    movingSeconds: vm.movingSeconds,
                    distanceMeters: vm.distanceMeters,
                    currentPaceSecPerKm: vm.currentPaceSecPerKm,
                    avgPaceSecPerKm: vm.avgPaceSecPerKm,
                  ),
                  if (vm.errorMessage != null) ...[
                    const SizedBox(height: 14),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: ProfileColors.border),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.info_outline_rounded,
                            size: 20,
                            color: ProfileColors.dark,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              vm.errorMessage!,
                              style: AppTextStyles.bodySm.copyWith(
                                color: ProfileColors.dark,
                              ),
                            ),
                          ),
                          IconButton(
                            onPressed: vm.clearError,
                            icon: const Icon(
                              Icons.close_rounded,
                              size: 18,
                              color: ProfileColors.mid,
                            ),
                            visualDensity: VisualDensity.compact,
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 20),
                  RunControls(
                    state: vm.state,
                    onStart: vm.start,
                    onPause: vm.pause,
                    onResume: vm.resume,
                    onFinish: () => _handleFinish(vm),
                    onDiscard: vm.discard,
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _RecoverableRunCard extends StatelessWidget {
  final int movingSeconds;
  final int pointCount;
  final VoidCallback onResume;
  final VoidCallback onDiscard;

  const _RecoverableRunCard({
    required this.movingSeconds,
    required this.pointCount,
    required this.onResume,
    required this.onDiscard,
  });

  @override
  Widget build(BuildContext context) {
    final mins = movingSeconds ~/ 60;
    final secs = (movingSeconds % 60).toString().padLeft(2, '0');

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: ProfileColors.accent.withValues(alpha: 0.22),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: ProfileColors.dark),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.restore_rounded,
                size: 20,
                color: ProfileColors.dark,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Unfinished run found',
                  style: AppTextStyles.labelLg.copyWith(
                    color: ProfileColors.dark,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '$mins:$secs moving time • $pointCount GPS points saved',
            style: AppTextStyles.bodySm.copyWith(color: ProfileColors.mid),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: onResume,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: ProfileColors.dark,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: Text(
                    'Resume run',
                    style: AppTextStyles.labelMd.copyWith(color: Colors.white),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              OutlinedButton(
                onPressed: onDiscard,
                style: OutlinedButton.styleFrom(
                  foregroundColor: ProfileColors.dark,
                  side: const BorderSide(color: ProfileColors.dark),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: Text(
                  'Discard',
                  style: AppTextStyles.labelMd.copyWith(
                    color: ProfileColors.dark,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SavedMetric extends StatelessWidget {
  final String label;
  final String value;

  const _SavedMetric({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: AppTextStyles.labelSm.copyWith(
            color: ProfileColors.mid,
            fontSize: 10,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 4),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            value,
            style: AppTextStyles.labelLg.copyWith(
              color: ProfileColors.dark,
            ),
          ),
        ),
      ],
    );
  }
}
