import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:resolve/core/app_routes.dart';
import 'package:resolve/repository/workout_repository_impl.dart';
import 'package:resolve/view/workout/interval_timer_screen.dart';
import 'package:resolve/view/workout/workout_session_screen.dart';
import 'package:resolve/viewmodel/workout_viewmodel.dart';

Future<void> _pumpTimer(WidgetTester tester, {Widget? home}) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(
    MaterialApp(home: home ?? const IntervalTimerScreen()),
  );
  await tester.pumpAndSettle();
}

Future<void> _tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await tester.pump();
}

void main() {
  testWidgets('Interval timer starts with the HIIT setup', (
    WidgetTester tester,
  ) async {
    await _pumpTimer(tester);

    expect(find.text('Interval Timer'), findsOneWidget);
    expect(find.text('WORK'), findsOneWidget);
    expect(find.text('00:30'), findsOneWidget);
    expect(find.text('ROUND 1 OF 8'), findsOneWidget);
    expect(find.text('START TIMER'), findsOneWidget);
    expect(find.text('HIIT 30/15'), findsOneWidget);
    expect(find.text('Tabata 20/10'), findsOneWidget);
    expect(find.text('WORK TIME'), findsOneWidget);
    expect(find.text('REST TIME'), findsOneWidget);
    expect(find.text('ROUNDS'), findsOneWidget);
  });

  testWidgets('Start counts down, pause stops it and resume continues', (
    WidgetTester tester,
  ) async {
    await _pumpTimer(tester);

    await _tapVisible(tester, find.text('START TIMER'));
    expect(find.text('PAUSE'), findsOneWidget);

    await tester.pump(const Duration(seconds: 2));
    expect(find.text('00:28'), findsOneWidget);

    await _tapVisible(tester, find.text('PAUSE'));
    expect(find.text('RESUME'), findsOneWidget);

    await tester.pump(const Duration(seconds: 3));
    expect(find.text('00:28'), findsOneWidget);

    await _tapVisible(tester, find.text('RESUME'));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('00:27'), findsOneWidget);
  });

  testWidgets('Work flows into rest and then into the next round', (
    WidgetTester tester,
  ) async {
    await _pumpTimer(tester);

    await _tapVisible(tester, find.text('START TIMER'));

    await _tapVisible(tester, find.text('Skip phase'));
    expect(find.text('REST'), findsOneWidget);
    expect(find.text('00:15'), findsOneWidget);
    expect(find.text('ROUND 1 OF 8'), findsOneWidget);
    expect(find.text('Next: 30s work, round 2'), findsOneWidget);

    await _tapVisible(tester, find.text('Skip phase'));
    expect(find.text('WORK'), findsOneWidget);
    expect(find.text('00:30'), findsOneWidget);
    expect(find.text('ROUND 2 OF 8'), findsOneWidget);
  });

  testWidgets('+15s extends the phase and reset returns to idle', (
    WidgetTester tester,
  ) async {
    await _pumpTimer(tester);

    await _tapVisible(tester, find.text('START TIMER'));

    await _tapVisible(tester, find.text('+15s'));
    expect(find.text('00:45'), findsOneWidget);

    await tester.pump(const Duration(seconds: 2));
    expect(find.text('00:43'), findsOneWidget);

    await _tapVisible(tester, find.text('Reset'));
    expect(find.text('START TIMER'), findsOneWidget);
    expect(find.text('00:30'), findsOneWidget);
    expect(find.text('ROUND 1 OF 8'), findsOneWidget);
  });

  testWidgets('Completing the last round finishes and restart begins again', (
    WidgetTester tester,
  ) async {
    await _pumpTimer(
      tester,
      home: const IntervalTimerScreen(
        initialWorkSeconds: 5,
        initialRestSeconds: 0,
        initialRounds: 1,
      ),
    );

    expect(find.text('00:05'), findsOneWidget);
    await _tapVisible(tester, find.text('START TIMER'));

    await tester.pump(const Duration(seconds: 5));
    expect(find.text('COMPLETE'), findsOneWidget);
    expect(find.text('FINISHED'), findsOneWidget);
    expect(find.text('00:00'), findsOneWidget);
    expect(find.text('All 1 rounds done'), findsOneWidget);
    expect(find.text('RESTART TIMER'), findsOneWidget);

    await _tapVisible(tester, find.text('RESTART TIMER'));
    expect(find.text('PAUSE'), findsOneWidget);
    expect(find.text('WORK'), findsOneWidget);
    expect(find.text('00:05'), findsOneWidget);
    expect(find.text('ROUND 1 OF 1'), findsOneWidget);
  });

  testWidgets('Setup buttons and presets adjust intervals when idle', (
    WidgetTester tester,
  ) async {
    await _pumpTimer(tester);

    await _tapVisible(tester, find.byTooltip('Increase WORK TIME'));
    expect(find.text('00:35'), findsOneWidget);

    for (int i = 0; i < 3; i++) {
      await _tapVisible(tester, find.byTooltip('Decrease REST TIME'));
    }
    expect(find.text('0s'), findsOneWidget);

    await _tapVisible(tester, find.byTooltip('Increase ROUNDS'));
    expect(find.text('ROUND 1 OF 9'), findsOneWidget);

    await _tapVisible(tester, find.text('Tabata 20/10'));
    expect(find.text('00:20'), findsOneWidget);
    expect(find.text('10s'), findsOneWidget);
    expect(find.text('ROUND 1 OF 8'), findsOneWidget);
  });

  testWidgets('Running timer ignores setup changes', (
    WidgetTester tester,
  ) async {
    await _pumpTimer(tester);

    await _tapVisible(tester, find.text('START TIMER'));

    final IconButton workStep = tester.widget<IconButton>(
      find.ancestor(
        of: find.byTooltip('Increase WORK TIME'),
        matching: find.byType(IconButton),
      ),
    );
    expect(workStep.onPressed, isNull);

    final OutlinedButton preset = tester.widget<OutlinedButton>(
      find.widgetWithText(OutlinedButton, 'Tabata 20/10'),
    );
    expect(preset.onPressed, isNull);
    expect(find.text('00:30'), findsOneWidget);
    expect(find.text('ROUND 1 OF 8'), findsOneWidget);
  });

  testWidgets('Interval timer fits a small phone without overflow', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(
          size: Size(320, 568),
          textScaler: TextScaler.linear(1.3),
        ),
        child: const MaterialApp(home: IntervalTimerScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('START TIMER'), findsOneWidget);
  });

  testWidgets('Workout session opens the interval timer from the bottom bar', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => WorkoutViewModel(repository: WorkoutRepositoryImpl()),
        child: MaterialApp(
          home: const WorkoutSessionScreen(),
          routes: AppRoutes.routes,
          onGenerateRoute: AppRoutes.onGenerateRoute,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byTooltip('Interval timer'), findsOneWidget);
    await tester.tap(find.byTooltip('Interval timer'));
    await tester.pumpAndSettle();

    expect(find.byType(IntervalTimerScreen), findsOneWidget);
    expect(find.text('START TIMER'), findsOneWidget);
  });
}
