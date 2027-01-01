import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:resolve/core/app_routes.dart';
import 'package:resolve/core/app_text_styles.dart';
import 'package:resolve/view/profile/profile_colors.dart';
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
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<RunTrackerViewModel>().prepare();
    });
  }

  Future<void> _handleFinish(RunTrackerViewModel vm) async {
    final saved = await vm.finish();
    if (!mounted || saved == null) return;
    await Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => RunDetailsScreen(run: saved),
      ),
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
                  RunMapView.live(
                    points: vm.points,
                    isPaused: vm.state == RunTrackerState.paused,
                    height: 210,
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
