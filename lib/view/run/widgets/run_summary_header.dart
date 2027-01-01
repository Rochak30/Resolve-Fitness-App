import 'package:flutter/material.dart';
import 'package:resolve/core/app_text_styles.dart';
import 'package:resolve/core/run_calculator.dart';
import 'package:resolve/model/completed_run.dart';
import 'package:resolve/core/app_colors.dart';
import 'package:resolve/view/run/widgets/run_formatters.dart';

class RunSummaryHeader extends StatefulWidget {
  final CompletedRun run;

  const RunSummaryHeader({super.key, required this.run});

  @override
  State<RunSummaryHeader> createState() => _RunSummaryHeaderState();
}

class _RunSummaryHeaderState extends State<RunSummaryHeader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _staggerController;

  @override
  void initState() {
    super.initState();
    _staggerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 520),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (MediaQuery.of(context).disableAnimations) {
        _staggerController.value = 1.0;
      } else {
        _staggerController.forward(from: 0);
      }
    });
  }

  @override
  void dispose() {
    _staggerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    final animDuration = reduceMotion
        ? Duration.zero
        : const Duration(milliseconds: 650);
    final run = widget.run;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.dark, AppColors.slate],
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.dark.withValues(alpha: 0.14),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${RunFormatters.formatDate(run.startedAt)} • '
            '${RunFormatters.formatTime(run.startedAt)}',
            style: AppTextStyles.labelMd.copyWith(color: AppColors.teal),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _buildStaggeredCard(
                  index: 0,
                  reduceMotion: reduceMotion,
                  child: TweenAnimationBuilder<double>(
                    tween: Tween<double>(
                      begin: 0,
                      end: run.distanceMeters / 1000.0,
                    ),
                    duration: animDuration,
                    curve: Curves.easeOutCubic,
                    builder: (context, value, _) {
                      final km = reduceMotion
                          ? (run.distanceMeters / 1000.0)
                          : value;
                      return _SummaryMetricCard(
                        label: 'DISTANCE',
                        value: km.toStringAsFixed(2),
                        unit: 'km',
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildStaggeredCard(
                  index: 1,
                  reduceMotion: reduceMotion,
                  child: TweenAnimationBuilder<double>(
                    tween: Tween<double>(
                      begin: 0,
                      end: run.durationSeconds.toDouble(),
                    ),
                    duration: animDuration,
                    curve: Curves.easeOutCubic,
                    builder: (context, value, _) {
                      final sec = reduceMotion
                          ? run.durationSeconds
                          : value.round();
                      return _SummaryMetricCard(
                        label: 'MOVING TIME',
                        value: RunFormatters.formatClock(sec),
                        unit: 'min',
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildStaggeredCard(
                  index: 2,
                  reduceMotion: reduceMotion,
                  child: TweenAnimationBuilder<double>(
                    tween: Tween<double>(begin: 0, end: run.avgPaceSecPerKm),
                    duration: animDuration,
                    curve: Curves.easeOutCubic,
                    builder: (context, value, _) {
                      final pace = reduceMotion ? run.avgPaceSecPerKm : value;
                      return _SummaryMetricCard(
                        label: 'AVG PACE',
                        value: run.avgPaceSecPerKm <= 0
                            ? '--:--'
                            : RunCalculator.formatPace(pace),
                        unit: '/km',
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _buildStaggeredCard(
                  index: 3,
                  reduceMotion: reduceMotion,
                  child: _SummaryMetricCard(
                    label: 'CALORIES',
                    value: RunCalculator.estimateCaloriesKcal(
                      run.distanceMeters,
                    ).round().toString(),
                    unit: 'kcal',
                  ),
                ),
              ),
              if (run.elevationGainMeters > 0) ...[
                const SizedBox(width: 10),
                Expanded(
                  child: _buildStaggeredCard(
                    index: 4,
                    reduceMotion: reduceMotion,
                    child: _SummaryMetricCard(
                      label: 'ELEVATION GAIN',
                      value: run.elevationGainMeters.round().toString(),
                      unit: 'm',
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStaggeredCard({
    required int index,
    required bool reduceMotion,
    required Widget child,
  }) {
    if (reduceMotion) return child;
    final start = (index * 0.16).clamp(0.0, 0.5);
    final end = (start + 0.5).clamp(0.0, 1.0);
    final anim = CurvedAnimation(
      parent: _staggerController,
      curve: Interval(start, end, curve: Curves.easeOutCubic),
    );
    return FadeTransition(
      opacity: anim,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.14),
          end: Offset.zero,
        ).animate(anim),
        child: child,
      ),
    );
  }
}

class _SummaryMetricCard extends StatelessWidget {
  final String label;
  final String value;
  final String unit;

  const _SummaryMetricCard({
    required this.label,
    required this.value,
    required this.unit,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.11),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.teal.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppTextStyles.labelSm.copyWith(
              color: Colors.white.withValues(alpha: 0.78),
              fontSize: 9.5,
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
              style: AppTextStyles.headlineSm.copyWith(
                color: Colors.white,
                fontSize: 20,
              ),
            ),
          ),
          Text(
            unit,
            style: AppTextStyles.bodySm.copyWith(
              color: AppColors.teal,
              fontSize: 11,
            ),
            maxLines: 1,
          ),
        ],
      ),
    );
  }
}
