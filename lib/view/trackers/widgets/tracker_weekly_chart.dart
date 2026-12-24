import 'package:flutter/material.dart';
import 'package:resolve/core/app_text_styles.dart';
import 'package:resolve/model/rep_tracker_stats.dart';
import 'package:resolve/view/profile/profile_colors.dart';

const List<String> _weekdayLetters = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

class TrackerWeeklyChart extends StatelessWidget {
  final List<RepDayTotal> days;
  final Color barColor;
  final Color emptyBarColor;
  final DateTime? now;

  const TrackerWeeklyChart({
    super.key,
    required this.days,
    required this.barColor,
    this.emptyBarColor = const Color(0xFFE4EAEE),
    this.now,
  });

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  @override
  Widget build(BuildContext context) {
    final current = now ?? DateTime.now();
    final maxReps = days.fold<int>(
      0,
      (best, day) => day.reps > best ? day.reps : best,
    );

    return Column(
      children: [
        SizedBox(
          height: 126,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final day in days)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Column(
                      children: [
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            '${day.reps}',
                            maxLines: 1,
                            style: AppTextStyles.labelSm.copyWith(
                              fontSize: 10,
                              letterSpacing: 0,
                              fontWeight: FontWeight.w700,
                              color: day.reps > 0
                                  ? ProfileColors.dark
                                  : ProfileColors.mid.withValues(alpha: 0.6),
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Expanded(
                          child: LayoutBuilder(
                            builder: (context, constraints) {
                              final available = constraints.maxHeight;
                              final isToday = _sameDay(day.date, current);
                              final double height;
                              if (day.reps <= 0) {
                                height = available < 4.0 ? available : 4.0;
                              } else {
                                final ratio =
                                    maxReps == 0 ? 0.0 : day.reps / maxReps;
                                final minBar = available < 6.0 ? available : 6.0;
                                height = (available * ratio)
                                    .clamp(minBar, available)
                                    .toDouble();
                              }
                              return Align(
                                alignment: Alignment.bottomCenter,
                                child: Container(
                                  height: height,
                                  decoration: BoxDecoration(
                                    color: day.reps <= 0
                                        ? emptyBarColor
                                        : isToday
                                            ? barColor
                                            : barColor.withValues(alpha: 0.72),
                                    borderRadius: const BorderRadius.vertical(
                                      top: Radius.circular(6),
                                      bottom: Radius.circular(3),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            for (var index = 0; index < days.length; index++)
              Expanded(
                child: Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      _weekdayLetters[(days[index].date.weekday - 1).clamp(0, 6)],
                      style: AppTextStyles.labelSm.copyWith(
                        fontSize: 10.5,
                        letterSpacing: 0,
                        color: _sameDay(days[index].date, current)
                            ? barColor
                            : ProfileColors.mid,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
