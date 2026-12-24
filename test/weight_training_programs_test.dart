// Owner: Rochak
// US-5.1 Strength, powerlifting and bodybuilding programs.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:resolve/core/app_routes.dart';
import 'package:resolve/model/one_rep_max.dart';
import 'package:resolve/model/workout_program.dart';
import 'package:resolve/repository/one_rep_max_repository.dart';
import 'package:resolve/repository/program_repository_impl.dart';
import 'package:resolve/repository/sample_programs.dart';
import 'package:resolve/repository/started_program_repository_impl.dart';
import 'package:resolve/repository/workout_repository_impl.dart';
import 'package:resolve/view/one_rep_max/one_rep_max_screen.dart';
import 'package:resolve/view/programs/program_details_screen.dart';
import 'package:resolve/view/programs/program_list_screen.dart';
import 'package:resolve/view/programs/widgets/goal_selector.dart';
import 'package:resolve/view/programs/widgets/program_phases.dart';
import 'package:resolve/view/workout/workout_session_screen.dart';
import 'package:resolve/viewmodel/one_rep_max_viewmodel.dart';
import 'package:resolve/viewmodel/program_details_viewmodel.dart';
import 'package:resolve/viewmodel/program_viewmodel.dart';
import 'package:resolve/viewmodel/workout_viewmodel.dart';
import 'package:shared_preferences/shared_preferences.dart';

const List<ProgramGoal> weightGoals = [
  ProgramGoal.strength,
  ProgramGoal.powerlifting,
  ProgramGoal.bodybuilding,
];

// Stands in for Firestore, with nothing saved.
class EmptyOneRepMaxRepository implements OneRepMaxRepository {
  @override
  Future<List<OneRepMaxRecord>> getRecords() async => [];

  @override
  Future<void> saveRecord(OneRepMaxRecord record) async {}

  @override
  Future<void> deleteRecord(Lift lift) async {}
}

WorkoutProgram programWithId(String id) {
  return samplePrograms.firstWhere((program) => program.id == id);
}

// Opens a screen with everything the program screens need.
Future<void> openScreen(
  WidgetTester tester,
  Widget screen, {
  Size size = const Size(390, 1600),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => ProgramViewModel(repository: ProgramRepositoryImpl()),
        ),
        ChangeNotifierProvider(
          create: (_) => ProgramDetailsViewModel(
            repository: StartedProgramRepositoryImpl(),
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => WorkoutViewModel(repository: WorkoutRepositoryImpl()),
        ),
        ChangeNotifierProvider(
          create: (_) =>
              OneRepMaxViewModel(repository: EmptyOneRepMaxRepository()),
        ),
      ],
      child: MaterialApp(
        onGenerateRoute: AppRoutes.onGenerateRoute,
        home: screen,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  // Each test starts with nothing saved on the "phone".
  setUp(() => SharedPreferences.setMockInitialValues({}));

  // ---------- Sample data ----------
  test('Every powerlifting program trains the three competition lifts', () {
    final programs = samplePrograms.where(
      (program) => program.goal == ProgramGoal.powerlifting,
    );

    for (final program in programs) {
      final names = [
        for (final day in program.week)
          if (day.workout != null)
            for (final exercise in day.workout!.exercises) exercise.name,
      ];

      expect(
        names,
        containsAll([
          'Barbell Back Squat',
          'Barbell Bench Press',
          'Barbell Deadlift',
        ]),
        reason: program.name,
      );
    }
  });

  test('Training blocks cover every week of the program', () {
    final programs = samplePrograms.where(
      (program) => weightGoals.contains(program.goal),
    );
    expect(programs.length, 6);

    for (final program in programs) {
      int nextWeek = 1;
      for (final phase in program.phases) {
        expect(phase.firstWeek, nextWeek, reason: program.name);
        expect(phase.lastWeek, greaterThanOrEqualTo(phase.firstWeek));
        nextWeek = phase.lastWeek + 1;
      }
      expect(nextWeek, program.weeks + 1, reason: program.name);
    }
  });

  test('Every block weight can be read off the working weights table', () {
    final percents = workingZones.map((zone) => zone.percent).toList();

    for (final program in samplePrograms) {
      for (final phase in program.phases) {
        expect(percents, contains(phase.percent), reason: program.name);
      }
    }
  });

  // ---------- Screens ----------
  testWidgets('Picking powerlifting shows its programs', (tester) async {
    await openScreen(tester, const ProgramListScreen());

    await tester.tap(find.text('Powerlifting'));
    await tester.pump();

    expect(find.text('Big Three Builder'), findsOneWidget);
    expect(find.text('Meet Peaking'), findsOneWidget);
  });

  testWidgets('Picking bodybuilding shows its programs', (tester) async {
    await openScreen(tester, const ProgramListScreen());

    await tester.tap(find.text('Bodybuilding'));
    await tester.pump();

    expect(find.text('Upper Lower Split'), findsOneWidget);
    expect(find.text('Five Day Split'), findsOneWidget);
  });

  testWidgets('A strength program shows its training blocks', (tester) async {
    await openScreen(
      tester,
      ProgramDetailsScreen(program: programWithId('prog_power_01')),
    );

    expect(find.text('Training blocks'), findsOneWidget);
    expect(find.text('Weeks 1 to 4'), findsOneWidget);
    expect(find.text('Week 12'), findsOneWidget);
    expect(find.text('Deload'), findsOneWidget);
  });

  testWidgets('A fat loss program has no training blocks', (tester) async {
    await openScreen(
      tester,
      ProgramDetailsScreen(program: samplePrograms.first),
    );

    expect(find.text('Training blocks'), findsNothing);
    expect(find.text('Work out my weights'), findsNothing);
  });

  testWidgets('The training blocks lead to the one-rep max', (tester) async {
    await openScreen(
      tester,
      ProgramDetailsScreen(program: programWithId('prog_body_01')),
    );

    await tester.tap(find.text('Work out my weights'));
    await tester.pumpAndSettle();

    expect(find.byType(OneRepMaxScreen), findsOneWidget);
  });

  testWidgets('A started powerlifting program opens its workouts', (
    tester,
  ) async {
    await openScreen(
      tester,
      ProgramDetailsScreen(program: programWithId('prog_power_01')),
    );

    await tester.tap(find.text('Start program'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Squat Day'));
    await tester.pumpAndSettle();

    expect(find.byType(WorkoutSessionScreen), findsOneWidget);
  });

  testWidgets('The new programs fit a small phone', (tester) async {
    await openScreen(
      tester,
      const ProgramListScreen(),
      size: const Size(320, 2400),
    );
    for (final goal in ['Powerlifting', 'Bodybuilding']) {
      await tester.tap(find.text(goal));
      await tester.pump();
      expect(tester.takeException(), isNull, reason: goal);
    }

    await openScreen(
      tester,
      ProgramDetailsScreen(program: programWithId('prog_body_02')),
      size: const Size(320, 2400),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('Goal boxes and training blocks fit large text', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await openScreen(
      tester,
      Scaffold(
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            GoalSelector(
              selected: ProgramGoal.powerlifting,
              onSelected: (_) {},
            ),
            ProgramPhases(program: programWithId('prog_power_01')),
          ],
        ),
      ),
      size: const Size(320, 2400),
    );

    expect(tester.takeException(), isNull);
  });
}
