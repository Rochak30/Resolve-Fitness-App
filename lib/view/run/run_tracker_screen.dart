import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:resolve/core/app_routes.dart';
import 'package:resolve/core/app_text_styles.dart';
import 'package:resolve/core/run_calculator.dart';
import 'package:resolve/model/completed_run.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import 'package:resolve/core/app_colors.dart';
import 'package:resolve/view/run/run_details_screen.dart';
import 'package:resolve/view/run/widgets/run_controls.dart';
import 'package:resolve/view/run/widgets/run_gps_badge.dart';
import 'package:resolve/view/run/widgets/run_live_stats.dart';
import 'package:resolve/view/run/widgets/run_map_view.dart';
import 'package:resolve/view/run/widgets/run_permission_gate.dart';
import 'package:resolve/viewmodel/run_tracker_viewmodel.dart';

class RunTrackerScreen extends StatefulWidget {
  const RunTrackerScreen({super.key});

  @override
  State<RunTrackerScreen> createState() => _RunTrackerScreenState();
}

class _RunTrackerScreenState extends State<RunTrackerScreen> {
  RunTrackerViewModel? _viewModel;
  int _lastAnnouncedSplitKm = 0;
  bool _wakelockEnabled = false;

  @override
  void initState() {
    super.initState();
    _viewModel = context.read<RunTrackerViewModel>();
    _viewModel!.addListener(_onViewModelChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _viewModel!.prepare();
    });
  }

  @override
  void dispose() {
    _viewModel?.removeListener(_onViewModelChanged);
    if (_wakelockEnabled) {
      _setWakelock(false);
    }
    super.dispose();
  }

  void _onViewModelChanged() {
    final vm = _viewModel;
    if (vm == null || !mounted) return;

    final shouldKeepAwake =
        vm.state == RunTrackerState.tracking ||
        vm.state == RunTrackerState.paused;
    if (shouldKeepAwake != _wakelockEnabled) {
      _setWakelock(shouldKeepAwake);
    }

    if (vm.state == RunTrackerState.ready) {
      _lastAnnouncedSplitKm = 0;
      return;
    }

    final split = vm.lastCompletedSplit;
    if (vm.state == RunTrackerState.tracking &&
        split != null &&
        split.km > _lastAnnouncedSplitKm) {
      _lastAnnouncedSplitKm = split.km;
      final km = split.km;
      final pace = RunCalculator.formatPace(split.paceSecPerKm);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Km $km done — $pace/km'),
            duration: const Duration(seconds: 3),
          ),
        );
      });
    }
  }

  Future<void> _applyWakelock(bool enabled) async {
    // Platform call failures (e.g. in tests) must never break tracking.
    try {
      if (enabled) {
        await WakelockPlus.enable();
      } else {
        await WakelockPlus.disable();
      }
    } catch (_) {}
  }

  void _setWakelock(bool enabled) {
    _wakelockEnabled = enabled;
    _applyWakelock(enabled);
  }

  Future<void> _handleFinish(RunTrackerViewModel vm) async {
    final saved = await vm.finish();
    if (!mounted || saved == null) return;
    await Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => RunDetailsScreen(run: saved)),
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
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.dark,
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
                child: CircularProgressIndicator(color: AppColors.green),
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
                            color: AppColors.dark,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      RunGpsBadge(
                        quality: vm.gpsQuality,
                        accuracyMeters: vm.lastAccuracyMeters,
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  RunMapView.live(
                    points: vm.points,
                    isPaused: vm.state == RunTrackerState.paused,
                    previewPoint: vm.currentPosition == null
                        ? null
                        : RoutePoint(
                            lat: vm.currentPosition!.lat,
                            lng: vm.currentPosition!.lng,
                            elapsedSeconds: 0,
                            time: vm.currentPosition!.time,
                            accuracyMeters: vm.currentPosition!.accuracyMeters,
                            altitudeMeters: vm.currentPosition!.altitudeMeters,
                          ),
                    height: 210,
                  ),
                  if (vm.isWaitingForGps) ...[
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        children: [
                          const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: AppColors.green,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Searching for GPS… head to open sky for a stronger signal.',
                              style: AppTextStyles.bodySm.copyWith(
                                color: AppColors.dark,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  RunLiveStats(
                    movingSeconds: vm.movingSeconds,
                    distanceMeters: vm.distanceMeters,
                    currentPaceSecPerKm: vm.currentPaceSecPerKm,
                    avgPaceSecPerKm: vm.avgPaceSecPerKm,
                    currentSpeedKmh: vm.currentSpeedKmh,
                    estimatedCaloriesKcal: vm.estimatedCaloriesKcal,
                    elevationGainMeters: vm.elevationGainMeters,
                    lastSplitPaceSecPerKm: vm.lastCompletedSplit?.paceSecPerKm,
                    lastSplitKm: vm.lastCompletedSplit?.km,
                    progressToNextKm: vm.progressToNextKm,
                    distanceToNextKmMeters: vm.distanceToNextKmMeters,
                  ),
                  if (vm.errorMessage != null) ...[
                    const SizedBox(height: 14),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.info_outline_rounded,
                            size: 20,
                            color: AppColors.dark,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              vm.errorMessage!,
                              style: AppTextStyles.bodySm.copyWith(
                                color: AppColors.dark,
                              ),
                            ),
                          ),
                          IconButton(
                            onPressed: vm.clearError,
                            icon: const Icon(
                              Icons.close_rounded,
                              size: 18,
                              color: AppColors.slate,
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
        color: AppColors.teal.withValues(alpha: 0.22),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.dark),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.restore_rounded,
                size: 20,
                color: AppColors.dark,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Unfinished run found',
                  style: AppTextStyles.labelLg.copyWith(color: AppColors.dark),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '$mins:$secs moving time • $pointCount GPS points saved',
            style: AppTextStyles.bodySm.copyWith(color: AppColors.slate),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: onResume,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.green,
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
                  foregroundColor: AppColors.dark,
                  side: const BorderSide(color: AppColors.border),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: Text(
                  'Discard',
                  style: AppTextStyles.labelMd.copyWith(color: AppColors.dark),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
