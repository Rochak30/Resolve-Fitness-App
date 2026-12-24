import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:resolve/core/app_routes.dart';
import 'package:resolve/model/calisthenics_program.dart';
import 'package:resolve/model/progressive_overload.dart';
import 'package:resolve/model/user_profile.dart';
import 'package:resolve/repository/calisthenics_repository_impl.dart';
import 'package:resolve/view/calisthenics/calisthenics_detail_screen.dart';
import 'package:resolve/view/calisthenics/calisthenics_log_screen.dart';
import 'package:resolve/view/calisthenics/calisthenics_screen.dart';
import 'package:resolve/viewmodel/calisthenics_viewmodel.dart';
import 'package:resolve/viewmodel/profile_viewmodel.dart';
import 'package:resolve/viewmodel/workout_viewmodel.dart';
import 'package:resolve/repository/workout_repository_impl.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget _buildApp({
  required CalisthenicsViewModel vm,
  Size size = const Size(390, 844),
  double textScale = 1.0,
}) {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider<CalisthenicsViewModel>.value(value: vm),
      ChangeNotifierProvider(create: (_) => ProfileViewModel()),
      ChangeNotifierProvider(
        create: (_) => WorkoutViewModel(repository: WorkoutRepositoryImpl()),
      ),
    ],
    child: MediaQuery(
      data: MediaQueryData(
        size: size,
        textScaler: TextScaler.linear(textScale),
      ),
      child: MaterialApp(
        initialRoute: AppRoutes.calisthenicsPrograms,
        routes: {
          AppRoutes.calisthenicsPrograms: (_) => const CalisthenicsScreen(),
          AppRoutes.profile: (_) => const Scaffold(body: Text('Profile')),
          AppRoutes.dashboard: (_) => const Scaffold(body: Text('Dashboard')),
          AppRoutes.exerciseSelection: (_) =>
              const Scaffold(body: Text('Workout')),
          AppRoutes.meals: (_) => const Scaffold(body: Text('Meals')),
        },
        onGenerateRoute: AppRoutes.onGenerateRoute,
      ),
    ),
  );
}

