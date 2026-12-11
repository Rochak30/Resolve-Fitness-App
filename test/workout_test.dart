import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:resolve/repository/sample_workouts.dart';
import 'package:resolve/repository/workout_repository_impl.dart';
import 'package:resolve/view/workout/workout_session_screen.dart';
import 'package:resolve/viewmodel/workout_viewmodel.dart';

// Opens the workout screen on a phone-sized test screen.
Future<void> openWorkout(WidgetTester tester) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    ChangeNotifierProvider(
      create: (_) => WorkoutViewModel(repository: WorkoutRepositoryImpl()),
      child: const MaterialApp(home: WorkoutSessionScreen()),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Workout screen shows the first exercise', (
    WidgetTester tester,
  ) async {
    await openWorkout(tester);

    expect(find.text('EXERCISE 1 OF 6'), findsOneWidget);
    expect(find.text('0% Completed'), findsOneWidget);
    expect(find.text('Barbell Bicep Curl'), findsOneWidget);
  });

  testWidgets('Load buttons change the weight', (WidgetTester tester) async {
    await openWorkout(tester);
    expect(find.text('15.0 KG'), findsOneWidget);

    await tester.ensureVisible(find.text('+1.25'));
    await tester.tap(find.text('+1.25'));
    await tester.pump();

    expect(find.text('16.25 KG'), findsOneWidget);
  });

  testWidgets('Reps and effort can be changed', (WidgetTester tester) async {
    await openWorkout(tester);

    await tester.ensureVisible(find.text('+'));
    await tester.tap(find.text('+'));
    await tester.pump();
    expect(find.text('13 REPS'), findsOneWidget);

    await tester.ensureVisible(find.text('9'));
    await tester.tap(find.text('9'));
    await tester.pump();
    expect(find.text('9: you could do about 1 more rep'), findsOneWidget);
  });

  testWidgets('Logging a set starts a rest timer', (WidgetTester tester) async {
    await openWorkout(tester);

    await tester.tap(find.text('LOG SET 1 & REST (60S) →'));
    await tester.pump();
    expect(find.text('60s'), findsOneWidget);
    expect(find.text('SET 2 OF 3'), findsOneWidget);

    await tester.pump(const Duration(seconds: 2));
    expect(find.text('58s'), findsOneWidget);

    await tester.tap(find.text('Skip rest'));
    await tester.pump();
    expect(find.text('LOG SET 2 & REST (60S) →'), findsOneWidget);
  });

  testWidgets('END asks before leaving the workout', (
    WidgetTester tester,
  ) async {
    await openWorkout(tester);

    await tester.tap(find.text('END'));
    await tester.pumpAndSettle();

    expect(find.text('End workout?'), findsOneWidget);
  });

  testWidgets('Skipping every exercise shows the summary', (
    WidgetTester tester,
  ) async {
    await openWorkout(tester);

    for (int i = 0; i < 6; i++) {
      await tester.tap(find.text('Skip Exercise'));
      await tester.pump();
    }

    expect(find.text('Workout complete'), findsOneWidget);
  });

  test('Logging sets moves to the next exercise', () async {
    final viewModel = WorkoutViewModel(repository: WorkoutRepositoryImpl());
    await viewModel.load();

    expect(viewModel.exercise!.name, 'Barbell Bicep Curl');
    expect(viewModel.kg, 15);

    viewModel.changeKg(1.25);
    viewModel.logSet();
    expect(viewModel.currentSet, 2);
    expect(viewModel.totalVolume, 16.25 * 12);

    viewModel.logSet();
    viewModel.logSet();
    expect(viewModel.exercise!.name, 'Dumbbell Hammer Curl');
    expect(viewModel.currentSet, 1);
    expect(viewModel.completedSets, 3);
  });

  test('Skipping every exercise finishes the workout', () async {
    final viewModel = WorkoutViewModel(repository: WorkoutRepositoryImpl());
    await viewModel.load();

    for (int i = 0; i < 6; i++) {
      viewModel.skipExercise();
    }

    expect(viewModel.isFinished, true);
    expect(viewModel.completedSets, 0);
  });

  testWidgets('A chosen workout opens instead of today\'s workout', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => WorkoutViewModel(repository: WorkoutRepositoryImpl()),
        child: MaterialApp(home: WorkoutSessionScreen(session: pushDay)),
      ),
    );
    await tester.pumpAndSettle();

    // The header shows the workout name in capitals.
    expect(find.textContaining('PUSH DAY', findRichText: true), findsOneWidget);
    expect(find.text(pushDay.exercises.first.name), findsOneWidget);
  });
}
