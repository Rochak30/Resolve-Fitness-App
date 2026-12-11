// Owner: Nirajan

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:resolve/repository/sample_programs.dart';
import 'package:resolve/repository/started_program_repository_impl.dart';
import 'package:resolve/repository/workout_repository_impl.dart';
import 'package:resolve/view/programs/program_details_screen.dart';
import 'package:resolve/view/workout/workout_session_screen.dart';
import 'package:resolve/viewmodel/program_details_viewmodel.dart';
import 'package:resolve/viewmodel/workout_viewmodel.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Opens the details of Fat Burn Starter. The window is tall, so that
// all seven days are on the screen at once.
Future<void> openDetails(WidgetTester tester) async {
  tester.view.physicalSize = const Size(390, 1600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => ProgramDetailsViewModel(
            repository: StartedProgramRepositoryImpl(),
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => WorkoutViewModel(repository: WorkoutRepositoryImpl()),
        ),
      ],
      child: MaterialApp(
        home: ProgramDetailsScreen(program: samplePrograms.first),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  // Each test starts with nothing saved on the "phone".
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('The weekly plan shows all seven days', (
    WidgetTester tester,
  ) async {
    await openDetails(tester);

    for (final day in ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun']) {
      expect(find.text(day), findsOneWidget);
    }
    expect(find.text('Rest day'), findsNWidgets(4));
    expect(find.text('Start program'), findsOneWidget);
  });

  testWidgets('A workout cannot be opened before starting', (
    WidgetTester tester,
  ) async {
    await openDetails(tester);

    await tester.tap(find.text('Full Body Burn').first);
    await tester.pumpAndSettle();

    expect(find.byType(WorkoutSessionScreen), findsNothing);
  });

  testWidgets('Once started, a workout can be opened', (
    WidgetTester tester,
  ) async {
    await openDetails(tester);

    await tester.tap(find.text('Start program'));
    await tester.pumpAndSettle();
    expect(find.text('You are on this program'), findsOneWidget);

    await tester.tap(find.text('Full Body Burn').first);
    await tester.pumpAndSettle();

    // The workout screen shows the title in capital letters.
    expect(
      find.textContaining('FULL BODY BURN', findRichText: true),
      findsOneWidget,
    );
  });

  testWidgets('A program started earlier is shown as started', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'resolve_started_program': 'prog_fat_01',
    });

    await openDetails(tester);

    expect(find.text('You are on this program'), findsOneWidget);
    expect(find.byIcon(Icons.play_circle_fill), findsNWidgets(3));
  });
}
