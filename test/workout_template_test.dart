// Owner: Rochak

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:resolve/model/exercise.dart';
import 'package:resolve/model/workout_template.dart';
import 'package:resolve/repository/exercise_guide_repository_impl.dart';
import 'package:resolve/repository/exercise_repository.dart';
import 'package:resolve/repository/home_workout_repository_impl.dart';
import 'package:resolve/repository/workout_repository_impl.dart';
import 'package:resolve/repository/workout_template_repository.dart';
import 'package:resolve/view/templates/workout_templates_screen.dart';
import 'package:resolve/viewmodel/exercise_guide_viewmodel.dart';
import 'package:resolve/viewmodel/home_workout_viewmodel.dart';
import 'package:resolve/viewmodel/workout_builder_viewmodel.dart';
import 'package:resolve/viewmodel/workout_template_viewmodel.dart';
import 'package:resolve/viewmodel/workout_viewmodel.dart';

// Keeps the templates in memory, so no Firebase is needed.
class FakeTemplateRepository implements WorkoutTemplateRepository {
  final List<WorkoutTemplate> saved = [];
  bool shouldFail = false;

  @override
  Future<List<WorkoutTemplate>> getTemplates() async {
    if (shouldFail) throw Exception('offline');
    return List.of(saved);
  }

  @override
  Future<void> saveTemplate(WorkoutTemplate template) async {
    if (shouldFail) throw Exception('offline');
    final String id = template.id.isEmpty
        ? 'tpl_${saved.length + 1}'
        : template.id;
    saved.removeWhere((item) => item.id == id);
    saved.add(template.copyWith(id: id));
  }

  @override
  Future<void> deleteTemplate(String id) async {
    if (shouldFail) throw Exception('offline');
    saved.removeWhere((item) => item.id == id);
  }
}

class FakeExerciseRepository implements ExerciseRepository {
  @override
  Future<List<Exercise>> fetchAll() async => _exercises;

  @override
  Future<void> seedIfEmpty() async {}
}

const List<Exercise> _exercises = [
  Exercise(
    id: 'ex_001',
    name: 'Barbell Bench Press',
    muscleGroup: MuscleGroup.chest,
    equipment: Equipment.barbell,
    category: ExerciseCategory.strength,
  ),
  Exercise(
    id: 'ex_010',
    name: 'Pull Up',
    muscleGroup: MuscleGroup.back,
    equipment: Equipment.bodyweight,
    category: ExerciseCategory.strength,
  ),
  Exercise(
    id: 'ex_020',
    name: 'Back Squat',
    muscleGroup: MuscleGroup.legs,
    equipment: Equipment.barbell,
    category: ExerciseCategory.strength,
  ),
];

const TemplateExercise _bench = TemplateExercise(
  exerciseId: 'ex_001',
  name: 'Barbell Bench Press',
  muscle: 'Chest',
  equipment: 'Barbell',
  category: 'Strength',
  sets: 4,
  reps: 8,
  kg: 60,
  restSeconds: 90,
);

const TemplateExercise _pullUp = TemplateExercise(
  exerciseId: 'ex_010',
  name: 'Pull Up',
  muscle: 'Back',
  equipment: 'Bodyweight',
  category: 'Strength',
);

WorkoutBuilderViewModel _builder(FakeTemplateRepository repository) {
  return WorkoutBuilderViewModel(
    templateRepository: repository,
    exerciseRepository: FakeExerciseRepository(),
  );
}

