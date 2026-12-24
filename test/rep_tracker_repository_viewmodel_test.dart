import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:resolve/model/rep_tracker.dart';
import 'package:resolve/repository/rep_tracker_repository_impl.dart';
import 'package:resolve/viewmodel/rep_tracker_viewmodel.dart';
import 'package:shared_preferences/shared_preferences.dart';

RepSession _session({
  String id = 'sess',
  RepExerciseType type = RepExerciseType.pullUp,
  List<int> reps = const [10],
  DateTime? completedAt,
  int durationSeconds = 60,
}) {
  return RepSession(
    id: id,
    type: type,
    sets: reps.map((value) => RepSet(reps: value)).toList(),
    durationSeconds: durationSeconds,
    completedAt: completedAt ?? DateTime(2026, 12, 24, 9),
  );
}

class _FailingDeleteRepository extends RepTrackerRepositoryImpl {
  _FailingDeleteRepository() : super(useFirestore: false);

  @override
  Future<void> deleteSession(String sessionId) async {
    throw Exception('delete failed');
  }
}

class _FailingSettingsRepository extends RepTrackerRepositoryImpl {
  _FailingSettingsRepository() : super(useFirestore: false);

  @override
  Future<RepTrackerSettings> saveSettings(RepTrackerSettings settings) async {
    throw Exception('settings failed');
  }
}

class _FailingLoadRepository extends RepTrackerRepositoryImpl {
  _FailingLoadRepository() : super(useFirestore: false);