CalisthenicsSessionLog _logFor(
  String exerciseId,
  List<int> repsPerSet, {
  String muscle = 'Chest',
  int levelIndex = 0,
  String levelName = 'Level 1',
  int rpe = 7,
  DateTime? at,
  String programId = 'cal_001',
  double addedKg = 0,
}) {
  return CalisthenicsSessionLog(
    programId: programId,
    programTitle: 'Beginner Foundations',
    dayTitle: 'Full Body A',
    weekNumber: 1,
    completedAt: at ?? DateTime.now(),
    durationSeconds: 1200,
    bodyweightKg: 70,
    sets: [
      for (final reps in repsPerSet)
        CalisthenicsSetLog(
          exerciseId: exerciseId,
          exerciseName: 'Push-Up Progression',
          muscle: muscle,
          levelIndex: levelIndex,
          levelName: levelName,
          reps: reps,
          addedKg: addedKg,
          rpe: rpe,
        ),
    ],
  );
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('CalisthenicsProgram model', () {
    test('seed catalog has 6 programs with a full 7-day week each', () async {
      final repo = CalisthenicsRepositoryImpl(useFirestore: false);
      final programs = await repo.fetchAll();

      expect(programs.length, 6);
      expect(programs.first.title, 'Beginner Foundations');
      expect(programs.first.focus, CalisthenicsFocus.fullBody);
      expect(programs.first.level, FitnessLevel.beginner);
      expect(programs.first.daysPerWeek, 3);
      expect(programs.first.week.length, 7);
      expect(programs.map((p) => p.id), containsAll(['cal_001', 'cal_006']));

      final foundations = programs.first;
      final monday = foundations.dayForWeekday(1)!;
      expect(monday.isRest, isFalse);
      expect(monday.exercises.map((e) => e.name), contains('Push-Up Progression'));
      expect(monday.exercises.first.levels.length, greaterThan(1));
      expect(foundations.dayForWeekday(2)!.isRest, isTrue);
    });

    test('Firestore map round-trip preserves nested ladder and days', () async {
      final repo = CalisthenicsRepositoryImpl(useFirestore: false);
      final programs = await repo.fetchAll();
      final program = programs.firstWhere((p) => p.id == 'cal_003');

      final roundTrip = CalisthenicsProgram.fromMap(program.id, program.toMap());

      expect(roundTrip.title, program.title);
      expect(roundTrip.focus, program.focus);
      expect(roundTrip.goal, program.goal);
      expect(roundTrip.weeks, program.weeks);
      expect(roundTrip.moveCount, program.moveCount);
      final pullExercise =
          roundTrip.allExercises.firstWhere((e) => e.id == 'cal_ex_pullup');
      expect(pullExercise.levels.map((l) => l.name), contains('Full Pull-Up'));
    });

    test('invalid id/title throw, unknown enum strings fall back safely', () {
      expect(
        () => CalisthenicsProgram.fromMap(' ', {'title': 'X'}),
        throwsFormatException,
      );
      expect(
        () => CalisthenicsProgram.fromMap('cal_x', {'title': ' '}),
        throwsFormatException,
      );

      final program = CalisthenicsProgram.fromMap('cal_x', {
        'title': 'Mystery Program',
        'focus': 'nonsense',
        'goal': 'hypertrophy',
        'level': 'expert',
        'week': [
          {
            'weekday': 1,
            'title': 'Day One',
            'isRest': false,
            'exercises': [
              {
                'id': 'ex_1',
                'name': 'Push-Up',
                'levels': [
                  {'name': 'Full Push-Up', 'sets': 3, 'minReps': 5, 'maxReps': 10},
                ],
              },
            ],
          },
          {'weekday': 9, 'title': 'Broken day'},
        ],
      });
      expect(program.focus, CalisthenicsFocus.fullBody);
      expect(program.goal, CalisthenicsGoal.muscleGain);
      expect(program.level, FitnessLevel.beginner);
      expect(program.week.length, 1); // weekday 9 skipped
    });
  });

  group('ProgressiveOverloadEngine', () {
    CalisthenicsExercise exercise() => const CalisthenicsExercise(
          id: 'ex_push',
          name: 'Push-Up',
          category: 'Push',
          muscle: 'Chest',
          cue: 'Press the floor away.',
          tempo: '2-0-1-0',
          restSeconds: 60,
          isHold: false,
          levels: [
            CalisthenicsLevel(name: 'Incline Push-Up', sets: 3, minReps: 8, maxReps: 12),
            CalisthenicsLevel(name: 'Full Push-Up', sets: 3, minReps: 5, maxReps: 10),
            CalisthenicsLevel(name: 'Decline Push-Up', sets: 3, minReps: 5, maxReps: 8),
          ],
        );

    test('no history suggests starting at the start level', () {
      final suggestion = ProgressiveOverloadEngine.suggestForExercise(
        exercise: exercise(),
        history: const [],
      );
      expect(suggestion.action, OverloadAction.start);
      expect(suggestion.targetLevelName, 'Incline Push-Up');
      expect(suggestion.targetLabel, '3 sets x 8–12 reps');
    });

    test('easy top-out sets advance a level', () {
      final history = [
        _logFor(
          'ex_push',
          [12, 12, 12],
          levelIndex: 0,
          levelName: 'Incline Push-Up',
          rpe: 8,
        ),
      ];
      final suggestion = ProgressiveOverloadEngine.suggestForExercise(
        exercise: exercise(),
        history: history,
      );
      expect(suggestion.action, OverloadAction.advanceLevel);
      expect(suggestion.targetLevelName, 'Full Push-Up');
    });

    test('easy mid-range sets add reps', () {
      final history = [
        _logFor(
          'ex_push',
          [9, 9, 9],
          levelIndex: 0,
          levelName: 'Incline Push-Up',
          rpe: 7,
        ),
      ];
      final suggestion = ProgressiveOverloadEngine.suggestForExercise(
        exercise: exercise(),
        history: history,
      );
      expect(suggestion.action, OverloadAction.addReps);
      expect(suggestion.targetMinReps, 11); // avg 9 + 2
      expect(suggestion.targetMaxReps, 12);
    });

    test('grinding sets hold or deload instead of progressing', () {
      final grinding = [
        _logFor(
          'ex_push',
          [8, 8, 8],
          levelIndex: 0,
          levelName: 'Incline Push-Up',
          rpe: 10,
        ),
      ];
      final suggestion = ProgressiveOverloadEngine.suggestForExercise(
        exercise: exercise(),
        history: grinding,
      );
      expect(suggestion.action, OverloadAction.deload);

      final failed = [
        _logFor(
          'ex_push',
          [4, 4, 4],
          levelIndex: 0,
          levelName: 'Incline Push-Up',
          rpe: 7,
        ),
      ];
      final failedSuggestion = ProgressiveOverloadEngine.suggestForExercise(
        exercise: exercise(),
        history: failed,
      );
      expect(failedSuggestion.action, OverloadAction.deload);
    });

    test('top level top reps adds a set', () {
      final history = [
        _logFor(
          'ex_push',
          [8, 8, 8],
          levelIndex: 2,
          levelName: 'Decline Push-Up',
          rpe: 8,
        ),
      ];
      final suggestion = ProgressiveOverloadEngine.suggestForExercise(
        exercise: exercise(),
        history: history,
      );
      expect(suggestion.action, OverloadAction.addSet);
      expect(suggestion.targetSets, 4);
    });

    test('schedule prescription ramps reps then spills into the next level', () {
      final ex = exercise();
      final week1 = ProgressiveOverloadEngine.schedulePrescription(ex, 1);
      final week3 = ProgressiveOverloadEngine.schedulePrescription(ex, 3);
      final farWeek = ProgressiveOverloadEngine.schedulePrescription(ex, 12);

      expect(week1.levelIndex, 0);
      expect(week1.minReps, 8);
      expect(week3.minReps, 12); // 8 + 2 weeks * 2
      expect(farWeek.levelIndex, greaterThan(0)); // spilled upward
      expect(
        farWeek.minReps,
        lessThanOrEqualTo(farWeek.maxReps),
      );
    });
  });

  group('Volume tracking', () {
    test('session and summary volume math is correct', () {
      final log = _logFor(
        'ex_push',
        [10, 10],
        muscle: 'Chest',
        addedKg: 5,
        at: DateTime(2026, 12, 14),
      );
      final second = _logFor(
        'ex_squat',
        [15],
        muscle: 'Quads',
        programId: 'cal_001',
        at: DateTime(2026, 12, 21),
      );

      expect(log.totalReps, 20);
      expect(log.totalSets, 2);
      expect(log.weightedVolumeKg, 100); // 20 reps * 5 kg
      expect(log.loadVolumeKg, 20 * (70 + 5));
      expect(log.repsByMuscle(), {'Chest': 20});

      final summary = VolumeSummary.fromLogs([log, second]);
      expect(summary.sessions, 2);
      expect(summary.totalReps, 35);
      expect(summary.repsByMuscle['Chest'], 20);
      expect(summary.repsByMuscle['Quads'], 15);
      expect(summary.setsByMuscle['Chest'], 2);

      final byWeek = VolumeSummary.repsByWeekStart([log, second]);
      expect(byWeek.values, containsAll(<int>[20, 15]));
    });

    test('hold exercises track seconds separately from reps', () {
      final log = CalisthenicsSessionLog(
        programId: 'cal_005',
        programTitle: 'Core Control',
        dayTitle: 'Core A — Stability',
        weekNumber: 1,
        completedAt: DateTime(2026, 12, 14),
        durationSeconds: 900,
        sets: const [
          CalisthenicsSetLog(
            exerciseId: 'cal_ex_plank',
            exerciseName: 'Forearm Plank',
            muscle: 'Core',
            levelIndex: 1,
            levelName: 'Forearm Plank',
            reps: 0,
            holdSeconds: 30,
            rpe: 8,
          ),
          CalisthenicsSetLog(
            exerciseId: 'cal_ex_plank',
            exerciseName: 'Forearm Plank',
            muscle: 'Core',
            levelIndex: 1,
            levelName: 'Forearm Plank',
            reps: 0,
            holdSeconds: 30,
            rpe: 8,
          ),
        ],
      );
      expect(log.totalReps, 0);
      expect(log.totalHoldSeconds, 60);
      expect(VolumeSummary.fromLogs([log]).totalHoldSeconds, 60);
    });
  });

  group('CalisthenicsRepositoryImpl (local backend)', () {
    test('favorites, started and session logs persist and reload', () async {
      final repo = CalisthenicsRepositoryImpl(useFirestore: false);

      await repo.saveFavoriteIds({'cal_001'});
      expect(await repo.loadFavoriteIds(), {'cal_001'});

      await repo.saveStartedIds({'cal_001'});
      expect(await repo.loadStartedIds(), {'cal_001'});

      final saved = await repo.logSession(
        _logFor('cal_ex_incline_pushup', [8, 9, 10], levelIndex: 1),
      );
      expect(saved.programId, 'cal_001');

      final logs = await repo.loadSessionLogs(programId: 'cal_001');
      expect(logs.length, 1);
      expect(logs.first.totalReps, 27);
      expect(logs.first.sets.first.levelName, isNotEmpty);

      final otherProgramLogs = await repo.loadSessionLogs(programId: 'cal_002');
      expect(otherProgramLogs, isEmpty);
    });

    test('custom program create/fetch/delete works offline', () async {
      final repo = CalisthenicsRepositoryImpl(useFirestore: false);
      final programs = await repo.fetchAll();
      final base = programs.firstWhere((p) => p.id == 'cal_001');

      final created = await repo.createCustomProgram(base.copyWith(id: ''));
      expect(created.isCustom, isTrue);
      expect(created.id, startsWith('cal_usr_'));

      final afterCreate = await repo.fetchAll();
      expect(afterCreate.any((p) => p.id == created.id), isTrue);

      await repo.deleteCustomProgram(created.id);
      final afterDelete = await repo.fetchAll();
      expect(afterDelete.any((p) => p.id == created.id), isFalse);
      expect(afterDelete.length, programs.length);
    });
  });

  group('CalisthenicsViewModel', () {
    test('filters by focus, level, favorites and started', () async {
      final vm = CalisthenicsViewModel(
        repository: CalisthenicsRepositoryImpl(useFirestore: false),
      );
      await vm.load();

      expect(vm.totalProgramsCount, 6);
      expect(vm.programsForLevel(FitnessLevel.beginner).length, 4);
      expect(vm.programsForLevel(FitnessLevel.advanced).length, 1);

      vm.toggleFocus(CalisthenicsFocus.push);
      expect(vm.filteredPrograms.length, 1);
      expect(vm.filteredPrograms.first.id, 'cal_002');

      vm.toggleFocus(CalisthenicsFocus.push); // toggle off
      vm.setLevel(FitnessLevel.advanced);
      expect(vm.filteredPrograms.single.title, 'Muscle-Up Progression');

      vm.setLevel(null);
      await vm.toggleFavorite('cal_005');
      vm.toggleFavoritesOnly();
      expect(vm.filteredPrograms.single.id, 'cal_005');

      vm.clearFilters();
      expect(vm.filteredPrograms.length, 6);

      await vm.toggleStarted('cal_002');
      vm.toggleStartedOnly();
      expect(vm.filteredPrograms.single.id, 'cal_002');
    });

    test('logging a session updates volume and next overload target', () async {
      final vm = CalisthenicsViewModel(
        repository: CalisthenicsRepositoryImpl(useFirestore: false),
      );
      await vm.load();

      final program = vm.allPrograms.firstWhere((p) => p.id == 'cal_001');
      final pushExercise = program.allExercises.firstWhere(
        (e) => e.id == 'cal_ex_incline_pushup',
      );
      // Start level is Incline Push-Up (8-12). Log top reps at easy RPE.
      final level = pushExercise.levelAt(pushExercise.clampedStartIndex);
      await vm.logSession(
        _logFor(
          pushExercise.id,
          [level.maxReps, level.maxReps, level.maxReps],
          levelIndex: pushExercise.clampedStartIndex,
          levelName: level.name,
          rpe: 7,
        ),
      );

      expect(vm.isStarted('cal_001'), isTrue);
      expect(vm.volumeSummary.totalReps, level.maxReps * 3);
      expect(vm.weeklyVolume.totalReps, level.maxReps * 3);
      expect(vm.lastFourWeeksReps.last, level.maxReps * 3);

      final suggestion = vm.suggestionForExercise(pushExercise);
      expect(suggestion.action, OverloadAction.advanceLevel);
    });
  });

  group('Screens', () {
    testWidgets('list renders with zero overflow on 320px at 1.3x text', (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final vm = CalisthenicsViewModel(
        repository: CalisthenicsRepositoryImpl(useFirestore: false),
      );
      await tester.pumpWidget(
        _buildApp(vm: vm, size: const Size(320, 568), textScale: 1.3),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('CALISTHENICS'), findsWidgets);
      expect(find.text('Beginner Foundations'), findsOneWidget);
      expect(find.text('THIS WEEK’S VOLUME'), findsOneWidget);
    });

    testWidgets('filters narrow the list', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final vm = CalisthenicsViewModel(
        repository: CalisthenicsRepositoryImpl(useFirestore: false),
      );
      await tester.pumpWidget(_buildApp(vm: vm));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Push').first);
      await tester.tap(find.text('Push').first);
      await tester.pumpAndSettle();

      expect(find.text('Push Strength Foundations'), findsOneWidget);
      expect(find.text('Beginner Foundations'), findsNothing);
    });

    testWidgets('detail -> overload card -> log session -> saved dialog', (tester) async {
      tester.view.physicalSize = const Size(390, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final vm = CalisthenicsViewModel(
        repository: CalisthenicsRepositoryImpl(useFirestore: false),
      );
      await tester.pumpWidget(_buildApp(vm: vm));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Beginner Foundations'));
      await tester.pump();
      await tester.tap(find.text('Beginner Foundations'));
      await tester.pumpAndSettle();

      expect(find.byType(CalisthenicsDetailScreen), findsOneWidget);
      expect(find.text('Push-Up Progression'), findsWidgets);
      expect(find.textContaining('PROGRESSIVE OVERLOAD'), findsOneWidget);

      await tester.ensureVisible(find.text("LOG TODAY'S SESSION"));
      await tester.tap(find.text("LOG TODAY'S SESSION"));
      await tester.pumpAndSettle();

      expect(find.byType(CalisthenicsLogScreen), findsOneWidget);
      expect(find.text('SAVE SESSION'), findsOneWidget);

      await tester.tap(find.text('SAVE SESSION'));
      await tester.pumpAndSettle();

      expect(find.text('Session saved'), findsOneWidget);
      expect(find.textContaining('YOUR NEXT TARGETS'), findsOneWidget);

      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();

      // Back on detail; volume now recorded in the view model.
      expect(find.byType(CalisthenicsDetailScreen), findsOneWidget);
      expect(vm.logs.length, 1);
      expect(vm.volumeSummary.totalSets, greaterThan(0));
      expect(vm.isStarted('cal_001'), isTrue);
    });

    testWidgets('detail has zero overflow on 320px phone', (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final vm = CalisthenicsViewModel(
        repository: CalisthenicsRepositoryImpl(useFirestore: false),
      );
      await tester.pumpWidget(
        _buildApp(vm: vm, size: const Size(320, 568), textScale: 1.2),
      );
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Muscle-Up Progression'));
      await tester.pump();
      await tester.tap(find.text('Muscle-Up Progression'));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.byType(CalisthenicsDetailScreen), findsOneWidget);
      expect(find.text('WEEK 1 OF 10'), findsOneWidget);
    });
  });
}