void main() {
  group('WorkoutTemplate', () {
    test('keeps its data when saved and read back', () {
      const template = WorkoutTemplate(
        id: 'tpl_1',
        name: 'Push Day',
        exercises: [_bench, _pullUp],
        createdAt: 1000,
      );

      final WorkoutTemplate copy = WorkoutTemplate.fromMap(
        'tpl_1',
        template.toMap(),
      );

      expect(copy.id, 'tpl_1');
      expect(copy.name, 'Push Day');
      expect(copy.createdAt, 1000);
      expect(copy.exercises.length, 2);
      expect(copy.exercises.first.name, 'Barbell Bench Press');
      expect(copy.exercises.first.kg, 60);
      expect(copy.exercises.first.restSeconds, 90);
    });

    test('works out the facts shown on the card', () {
      const template = WorkoutTemplate(
        id: 'tpl_1',
        name: 'Push Day',
        exercises: [_bench, _pullUp, _bench],
        createdAt: 1,
      );

      expect(template.totalSets, 11);
      expect(template.muscles, ['Chest', 'Back']);
      expect(template.estimatedMinutes, greaterThan(0));
    });

    test('turns into a workout the session screen can run', () {
      const template = WorkoutTemplate(
        id: 'tpl_1',
        name: 'Push Day',
        exercises: [_bench],
        createdAt: 1,
      );

      final session = template.toSession();

      expect(session.title, 'Push Day');
      expect(session.exercises.length, 1);
      expect(session.exercises.first.id, 'ex_001');
      expect(session.exercises.first.sets, 4);
      expect(session.exercises.first.targetReps, 8);
      expect(session.exercises.first.targetKg, 60);
      expect(session.exercises.first.restSeconds, 90);
    });
  });

  group('WorkoutBuilderViewModel', () {
    test('cannot be saved without a name and an exercise', () {
      final viewModel = _builder(FakeTemplateRepository());
      expect(viewModel.canSave, isFalse);

      viewModel.setName('Push Day');
      expect(viewModel.canSave, isFalse);

      viewModel.addExercise(_exercises[0]);
      expect(viewModel.canSave, isTrue);

      viewModel.setName('   ');
      expect(viewModel.canSave, isFalse);
    });

    test('adds an exercise only once and can remove it', () {
      final viewModel = _builder(FakeTemplateRepository());

      viewModel.addExercise(_exercises[0]);
      viewModel.addExercise(_exercises[0]);
      expect(viewModel.exercises.length, 1);
      expect(viewModel.isAdded('ex_001'), isTrue);

      viewModel.removeExercise('ex_001');
      expect(viewModel.exercises, isEmpty);
      expect(viewModel.isAdded('ex_001'), isFalse);
    });

    test('bodyweight exercises start at zero kg', () {
      final viewModel = _builder(FakeTemplateRepository());

      viewModel.addExercise(_exercises[0]);
      viewModel.addExercise(_exercises[1]);

      expect(viewModel.exercises[0].kg, 20);
      expect(viewModel.exercises[1].kg, 0);
    });

    test('moves an exercise to a new place', () {
      final viewModel = _builder(FakeTemplateRepository());
      for (final exercise in _exercises) {
        viewModel.addExercise(exercise);
      }

      viewModel.moveExercise(0, 2);

      expect(viewModel.exercises.map((e) => e.exerciseId).toList(), [
        'ex_010',
        'ex_020',
        'ex_001',
      ]);
    });

    test('keeps sets, reps, weight and rest inside sensible limits', () {
      final viewModel = _builder(FakeTemplateRepository());
      viewModel.addExercise(_exercises[0]);

      viewModel.changeSets('ex_001', -10);
      viewModel.changeReps('ex_001', -100);
      viewModel.changeKg('ex_001', -100);
      viewModel.changeRest('ex_001', -1000);
      final low = viewModel.exercises.first;
      expect(low.sets, 1);
      expect(low.reps, 1);
      expect(low.kg, 0);
      expect(low.restSeconds, 0);

      viewModel.changeSets('ex_001', 100);
      viewModel.changeReps('ex_001', 100);
      viewModel.changeKg('ex_001', 1000);
      viewModel.changeRest('ex_001', 1000);
      final high = viewModel.exercises.first;
      expect(high.sets, 10);
      expect(high.reps, 50);
      expect(high.kg, 500);
      expect(high.restSeconds, 300);
    });

    test('saves the template through the repository', () async {
      final repository = FakeTemplateRepository();
      final viewModel = _builder(repository);
      viewModel.addExercise(_exercises[0]);
      viewModel.setName('  Push Day  ');

      final bool saved = await viewModel.save();

      expect(saved, isTrue);
      expect(repository.saved.length, 1);
      expect(repository.saved.first.name, 'Push Day');
      expect(repository.saved.first.exercises.length, 1);
      expect(viewModel.isSaving, isFalse);
    });

    test('says so when the save fails', () async {
      final repository = FakeTemplateRepository()..shouldFail = true;
      final viewModel = _builder(repository);
      viewModel.addExercise(_exercises[0]);
      viewModel.setName('Push Day');

      final bool saved = await viewModel.save();

      expect(saved, isFalse);
      expect(viewModel.errorMessage, isNotNull);
      expect(viewModel.isSaving, isFalse);
    });

    test('editing a saved template keeps its id', () async {
      final repository = FakeTemplateRepository();
      final viewModel = _builder(repository);
      const template = WorkoutTemplate(
        id: 'tpl_9',
        name: 'Old name',
        exercises: [_bench],
        createdAt: 500,
      );

      viewModel.start(template);
      viewModel.setName('New name');
      await viewModel.save();

      expect(viewModel.isEditing, isTrue);
      expect(repository.saved.length, 1);
      expect(repository.saved.first.id, 'tpl_9');
      expect(repository.saved.first.name, 'New name');
      expect(repository.saved.first.createdAt, 500);
    });

    test('narrows the exercise list by search and muscle', () async {
      final viewModel = _builder(FakeTemplateRepository());
      await viewModel.loadLibrary();
      expect(viewModel.results.length, 3);

      viewModel.setSearch('squat');
      expect(viewModel.results.map((e) => e.id).toList(), ['ex_020']);

      viewModel.setSearch('');
      viewModel.setMuscleFilter(MuscleGroup.back);
      expect(viewModel.results.map((e) => e.id).toList(), ['ex_010']);

      viewModel.setMuscleFilter(MuscleGroup.back);
      expect(viewModel.muscleFilter, isNull);
      expect(viewModel.results.length, 3);
    });
  });

  group('WorkoutTemplateViewModel', () {
    test('loads the saved templates', () async {
      final repository = FakeTemplateRepository();
      repository.saved.add(
        const WorkoutTemplate(
          id: 'tpl_1',
          name: 'Push Day',
          exercises: [_bench],
          createdAt: 1,
        ),
      );
      final viewModel = WorkoutTemplateViewModel(repository: repository);

      await viewModel.load();

      expect(viewModel.templates.length, 1);
      expect(viewModel.errorMessage, isNull);
      expect(viewModel.isLoading, isFalse);
    });

    test('shows an error when loading fails', () async {
      final repository = FakeTemplateRepository()..shouldFail = true;
      final viewModel = WorkoutTemplateViewModel(repository: repository);

      await viewModel.load();

      expect(viewModel.errorMessage, isNotNull);
      expect(viewModel.templates, isEmpty);
    });

    test('deletes a template', () async {
      final repository = FakeTemplateRepository();
      repository.saved.add(
        const WorkoutTemplate(
          id: 'tpl_1',
          name: 'Push Day',
          exercises: [_bench],
          createdAt: 1,
        ),
      );
      final viewModel = WorkoutTemplateViewModel(repository: repository);
      await viewModel.load();

      final bool deleted = await viewModel.deleteTemplate('tpl_1');

      expect(deleted, isTrue);
      expect(viewModel.templates, isEmpty);
      expect(repository.saved, isEmpty);
    });

    test('keeps the list when a delete fails', () async {
      final repository = FakeTemplateRepository();
      repository.saved.add(
        const WorkoutTemplate(
          id: 'tpl_1',
          name: 'Push Day',
          exercises: [_bench],
          createdAt: 1,
        ),
      );
      final viewModel = WorkoutTemplateViewModel(repository: repository);
      await viewModel.load();
      repository.shouldFail = true;

      final bool deleted = await viewModel.deleteTemplate('tpl_1');

      expect(deleted, isFalse);
      expect(viewModel.templates.length, 1);
    });
  });

  group('Templates screens', () {
    Future<FakeTemplateRepository> openTemplates(
      WidgetTester tester, {
      List<WorkoutTemplate> existing = const [],
    }) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      final repository = FakeTemplateRepository()..saved.addAll(existing);

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider(
              create: (_) => WorkoutTemplateViewModel(repository: repository),
            ),
            ChangeNotifierProvider(create: (_) => _builder(repository)),
            ChangeNotifierProvider(
              create: (_) =>
                  WorkoutViewModel(repository: WorkoutRepositoryImpl()),
            ),
            ChangeNotifierProvider(
              create: (_) =>
                  HomeWorkoutViewModel(repository: HomeWorkoutRepositoryImpl()),
            ),
            ChangeNotifierProvider(
              create: (_) => ExerciseGuideViewModel(
                repository: ExerciseGuideRepositoryImpl(),
              ),
            ),
          ],
          child: const MaterialApp(home: WorkoutTemplatesScreen()),
        ),
      );
      await tester.pumpAndSettle();
      return repository;
    }

    testWidgets('shows a message when there are no templates', (
      WidgetTester tester,
    ) async {
      await openTemplates(tester);

      expect(find.text('No templates yet'), findsOneWidget);
      expect(find.text('Create template'), findsOneWidget);
    });

    testWidgets('builds a template and shows it in the list', (
      WidgetTester tester,
    ) async {
      final repository = await openTemplates(tester);

      await tester.tap(find.text('Create template'));
      await tester.pumpAndSettle();

      final saveButton = find.widgetWithText(ElevatedButton, 'Save template');
      expect(tester.widget<ElevatedButton>(saveButton).onPressed, isNull);

      await tester.enterText(find.byType(TextField), 'Push Day');
      await tester.tap(find.text('Add exercise'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Barbell Bench Press'));
      await tester.pump();
      expect(find.text('Done (1)'), findsOneWidget);

      await tester.tap(find.text('Done (1)'));
      await tester.pumpAndSettle();

      expect(find.text('Barbell Bench Press'), findsOneWidget);
      expect(tester.widget<ElevatedButton>(saveButton).onPressed, isNotNull);

      await tester.tap(saveButton);
      await tester.pumpAndSettle();

      expect(repository.saved.length, 1);
      expect(find.text('Push Day'), findsOneWidget);
      expect(find.text('1 exercise • 3 sets • ~5 min'), findsOneWidget);
    });

    testWidgets('picker narrows the exercises by muscle', (
      WidgetTester tester,
    ) async {
      await openTemplates(tester);

      await tester.tap(find.text('Create template'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Add exercise'));
      await tester.pumpAndSettle();
      expect(find.text('Back Squat'), findsOneWidget);

      await tester.tap(find.widgetWithText(ChoiceChip, 'Back'));
      await tester.pumpAndSettle();

      expect(find.text('Pull Up'), findsOneWidget);
      expect(find.text('Back Squat'), findsNothing);
    });

    testWidgets('a step button changes the sets', (WidgetTester tester) async {
      await openTemplates(tester);

      await tester.tap(find.text('Create template'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Add exercise'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Barbell Bench Press'));
      await tester.pump();
      await tester.tap(find.text('Done (1)'));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('More Sets'));
      await tester.pump();

      expect(find.text('4'), findsOneWidget);
    });

    testWidgets('delete asks first, then removes the template', (
      WidgetTester tester,
    ) async {
      final repository = await openTemplates(
        tester,
        existing: const [
          WorkoutTemplate(
            id: 'tpl_1',
            name: 'Push Day',
            exercises: [_bench],
            createdAt: 1,
          ),
        ],
      );
      expect(find.text('Push Day'), findsOneWidget);

      await tester.tap(find.byTooltip('Delete Push Day'));
      await tester.pumpAndSettle();
      expect(find.text('Delete template?'), findsOneWidget);

      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();

      expect(repository.saved, isEmpty);
      expect(find.text('Push Day'), findsNothing);
      expect(find.text('No templates yet'), findsOneWidget);
    });

    testWidgets('start opens the template as a workout', (
      WidgetTester tester,
    ) async {
      await openTemplates(
        tester,
        existing: const [
          WorkoutTemplate(
            id: 'tpl_1',
            name: 'Push Day',
            exercises: [_bench],
            createdAt: 1,
          ),
        ],
      );

      await tester.tap(find.text('Start'));
      await tester.pumpAndSettle();

      expect(find.text('EXERCISE 1 OF 1'), findsOneWidget);
      expect(find.text('Barbell Bench Press'), findsWidgets);
    });
  });
}
