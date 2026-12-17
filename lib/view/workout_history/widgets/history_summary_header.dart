import 'package:flutter/material.dart';
import 'package:resolve/core/app_text_styles.dart';
import 'package:resolve/view/profile/profile_colors.dart';
import 'package:resolve/view/workout_history/widgets/history_formatters.dart';

class HistorySummaryHeader extends StatelessWidget {
  final int totalWorkouts;
  final int totalDurationSeconds;
  final int activeDaysLast7;

  const HistorySummaryHeader({
    super.key,
    required this.totalWorkouts,
    required this.totalDurationSeconds,
    required this.activeDaysLast7,
  });

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    final animDuration =
        reduceMotion ? Duration.zero : const Duration(milliseconds: 650);
    final clampedDays = activeDaysLast7.clamp(0, 7);
    final targetProgress = clampedDays / 7.0;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            ProfileColors.dark,
            ProfileColors.mid,
            ProfileColors.mid.withValues(alpha: 0.92),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: ProfileColors.dark.withValues(alpha: 0.16),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Workout History',
                      style: AppTextStyles.headlineLg.copyWith(
                        color: Colors.white,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Your training journey, all in one place.',
                      style: AppTextStyles.bodyMd.copyWith(
                        color: Colors.white.withValues(alpha: 0.82),
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0, end: targetProgress),
                duration: animDuration,
                curve: Curves.easeOutCubic,
                builder: (context, progress, _) {
                  return _WeeklyRing(
                    progress: reduceMotion ? targetProgress : progress,
                    activeDays: clampedDays,
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: ProfileColors.accent.withValues(alpha: 0.30),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TweenAnimationBuilder<double>(
                    tween: Tween<double>(
                      begin: 0,
                      end: totalWorkouts.toDouble(),
                    ),
                    duration: animDuration,
                    curve: Curves.easeOutCubic,
                    builder: (context, value, _) {
                      final displayed =
                          reduceMotion ? totalWorkouts : value.round();
                      return _StatTile(
                        icon: Icons.event_available_outlined,
                        label: 'TOTAL WORKOUTS',
                        value: '$displayed',
                      );
                    },
                  ),
                ),
                Container(
                  width: 1,
                  height: 32,
                  color: Colors.white.withValues(alpha: 0.18),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(left: 14),
                    child: TweenAnimationBuilder<double>(
                      tween: Tween<double>(
                        begin: 0,
                        end: totalDurationSeconds.toDouble(),
                      ),
                      duration: animDuration,
                      curve: Curves.easeOutCubic,
                      builder: (context, value, _) {
                        final displayedSeconds =
                            reduceMotion ? totalDurationSeconds : value.round();
                        return _StatTile(
                          icon: Icons.timer_outlined,
                          label: 'TRAINING TIME',
                          value: HistoryFormatters.formatDuration(
                            displayedSeconds,
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _WeeklyRing extends StatelessWidget {
  final double progress;
  final int activeDays;

  const _WeeklyRing({
    required this.progress,
    required this.activeDays,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 66,
          height: 66,
          child: Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 66,
                height: 66,
                child: CircularProgressIndicator(
                  value: progress.clamp(0.0, 1.0),
                  strokeWidth: 6,
                  strokeCap: StrokeCap.round,
                  backgroundColor: Colors.white.withValues(alpha: 0.18),
                  valueColor: const AlwaysStoppedAnimation<Color>(
                    ProfileColors.accent,
                  ),
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '$activeDays/7',
                    style: AppTextStyles.labelLg.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    '7d',
                    style: AppTextStyles.labelSm.copyWith(
                      color: ProfileColors.accent,
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Active days',
          style: AppTextStyles.bodySm.copyWith(
            color: Colors.white.withValues(alpha: 0.78),
            fontSize: 11,
          ),
        ),
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _StatTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: ProfileColors.accent),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: AppTextStyles.labelSm.copyWith(
                  color: Colors.white.withValues(alpha: 0.72),
                  fontSize: 10,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: AppTextStyles.headlineSm.copyWith(
                  color: Colors.white,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
