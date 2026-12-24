import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resolve/model/rep_tracker.dart';
import 'package:resolve/model/rep_tracker_stats.dart';
import 'package:shared_preferences/shared_preferences.dart';

RepSession _makeSession({
  required String id,
  required RepExerciseType type,
  required List<int> reps,
  required DateTime completedAt,
  int durationSeconds = 120,
}) {
  return RepSession(
    id: id,
    type: type,
    sets: reps.map((value) => RepSet(reps: value)).toList(),
    durationSeconds: durationSeconds,
    completedAt: completedAt,
  );
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('rep tracker models', () {
    test('RepSession round-trips through Firestore maps and JSON', () {
      final created = DateTime.utc(2026, 12, 20, 9, 30);
      final session = RepSession(
        id: 'sess_1',
        type: RepExerciseType.pullUp,
        sets: const [
          RepSet(reps: 10),
          RepSet(reps: 8),
          RepSet(reps: 12),
        ],
        durationSeconds: 185,
        completedAt: created,
      );

      expect(session.totalReps, 30);
      expect(session.bestSet, 12);
      expect(session.setCount, 3);
      expect(session.averageRepsPerSet, closeTo(10, 0.0001));

      final map = session.toMap();
      expect(map['completedAt'], isA<Timestamp>());
      expect(map['type'], 'pullUp');
      expect(map['totalReps'], 30);

      final fromMap = RepSession.fromMap('sess_1', map);
      expect(fromMap.type, RepExerciseType.pullUp);
      expect(fromMap.sets, session.sets);
      expect(fromMap.totalReps, 30);
      expect(fromMap.durationSeconds, 185);
      expect(fromMap.completedAt.isAtSameMomentAs(created), isTrue);

      final fromJson = RepSession.fromMap('sess_1', session.toJson());
      expect(fromJson.completedAt.isAtSameMomentAs(created), isTrue);
      expect(fromJson.sets, session.sets);

      final fromDateTime = RepSession.fromMap(
        'sess_1',
        {...map, 'completedAt': created},
      );
      expect(fromDateTime.completedAt, created);

      final fromMillis = RepSession.fromMap(
        'sess_1',
        {...map, 'completedAt': created.millisecondsSinceEpoch},
      );
      expect(fromMillis.completedAt.isAtSameMomentAs(created), isTrue);

      final clampedDuration = RepSession.fromMap(
        'sess_1',
        {...map, 'durationSeconds': -20},
      );
      expect(clampedDuration.durationSeconds, 0);

      final copy = session.copyWith(id: 'sess_2');
      expect(copy.id, 'sess_2');
      expect(copy.sets, session.sets);
      expect(copy.completedAt, created);
      expect(RepSet.fromMap({'reps': 7.0}), const RepSet(reps: 7));
    });

    test('RepSession rejects malformed data', () {
      final valid = _makeSession(
        id: 'sess_1',
        type: RepExerciseType.pushUp,
        reps: const [10],
        completedAt: DateTime.utc(2026, 12, 20),
      );
      final map = valid.toMap();

      expect(() => RepSet.fromMap({'reps': 0}), throwsFormatException);
      expect(() => RepSet.fromMap({'reps': -3}), throwsFormatException);
      expect(() => RepSession.fromMap('  ', map), throwsFormatException);
      expect(
        () => RepSession.fromMap('x', {...map, 'type': 'squat'}),
        throwsFormatException,
      );
      expect(
        () => RepSession.fromMap('x', {...map, 'type': null}),
        throwsFormatException,
      );
      expect(
        () => RepSession.fromMap('x', {...map, 'sets': <dynamic>[]}),
        throwsFormatException,
      );
      expect(
        () => RepSession.fromMap('x', {...map, 'sets': 'ten'}),
        throwsFormatException,
      );
      expect(
        () => RepSession.fromMap('x', {...map, 'sets': <dynamic>[10]}),
        throwsFormatException,
      );
      expect(
        () => RepSession.fromMap(
          'x',
          {
            ...map,
            'sets': <dynamic>[
              {'reps': 0},
            ],
          },
        ),
        throwsFormatException,
      );
      expect(
        () => RepSession.fromMap('x', {...map, 'completedAt': 'not-a-date'}),
        throwsFormatException,
      );
      expect(
        () => RepSession.fromMap('x', {...map, 'completedAt': null}),
        throwsFormatException,
      );
    });

    test('RepTrackerSettings clamps values and parses timestamps', () {
      final created = DateTime.utc(2026, 12, 20, 9, 30);
      expect(RepTrackerSettings.defaults.pullUpDailyGoal, 30);
      expect(RepTrackerSettings.defaults.pushUpDailyGoal, 100);
      expect(RepTrackerSettings.defaults.restSeconds, 60);
      expect(
        RepTrackerSettings.defaults.dailyGoalFor(RepExerciseType.pullUp),
        30,
      );
      expect(
        RepTrackerSettings.defaults.dailyGoalFor(RepExerciseType.pushUp),
        100,
      );

      final settings = RepTrackerSettings.defaults.copyWith(
        pullUpDailyGoal: 40,
        pushUpDailyGoal: 120,
        restSeconds: 45,
        updatedAt: created,
      );
      final round = RepTrackerSettings.fromMap(settings.toMap());
      expect(round.pullUpDailyGoal, 40);
      expect(round.pushUpDailyGoal, 120);
      expect(round.restSeconds, 45);
      expect(round.updatedAt.isAtSameMomentAs(created), isTrue);

      final clampedLow = RepTrackerSettings.fromMap({
        'pullUpDailyGoal': 2,
        'pushUpDailyGoal': -4,
        'restSeconds': 5,
      });
      expect(clampedLow.pullUpDailyGoal, RepTrackerSettings.minDailyGoal);
      expect(clampedLow.pushUpDailyGoal, RepTrackerSettings.minDailyGoal);
      expect(clampedLow.restSeconds, RepTrackerSettings.minRestSeconds);

      final clampedHigh = RepTrackerSettings.fromMap({
        'pullUpDailyGoal': 5000,
        'pushUpDailyGoal': 9999,
        'restSeconds': 9999,
        'updatedAt': created.millisecondsSinceEpoch,
      });
      expect(clampedHigh.pullUpDailyGoal, RepTrackerSettings.maxDailyGoal);
      expect(clampedHigh.pushUpDailyGoal, RepTrackerSettings.maxDailyGoal);
      expect(clampedHigh.restSeconds, RepTrackerSettings.maxRestSeconds);
      expect(clampedHigh.updatedAt.isAtSameMomentAs(created), isTrue);

      final fromTimestamp = RepTrackerSettings.fromMap({
        'updatedAt': Timestamp.fromDate(created),
      });
      expect(fromTimestamp.updatedAt.isAtSameMomentAs(created), isTrue);

      final fallback = RepTrackerSettings.fromMap({'updatedAt': 'garbage'});
      expect(fallback.updatedAt, RepTrackerSettings.defaults.updatedAt);
      expect(fallback.pullUpDailyGoal, 30);
      expect(fallback.restSeconds, 60);
    });

    test('RepExerciseType maps keys and labels', () {
      expect(RepExerciseType.fromKey('pullUp'), RepExerciseType.pullUp);
      expect(RepExerciseType.fromKey('pushUp'), RepExerciseType.pushUp);
      expect(RepExerciseType.fromKey('squat'), isNull);
      expect(RepExerciseType.fromKey(null), isNull);
      expect(RepExerciseType.pullUp.title, 'Pull-Up');
      expect(RepExerciseType.pushUp.title, 'Push-Up');
      expect(RepExerciseType.pullUp.trackerTitle, 'Pull-Up Tracker');
      expect(RepExerciseType.pushUp.sessionTitle, 'Push-Up Session');
      expect(RepExerciseType.pullUp.pluralLabel, 'Pull-Ups');
      expect(RepExerciseType.pushUp.formCue, isNotEmpty);
    });
  });

  group('rep tracker stats', () {
    final now = DateTime(2026, 12, 24, 10);

    List<RepSession> buildSessions() {
      return [
        _makeSession(
          id: 'p1',
          type: RepExerciseType.pullUp,
          reps: const [15, 10],
          completedAt: DateTime(2026, 12, 24, 8),
        ),
        _makeSession(
          id: 'p2',
          type: RepExerciseType.pullUp,
          reps: const [12, 12],
          completedAt: DateTime(2026, 12, 23, 18),
        ),
        _makeSession(
          id: 'p3',
          type: RepExerciseType.pullUp,
          reps: const [10, 8],
          completedAt: DateTime(2026, 12, 22, 9),
        ),
        _makeSession(
          id: 'p4',
          type: RepExerciseType.pullUp,
          reps: const [20],
          completedAt: DateTime(2026, 12, 21, 7),
        ),
        _makeSession(
          id: 'p5',
          type: RepExerciseType.pullUp,
          reps: const [20, 20, 20],
          completedAt: DateTime(2026, 12, 20, 10),
        ),
        _makeSession(
          id: 'p6',
          type: RepExerciseType.pullUp,
          reps: const [8],
          completedAt: DateTime(2026, 12, 18, 11),
        ),
        _makeSession(
          id: 'u1',
          type: RepExerciseType.pushUp,
          reps: const [30],
          completedAt: DateTime(2026, 12, 24, 9),
        ),
        _makeSession(
          id: 'u2',
          type: RepExerciseType.pushUp,
          reps: const [25, 25],
          completedAt: DateTime(2026, 11, 30, 9),
        ),
      ];
    }

    test('computes pull-up totals, week, chart, streaks and goals', () {
      final stats = RepTrackerStats.from(
        buildSessions(),
        RepExerciseType.pullUp,
        now: now,
      );

      expect(stats.sessions.length, 6);
      expect(stats.sessions.first.id, 'p1');
      expect(stats.totalReps, 155);
      expect(stats.totalSets, 11);
      expect(stats.todayReps, 25);
      expect(stats.todaySets, 2);
      expect(stats.todaySessions, 1);
      expect(stats.personalBestSet, 20);
      expect(stats.bestSessionReps, 60);
      expect(stats.bestSession?.id, 'p5');
      expect(stats.averagePerSession, closeTo(155 / 6, 0.0001));
      expect(stats.thisWeekReps, 87);
      expect(stats.thisWeekActiveDays, 4);
      expect(stats.isActiveToday, isTrue);
      expect(stats.currentStreak, 5);
      expect(stats.longestStreak, 5);

      expect(stats.last7DayReps, 155);
      expect(stats.activeDaysLast7, 6);
      expect(stats.averagePerActiveDayLast7, 26);
      expect(
        stats.last7Days.map((day) => day.reps).toList(),
        [8, 0, 60, 20, 18, 24, 25],
      );
      expect(stats.last7Days.first.date, DateTime(2026, 12, 18));
      expect(stats.last7Days.last.date, DateTime(2026, 12, 24));

      expect(stats.goalProgress(30), closeTo(25 / 30, 0.0001));
      expect(stats.goalProgress(20), 1.0);
      expect(stats.goalProgress(0), 0.0);
      expect(stats.goalProgress(-10), 0.0);
      expect(stats.goalPercent(30), 83);
      expect(stats.goalPercent(40), 63);
      expect(stats.goalPercent(0), 0);
    });

    test('computes push-up stats and combined overview', () {
      final all = buildSessions();
      final pushStats = RepTrackerStats.from(
        all,
        RepExerciseType.pushUp,
        now: now,
      );
      expect(pushStats.totalReps, 80);
      expect(pushStats.totalSets, 3);
      expect(pushStats.todayReps, 30);
      expect(pushStats.thisWeekReps, 30);
      expect(pushStats.thisWeekActiveDays, 1);
      expect(pushStats.currentStreak, 1);
      expect(pushStats.longestStreak, 1);

      final overview = RepTrackerOverview.from(all, now: now);
      expect(overview.totalReps, 235);
      expect(overview.totalSessions, 8);
      expect(overview.totalSets, 14);
      expect(overview.thisWeekReps, 117);
      expect(overview.activeDaysThisWeek, 4);
      expect(overview.currentStreak, 5);
      expect(overview.longestStreak, 5);
    });

    test('handles empty history and streak helpers', () {
      final empty = RepTrackerStats.from(
        const [],
        RepExerciseType.pullUp,
        now: now,
      );
      expect(empty.isEmpty, isTrue);
      expect(empty.totalReps, 0);
      expect(empty.todayReps, 0);
      expect(empty.bestSession, isNull);
      expect(empty.currentStreak, 0);
      expect(empty.longestStreak, 0);
      expect(empty.goalProgress(30), 0);
      expect(empty.goalPercent(30), 0);
      expect(empty.last7Days.length, 7);
      expect(empty.last7Days.every((day) => day.reps == 0), isTrue);

      final emptyOverview = RepTrackerOverview.from(const [], now: now);
      expect(emptyOverview.totalReps, 0);
      expect(emptyOverview.totalSessions, 0);
      expect(emptyOverview.thisWeekReps, 0);
      expect(emptyOverview.currentStreak, 0);

      final todayAndYesterday = {
        DateTime.utc(2026, 12, 23),
        DateTime.utc(2026, 12, 24),
      };
      expect(currentStreakFromDays(todayAndYesterday, now), 2);
      expect(
        currentStreakFromDays({DateTime.utc(2026, 12, 23)}, now),
        1,
      );
      expect(
        currentStreakFromDays({
          DateTime.utc(2026, 12, 20),
          DateTime.utc(2026, 12, 21),
        }, now),
        0,
      );
      expect(
        currentStreakFromDays({DateTime.utc(2026, 12, 24)}, now),
        1,
      );
      expect(currentStreakFromDays({}, now), 0);

      expect(
        longestStreakFromDays({
          DateTime.utc(2026, 12, 18),
          DateTime.utc(2026, 12, 20),
          DateTime.utc(2026, 12, 21),
          DateTime.utc(2026, 12, 22),
          DateTime.utc(2026, 12, 24),
        }),
        3,
      );
      expect(longestStreakFromDays({}), 0);
      expect(longestStreakFromDays({DateTime.utc(2026, 12, 24)}), 1);
    });
  });
}
