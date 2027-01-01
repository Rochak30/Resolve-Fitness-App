import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:resolve/core/app_routes.dart';
import 'package:resolve/core/app_text_styles.dart';
import 'package:resolve/core/run_calculator.dart';
import 'package:resolve/model/completed_run.dart';
import 'package:resolve/view/profile/profile_colors.dart';
import 'package:resolve/view/run/run_details_screen.dart';
import 'package:resolve/view/run/widgets/run_formatters.dart';
import 'package:resolve/view/run/widgets/run_route_preview.dart';
import 'package:resolve/viewmodel/run_history_viewmodel.dart';

class RunHistoryScreen extends StatefulWidget {
  const RunHistoryScreen({super.key});

  @override
  State<RunHistoryScreen> createState() => _RunHistoryScreenState();
}

class _RunHistoryScreenState extends State<RunHistoryScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<RunHistoryViewModel>().load();
    });
  }

  void _openDetails(CompletedRun run) {
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    Navigator.of(context).push(
      PageRouteBuilder<void>(
        transitionDuration:
            reduceMotion ? Duration.zero : const Duration(milliseconds: 300),
        reverseTransitionDuration:
            reduceMotion ? Duration.zero : const Duration(milliseconds: 240),
        pageBuilder: (_, _, _) => RunDetailsScreen(run: run),
        transitionsBuilder: (_, animation, _, child) {
          if (reduceMotion) return child;
          final curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
          );
          return FadeTransition(
            opacity: curved,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.04),
                end: Offset.zero,
              ).animate(curved),
              child: child,
            ),
          );
        },
      ),
    );
  }

  Future<void> _confirmDelete(
    RunHistoryViewModel vm,
    CompletedRun run,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete run'),
        content: Text(
          'Delete your ${RunFormatters.formatDistanceKm(run.distanceMeters)} km run from ${RunFormatters.formatDate(run.startedAt)}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await vm.deleteRun(run.id);
    }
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
          'Run History',
          style: AppTextStyles.headlineSm.copyWith(color: Colors.white),
        ),
      ),
      body: SafeArea(
        child: Consumer<RunHistoryViewModel>(
          builder: (context, vm, _) {
            if (vm.isLoading) {
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const CircularProgressIndicator(color: ProfileColors.dark),
                    const SizedBox(height: 12),
                    Text(
                      'Loading your runs...',
                      style: AppTextStyles.bodyMd.copyWith(
                        color: ProfileColors.mid,
                      ),
                    ),
                  ],
                ),
              );
            }

            if (vm.notSignedIn) {
              return _RunHistoryStateCard(
                icon: Icons.lock_outline_rounded,
                title: 'Please log in',
                message: 'Sign in to view your recorded runs and split analytics.',
                actionLabel: 'Log in',
                onAction: () =>
                    Navigator.of(context).pushNamed(AppRoutes.login),
              );
            }

            if (vm.errorMessage != null && vm.runs.isEmpty) {
              return _RunHistoryStateCard(
                icon: Icons.cloud_off_rounded,
                title: 'Could not load runs',
                message: vm.errorMessage!,
                actionLabel: 'Retry',
                onAction: vm.load,
              );
            }

            if (vm.runs.isEmpty) {
              return _RunHistoryStateCard(
                icon: Icons.directions_run_rounded,
                title: 'No runs recorded yet',
                message:
                    'Start your first outdoor run to track distance, route map, and per-kilometre splits.',
                actionLabel: 'Start a run',
                onAction: () =>
                    Navigator.of(context).pushNamed(AppRoutes.runTracker),
              );
            }

            return RefreshIndicator(
              color: ProfileColors.dark,
              onRefresh: vm.load,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
                children: [
                  _RunHistorySummaryHeader(
                    totalRuns: vm.totalRuns,
                    totalDistanceMeters: vm.totalDistanceMeters,
                  ),
                  const SizedBox(height: 16),
                  for (int i = 0; i < vm.runs.length; i++) ...[
                    if (i > 0) const SizedBox(height: 12),
                    _RunHistoryCard(
                      run: vm.runs[i],
                      onTap: () => _openDetails(vm.runs[i]),
                      onDelete: () => _confirmDelete(vm, vm.runs[i]),
                    ),
                  ],
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _RunHistorySummaryHeader extends StatelessWidget {
  final int totalRuns;
  final double totalDistanceMeters;

  const _RunHistorySummaryHeader({
    required this.totalRuns,
    required this.totalDistanceMeters,
  });

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    final duration =
        reduceMotion ? Duration.zero : const Duration(milliseconds: 600);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            ProfileColors.dark,
            ProfileColors.mid,
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: ProfileColors.dark.withValues(alpha: 0.14),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: totalRuns.toDouble()),
              duration: duration,
              curve: Curves.easeOutCubic,
              builder: (context, value, _) {
                final count = reduceMotion ? totalRuns : value.round();
                return _HeaderMetric(
                  label: 'TOTAL RUNS',
                  value: '$count',
                );
              },
            ),
          ),
          Container(
            width: 1,
            height: 36,
            color: Colors.white.withValues(alpha: 0.2),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(left: 14),
              child: TweenAnimationBuilder<double>(
                tween: Tween<double>(
                  begin: 0,
                  end: totalDistanceMeters / 1000.0,
                ),
                duration: duration,
                curve: Curves.easeOutCubic,
                builder: (context, value, _) {
                  final km = reduceMotion
                      ? (totalDistanceMeters / 1000.0)
                      : value;
                  return _HeaderMetric(
                    label: 'TOTAL DISTANCE',
                    value: '${km.toStringAsFixed(2)} km',
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeaderMetric extends StatelessWidget {
  final String label;
  final String value;

  const _HeaderMetric({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextStyles.labelSm.copyWith(
            color: Colors.white.withValues(alpha: 0.78),
            fontSize: 10,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 4),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            value,
            style: AppTextStyles.headlineLg.copyWith(
              color: Colors.white,
              fontSize: 22,
            ),
          ),
        ),
      ],
    );
  }
}

class _RunHistoryCard extends StatelessWidget {
  final CompletedRun run;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const _RunHistoryCard({
    required this.run,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final fastest = run.fastestSplit;
    final thumbnail = RunRoutePreview(
      points: run.route,
      height: 82,
      strokeWidth: 2.5,
      showEndpoints: false,
      compact: true,
    );

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: ProfileColors.border),
            boxShadow: [
              BoxShadow(
                color: ProfileColors.dark.withValues(alpha: 0.05),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 88,
                    child: run.id.isNotEmpty
                        ? Hero(
                            tag: 'run-route-${run.id}',
                            child: Material(
                              type: MaterialType.transparency,
                              child: thumbnail,
                            ),
                          )
                        : thumbnail,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                '${RunFormatters.formatDate(run.startedAt)} • '
                                '${RunFormatters.formatTime(run.startedAt)}',
                                style: AppTextStyles.bodySm.copyWith(
                                  color: ProfileColors.mid,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            IconButton(
                              onPressed: onDelete,
                              tooltip: 'Delete run',
                              icon: const Icon(
                                Icons.delete_outline_rounded,
                                size: 20,
                                color: ProfileColors.mid,
                              ),
                              visualDensity: VisualDensity.compact,
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${RunFormatters.formatDistanceKm(run.distanceMeters)} km',
                          style: AppTextStyles.headlineSm.copyWith(
                            color: ProfileColors.dark,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 12,
                          runSpacing: 4,
                          children: [
                            Text(
                              RunFormatters.formatClock(run.durationSeconds),
                              style: AppTextStyles.labelMd.copyWith(
                                color: ProfileColors.mid,
                                fontSize: 12,
                              ),
                            ),
                            Text(
                              '${RunCalculator.formatPace(run.avgPaceSecPerKm)} /km',
                              style: AppTextStyles.labelMd.copyWith(
                                color: ProfileColors.dark,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (fastest != null) ...[
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: ProfileColors.accent.withValues(alpha: 0.22),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.bolt_rounded,
                        size: 14,
                        color: ProfileColors.dark,
                      ),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          'Fastest km: Km ${fastest.km} (${RunCalculator.formatPace(fastest.paceSecPerKm)} /km)',
                          style: AppTextStyles.labelSm.copyWith(
                            color: ProfileColors.dark,
                            fontSize: 10.5,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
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

class _RunHistoryStateCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  const _RunHistoryStateCard({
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
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: ProfileColors.accent.withValues(alpha: 0.22),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 30, color: ProfileColors.dark),
              ),
              const SizedBox(height: 16),
              Text(
                title,
                textAlign: TextAlign.center,
                style: AppTextStyles.headlineSm.copyWith(
                  color: ProfileColors.dark,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                message,
                textAlign: TextAlign.center,
                style: AppTextStyles.bodyMd.copyWith(color: ProfileColors.mid),
              ),
              if (actionLabel != null && onAction != null) ...[
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: onAction,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: ProfileColors.dark,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 22,
                      vertical: 12,
                    ),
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
