import 'package:resolve/model/rep_tracker.dart';

DateTime repDay(DateTime date) => DateTime(date.year, date.month, date.day);

DateTime _utcDay(DateTime date) => DateTime.utc(date.year, date.month, date.day);

int currentStreakFromDays(Set<DateTime> activeDays, DateTime now) {
  if (activeDays.isEmpty) return 0;
  final today = _utcDay(now);
  final yesterday = today.subtract(const Duration(days: 1));
  DateTime cursor;
  if (activeDays.contains(today)) {
    cursor = today;
  } else if (activeDays.contains(yesterday)) {
    cursor = yesterday;
  } else {
    return 0;
  }

  var streak = 0;
  while (activeDays.contains(cursor)) {
    streak++;
    cursor = cursor.subtract(const Duration(days: 1));
  }
  return streak;
}

int longestStreakFromDays(Set<DateTime> activeDays) {
  if (activeDays.isEmpty) return 0;
  final sorted = activeDays.toList()..sort();
  var best = 1;
  var run = 1;
  for (var i = 1; i < sorted.length; i++) {
    final gap = sorted[i].difference(sorted[i - 1]).inDays;
    if (gap == 1) {
      run++;
      if (run > best) best = run;
    } else {
      run = 1;
    }
  }
  return best;
}

class RepDayTotal {
  final DateTime date;
  final int reps;

  const RepDayTotal({required this.date, required this.reps});
}

class RepTrackerStats {
  final List<RepSession> sessions;
  final DateTime now;

  RepTrackerStats._(this.sessions, this.now);

  factory RepTrackerStats.from(
    List<RepSession> allSessions,
    RepExerciseType type, {
    DateTime? now,
  }) {
    final current = now ?? DateTime.now();
    final filtered = allSessions.where((item) => item.type == type).toList()
      ..sort((a, b) => b.completedAt.compareTo(a.completedAt));
    return RepTrackerStats._(List<RepSession>.unmodifiable(filtered), current);
  }

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  int _repsOn(DateTime day) {
    var total = 0;
    for (final session in sessions) {
      if (_sameDay(session.completedAt, day)) total += session.totalReps;
    }
    return total;
  }

  int _setsOn(DateTime day) {
    var total = 0;
    for (final session in sessions) {
      if (_sameDay(session.completedAt, day)) total += session.setCount;
    }
    return total;
  }

  bool get isEmpty => sessions.isEmpty;

  int get todayReps => _repsOn(repDay(now));

  int get todaySets => _setsOn(repDay(now));

  int get todaySessions =>
      sessions.where((item) => _sameDay(item.completedAt, now)).length;

  int get totalReps =>
      sessions.fold<int>(0, (total, item) => total + item.totalReps);

  int get totalSets =>
      sessions.fold<int>(0, (total, item) => total + item.setCount);

  int get totalSessions => sessions.length;

  int get personalBestSet => sessions.fold<int>(
        0,
        (best, item) => item.bestSet > best ? item.bestSet : best,
      );

  int get bestSessionReps => sessions.fold<int>(
        0,
        (best, item) => item.totalReps > best ? item.totalReps : best,
      );

  RepSession? get bestSession {
    if (sessions.isEmpty) return null;
    var best = sessions.first;
    for (final session in sessions) {
      if (session.totalReps > best.totalReps) best = session;
    }
    return best;
  }

  double get averagePerSession =>
      sessions.isEmpty ? 0 : totalReps / sessions.length;

  DateTime get _thisWeekStart {
    final today = repDay(now);
    return DateTime(today.year, today.month, today.day - (today.weekday - 1));
  }

  bool _inThisWeek(DateTime date) {
    final day = repDay(date);
    return !day.isBefore(_thisWeekStart) && !day.isAfter(repDay(now));
  }

  int get thisWeekReps => sessions
      .where((item) => _inThisWeek(item.completedAt))
      .fold<int>(0, (total, item) => total + item.totalReps);

  int get thisWeekActiveDays => sessions
      .where((item) => _inThisWeek(item.completedAt) && item.totalReps > 0)
      .map((item) => repDay(item.completedAt))
      .toSet()
      .length;

  List<RepDayTotal> get last7Days {
    final today = repDay(now);
    return List<RepDayTotal>.unmodifiable(
      List<RepDayTotal>.generate(7, (index) {
        final day = DateTime(today.year, today.month, today.day - (6 - index));
        return RepDayTotal(date: day, reps: _repsOn(day));
      }),
    );
  }

  int get last7DayReps =>
      last7Days.fold<int>(0, (total, item) => total + item.reps);

  int get activeDaysLast7 => last7Days.where((item) => item.reps > 0).length;

  int get averagePerActiveDayLast7 =>
      activeDaysLast7 == 0 ? 0 : (last7DayReps / activeDaysLast7).round();

  Set<DateTime> get _activeDayKeys {
    final days = <DateTime>{};
    for (final session in sessions) {
      if (session.totalReps > 0) days.add(_utcDay(session.completedAt));
    }
    return days;
  }

  bool get isActiveToday => _activeDayKeys.contains(_utcDay(now));

  int get currentStreak => currentStreakFromDays(_activeDayKeys, now);

  int get longestStreak => longestStreakFromDays(_activeDayKeys);

  double goalProgress(int goal) {
    if (goal <= 0) return 0;
    return (todayReps / goal).clamp(0.0, 1.0).toDouble();
  }

  int goalPercent(int goal) {
    if (goal <= 0) return 0;
    return (todayReps / goal * 100).round();
  }
}

class RepTrackerOverview {
  final int totalReps;
  final int totalSessions;
  final int totalSets;
  final int thisWeekReps;
  final int activeDaysThisWeek;
  final int currentStreak;
  final int longestStreak;

  const RepTrackerOverview({
    required this.totalReps,
    required this.totalSessions,
    required this.totalSets,
    required this.thisWeekReps,
    required this.activeDaysThisWeek,
    required this.currentStreak,
    required this.longestStreak,
  });

  factory RepTrackerOverview.from(
    List<RepSession> sessions, {
    DateTime? now,
  }) {
    final current = now ?? DateTime.now();
    final today = repDay(current);
    final weekStart = DateTime(
      today.year,
      today.month,
      today.day - (today.weekday - 1),
    );
    final activeDays = <DateTime>{};
    final weekDays = <DateTime>{};
    var totalReps = 0;
    var totalSets = 0;
    var thisWeekReps = 0;

    for (final session in sessions) {
      totalReps += session.totalReps;
      totalSets += session.setCount;
      if (session.totalReps > 0) {
        activeDays.add(_utcDay(session.completedAt));
      }
      final day = repDay(session.completedAt);
      if (!day.isBefore(weekStart) && !day.isAfter(today)) {
        thisWeekReps += session.totalReps;
        if (session.totalReps > 0) weekDays.add(day);
      }
    }

    return RepTrackerOverview(
      totalReps: totalReps,
      totalSessions: sessions.length,
      totalSets: totalSets,
      thisWeekReps: thisWeekReps,
      activeDaysThisWeek: weekDays.length,
      currentStreak: currentStreakFromDays(activeDays, current),
      longestStreak: longestStreakFromDays(activeDays),
    );
  }
}
