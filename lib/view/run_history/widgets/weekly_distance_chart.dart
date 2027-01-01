// Owner: Rochak

import 'package:flutter/material.dart';
import 'package:resolve/core/app_colors.dart';
import 'package:resolve/model/run_week.dart';

// One bar per week with its distance on top. This week's bar is green.
// Built with plain Containers, like the calories chart on the dashboard.
class WeeklyDistanceChart extends StatelessWidget {
  final List<RunWeek> weeks;

  const WeeklyDistanceChart({super.key, required this.weeks});

  static const double _maxBarHeight = 100;

  @override
  Widget build(BuildContext context) {
    // ---------- Highest week ----------
    double highest = 0;
    for (final RunWeek week in weeks) {
      if (week.distanceMeters > highest) highest = week.distanceMeters;
    }

    return Container(
      padding: const EdgeInsets.fromLTRB(12, 16, 12, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (final RunWeek week in weeks)
            Expanded(
              child: _WeekBar(
                week: week,
                height: highest == 0
                    ? 0
                    : _maxBarHeight * week.distanceMeters / highest,
                isThisWeek: week == weeks.last,
              ),
            ),
        ],
      ),
    );
  }
}

// One bar with the day and month its week started on.
class _WeekBar extends StatelessWidget {
  final RunWeek week;
  final double height;
  final bool isThisWeek;

  const _WeekBar({
    required this.week,
    required this.height,
    required this.isThisWeek,
  });

  @override
  Widget build(BuildContext context) {
    final Color textColor = isThisWeek ? AppColors.green : AppColors.grey;

    return Column(
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            week.distanceMeters == 0
                ? ''
                : (week.distanceMeters / 1000).toStringAsFixed(1),
            style: TextStyle(
              color: textColor,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Container(
          height: height,
          margin: const EdgeInsets.symmetric(horizontal: 5),
          decoration: BoxDecoration(
            color: isThisWeek ? AppColors.green : AppColors.teal,
            borderRadius: BorderRadius.circular(6),
          ),
        ),
        const SizedBox(height: 8),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            '${week.start.day}/${week.start.month}',
            style: TextStyle(
              color: textColor,
              fontSize: 11,
              fontWeight: isThisWeek ? FontWeight.w800 : FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}
