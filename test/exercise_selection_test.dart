import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:resolve/core/app_routes.dart';
import 'package:resolve/model/exercise.dart';
import 'package:resolve/repository/exercise_repository.dart';
import 'package:resolve/view/exercises/exercise_search_and_filters_screen.dart';
import 'package:resolve/view/exercises/exercise_selection.dart';
import 'package:resolve/viewmodel/exercise_viewmodel.dart';

class _FakeExerciseRepository implements ExerciseRepository {
  @override
  Future<List<Exercise>> fetchAll() async => const [
        Exercise(
          id: 'ex_019',
          name: 'Barbell Bicep Curl',
          muscleGroup: MuscleGroup.arms,
          equipment: Equipment.barbell,
          category: ExerciseCategory.strength,
        ),
        Exercise(
          id: 'ex_020',
          name: 'Dumbbell Hammer Curl',
          muscleGroup: MuscleGroup.arms,
          equipment: Equipment.dumbbell,
          category: ExerciseCategory.strength,
        ),
      ];

  @override
  Future<void> seedIfEmpty() async {}
}

Widget _buildTestApp({Size size = const Size(390, 844)}) {
  return ChangeNotifierProvider(
    create: (_) => ExerciseViewModel(repository: _FakeExerciseRepository()),
    child: MediaQuery(
      data: MediaQueryData(size: size),
      child: MaterialApp(
        initialRoute: AppRoutes.exerciseSelection,
        routes: {
          AppRoutes.exerciseSelection: (_) => const ExerciseSelectionScreen(),
          AppRoutes.exerciseSearchAndFilters: (_) =>
              const ExerciseSearchAndFiltersScreen(),
        },
      ),
    ),
  );
}

void main() {
  testWidgets('ExerciseSelectionScreen renders all key sections without errors',
      (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_buildTestApp(size: const Size(360, 800)));
    await tester.pumpAndSettle();

    expect(find.text('RESOLVE'), findsOneWidget);
    expect(find.text('TRAIN'), findsOneWidget);
    expect(find.text('KATHMANDU STRENGTH'), findsOneWidget);
    expect(find.text('WEIGHT TRAINING'), findsOneWidget);
    expect(find.text('ARMS DAY'), findsOneWidget);
    expect(find.text('Day 1 of 6'), findsOneWidget);
    expect(find.text('Barbell Bicep Curl'), findsOneWidget);
    expect(find.text('Close-Grip Push-Ups'), findsOneWidget);

    await tester.ensureVisible(find.text('START WORKOUT'));
    expect(find.text('KATHMANDU VALLEY RECOVERY TIP'), findsOneWidget);
    expect(find.text('START WORKOUT'), findsOneWidget);
  });

  testWidgets('Selecting another microcycle day updates the workout preview',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_buildTestApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Chest'));
    await tester.pumpAndSettle();

    expect(find.text('CHEST DAY'), findsOneWidget);
    expect(find.text('Day 2 of 6'), findsOneWidget);
    expect(find.text('Barbell Bench Press'), findsOneWidget);
  });

  testWidgets('Tapping Add Move navigates to ExerciseSearchAndFiltersScreen',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_buildTestApp());
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Add Move'));
    await tester.tap(find.text('Add Move'));
    await tester.pumpAndSettle();

    expect(find.byType(ExerciseSearchAndFiltersScreen), findsOneWidget);
    expect(find.text('Exercise Search & Filters'), findsOneWidget);
  });
}
