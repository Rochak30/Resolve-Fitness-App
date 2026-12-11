// Owner: Rochak

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:resolve/core/app_routes.dart';
import 'package:resolve/model/workout_program.dart';
import 'package:resolve/repository/dashboard_repository_impl.dart';
import 'package:resolve/repository/program_repository_impl.dart';
import 'package:resolve/view/programs/program_list_screen.dart';
import 'package:resolve/viewmodel/dashboard_viewmodel.dart';
import 'package:resolve/viewmodel/program_viewmodel.dart';

// Opens the programs screen on a phone-sized window.
Future<void> openPrograms(WidgetTester tester) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    ChangeNotifierProvider(
      create: (_) => ProgramViewModel(repository: ProgramRepositoryImpl()),
      child: const MaterialApp(home: ProgramListScreen()),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  // ---------- Viewmodel ----------
  test('Only the programs for the picked goal are shown', () async {
    final viewModel = ProgramViewModel(repository: ProgramRepositoryImpl());
    await viewModel.load();

    for (final goal in ProgramGoal.values) {
      viewModel.selectGoal(goal);

      expect(viewModel.matchingPrograms.length, 2);
      expect(
        viewModel.matchingPrograms.every((program) => program.goal == goal),
        true,
      );
    }
  });

  // ---------- Sample data ----------
  test('Every program has a seven day week with some rest', () async {
    final programs = await ProgramRepositoryImpl().getPrograms();

    for (final program in programs) {
      expect(program.week.length, 7, reason: program.name);
      expect(program.daysPerWeek, inInclusiveRange(3, 6), reason: program.name);
    }
  });

  // ---------- Screen ----------
  testWidgets('Fat loss programs are shown first', (WidgetTester tester) async {
    await openPrograms(tester);

    expect(find.text('Fat Burn Starter'), findsOneWidget);
    expect(find.text('Sweat Circuit'), findsOneWidget);
    expect(find.text('Strong Basics'), findsNothing);
  });

  testWidgets('Picking a goal shows its programs', (WidgetTester tester) async {
    await openPrograms(tester);

    await tester.tap(find.text('Strength'));
    await tester.pump();

    expect(find.text('Strong Basics'), findsOneWidget);
    expect(find.text('Heavy Lifts'), findsOneWidget);
    expect(find.text('Fat Burn Starter'), findsNothing);
  });

  // ---------- Link ----------
  testWidgets('View all on the dashboard opens the programs', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(
            create: (_) =>
                DashboardViewModel(repository: DashboardRepositoryImpl()),
          ),
          ChangeNotifierProvider(
            create: (_) =>
                ProgramViewModel(repository: ProgramRepositoryImpl()),
          ),
        ],
        child: MaterialApp(
          routes: AppRoutes.routes,
          initialRoute: AppRoutes.dashboard,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('View all'));
    await tester.tap(find.text('View all'));
    await tester.pumpAndSettle();

    expect(find.text('What is your goal?'), findsOneWidget);
  });
}
