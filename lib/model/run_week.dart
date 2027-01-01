// Owner: Rochak
// US-7.3 Run history.

import 'package:resolve/model/completed_run.dart';

// The distance run in one week, for the weekly chart. Weeks start on Sunday,
// like the calories chart on the dashboard.
class RunWeek {
  final DateTime start;
  final double distanceMeters;

  const RunWeek({required this.start, required this.distanceMeters});

  // Returns the last weeks, oldest first and ending with this week.
  static List<RunWeek> lastWeeks(
    List<CompletedRun> runs,
    DateTime today, {
    int count = 8,
  }) {
    final int daysSinceSunday = today.weekday % 7;
    final List<RunWeek> weeks = [];

    for (int weeksAgo = count - 1; weeksAgo >= 0; weeksAgo--) {
      final int firstDay = today.day - daysSinceSunday - weeksAgo * 7;
      final DateTime start = DateTime(today.year, today.month, firstDay);
      final DateTime end = DateTime(today.year, today.month, firstDay + 7);

      double distance = 0;
      for (final CompletedRun run in runs) {
        if (!run.startedAt.isBefore(start) && run.startedAt.isBefore(end)) {
          distance += run.distanceMeters;
        }
      }
      weeks.add(RunWeek(start: start, distanceMeters: distance));
    }
    return weeks;
  }
}
