import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:resolve/core/app_routes.dart';
import 'package:resolve/model/running_program.dart';
import 'package:resolve/model/running_progress.dart';
import 'package:resolve/repository/running_program_repository_impl.dart';
import 'package:resolve/view/dashboard/widgets/running_programs_card.dart';
import 'package:resolve/view/running/running_program_detail_screen.dart';
import 'package:resolve/view/running/running_programs_screen.dart';
import 'package:resolve/viewmodel/running_programs_viewmodel.dart';

import 'support/running_test_helpers.dart';

RunningProgramsViewModel _vmFor(InMemoryRunningProgramBackend backend) {
  return RunningProgramsViewModel(
    repository: RunningProgramRepositoryImpl(backend: backend),
  );
}

Widget _app({
  required RunningProgramsViewModel vm,
  Widget? home,
  String? initialRoute,
  double textScale = 1.0,
}) {
  return ChangeNotifierProvider<RunningProgramsViewModel>.value(
    value: vm,
    child: MaterialApp(
      key: UniqueKey(),
      debugShowCheckedModeBanner: false,
      theme: ThemeData(fontFamily: 'PlusJakartaSans'),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(textScale)),
        child: child!,
      ),
      home: home,
      initialRoute: home == null ? initialRoute : null,
      routes: {
        AppRoutes.runningPrograms: (_) => const RunningProgramsScreen(),
        AppRoutes.login: (_) => const Scaffold(body: Text('Login screen')),
      },
      onGenerateRoute: AppRoutes.onGenerateRoute,
    ),
  );
}

