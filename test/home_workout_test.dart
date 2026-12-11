import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:resolve/core/app_routes.dart';
import 'package:resolve/model/home_workout.dart';
import 'package:resolve/repository/dashboard_repository_impl.dart';
import 'package:resolve/repository/home_workout_repository_impl.dart';
import 'package:resolve/repository/workout_repository_impl.dart';
import 'package:resolve/view/dashboard/dashboard_screen.dart';
import 'package:resolve/view/dashboard/widgets/dashboard_bottom_nav.dart';
import 'package:resolve/view/exercises/exercise_selection.dart';
import 'package:resolve/view/profile/profile_screen.dart';
import 'package:resolve/view/workout/exercise_guide_screen.dart';
import 'package:resolve/view/workout/home_workout_detail_screen.dart';
import 'package:resolve/view/workout/home_workout_screen.dart';
import 'package:resolve/view/workout/workout_session_screen.dart';
import 'package:resolve/viewmodel/dashboard_viewmodel.dart';
import 'package:resolve/viewmodel/home_workout_viewmodel.dart';
import 'package:resolve/viewmodel/profile_viewmodel.dart';
import 'package:resolve/viewmodel/training_preferences_viewmodel.dart';
import 'package:resolve/viewmodel/workout_viewmodel.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget _buildHomeWorkoutTestApp({
  required HomeWorkoutViewModel homeVm,
  Size size = const Size(390, 844),
  double textScale = 1.0,
}) {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider<HomeWorkoutViewModel>.value(value: homeVm),
      ChangeNotifierProvider<WorkoutViewModel>(
        create: (_) => WorkoutViewModel(repository: WorkoutRepositoryImpl()),
      ),
    ],
    child: MediaQuery(
      data: MediaQueryData(
        size: size,
        textScaler: TextScaler.linear(textScale),
      ),
      child: MaterialApp(
        initialRoute: AppRoutes.homeWorkouts,
        routes: {
          AppRoutes.homeWorkouts: (_) => const HomeWorkoutScreen(),
          AppRoutes.profile: (_) => const Scaffold(body: Text('Profile')),
          AppRoutes.dashboard: (_) => const Scaffold(body: Text('Dashboard')),
        },
      ),
    ),
  );
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('HomeWorkoutRepositoryImpl provides 12 zero-equipment sessions and persists favorites & logs', () async {
    final repo = HomeWorkoutRepositoryImpl(useFirestore: false);

    final workouts = await repo.fetchAll();
    expect(workouts.length, 12);
    expect(workouts.first.title, 'Morning Wake-Up Flow');
    expect(workouts.first.durationMinutes, 10);
    expect(workouts.first.restSeconds, 0);
    expect(workouts.first.metaSummary, '6 moves • 2 rounds • no rest');

    // Verify Firestore map round-trip.
    final serialized = workouts.first.toMap();
    final roundTrip = HomeWorkout.fromMap(workouts.first.id, serialized);
    expect(roundTrip.title, workouts.first.title);
    expect(roundTrip.exercises.length, workouts.first.exercises.length);

    // Favorites persistence.
    await repo.saveFavoriteIds({'hw_001', 'hw_002'});
    expect(await repo.loadFavoriteIds(), {'hw_001', 'hw_002'});

    // Completion persistence.
    await repo.logCompletion(
      HomeWorkoutCompletionLog(
        workoutId: 'hw_001',
        title: workouts.first.title,
        completedAt: DateTime(2026, 12, 11),
        durationSeconds: 540,
        completedSets: 12,
        totalVolume: 0,
      ),
    );
    expect(await repo.loadCompletedIds(), {'hw_001'});
  });

  test('HomeWorkoutViewModel filters by duration, focus, and favorites', () async {
    final vm = HomeWorkoutViewModel(
      repository: HomeWorkoutRepositoryImpl(useFirestore: false),
    );
    await vm.load();

    expect(vm.totalSessionsCount, 12);
    expect(vm.durationRangeLabel, '8–45m');
    expect(vm.shortWorkouts.length, 6);
    expect(vm.longWorkouts.length, 6);

    vm.setDurationFilter(HomeWorkoutDurationFilter.short);
    expect(vm.longWorkouts, isEmpty);
    expect(vm.shortWorkouts.length, 6);

    vm.toggleFocus(HomeWorkoutFocus.core);
    expect(vm.filteredWorkouts.length, 1);
    expect(vm.filteredWorkouts.first.title, 'Core Crusher Express');

    // Tapping same chip again clears focus filter.
    vm.toggleFocus(HomeWorkoutFocus.core);
    expect(vm.shortWorkouts.length, 6);

    await vm.toggleFavorite('hw_002');
    vm.toggleFavoritesOnly();
    expect(vm.filteredWorkouts.length, 1);
    expect(vm.filteredWorkouts.first.id, 'hw_002');

    vm.clearFilters();
    expect(vm.filteredWorkouts.length, 12);
  });

  testWidgets('HomeWorkoutScreen renders cleanly with zero overflow on 320px small phone and 1.3x text scale', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final vm = HomeWorkoutViewModel(
      repository: HomeWorkoutRepositoryImpl(useFirestore: false),
    );

    await tester.pumpWidget(
      _buildHomeWorkoutTestApp(
        homeVm: vm,
        size: const Size(320, 568),
        textScale: 1.3,
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('HOME WORKOUTS'), findsOneWidget);
    expect(find.text('TRAIN AT HOME'), findsOneWidget);
    expect(find.text('12'), findsAtLeastNWidgets(1));
    expect(find.text('Morning Wake-Up Flow'), findsOneWidget);
    expect(find.text('Core Crusher Express'), findsOneWidget);
  });

  testWidgets('Duration tabs and focus chips filter displayed sessions', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final vm = HomeWorkoutViewModel(
      repository: HomeWorkoutRepositoryImpl(useFirestore: false),
    );

    await tester.pumpWidget(
      _buildHomeWorkoutTestApp(homeVm: vm, size: const Size(360, 640)),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Long 30m+'));
    await tester.pumpAndSettle();

    expect(find.text('Morning Wake-Up Flow'), findsNothing);
    expect(find.text('Full Body Foundation'), findsOneWidget);

    await tester.tap(find.text('Core'));
    await tester.pumpAndSettle();

    expect(find.text('Deep Core & Posture'), findsOneWidget);
    expect(find.text('Full Body Foundation'), findsNothing);
  });

  testWidgets('End-to-end flow: HomeWorkoutScreen -> Detail Preview -> ExerciseGuide -> Active WorkoutSession -> Summary', (tester) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final vm = HomeWorkoutViewModel(
      repository: HomeWorkoutRepositoryImpl(useFirestore: false),
    );

    await tester.pumpWidget(
      _buildHomeWorkoutTestApp(homeVm: vm, size: const Size(360, 740)),
    );
    await tester.pumpAndSettle();

    // Open Morning Wake-Up Flow preview.
    await tester.tap(find.text('Morning Wake-Up Flow'));
    await tester.pumpAndSettle();

    expect(find.byType(HomeWorkoutDetailScreen), findsOneWidget);
    expect(find.text('Cat-Cow Thoracic Mobility'), findsOneWidget);

    // Open exercise guide from planned exercise card.
    await tester.tap(find.text('Cat-Cow Thoracic Mobility'));
    await tester.pumpAndSettle();

    expect(find.byType(ExerciseGuideScreen), findsOneWidget);
    expect(find.text('How to do it'), findsOneWidget);

    await tester.ensureVisible(find.text('Got it'));
    await tester.tap(find.text('Got it'));
    await tester.pumpAndSettle();

    // Launch active workout session.
    await tester.ensureVisible(find.text('START WORKOUT'));
    await tester.tap(find.text('START WORKOUT'));
    await tester.pumpAndSettle();

    expect(find.byType(WorkoutSessionScreen), findsOneWidget);
    expect(find.text('EXERCISE 1 OF 6'), findsOneWidget);
    expect(find.text('LOG SET 1 →'), findsOneWidget);

    // Log 1 set (no rest timer because restSeconds == 0), then skip remaining exercises.
    await tester.tap(find.text('LOG SET 1 →'));
    await tester.pump();
    expect(find.text('SET 2 OF 2'), findsOneWidget);

    for (int i = 0; i < 6; i++) {
      await tester.tap(find.text('Skip Exercise'));
      await tester.pump();
    }

    expect(find.text('Workout complete'), findsOneWidget);
    expect(find.text('Bodyweight'), findsOneWidget);
    expect(vm.isCompleted('hw_001'), isTrue);
  });

  testWidgets('HomeWorkoutDetailScreen and 5-round WorkoutSessionScreen have zero overflow on 320px phone', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final vm = HomeWorkoutViewModel(
      repository: HomeWorkoutRepositoryImpl(useFirestore: false),
    );

    await tester.pumpWidget(
      _buildHomeWorkoutTestApp(
        homeVm: vm,
        size: const Size(320, 568),
        textScale: 1.2,
      ),
    );
    await tester.pumpAndSettle();

    // Toggle favorite on Core Crusher Express, then filter by Favorites.
    await tester.tap(find.text('Long 30m+'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Kathmandu Stamina Circuit'));
    await tester.tap(find.text('Kathmandu Stamina Circuit'));
    await tester.pumpAndSettle();

    expect(find.byType(HomeWorkoutDetailScreen), findsOneWidget);

    await tester.ensureVisible(find.text('START WORKOUT'));
    await tester.tap(find.text('START WORKOUT'));
    await tester.pumpAndSettle();

    expect(find.byType(WorkoutSessionScreen), findsOneWidget);
    expect(find.text('SET 1 OF 5'), findsOneWidget);
  });

  testWidgets('Favorites toggle shows empty state when none saved and clears back cleanly', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final vm = HomeWorkoutViewModel(
      repository: HomeWorkoutRepositoryImpl(useFirestore: false),
    );

    await tester.pumpWidget(
      _buildHomeWorkoutTestApp(homeVm: vm, size: const Size(360, 640)),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Show favorite sessions'));
    await tester.pumpAndSettle();

    expect(find.text('No favorite sessions yet'), findsOneWidget);

    await tester.ensureVisible(find.text('Show all workouts'));
    await tester.tap(find.text('Show all workouts'));
    await tester.pumpAndSettle();

    expect(find.text('Morning Wake-Up Flow'), findsOneWidget);
  });

  testWidgets('Main pages share the uniform DashboardBottomNav and ScanButton', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final homeVm = HomeWorkoutViewModel(
      repository: HomeWorkoutRepositoryImpl(useFirestore: false),
    );

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(
            create: (_) =>
                DashboardViewModel(repository: DashboardRepositoryImpl()),
          ),
          ChangeNotifierProvider<HomeWorkoutViewModel>.value(value: homeVm),
          ChangeNotifierProvider(create: (_) => ProfileViewModel()),
          ChangeNotifierProvider(create: (_) => TrainingPreferencesViewModel()),
        ],
        child: MaterialApp(
          initialRoute: AppRoutes.dashboard,
          routes: {
            AppRoutes.dashboard: (_) => const DashboardScreen(),
            AppRoutes.exerciseSelection: (_) => const ExerciseSelectionScreen(),
            AppRoutes.homeWorkouts: (_) => const HomeWorkoutScreen(),
            AppRoutes.profile: (_) => const ProfileScreen(),
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Dashboard uses DashboardBottomNav(selectedIndex: 0) and ScanButton.
    expect(find.byType(DashboardBottomNav), findsOneWidget);
    expect(find.byType(ScanButton), findsOneWidget);
    expect(
      tester.widget<DashboardBottomNav>(find.byType(DashboardBottomNav)).selectedIndex,
      0,
    );

    // Switch to Workout tab -> ExerciseSelectionScreen uses same DashboardBottomNav(1).
    await tester.tap(find.text('Workout'));
    await tester.pumpAndSettle();
    expect(find.byType(ExerciseSelectionScreen), findsOneWidget);
    expect(find.byType(DashboardBottomNav), findsOneWidget);
    expect(find.byType(ScanButton), findsOneWidget);
    expect(
      tester.widget<DashboardBottomNav>(find.byType(DashboardBottomNav)).selectedIndex,
      1,
    );

    // Switch to Profile tab -> ProfileScreen uses same DashboardBottomNav(3).
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.byType(ProfileScreen), findsOneWidget);
    expect(find.byType(DashboardBottomNav), findsOneWidget);
    expect(find.byType(ScanButton), findsOneWidget);
    expect(
      tester.widget<DashboardBottomNav>(find.byType(DashboardBottomNav)).selectedIndex,
      3,
    );

    // Switch back to Home tab -> DashboardScreen.
    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    expect(find.byType(DashboardScreen), findsOneWidget);
  });
}