  @override
  Future<List<RepSession>> fetchSessions() async {
    throw Exception('load failed');
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final now = DateTime(2026, 12, 24, 10);

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  RepTrackerRepositoryImpl repository() =>
      RepTrackerRepositoryImpl(useFirestore: false);

  RepTrackerViewModel vmWith(
    RepTrackerRepositoryImpl repo, {
    DateTime? clockNow,
  }) {
    return RepTrackerViewModel(
      repository: repo,
      clock: () => clockNow ?? now,
    );
  }

  group('offline rep tracker repository', () {
    test('starts empty with default settings', () async {
      final repo = repository();

      expect(await repo.fetchSessions(), isEmpty);

      final settings = await repo.loadSettings();
      expect(settings.pullUpDailyGoal, 30);
      expect(settings.pushUpDailyGoal, 100);
      expect(settings.restSeconds, 60);
      expect(repo.toString(), isNotEmpty);
    });

    test('saves, sorts, generates ids, persists and deletes sessions',
        () async {
      final repo = repository();
      final older = await repo.saveSession(_session(
        id: '  older  ',
        completedAt: DateTime(2026, 12, 22, 8),
      ));
      expect(older.id, 'older');

      final generated = await repo.saveSession(_session(
        id: '   ',
        type: RepExerciseType.pushUp,
        reps: const [20, 15],
        completedAt: DateTime(2026, 12, 23, 8),
      ));
      expect(generated.id, startsWith('rep_pushUp_'));
      expect(generated.id.length, greaterThan('rep_pushUp_'.length));

      final newest = await repo.saveSession(_session(
        id: 'newest',
        completedAt: DateTime(2026, 12, 24, 8),
      ));

      final fetched = await repo.fetchSessions();
      expect(fetched.map((item) => item.id).toList(), [
        newest.id,
        generated.id,
        'older',
      ]);

      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString('resolve_rep_tracker_sessions_v1_local');
      expect(raw, isNotNull);
      final decoded = jsonDecode(raw!) as List<dynamic>;
      expect(decoded.length, 3);

      final reloadedRepo = repository();
      final reloaded = await reloadedRepo.fetchSessions();
      expect(reloaded.map((item) => item.id).toList(), [
        newest.id,
        generated.id,
        'older',
      ]);
      expect(
        reloaded.firstWhere((item) => item.id == generated.id).totalReps,
        35,
      );

      await reloadedRepo.deleteSession(generated.id);
      final afterDelete = await repository().fetchSessions();
      expect(afterDelete.map((item) => item.id).toList(), [
        newest.id,
        'older',
      ]);

      await reloadedRepo.deleteSession('missing');
      expect((await reloadedRepo.fetchSessions()).length, 2);
    });

    test('ignores corrupt or partially invalid local data', () async {
      final repo = repository();
      SharedPreferences.setMockInitialValues({
        'resolve_rep_tracker_sessions_v1_local': 'not-json',
      });
      expect(await repo.fetchSessions(), isEmpty);

      SharedPreferences.setMockInitialValues({
        'resolve_rep_tracker_sessions_v1_local': jsonEncode([
          'bad-row',
          {'id': 'broken', 'type': 'squat', 'sets': []},
          {..._session(id: 'good').toJson(), 'id': 'good'},
        ]),
      });
      final fetched = await repo.fetchSessions();
      expect(fetched.map((item) => item.id).toList(), ['good']);

      SharedPreferences.setMockInitialValues({
        'resolve_rep_tracker_sessions_v1_local': jsonEncode({'id': 'x'}),
      });
      expect(await repo.fetchSessions(), isEmpty);

      SharedPreferences.setMockInitialValues({
        'resolve_rep_tracker_settings_v1_local': '{broken',
      });
      final settings = await repo.loadSettings();
      expect(settings.pullUpDailyGoal, 30);
      expect(settings.restSeconds, 60);
    });

    test('saves and reloads clamped settings', () async {
      final repo = repository();
      final before = DateTime.now().subtract(const Duration(seconds: 1));
      final saved = await repo.saveSettings(
        RepTrackerSettings.defaults.copyWith(
          pullUpDailyGoal: 45,
          pushUpDailyGoal: 120,
          restSeconds: 45,
          updatedAt: DateTime.utc(2001),
        ),
      );
      expect(saved.pullUpDailyGoal, 45);
      expect(saved.pushUpDailyGoal, 120);
      expect(saved.restSeconds, 45);
      expect(saved.updatedAt.isAfter(before), isTrue);

      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString('resolve_rep_tracker_settings_v1_local');
      expect(raw, isNotNull);

      final loaded = await repository().loadSettings();
      expect(loaded.pullUpDailyGoal, 45);
      expect(loaded.pushUpDailyGoal, 120);
      expect(loaded.restSeconds, 45);

      await repo.saveSettings(
        RepTrackerSettings.defaults.copyWith(
          pullUpDailyGoal: 1,
          pushUpDailyGoal: 5000,
          restSeconds: 900,
        ),
      );
      final extreme = await repository().loadSettings();
      expect(extreme.pullUpDailyGoal, RepTrackerSettings.minDailyGoal);
      expect(extreme.pushUpDailyGoal, RepTrackerSettings.maxDailyGoal);
      expect(extreme.restSeconds, RepTrackerSettings.maxRestSeconds);
    });
  });

  group('RepTrackerViewModel', () {
    test('loads sorted data and exposes stats and settings', () async {
      final repo = repository();
      await repo.saveSession(_session(
        id: 'p_old',
        completedAt: DateTime(2026, 12, 20, 8),
        reps: const [5],
      ));
      await repo.saveSession(_session(
        id: 'u_new',
        type: RepExerciseType.pushUp,
        completedAt: DateTime(2026, 12, 24, 8),
        reps: const [40, 20],
      ));
      await repo.saveSettings(
        RepTrackerSettings.defaults.copyWith(
          pullUpDailyGoal: 40,
          pushUpDailyGoal: 120,
          restSeconds: 45,
        ),
      );

      final vm = vmWith(repo);
      await vm.load();

      expect(vm.isLoaded, isTrue);
      expect(vm.isLoading, isFalse);
      expect(vm.errorMessage, isNull);
      expect(vm.hasAnySessions, isTrue);
      expect(vm.allSessions.map((item) => item.id).toList(), ['u_new', 'p_old']);
      expect(vm.recentSessions(limit: 1).map((item) => item.id), ['u_new']);
      expect(vm.sessionsFor(RepExerciseType.pullUp).map((item) => item.id), [
        'p_old',
      ]);
      expect(vm.totalRepsAll, 65);
      expect(vm.dailyGoalFor(RepExerciseType.pullUp), 40);
      expect(vm.dailyGoalFor(RepExerciseType.pushUp), 120);
      expect(vm.restSeconds, 45);
      expect(vm.statsFor(RepExerciseType.pushUp).todayReps, 60);
      expect(vm.overview.totalSessions, 2);
      expect(vm.overview.totalReps, 65);

      await vm.load();
      expect(vm.isLoaded, isTrue);
    });

    test('saveSession computes PR and goal outcomes and filters zero sets',
        () async {
      final repo = repository();
      final vm = vmWith(repo);
      await vm.load();

      final first = await vm.saveSession(
        type: RepExerciseType.pullUp,
        sets: const [RepSet(reps: 10), RepSet(reps: 8), RepSet(reps: 12)],
        durationSeconds: 90,
      );
      expect(first, isNotNull);
      expect(first!.session.id, startsWith('rep_pullUp_'));
      expect(first.session.totalReps, 30);
      expect(first.isNewBestSet, isTrue);
      expect(first.isNewBestSession, isTrue);
      expect(first.isGoalReached, isTrue);
      expect(first.todayReps, 30);
      expect(first.dailyGoal, 30);

      final push = await vm.saveSession(
        type: RepExerciseType.pushUp,
        sets: const [
          RepSet(reps: 50),
          RepSet(reps: 0),
          RepSet(reps: 60),
        ],
        durationSeconds: -10,
      );
      expect(push, isNotNull);
      expect(push!.session.sets, const [RepSet(reps: 50), RepSet(reps: 60)]);
      expect(push.session.durationSeconds, 0);
      expect(push.session.totalReps, 110);
      expect(push.isNewBestSet, isTrue);
      expect(push.isNewBestSession, isTrue);
      expect(push.isGoalReached, isTrue);
      expect(push.todayReps, 110);
      expect(push.dailyGoal, 100);

      final second = await vm.saveSession(
        type: RepExerciseType.pullUp,
        sets: const [RepSet(reps: 5), RepSet(reps: 4)],
        durationSeconds: 30,
      );
      expect(second, isNotNull);
      expect(second!.session.totalReps, 9);
      expect(second.isNewBestSet, isFalse);
      expect(second.isNewBestSession, isFalse);
      expect(second.isGoalReached, isTrue);
      expect(second.todayReps, 39);

      expect(vm.allSessions.length, 3);
      expect(vm.statsFor(RepExerciseType.pullUp).todayReps, 39);
      expect(vm.statsFor(RepExerciseType.pushUp).todayReps, 110);
    });

    test('saveSession handles earlier days and rejects empty sets', () async {
      final vm = vmWith(repository());
      await vm.load();

      final earlier = await vm.saveSession(
        type: RepExerciseType.pullUp,
        sets: const [RepSet(reps: 7)],
        durationSeconds: -5,
        completedAt: DateTime(2026, 12, 23, 12),
      );
      expect(earlier, isNotNull);
      expect(earlier!.isNewBestSet, isTrue);
      expect(earlier.isNewBestSession, isTrue);
      expect(earlier.isGoalReached, isFalse);
      expect(earlier.todayReps, 0);
      expect(earlier.session.durationSeconds, 0);
      expect(earlier.session.completedAt, DateTime(2026, 12, 23, 12));

      final invalid = await vm.saveSession(
        type: RepExerciseType.pushUp,
        sets: const [RepSet(reps: 0), RepSet(reps: 0)],
        durationSeconds: 20,
      );
      expect(invalid, isNull);
      expect(vm.allSessions.length, 1);
      expect(vm.errorMessage, 'Log at least one rep before finishing.');

      vm.clearError();
      expect(vm.errorMessage, isNull);
    });

    test('refresh reloads repository data', () async {
      final repo = repository();
      final vm = vmWith(repo);
      await vm.load();
      expect(vm.allSessions, isEmpty);

      await repo.saveSession(_session(
        id: 'remote_added',
        completedAt: DateTime(2026, 12, 23, 9),
      ));
      await vm.refresh();
      expect(vm.allSessions.map((item) => item.id), ['remote_added']);
    });

    test('deleteSession removes session and rolls back on failure', () async {
      final repo = repository();
      await repo.saveSession(_session(id: 'keep'));
      final vm = vmWith(repo);
      await vm.load();

      expect(await vm.deleteSession('keep'), isTrue);
      expect(vm.allSessions, isEmpty);
      expect(await vm.deleteSession('unknown'), isTrue);

      final failingRepo = _FailingDeleteRepository();
      await failingRepo.saveSession(_session(id: 'stuck'));
      final failingVm = vmWith(failingRepo);
      await failingVm.load();
      expect(failingVm.allSessions.length, 1);

      expect(await failingVm.deleteSession('stuck'), isFalse);
      expect(failingVm.allSessions.map((item) => item.id), ['stuck']);
      expect(failingVm.errorMessage, contains('delete'));
    });

    test('settings updates clamp, persist, and roll back on failure',
        () async {
      final vm = vmWith(repository());
      await vm.load();

      expect(await vm.updateDailyGoal(RepExerciseType.pullUp, 2), isTrue);
      expect(vm.dailyGoalFor(RepExerciseType.pullUp), 5);
      expect(await vm.updateDailyGoal(RepExerciseType.pushUp, 99999), isTrue);
      expect(vm.dailyGoalFor(RepExerciseType.pushUp), 1000);
      expect(await vm.updateRestSeconds(1), isTrue);
      expect(vm.restSeconds, 15);
      expect(await vm.updateRestSeconds(9999), isTrue);
      expect(vm.restSeconds, 300);

      expect(await vm.updateDailyGoal(RepExerciseType.pullUp, 42), isTrue);
      expect(await vm.updateRestSeconds(60), isTrue);
      expect(await vm.updateDailyGoal(RepExerciseType.pullUp, 42), isTrue);

      final reloadedVm = vmWith(repository());
      await reloadedVm.load();
      expect(reloadedVm.dailyGoalFor(RepExerciseType.pullUp), 42);
      expect(reloadedVm.dailyGoalFor(RepExerciseType.pushUp), 1000);
      expect(reloadedVm.restSeconds, 60);

      SharedPreferences.setMockInitialValues({});
      final failingVm = vmWith(_FailingSettingsRepository());
      await failingVm.load();
      expect(await failingVm.updateDailyGoal(RepExerciseType.pullUp, 50),
          isFalse);
      expect(failingVm.dailyGoalFor(RepExerciseType.pullUp), 30);
      expect(failingVm.errorMessage, contains('update'));

      expect(await failingVm.updateRestSeconds(45), isFalse);
      expect(failingVm.restSeconds, 60);
    });

    test('load failure exposes an error and leaves no sessions loaded',
        () async {
      final vm = vmWith(_FailingLoadRepository());
      await vm.load();
      expect(vm.isLoaded, isFalse);
      expect(vm.isLoading, isFalse);
      expect(vm.allSessions, isEmpty);
      expect(vm.errorMessage, contains('load'));
    });
  });
}