Future<void> _setSurface(WidgetTester tester, Size size) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Future<void> _pumpList(
  WidgetTester tester,
  RunningProgramsViewModel vm, {
  Size size = const Size(390, 844),
  double textScale = 1.0,
}) async {
  await _setSurface(tester, size);
  await tester.pumpWidget(
    _app(
      vm: vm,
      initialRoute: AppRoutes.runningPrograms,
      textScale: textScale,
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _pumpDetail(
  WidgetTester tester,
  RunningProgramsViewModel vm,
  RunningProgram program, {
  Size size = const Size(390, 844),
  double textScale = 1.0,
  bool settle = true,
}) async {
  await _setSurface(tester, size);
  await tester.pumpWidget(
    _app(
      vm: vm,
      home: RunningProgramDetailScreen(program: program),
      textScale: textScale,
    ),
  );
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    await tester.pump();
  }
}

Finder _toggle(int week, int day) =>
    find.byKey(ValueKey('running-toggle-w$week-d$day'));

Future<void> _tapToggle(
  WidgetTester tester,
  int week,
  int day,
) async {
  final finder = _toggle(week, day);
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _scrollToText(
  WidgetTester tester,
  String text, {
  double delta = -250,
}) async {
  await tester.scrollUntilVisible(
    find.text(text),
    delta,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.pumpAndSettle();
}

void main() {
  group('RunningProgramsScreen states', () {
    testWidgets('shows a loading indicator while the catalog loads', (
      tester,
    ) async {
      final gate = Completer<void>();
      final backend = InMemoryRunningProgramBackend(userId: 'user-1')
        ..loadGate = gate.future;
      final vm = _vmFor(backend);
      await _setSurface(tester, const Size(390, 844));
      await tester.pumpWidget(
        _app(vm: vm, initialRoute: AppRoutes.runningPrograms),
      );
      await tester.pump();

      expect(find.text('Loading running programs...'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      gate.complete();
      await tester.pumpAndSettle();
      expect(find.text('Loading running programs...'), findsNothing);
      expect(find.text('Couch to 5K'), findsOneWidget);
    });

    testWidgets('requires sign in and routes to the login screen', (
      tester,
    ) async {
      final backend = InMemoryRunningProgramBackend(userId: null);
      final vm = _vmFor(backend);
      await _pumpList(tester, vm);

      expect(find.text('Sign in to see running programs'), findsOneWidget);
      await tester.tap(find.text('Sign in'));
      await tester.pumpAndSettle();
      expect(find.text('Login screen'), findsOneWidget);
    });

    testWidgets('shows an error state and retries', (tester) async {
      final backend = InMemoryRunningProgramBackend(userId: 'user-1')
        ..failFetchCatalog = true;
      final vm = _vmFor(backend);
      await _pumpList(tester, vm);

      expect(find.text('Could not load running programs'), findsOneWidget);
      expect(find.text('3 days/week'), findsNothing);

      backend.failFetchCatalog = false;
      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();
      expect(find.text('Could not load running programs'), findsNothing);
      expect(find.text('Couch to 5K'), findsOneWidget);
    });

    testWidgets('shows an empty state when the catalog has no programs', (
      tester,
    ) async {
      final backend = InMemoryRunningProgramBackend(
        userId: 'user-1',
        catalog: [],
      );
      final vm = _vmFor(backend);
      await _pumpList(tester, vm);

      expect(find.text('No running programs yet'), findsOneWidget);
      expect(find.text('Refresh'), findsOneWidget);
    });

    testWidgets('lists seeded programs with level filters', (tester) async {
      final backend = InMemoryRunningProgramBackend(userId: 'user-1');
      final vm = _vmFor(backend);
      await _pumpList(tester, vm);

      expect(find.text('Running programs'), findsOneWidget);
      expect(find.text('All levels'), findsOneWidget);
      expect(find.text('Beginner'), findsOneWidget);
      expect(find.text('Intermediate'), findsOneWidget);
      expect(find.text('Advanced'), findsOneWidget);
      expect(find.text('Couch to 5K'), findsOneWidget);
      expect(find.text('5K Builder'), findsOneWidget);
      expect(find.textContaining('9 weeks'), findsOneWidget);

      await tester.tap(find.text('Beginner'));
      await tester.pumpAndSettle();
      expect(find.text('Couch to 5K'), findsOneWidget);
      expect(find.text('5K Builder'), findsOneWidget);
      expect(find.text('10K Build'), findsNothing);
      expect(find.text('Half Marathon'), findsNothing);
      expect(find.text('Marathon'), findsNothing);

      await tester.tap(find.text('Intermediate'));
      await tester.pumpAndSettle();
      expect(find.text('10K Build'), findsOneWidget);
      expect(find.text('Couch to 5K'), findsNothing);
      expect(find.text('Marathon'), findsNothing);

      await tester.tap(find.text('Advanced'));
      await tester.pumpAndSettle();
      expect(find.text('Half Marathon'), findsOneWidget);
      expect(find.text('Marathon'), findsOneWidget);
      expect(find.text('Couch to 5K'), findsNothing);

      await tester.tap(find.text('All levels'));
      await tester.pumpAndSettle();
      expect(find.text('Couch to 5K'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Marathon'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(find.text('Marathon'), findsOneWidget);
    });

    testWidgets('shows a friendly message when a level has no programs', (
      tester,
    ) async {
      final beginnerOnly = loadSeedRunningPrograms()
          .where((p) => p.level.name == 'beginner')
          .toList();
      final backend = InMemoryRunningProgramBackend(
        userId: 'user-1',
        catalog: beginnerOnly,
      );
      final vm = _vmFor(backend);
      await _pumpList(tester, vm);

      await tester.tap(find.text('Advanced'));
      await tester.pumpAndSettle();
      expect(
        find.text('No advanced running programs yet.'),
        findsOneWidget,
      );

      await tester.tap(find.text('Show all levels'));
      await tester.pumpAndSettle();
      expect(find.text('Couch to 5K'), findsOneWidget);
    });

    testWidgets('shows active and paused progress on program cards', (
      tester,
    ) async {
      final backend = InMemoryRunningProgramBackend(userId: 'user-1');
      final c25k = backend.catalog.firstWhere((p) => p.id == 'run_c25k');
      final fiveK = backend.catalog.firstWhere((p) => p.id == 'run_5k');
      backend.activeByUser['user-1'] = 'run_c25k';
      backend.progressFor('user-1')['run_c25k'] = RunningProgress(
        programId: 'run_c25k',
        startedAt: DateTime(2026, 1, 1),
        completedSessions: {
          RunningProgram.sessionKey(
            c25k.schedule[0].weekNumber,
            c25k.schedule[0].days.firstWhere((d) => !d.isRestDay).dayOfWeek,
          ): DateTime(2026, 1, 1, 10),
        },
      );
      backend.progressFor('user-1')['run_5k'] = RunningProgress(
        programId: 'run_5k',
        startedAt: DateTime(2026, 1, 2),
        completedSessions: {
          RunningProgram.sessionKey(
            fiveK.schedule[0].weekNumber,
            fiveK.schedule[0].days.firstWhere((d) => !d.isRestDay).dayOfWeek,
          ): DateTime(2026, 1, 2, 10),
        },
      );
      final vm = _vmFor(backend);
      await _pumpList(tester, vm);

      expect(find.text('Active · 1 of 27 sessions'), findsOneWidget);
      expect(
        find.text('1 of 18 sessions saved · paused'),
        findsOneWidget,
      );
    });
  });

  group('Running Programs navigation and actions', () {
    testWidgets('dashboard entry card is routed and opens the list screen', (
      tester,
    ) async {
      final backend = InMemoryRunningProgramBackend(userId: 'user-1');
      final vm = _vmFor(backend);
      await _setSurface(tester, const Size(390, 844));
      await tester.pumpWidget(
        _app(vm: vm, home: const Scaffold(body: RunningProgramsCard())),
      );
      await tester.pumpAndSettle();

      expect(AppRoutes.routes.containsKey(AppRoutes.runningPrograms), isTrue);
      expect(find.text('Running programs'), findsOneWidget);

      await tester.tap(find.text('Running programs'));
      await tester.pumpAndSettle();
      expect(find.text('Couch to 5K'), findsOneWidget);
      expect(find.text('All levels'), findsOneWidget);
    });

    testWidgets('tapping a card opens its detail screen', (tester) async {
      final backend = InMemoryRunningProgramBackend(userId: 'user-1');
      final vm = _vmFor(backend);
      await _pumpList(tester, vm);

      await tester.tap(find.text('Couch to 5K'));
      await tester.pumpAndSettle();

      expect(find.text('Running program'), findsOneWidget);
      expect(find.text('Week-by-week schedule'), findsOneWidget);
      expect(find.text('Start program'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Live run tracking'),
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(find.text('Live run tracking'), findsOneWidget);
    });

    testWidgets(
      'start, mark sessions, leave and resume keep progress saved',
      (tester) async {
        final backend = InMemoryRunningProgramBackend(userId: 'user-1');
        final vm = _vmFor(backend);
        final program = backend.catalog.firstWhere(
          (p) => p.id == 'run_c25k',
        );
        final firstDay = program.schedule.first.days.firstWhere(
          (d) => !d.isRestDay,
        );
        final restDay = program.schedule.first.days.firstWhere(
          (d) => d.isRestDay,
        );
        await _pumpDetail(tester, vm, program);

        expect(find.text('Not started'), findsOneWidget);
        expect(find.text('Start program'), findsOneWidget);
        expect(find.text('0 of 27 sessions completed'), findsOneWidget);
        expect(find.text('Week 1'), findsOneWidget);
        expect(find.text(firstDay.title), findsWidgets);

        // Starting a fresh program needs no confirmation dialog.
        await tester.tap(find.byKey(const Key('start-program-button')));
        await tester.pumpAndSettle();
        expect(find.text('Started Couch to 5K.'), findsOneWidget);
        expect(find.text('Active'), findsOneWidget);
        expect(find.byKey(const Key('leave-program-button')), findsOneWidget);
        expect(backend.activeFor('user-1'), 'run_c25k');
        expect(backend.progressFor('user-1')['run_c25k'], isNotNull);

        // Rest days cannot be toggled.
        expect(_toggle(1, restDay.dayOfWeek), findsNothing);

        // Mark the first training day complete.
        final firstToggle = _toggle(1, firstDay.dayOfWeek);
        await tester.ensureVisible(firstToggle);
        await tester.pumpAndSettle();
        expect(
          find.descendant(
            of: firstToggle,
            matching: find.byIcon(Icons.radio_button_unchecked_rounded),
          ),
          findsOneWidget,
        );
        await _tapToggle(tester, 1, firstDay.dayOfWeek);

        await _scrollToText(tester, '1 of 27 sessions completed');
        expect(find.text('1 of 27 sessions completed'), findsOneWidget);
        expect(find.textContaining('Next up: Week 1'), findsOneWidget);
        expect(vm.isCompleted('run_c25k', 'w1d1'), isTrue);
        expect(
          backend
              .progressFor('user-1')['run_c25k']!
              .completedCount,
          1,
        );
        expect(
          find.descendant(
            of: _toggle(1, firstDay.dayOfWeek),
            matching: find.byIcon(Icons.check_circle_rounded),
          ),
          findsOneWidget,
        );

        // Toggle back off and on again.
        await _tapToggle(tester, 1, firstDay.dayOfWeek);
        await _scrollToText(tester, '0 of 27 sessions completed');
        expect(find.text('0 of 27 sessions completed'), findsOneWidget);
        expect(backend.progressFor('user-1')['run_c25k']!.completedCount, 0);

        await _tapToggle(tester, 1, firstDay.dayOfWeek);
        await _scrollToText(tester, '1 of 27 sessions completed');
        expect(find.text('1 of 27 sessions completed'), findsOneWidget);

        // Leaving warns first; cancel keeps the program active.
        await tester.tap(find.byKey(const Key('leave-program-button')));
        await tester.pumpAndSettle();
        expect(find.text('Leave Couch to 5K?'), findsOneWidget);
        expect(
          find.textContaining('Your progress is saved'),
          findsOneWidget,
        );
        await tester.tap(find.text('Cancel'));
        await tester.pumpAndSettle();
        expect(find.text('Leave Couch to 5K?'), findsNothing);
        expect(backend.activeFor('user-1'), 'run_c25k');

        // Confirming leave clears only the active pointer.
        await tester.tap(find.byKey(const Key('leave-program-button')));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Leave'));
        await tester.pumpAndSettle();
        expect(
          find.text('Left Couch to 5K. Your progress is saved.'),
          findsOneWidget,
        );
        await _scrollToText(tester, '1 of 27 sessions completed');
        expect(find.text('Paused'), findsOneWidget);
        expect(find.text('1 of 27 sessions completed'), findsOneWidget);
        expect(find.text('Resume program'), findsOneWidget);
        expect(backend.activeFor('user-1'), isNull);
        expect(
          backend.progressFor('user-1')['run_c25k']!.completedCount,
          1,
        );
        // Sessions are read-only while the program is paused.
        expect(_toggle(1, firstDay.dayOfWeek), findsNothing);

        // Resuming warns first; cancel keeps it paused.
        await tester.tap(find.byKey(const Key('start-program-button')));
        await tester.pumpAndSettle();
        expect(find.text('Resume Couch to 5K?'), findsOneWidget);
        expect(
          find.textContaining('You have completed 1 of 27 sessions.'),
          findsOneWidget,
        );
        await tester.tap(find.text('Cancel'));
        await tester.pumpAndSettle();
        expect(backend.activeFor('user-1'), isNull);

        // Confirm resume; saved progress is untouched.
        await tester.tap(find.byKey(const Key('start-program-button')));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Resume'));
        await tester.pumpAndSettle();
        expect(find.text('Resumed Couch to 5K.'), findsOneWidget);
        expect(find.text('Active'), findsOneWidget);
        await _scrollToText(tester, '1 of 27 sessions completed');
        expect(find.text('1 of 27 sessions completed'), findsOneWidget);
        expect(backend.activeFor('user-1'), 'run_c25k');
        expect(
          backend.progressFor('user-1')['run_c25k']!.completedCount,
          1,
        );

        // The tracking placeholder is visible and clearly disabled.
        final trackButton = find.widgetWithText(
          OutlinedButton,
          'Track run (coming soon)',
        );
        await tester.scrollUntilVisible(
          trackButton,
          250,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        expect(trackButton, findsOneWidget);
        expect(tester.widget<OutlinedButton>(trackButton).onPressed, isNull);
        expect(find.textContaining('coming soon'), findsWidgets);
      },
    );

    testWidgets(
      'starting another program asks to switch and pauses the old one',
      (tester) async {
        final backend = InMemoryRunningProgramBackend(userId: 'user-1');
        final startedAt = DateTime(2026, 1, 1, 8);
        backend.activeByUser['user-1'] = 'run_c25k';
        backend.progressFor('user-1')['run_c25k'] = RunningProgress(
          programId: 'run_c25k',
          startedAt: startedAt,
          completedSessions: {'w1d1': DateTime(2026, 1, 1, 9)},
        );
        final vm = _vmFor(backend);
        final fiveK = backend.catalog.firstWhere((p) => p.id == 'run_5k');
        await _pumpDetail(tester, vm, fiveK);

        expect(find.text('Start program'), findsOneWidget);
        expect(vm.activeProgramId, 'run_c25k');

        // Cancel leaves everything untouched.
        await tester.tap(find.byKey(const Key('start-program-button')));
        await tester.pumpAndSettle();
        expect(find.text('Switch program?'), findsOneWidget);
        expect(
          find.textContaining('"Couch to 5K" will be paused, not deleted.'),
          findsOneWidget,
        );
        await tester.tap(find.text('Cancel'));
        await tester.pumpAndSettle();
        expect(find.text('Switch program?'), findsNothing);
        expect(backend.activeFor('user-1'), 'run_c25k');
        expect(vm.activeProgramId, 'run_c25k');

        // Confirm switch.
        await tester.tap(find.byKey(const Key('start-program-button')));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Switch'));
        await tester.pumpAndSettle();
        expect(
          find.textContaining('Switched to 5K Builder. Couch to 5K is paused'),
          findsOneWidget,
        );
        expect(find.text('Active'), findsOneWidget);
        expect(find.byKey(const Key('leave-program-button')), findsOneWidget);
        expect(backend.activeFor('user-1'), 'run_5k');
        expect(vm.activeProgramId, 'run_5k');
        expect(vm.isActive('run_c25k'), isFalse);

        // The old program's progress is intact and resumable.
        final saved = backend.progressFor('user-1')['run_c25k']!;
        expect(saved.startedAt, startedAt);
        expect(saved.completedCount, 1);
        expect(saved.isCompleted('w1d1'), isTrue);
        expect(saved.isCompleted('w2d1'), isFalse);
      },
    );

    testWidgets('parallel session toggles are rejected while busy', (
      tester,
    ) async {
      final backend = InMemoryRunningProgramBackend(userId: 'user-1');
      final vm = _vmFor(backend);
      final program = backend.catalog.firstWhere((p) => p.id == 'run_c25k');
      backend.activeByUser['user-1'] = 'run_c25k';
      await vm.load();
      await _pumpDetail(tester, vm, program);

      // Start a toggle without settling so the session is busy.
      final toggle = _toggle(1, 1);
      await tester.ensureVisible(toggle);
      await tester.pumpAndSettle();
      final first = vm.setSessionCompleted(
        programId: 'run_c25k',
        sessionKey: 'w1d1',
        completed: true,
      );
      expect(vm.isSessionBusy('run_c25k', 'w1d1'), isTrue);
      final second = vm.setSessionCompleted(
        programId: 'run_c25k',
        sessionKey: 'w1d1',
        completed: false,
      );
      await tester.pump();
      expect(await second, isFalse);
      expect(await first, isTrue);
      await tester.pumpAndSettle();
      expect(vm.isSessionBusy('run_c25k', 'w1d1'), isFalse);
      expect(vm.isCompleted('run_c25k', 'w1d1'), isTrue);
    });
  });

  group('Running Programs responsive layouts', () {
    const sizes = [
      Size(320, 568),
      Size(375, 812),
      Size(768, 1024),
      Size(1280, 800),
    ];

    for (final size in sizes) {
      testWidgets('list and detail fit at ${size.width.toInt()}x${size.height.toInt()}', (
        tester,
      ) async {
        final backend = InMemoryRunningProgramBackend(userId: 'user-1');
        backend.activeByUser['user-1'] = 'run_c25k';
        backend.progressFor('user-1')['run_c25k'] = RunningProgress(
          programId: 'run_c25k',
          startedAt: DateTime(2026, 1, 1),
          completedSessions: {'w1d1': DateTime(2026, 1, 1, 9)},
        );
        final vm = _vmFor(backend);

        await _pumpList(tester, vm, size: size);
        expect(tester.takeException(), isNull);
        expect(find.text('Couch to 5K'), findsOneWidget);

        await tester.scrollUntilVisible(
          find.text('Marathon'),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.text('Marathon'), findsOneWidget);

        final program = backend.catalog.firstWhere(
          (p) => p.id == 'run_c25k',
        );
        await _pumpDetail(tester, vm, program, size: size);
        expect(tester.takeException(), isNull);
        expect(find.text('Couch to 5K'), findsOneWidget);

        await tester.scrollUntilVisible(
          find.text('1 of 27 sessions completed'),
          150,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.text('1 of 27 sessions completed'), findsOneWidget);

        await tester.scrollUntilVisible(
          find.text('Week 9'),
          250,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.text('Week 9'), findsOneWidget);
        expect(find.byKey(const Key('leave-program-button')), findsOneWidget);
      });
    }

    testWidgets('detail fits at 320x568 with large text', (tester) async {
      final backend = InMemoryRunningProgramBackend(userId: 'user-1');
      backend.activeByUser['user-1'] = 'run_marathon';
      final vm = _vmFor(backend);
      final marathon = backend.catalog.firstWhere(
        (p) => p.id == 'run_marathon',
      );
      await _pumpDetail(
        tester,
        vm,
        marathon,
        size: const Size(320, 568),
        textScale: 1.3,
      );
      expect(tester.takeException(), isNull);
      expect(find.text('Marathon'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Week 16'),
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      await tester.scrollUntilVisible(
        find.text('Live run tracking'),
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  });
}
