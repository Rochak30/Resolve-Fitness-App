import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:resolve/repository/workout_repository_impl.dart';
import 'package:resolve/view/workout/workout_session_screen.dart';
import 'package:resolve/viewmodel/workout_viewmodel.dart';

Future<WorkoutViewModel> _openWorkout(WidgetTester tester) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  final WorkoutViewModel viewModel = WorkoutViewModel(
    repository: WorkoutRepositoryImpl(),
  );
  await tester.pumpWidget(
    ChangeNotifierProvider<WorkoutViewModel>.value(
      value: viewModel,
      child: const MaterialApp(home: WorkoutSessionScreen()),
    ),
  );
  await tester.pumpAndSettle();
  return viewModel;
}

void main() {
  testWidgets('Weighted exercise logs weight, reps and effort', (
    WidgetTester tester,
  ) async {
    final WorkoutViewModel viewModel = await _openWorkout(tester);

    expect(find.text('ACTUAL LOAD (KG)'), findsOneWidget);
    expect(find.text('Total weight for barbell'), findsOneWidget);
    expect(find.text('15.0 KG'), findsOneWidget);
    expect(find.text('12 REPS'), findsOneWidget);

    await tester.ensureVisible(find.text('+5'));
    await tester.tap(find.text('+5'));
    await tester.pump();
    expect(find.text('20.0 KG'), findsOneWidget);

    await tester.ensureVisible(find.text('+'));
    await tester.tap(find.text('+'));
    await tester.pump();
    expect(find.text('13 REPS'), findsOneWidget);

    await tester.ensureVisible(find.text('9'));
    await tester.tap(find.text('9'));
    await tester.pump();

    await tester.tap(find.text('LOG SET 1 & REST (60S) →'));
    await tester.pump();

    expect(viewModel.currentSet, 2);
    expect(viewModel.currentLogs.single.kg, 20);
    expect(viewModel.currentLogs.single.reps, 13);
    expect(viewModel.currentLogs.single.rpe, 9);
    expect(viewModel.totalVolume, 20 * 13);
    expect(find.text('Set 1: 20.0 kg × 13 reps, RPE 9'), findsOneWidget);
    expect(find.text('60s'), findsOneWidget);
  });

  test(
    'Weight and reps stay in valid ranges and fill the next target',
    () async {
      final WorkoutViewModel viewModel = WorkoutViewModel(
        repository: WorkoutRepositoryImpl(),
      );
      await viewModel.load();

      viewModel.changeKg(-100);
      expect(viewModel.kg, 0);
      viewModel.changeKg(102.5);
      expect(viewModel.kg, 102.5);
      viewModel.changeReps(-100);
      expect(viewModel.reps, 1);

      viewModel.logSet();
      expect(viewModel.currentLogs.single.kg, 102.5);
      expect(viewModel.currentLogs.single.reps, 1);
      expect(viewModel.totalVolume, 102.5);

      // Finish the remaining sets of the first exercise.
      viewModel.logSet();
      viewModel.logSet();
      expect(viewModel.exercise!.name, 'Dumbbell Hammer Curl');
      expect(viewModel.currentSet, 1);
      expect(viewModel.kg, 7.5);
      expect(viewModel.reps, 12);
      expect(viewModel.rpe, 8);
      expect(viewModel.completedSets, 3);
    },
  );

  testWidgets('Bodyweight exercise shows added weight instead of load', (
    WidgetTester tester,
  ) async {
    await _openWorkout(tester);

    for (int i = 0; i < 5; i++) {
      await tester.tap(find.text('Skip Exercise'));
      await tester.pump();
    }

    expect(find.text('EXERCISE 6 OF 6'), findsOneWidget);
    expect(find.text('Tricep Bench Dips'), findsOneWidget);
    expect(find.text('Body weight × 12 reps'), findsOneWidget);
    expect(find.text('ADDED WEIGHT (KG)'), findsOneWidget);
    expect(find.text('Leave at 0 if you add no weight'), findsOneWidget);
    expect(find.text('0.0 KG'), findsOneWidget);

    await tester.tap(find.text('LOG SET 1 & REST (60S) →'));
    await tester.pump();
    expect(find.text('Set 1: Bodyweight × 12 reps, RPE 8'), findsOneWidget);
  });

  testWidgets('Rest timer adds 15s and returns to the log bar at zero', (
    WidgetTester tester,
  ) async {
    await _openWorkout(tester);

    await tester.tap(find.text('LOG SET 1 & REST (60S) →'));
    await tester.pump();
    expect(find.text('60s'), findsOneWidget);

    await tester.tap(find.text('+15s'));
    await tester.pump();
    expect(find.text('75s'), findsOneWidget);

    await tester.pump(const Duration(seconds: 75));
    expect(find.text('75s'), findsNothing);
    expect(find.text('LOG SET 2 & REST (60S) →'), findsOneWidget);
  });
}
