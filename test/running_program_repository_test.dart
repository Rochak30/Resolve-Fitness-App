import 'package:flutter_test/flutter_test.dart';
import 'package:resolve/model/running_program.dart';
import 'package:resolve/model/running_progress.dart';
import 'package:resolve/model/user_profile.dart';
import 'package:resolve/repository/bundled_running_program_catalog.dart';
import 'package:resolve/repository/firestore_running_program_backend.dart';
import 'package:resolve/repository/running_program_repository.dart';
import 'package:resolve/repository/running_program_repository_impl.dart';
import 'package:resolve/viewmodel/running_programs_viewmodel.dart';

import 'support/running_test_helpers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('bundled catalog invariants', () {
    test(
      'asset contains the five running programs with valid schedules',
      () async {
        final programs = await loadBundledRunningPrograms();
        expect(programs.map((p) => p.id).toList(), [
          'run_c25k',
          'run_5k',
          'run_10k',
          'run_half',
          'run_marathon',
        ]);
        expect(programs.map((p) => p.weeks).toList(), [9, 6, 8, 12, 16]);
        expect(programs.map((p) => p.daysPerWeek).toList(), [3, 3, 4, 5, 6]);
        expect(programs.map((p) => p.level).toList(), [
          FitnessLevel.beginner,
          FitnessLevel.beginner,
          FitnessLevel.intermediate,
          FitnessLevel.advanced,
          FitnessLevel.advanced,
        ]);

        for (final program in programs) {
          expect(program.title.trim(), isNotEmpty);
          expect(program.description.trim(), isNotEmpty);
          expect(program.schedule.length, program.weeks);
          expect(program.totalSessions, program.weeks * program.daysPerWeek);
          expect(program.findDayByKey('w1d1'), isNotNull);
          expect(program.findDayByKey('w0d1'), isNull);
          expect(program.findDayByKey('w1d8'), isNull);
          expect(program.findDayByKey('bad'), isNull);
          for (var w = 0; w < program.schedule.length; w++) {
            final week = program.schedule[w];
            expect(week.weekNumber, w + 1);
            expect(week.days.length, 7);
            expect(week.sessionCount, program.daysPerWeek);
            for (var d = 0; d < week.days.length; d++) {
              expect(week.days[d].dayOfWeek, d + 1);
              if (week.days[d].isRestDay) {
                expect(week.days[d].type, RunningSessionType.rest);
              }
            }
          }
        }
      },
    );

    test('program roundtrips through map serialization', () async {
      final program = (await loadBundledRunningPrograms()).first;
      final restored = RunningProgram.fromMap(program.id, program.toMap());
      expect(restored.id, program.id);
      expect(restored.title, program.title);
      expect(restored.subtitle, program.subtitle);
      expect(restored.description, program.description);
      expect(restored.level, program.level);
      expect(restored.weeks, program.weeks);
      expect(restored.daysPerWeek, program.daysPerWeek);
      expect(restored.distanceLabel, program.distanceLabel);
      expect(restored.sortOrder, program.sortOrder);
      expect(restored.schedule.length, program.schedule.length);
      for (var w = 0; w < program.schedule.length; w++) {
        final expectedWeek = program.schedule[w];
        final actualWeek = restored.schedule[w];
        expect(actualWeek.weekNumber, expectedWeek.weekNumber);
        expect(actualWeek.focus, expectedWeek.focus);
        expect(actualWeek.days, expectedWeek.days);
      }
    });

    test('rejects malformed catalog entries', () async {
      final program = (await loadBundledRunningPrograms()).first;
      final map = program.toMap();

      expect(
        () => RunningProgram.fromMap('', map),
        throwsA(isA<FormatException>()),
      );
      expect(
        () => RunningProgram.fromMap('run_x', {...map, 'title': '  '}),
        throwsA(isA<FormatException>()),
      );
      expect(
        () => RunningProgram.fromMap('run_x', {...map, 'schedule': []}),
        throwsA(isA<FormatException>()),
      );
      expect(
        () => RunningProgram.fromMap('run_x', {...map, 'weeks': 99}),
        throwsA(isA<FormatException>()),
      );
      expect(
        () => RunningProgram.fromMap('run_x', {...map, 'daysPerWeek': 2}),
        throwsA(isA<FormatException>()),
      );
      expect(
        () => RunningSessionType.fromString('swim'),
        throwsA(isA<FormatException>()),
      );
    });

    test(
      'Firestore backend serves the catalog from the bundled asset',
      () async {
        expect(runningProgramsAssetPath, 'test_data/running_programs.json');
        final backend = FirestoreRunningProgramBackend(useFirestore: false);
        final programs = await backend.fetchCatalog();
        expect(programs.map((p) => p.id).toList(), [
          'run_c25k',
          'run_5k',
          'run_10k',
          'run_half',
          'run_marathon',
        ]);
      },
    );
  });

  group('RunningProgress', () {
    test('marks sessions complete and incomplete while keeping startedAt', () {
      final started = DateTime(2026, 1, 1, 8);
      final progress = RunningProgress(
        programId: 'run_c25k',
        startedAt: started,
      );
      expect(progress.completedCount, 0);

      final step1 = progress.withSession(
        'w1d1',
        true,
        now: DateTime(2026, 1, 1, 9),
      );
      expect(step1.isCompleted('w1d1'), isTrue);
      expect(step1.completedCount, 1);
      expect(step1.startedAt, started);
      expect(step1.updatedAt, DateTime(2026, 1, 1, 9));

      final step2 = step1.withSession(
        'w1d3',
        true,
        now: DateTime(2026, 1, 3, 9),
      );
      expect(step2.completedCount, 2);

      final step3 = step2.withSession(
        'w1d1',
        false,
        now: DateTime(2026, 1, 4, 9),
      );
      expect(step3.isCompleted('w1d1'), isFalse);
      expect(step3.isCompleted('w1d3'), isTrue);
      expect(step3.completedCount, 1);
      expect(step3.startedAt, started);
    });
  });

  group('RunningProgramRepositoryImpl', () {
    late InMemoryRunningProgramBackend backend;
    late RunningProgramRepositoryImpl repo;

    setUp(() {
      backend = InMemoryRunningProgramBackend(userId: 'user-1');
      repo = RunningProgramRepositoryImpl(backend: backend);
    });

    test('requires a signed-in user for every operation', () async {
      backend.userId = null;

      expect(repo.load(), throwsA(isA<RunningAuthRequiredException>()));
      expect(
        repo.startProgram('run_c25k'),
        throwsA(isA<RunningAuthRequiredException>()),
      );
      expect(repo.leaveProgram(), throwsA(isA<RunningAuthRequiredException>()));
      expect(
        repo.setSessionCompleted(
          programId: 'run_c25k',
          sessionKey: 'w1d1',
          completed: true,
        ),
        throwsA(isA<RunningAuthRequiredException>()),
      );
    });

    test('load returns catalog, active program and saved progress', () async {
      backend.activeByUser['user-1'] = 'run_c25k';
      backend.progressFor('user-1')['run_c25k'] = RunningProgress(
        programId: 'run_c25k',
        startedAt: DateTime(2026, 1, 1),
        completedSessions: {'w1d1': DateTime(2026, 1, 1, 10)},
      );

      final snapshot = await repo.load();
      expect(snapshot.programs.length, 5);
      expect(snapshot.activeProgramId, 'run_c25k');
      expect(snapshot.progressByProgram['run_c25k']!.completedCount, 1);
      expect(repo.currentUserId, 'user-1');
    });

    test(
      'start creates progress once and switching preserves the old one',
      () async {
        await repo.startProgram('run_c25k');
        expect(backend.activeFor('user-1'), 'run_c25k');
        final firstProgress = backend.progressFor('user-1')['run_c25k']!;
        expect(firstProgress.completedSessions, isEmpty);

        final done = await repo.setSessionCompleted(
          programId: 'run_c25k',
          sessionKey: 'w1d1',
          completed: true,
        );
        expect(done.isCompleted('w1d1'), isTrue);
        expect(done.startedAt, firstProgress.startedAt);

        // Switching programs only moves the active pointer.
        await repo.startProgram('run_10k');
        expect(backend.activeFor('user-1'), 'run_10k');
        expect(backend.progressFor('user-1')['run_c25k']!.completedCount, 1);
        expect(backend.progressFor('user-1')['run_10k']!.completedCount, 0);

        // Switching back keeps the original startedAt and completed sessions.
        await repo.startProgram('run_c25k');
        final resumed = backend.progressFor('user-1')['run_c25k']!;
        expect(resumed.startedAt, firstProgress.startedAt);
        expect(resumed.completedCount, 1);
        expect(backend.progressFor('user-1')['run_10k']!.completedCount, 0);
      },
    );

    test('leave only clears the active pointer', () async {
      await repo.startProgram('run_c25k');
      await repo.setSessionCompleted(
        programId: 'run_c25k',
        sessionKey: 'w1d1',
        completed: true,
      );

      await repo.leaveProgram();
      expect(backend.activeFor('user-1'), isNull);
      expect(backend.progressFor('user-1')['run_c25k']!.completedCount, 1);

      final snapshot = await repo.load();
      expect(snapshot.activeProgramId, isNull);
      expect(snapshot.progressByProgram['run_c25k']!.completedCount, 1);
    });

    test('start rejects unknown programs', () async {
      expect(
        repo.startProgram('run_unknown'),
        throwsA(isA<RunningProgramException>()),
      );
      expect(backend.activeFor('user-1'), isNull);
    });

    test(
      'session completion validates active program, day and rest days',
      () async {
        // Not active yet.
        expect(
          repo.setSessionCompleted(
            programId: 'run_c25k',
            sessionKey: 'w1d1',
            completed: true,
          ),
          throwsA(isA<RunningProgramException>()),
        );

        await repo.startProgram('run_c25k');

        // Week 1 day 2 is a rest day for Couch to 5K.
        expect(
          repo.setSessionCompleted(
            programId: 'run_c25k',
            sessionKey: 'w1d2',
            completed: true,
          ),
          throwsA(isA<RunningProgramException>()),
        );

        // Unknown session key and unknown program.
        expect(
          repo.setSessionCompleted(
            programId: 'run_c25k',
            sessionKey: 'w99d1',
            completed: true,
          ),
          throwsA(isA<RunningProgramException>()),
        );
        expect(
          repo.setSessionCompleted(
            programId: 'run_unknown',
            sessionKey: 'w1d1',
            completed: true,
          ),
          throwsA(isA<RunningProgramException>()),
        );

        // A program that is not the active one cannot be updated either.
        expect(
          repo.setSessionCompleted(
            programId: 'run_5k',
            sessionKey: 'w1d1',
            completed: true,
          ),
          throwsA(isA<RunningProgramException>()),
        );
        expect(backend.progressFor('user-1')['run_5k'], isNull);
      },
    );

    test('progress is isolated per user', () async {
      await repo.startProgram('run_c25k');
      await repo.setSessionCompleted(
        programId: 'run_c25k',
        sessionKey: 'w1d1',
        completed: true,
      );

      backend.userId = 'user-2';
      final otherSnapshot = await repo.load();
      expect(otherSnapshot.activeProgramId, isNull);
      expect(otherSnapshot.progressByProgram, isEmpty);

      await repo.startProgram('run_5k');
      final firstUser = backend.progressFor('user-1');
      expect(firstUser['run_c25k']!.completedCount, 1);
      expect(firstUser['run_5k'], isNull);
      expect(backend.progressFor('user-2')['run_5k']!.completedCount, 0);
      expect(backend.activeFor('user-1'), 'run_c25k');
      expect(backend.activeFor('user-2'), 'run_5k');
    });
  });

  group('RunningProgramsViewModel', () {
    test('load populates state and filters by level', () async {
      final backend = InMemoryRunningProgramBackend(userId: 'user-1');
      final vm = RunningProgramsViewModel(
        repository: RunningProgramRepositoryImpl(backend: backend),
      );
      expect(vm.hasLoaded, isFalse);

      await vm.load();
      expect(vm.hasLoaded, isTrue);
      expect(vm.errorMessage, isNull);
      expect(vm.programs.length, 5);
      expect(vm.filteredPrograms.length, 5);
      expect(vm.currentUserId, 'user-1');

      vm.selectLevel(FitnessLevel.beginner);
      expect(vm.filteredPrograms.map((p) => p.id).toList(), [
        'run_c25k',
        'run_5k',
      ]);
      vm.selectLevel(FitnessLevel.advanced);
      expect(vm.filteredPrograms.map((p) => p.id).toList(), [
        'run_half',
        'run_marathon',
      ]);
      vm.selectLevel(null);
      expect(vm.filteredPrograms.length, 5);
    });

    test('load reports signed-out and error states', () async {
      final backend = InMemoryRunningProgramBackend(userId: null);
      final vm = RunningProgramsViewModel(
        repository: RunningProgramRepositoryImpl(backend: backend),
      );
      await vm.load();
      expect(vm.requiresSignIn, isTrue);
      expect(vm.hasLoaded, isTrue);
      expect(vm.programs, isEmpty);

      backend.userId = 'user-1';
      backend.failFetchCatalog = true;
      await vm.load();
      expect(vm.requiresSignIn, isFalse);
      expect(vm.errorMessage, isNotNull);
      expect(vm.programs, isEmpty);

      backend.failFetchCatalog = false;
      await vm.load();
      expect(vm.errorMessage, isNull);
      expect(vm.programs.length, 5);
    });

    test('start, toggle, leave and resume keep progress in state', () async {
      final backend = InMemoryRunningProgramBackend(userId: 'user-1');
      final vm = RunningProgramsViewModel(
        repository: RunningProgramRepositoryImpl(backend: backend),
      );
      await vm.load();

      expect(await vm.startProgram('run_c25k'), isTrue);
      expect(vm.isActive('run_c25k'), isTrue);
      expect(vm.activeProgramId, 'run_c25k');

      final program = vm.programById('run_c25k')!;
      expect(vm.nextSessionKey(program), 'w1d1');
      expect(vm.currentWeekNumber(program), 1);

      expect(
        await vm.setSessionCompleted(
          programId: 'run_c25k',
          sessionKey: 'w1d1',
          completed: true,
        ),
        isTrue,
      );
      expect(vm.isCompleted('run_c25k', 'w1d1'), isTrue);
      expect(vm.completedCount('run_c25k'), 1);
      expect(vm.progressRatio('run_c25k'), closeTo(1 / 27, 0.0001));
      expect(vm.nextSessionKey(program), 'w1d3');

      // Marking inactive programs is rejected and surfaces an action error.
      expect(
        await vm.setSessionCompleted(
          programId: 'run_5k',
          sessionKey: 'w1d1',
          completed: true,
        ),
        isFalse,
      );
      expect(vm.actionError, isNotNull);
      vm.clearActionError();
      expect(vm.actionError, isNull);

      // Toggle the session back off.
      expect(
        await vm.setSessionCompleted(
          programId: 'run_c25k',
          sessionKey: 'w1d1',
          completed: false,
        ),
        isTrue,
      );
      expect(vm.isCompleted('run_c25k', 'w1d1'), isFalse);
      expect(vm.nextSessionKey(program), 'w1d1');

      await vm.setSessionCompleted(
        programId: 'run_c25k',
        sessionKey: 'w1d1',
        completed: true,
      );

      // Switch to another program; the first one stays saved and inactive.
      expect(await vm.startProgram('run_half'), isTrue);
      expect(vm.isActive('run_c25k'), isFalse);
      expect(vm.isActive('run_half'), isTrue);
      expect(vm.completedCount('run_c25k'), 1);

      // Leave: progress remains, no active program.
      expect(await vm.leaveProgram(), isTrue);
      expect(vm.activeProgramId, isNull);
      expect(vm.completedCount('run_c25k'), 1);

      // Resume keeps prior sessions.
      expect(await vm.startProgram('run_c25k'), isTrue);
      expect(vm.isActive('run_c25k'), isTrue);
      expect(vm.isCompleted('run_c25k', 'w1d1'), isTrue);
      // Initial docs for run_c25k and run_half plus three w1d1 toggles.
      expect(backend.saveProgressCalls, 5);
    });

    test(
      'nextSessionKey and currentWeekNumber advance through the plan',
      () async {
        final backend = InMemoryRunningProgramBackend(userId: 'user-1');
        final vm = RunningProgramsViewModel(
          repository: RunningProgramRepositoryImpl(backend: backend),
        );
        await vm.load();
        await vm.startProgram('run_c25k');
        final program = vm.programById('run_c25k')!;

        // Complete all of week 1 (training days are Mon, Wed, Fri).
        for (final key in ['w1d1', 'w1d3', 'w1d5']) {
          await vm.setSessionCompleted(
            programId: 'run_c25k',
            sessionKey: key,
            completed: true,
          );
        }
        expect(vm.currentWeekNumber(program), 2);
        expect(vm.nextSessionKey(program), 'w2d1');

        // Complete the whole program.
        for (final week in program.schedule) {
          for (final day in week.days) {
            if (day.isRestDay) continue;
            await vm.setSessionCompleted(
              programId: 'run_c25k',
              sessionKey: RunningProgram.sessionKey(
                week.weekNumber,
                day.dayOfWeek,
              ),
              completed: true,
            );
          }
        }
        expect(vm.nextSessionKey(program), isNull);
        expect(vm.completedCount('run_c25k'), program.totalSessions);
        expect(vm.currentWeekNumber(program), program.schedule.last.weekNumber);
      },
    );
  });
}
