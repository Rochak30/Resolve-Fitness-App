import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:resolve/core/app_routes.dart';
import 'package:resolve/model/hiit_workout.dart';
import 'package:resolve/model/user_profile.dart';
import 'package:resolve/model/workout_exercise.dart';
import 'package:resolve/repository/hiit_workout_repository_impl.dart';
import 'package:resolve/repository/workout_repository_impl.dart';
import 'package:resolve/view/exercises/exercise_selection.dart';
import 'package:resolve/view/workout/hiit_workout_detail_screen.dart';
import 'package:resolve/view/workout/hiit_workout_screen.dart';
import 'package:resolve/viewmodel/hiit_workout_viewmodel.dart';
import 'package:resolve/viewmodel/profile_viewmodel.dart';
import 'package:resolve/viewmodel/workout_viewmodel.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget _buildHiitTestApp({
  required HiitWorkoutViewModel hiitVm,
  Size size = const Size(390, 844),
  double textScale = 1.0,
}) {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider<HiitWorkoutViewModel>.value(value: hiitVm),
      ChangeNotifierProvider<WorkoutViewModel>(
        create: (_) => WorkoutViewModel(repository: WorkoutRepositoryImpl()),
      ),
      ChangeNotifierProvider<ProfileViewModel>(
        create: (_) => ProfileViewModel(),
      ),
    ],
    child: MediaQuery(
      data: MediaQueryData(
        size: size,
        textScaler: TextScaler.linear(textScale),
      ),
      child: MaterialApp(
        initialRoute: AppRoutes.hiitWorkouts,
        routes: {
          AppRoutes.hiitWorkouts: (_) => const HiitWorkoutScreen(),
          AppRoutes.hiitWorkoutDetail: (context) {
            final workout =
                ModalRoute.of(context)?.settings.arguments as HiitWorkout;
            return HiitWorkoutDetailScreen(workout: workout);
          },
          AppRoutes.profile: (_) => const Scaffold(body: Text('Profile')),
          AppRoutes.dashboard: (_) => const Scaffold(body: Text('Dashboard')),
          AppRoutes.exerciseSelection: (_) => const ExerciseSelectionScreen(),
        },
      ),
    ),
  );
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('HiitWorkoutRepositoryImpl provides 12 workouts across 4 styles and '
      'persists favorites, logs & custom workouts (offline)', () async {
    final repo = HiitWorkoutRepositoryImpl(useFirestore: false);

    final workouts = await repo.fetchAll();
    expect(workouts.length, 12);
    expect(workouts.where((w) => w.category == HiitCategory.hiit).length, 3);
    expect(
      workouts.where((w) => w.category == HiitCategory.functional).length,
      3,
    );
    expect(
      workouts.where((w) => w.category == HiitCategory.calisthenics).length,
      3,
    );
    expect(
      workouts.where((w) => w.category == HiitCategory.crossfit).length,
      3,
    );

    final first = workouts.firstWhere((w) => w.id == 'hiit_001');
    expect(first.title, 'Tabata Torch');
    expect(first.intervalLabel, '20s ON • 10s OFF');
    expect(first.metaSummary, isNotEmpty);

    // Firestore map round-trip (numbers may come back as num).
    final roundTrip = HiitWorkout.fromMap(first.id, first.toMap());
    expect(roundTrip.title, first.title);
    expect(roundTrip.category, first.category);
    expect(roundTrip.exercises.length, first.exercises.length);
    expect(roundTrip.toWorkoutSession().title, first.title);

    // Favorites persistence.
    await repo.saveFavoriteIds({'hiit_001', 'hiit_010'});
    expect(await repo.loadFavoriteIds(), {'hiit_001', 'hiit_010'});

    // Completion persistence.
    await repo.logCompletion(
      HiitWorkoutCompletionLog(
        workoutId: 'hiit_001',
        title: first.title,
        category: first.category.name,
        completedAt: DateTime(2026, 12, 18),
        durationSeconds: 720,
        completedSets: 32,
        totalVolume: 0,
      ),
    );
    expect(await repo.loadCompletedIds(), {'hiit_001'});
    expect((await repo.loadCompletionLogs()).length, 1);

    // Custom workout CRUD (local cache path, signed out).
    final custom = await repo.createCustomWorkout(
      HiitWorkout(
        id: '',
        title: 'My Garage EMOM',
        subtitle: 'Built in a test',
        durationMinutes: 15,
        category: HiitCategory.crossfit,
        level: FitnessLevel.intermediate,
        rounds: 6,
        workSeconds: 40,
        restSeconds: 20,
        equipment: const ['Dumbbells'],
        recoveryTip: 'Shake out your arms between rounds.',
        exercises: const [
          WorkoutExercise(
            id: 'ex_1',
            name: 'Thrusters',
            category: 'WOD',
            muscle: 'Legs & shoulders',
            equipment: 'Dumbbells',
            cue: 'Drive from the legs.',
            tempo: 'Fast',
            imagePath: '',
            sets: 6,
            targetKg: 10,
            targetReps: 10,
            benchmarkKg: 10,
            benchmarkReps: 10,
            restSeconds: 20,
          ),
        ],
        isCustom: true,
      ),
    );
    expect(custom.id, isNotEmpty);
    expect(custom.isCustom, isTrue);

    final afterCreate = await repo.fetchAll();
    expect(afterCreate.any((w) => w.id == custom.id), isTrue);

    await repo.deleteCustomWorkout(custom.id);
    final afterDelete = await repo.fetchAll();
    expect(afterDelete.any((w) => w.id == custom.id), isFalse);
  });

  test(
    'HiitWorkoutViewModel filters by category, duration, favorites & search',
    () async {
      final vm = HiitWorkoutViewModel(
        repository: HiitWorkoutRepositoryImpl(useFirestore: false),
      );
      await vm.load();

      expect(vm.totalSessionsCount, 12);
      expect(vm.durationRangeLabel, '12–35m');

      vm.toggleCategory(HiitCategory.calisthenics);
      expect(vm.filteredWorkouts.length, 3);
      expect(
        vm.filteredWorkouts.every(
          (w) => w.category == HiitCategory.calisthenics,
        ),
        isTrue,
      );
      vm.toggleCategory(HiitCategory.calisthenics); // clear
      expect(vm.filteredWorkouts.length, 12);

      vm.setDurationFilter(HiitDurationFilter.short);
      expect(vm.filteredWorkouts.every((w) => w.isShort), isTrue);
      // ≤20m: Tabata 12, Fat Burn 16, EMOM 20, Movement Flow 20, Cindy 20, Fran 18.
      expect(vm.filteredWorkouts.length, 6);
      vm.clearFilters();
      expect(vm.filteredWorkouts.length, 12);

      await vm.toggleFavorite('hiit_002');
      vm.toggleFavoritesOnly();
      expect(vm.filteredWorkouts.length, 1);
      expect(vm.filteredWorkouts.first.id, 'hiit_002');
      vm.clearFilters();

      vm.setSearchQuery('kettlebell');
      expect(vm.filteredWorkouts, isNotEmpty);
      expect(
        vm.filteredWorkouts.every(
          (w) =>
              w.title.toLowerCase().contains('kettlebell') ||
              w.subtitle.toLowerCase().contains('kettlebell') ||
              w.equipment.join(' ').toLowerCase().contains('kettlebell') ||
              w.exercises.any(
                (e) => e.name.toLowerCase().contains('kettlebell'),
              ),
        ),
        isTrue,
      );
      vm.clearFilters();
      expect(vm.filteredWorkouts.length, 12);
    },
  );

  testWidgets(
    'HiitWorkoutScreen renders cleanly on 320px phone at 1.3x text scale',
    (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final vm = HiitWorkoutViewModel(
        repository: HiitWorkoutRepositoryImpl(useFirestore: false),
      );
      await vm.load();

      await tester.pumpWidget(
        _buildHiitTestApp(
          hiitVm: vm,
          size: const Size(320, 568),
          textScale: 1.3,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('HIIT & FUNCTIONAL'), findsWidgets);
      expect(find.text('Tabata Torch'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('Workout page entry opens HIIT hub and detail starts session', (
    tester,
  ) async {
    final vm = HiitWorkoutViewModel(
      repository: HiitWorkoutRepositoryImpl(useFirestore: false),
    );
    await vm.load();

    await tester.pumpWidget(_buildHiitTestApp(hiitVm: vm));
    await tester.pumpAndSettle();

    // Navigate as the bottom-nav Workout tab would: via AppRoutes.
    final context = tester.element(find.byType(HiitWorkoutScreen));
    Navigator.of(context).pushNamed(AppRoutes.exerciseSelection);
    await tester.pumpAndSettle();

    expect(find.text('HIIT & FUNCTIONAL'), findsOneWidget);
    await tester.tap(find.text('HIIT & FUNCTIONAL'));
    await tester.pumpAndSettle();

    expect(find.byType(HiitWorkoutScreen), findsOneWidget);
    expect(find.text('Tabata Torch'), findsOneWidget);

    await tester.ensureVisible(find.text('Tabata Torch'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tabata Torch'));
    await tester.pumpAndSettle();

    expect(find.byType(HiitWorkoutDetailScreen), findsOneWidget);
    expect(find.text('INTERVAL STRUCTURE'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
