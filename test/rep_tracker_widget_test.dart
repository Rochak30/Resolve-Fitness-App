import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resolve/model/rep_tracker.dart';
import 'package:resolve/view/dashboard/widgets/rep_tracker_entry_row.dart';
import 'package:resolve/view/trackers/rep_session_detail_screen.dart';
import 'package:resolve/view/trackers/rep_tracker_detail_screen.dart';
import 'package:resolve/view/trackers/rep_tracker_session_screen.dart';
import 'package:resolve/view/trackers/rep_trackers_hub_screen.dart';
import 'package:resolve/view/trackers/widgets/tracker_session_tile.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/rep_tracker_test_helpers.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('hub empty state and empty detail fit small screens',
      (tester) async {
    useMobileViewport(tester);
    final vm = await makeTrackerVm([]);

    await tester.pumpWidget(
      repTrackerApp(vm: vm, home: const RepTrackersHubScreen()),
    );
    await tester.pumpAndSettle();

    expect(find.text('RESOLVE REP TRACKERS'), findsOneWidget);
    expect(find.text('Every rep counts.'), findsOneWidget);
    expect(find.text('0 / 30 reps'), findsOneWidget);
    expect(find.text('0 / 100 reps'), findsOneWidget);
    expect(find.text('No reps logged yet'), findsOneWidget);
    expect(find.textContaining('No active streak yet'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tapVisible(
      tester,
      find.byKey(const ValueKey('tracker-insights-pullUp')),
    );

    expect(find.byType(RepTrackerDetailScreen), findsOneWidget);
    expect(find.text('Pull-Up Tracker'), findsOneWidget);
    expect(find.text('PERSONAL RECORDS'), findsOneWidget);
    expect(find.text('No pull-ups logged yet'), findsOneWidget);
    expect(tester.takeException(), isNull);

    Navigator.of(tester.element(find.byType(RepTrackerDetailScreen))).pop();
    await tester.pumpAndSettle();
    expect(find.byType(RepTrackersHubScreen), findsOneWidget);
  });

  testWidgets('hub shows overview cards, recent sessions and navigation',
      (tester) async {
    useMobileViewport(tester);
    final vm = await makeTrackerVm([
      makeRepSession(
        id: 'p_today',
        reps: const [15, 10],
        completedAt: DateTime(2026, 12, 24, 8),
      ),
      makeRepSession(
        id: 'u_today',
        type: RepExerciseType.pushUp,
        reps: const [25, 15],
        completedAt: DateTime(2026, 12, 24, 9),
      ),
      makeRepSession(
        id: 'p_yesterday',
        reps: const [20],
        completedAt: DateTime(2026, 12, 23, 8),
      ),
    ]);

    await tester.pumpWidget(
      repTrackerApp(vm: vm, home: const RepTrackersHubScreen()),
    );
    await tester.pumpAndSettle();

    expect(find.text('Pull-Up'), findsOneWidget);
    expect(find.text('Push-Up'), findsOneWidget);
    expect(find.text('25 / 30 reps'), findsOneWidget);
    expect(find.text('40 / 100 reps'), findsOneWidget);
    expect(find.text('RECENT SESSIONS'), findsOneWidget);
    expect(find.text('3 total'), findsOneWidget);
    expect(find.byType(RepSessionTile), findsNWidgets(3));
    expect(find.text('25 reps'), findsOneWidget);
    expect(find.text('40 reps'), findsOneWidget);
    expect(find.text('20 reps'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tapVisible(
      tester,
      find.byKey(const ValueKey('tracker-insights-pullUp')),
    );
    expect(find.byType(RepTrackerDetailScreen), findsOneWidget);
    expect(find.text('Pull-Up Tracker'), findsOneWidget);

    Navigator.of(tester.element(find.byType(RepTrackerDetailScreen))).pop();
    await tester.pumpAndSettle();

    await tapVisible(
      tester,
      find.byKey(const ValueKey('tracker-start-pushUp')),
    );
    expect(find.byType(RepTrackerSessionScreen), findsOneWidget);
    expect(find.text('Push-Up Session'), findsOneWidget);

    Navigator.of(tester.element(find.byType(RepTrackerSessionScreen))).pop();
    await tester.pumpAndSettle();
    expect(find.byType(RepTrackersHubScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('detail screen shows history, updates goal and rest, refreshes',
      (tester) async {
    useMobileViewport(tester);
    final vm = await makeTrackerVm([
      makeRepSession(
        id: 's1',
        reps: const [10, 10, 5],
        completedAt: DateTime(2026, 12, 24, 8),
      ),
      makeRepSession(
        id: 's2',
        reps: const [12, 12],
        completedAt: DateTime(2026, 12, 23, 8),
      ),
      makeRepSession(
        id: 's3',
        reps: const [10, 10, 10],
        completedAt: DateTime(2026, 12, 22, 8),
      ),
      makeRepSession(
        id: 's4',
        reps: const [20],
        completedAt: DateTime(2026, 12, 21, 8),
      ),
      makeRepSession(
        id: 's5',
        reps: const [15, 15],
        completedAt: DateTime(2026, 12, 20, 8),
      ),
      makeRepSession(
        id: 's6',
        reps: const [8],
        completedAt: DateTime(2026, 12, 18, 8),
      ),
      makeRepSession(
        id: 's7',
        reps: const [5],
        completedAt: DateTime(2026, 12, 10, 8),
      ),
    ]);

    await tester.pumpWidget(
      repTrackerApp(
        vm: vm,
        home: const RepTrackerDetailScreen(type: RepExerciseType.pullUp),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Pull-Up Tracker'), findsOneWidget);
    expect(find.text('25 of 30 reps'), findsOneWidget);
    expect(find.text('83%'), findsOneWidget);
    expect(find.text('PERSONAL RECORDS'), findsOneWidget);
    expect(find.text('LAST 7 DAYS'), findsOneWidget);
    expect(find.text('137 total'), findsOneWidget);
    expect(find.text('HISTORY'), findsOneWidget);
    expect(find.text('7 sessions'), findsOneWidget);
    expect(find.byType(RepSessionTile), findsNWidgets(5));
    expect(find.text('8 reps'), findsNothing);
    expect(find.text('5 reps'), findsNothing);
    expect(find.text('Show all 7 sessions'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tapVisible(tester, find.text('Show all 7 sessions'));
    expect(find.byType(RepSessionTile), findsNWidgets(7));
    expect(find.text('8 reps'), findsOneWidget);
    expect(find.text('5 reps'), findsOneWidget);
    expect(find.text('Show less'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tapVisible(tester, find.text('Show less'));
    expect(find.byType(RepSessionTile), findsNWidgets(5));
    expect(find.text('8 reps'), findsNothing);

    await tapVisible(tester, find.byKey(const ValueKey('edit-goal-button')));
    expect(find.text('Daily goal'), findsOneWidget);
    await tapVisible(tester, find.byKey(const ValueKey('goal-chip-50')));
    await tapVisible(tester, find.byKey(const ValueKey('save-goal-button')));
    expect(vm.dailyGoalFor(RepExerciseType.pullUp), 50);
    expect(find.text('Daily goal set to 50 reps.'), findsOneWidget);
    expect(find.text('25 of 50 reps'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await flushSnackBars(tester);

    await tester.tap(find.byTooltip('Tracker options'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Rest timer'));
    await tester.pumpAndSettle();
    expect(find.text('Save rest timer'), findsOneWidget);
    await tapVisible(tester, find.byKey(const ValueKey('rest-chip-90')));
    await tapVisible(tester, find.byKey(const ValueKey('save-rest-button')));
    expect(vm.restSeconds, 90);
    expect(find.text('Rest timer set to 90 seconds.'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await flushSnackBars(tester);

    await tester.tap(find.byTooltip('Tracker options'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Refresh'));
    await tester.pumpAndSettle();
    expect(find.text('Rep stats refreshed.'), findsOneWidget);
    expect(vm.dailyGoalFor(RepExerciseType.pullUp), 50);
    expect(vm.restSeconds, 90);
    await flushSnackBars(tester);

    await tapVisible(tester, find.text('25 reps'));
    expect(find.byType(RepSessionDetailScreen), findsOneWidget);
    expect(find.text('Pull-Up Session'), findsOneWidget);
    Navigator.of(tester.element(find.byType(RepSessionDetailScreen))).pop();
    await tester.pumpAndSettle();
    expect(find.byType(RepTrackerDetailScreen), findsOneWidget);

    await tapVisible(
      tester,
      find.byKey(const ValueKey('detail-start-button')),
    );
    expect(find.byType(RepTrackerSessionScreen), findsOneWidget);
    expect(find.text('Pull-Up Session'), findsOneWidget);
    Navigator.of(tester.element(find.byType(RepTrackerSessionScreen))).pop();
    await tester.pumpAndSettle();
    expect(find.byType(RepTrackerDetailScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('dashboard entry row works with and without provider',
      (tester) async {
    useMobileViewport(tester);
    final vm = await makeTrackerVm([
      makeRepSession(
        id: 'p',
        reps: const [15, 10],
        completedAt: DateTime(2026, 12, 24, 8),
      ),
      makeRepSession(
        id: 'u',
        type: RepExerciseType.pushUp,
        reps: const [25, 15],
        completedAt: DateTime(2026, 12, 24, 9),
      ),
    ]);
    var taps = 0;

    await tester.pumpWidget(
      repTrackerApp(
        vm: vm,
        home: Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: RepTrackerEntryRow(onOpen: () => taps++),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('25 / 30 reps'), findsOneWidget);
    expect(find.text('40 / 100 reps'), findsOneWidget);
    expect(find.text('1d streak • best 15'), findsOneWidget);
    expect(find.text('1d streak • best 25'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Pull-Up'));
    await tester.pump();
    expect(taps, 1);

    await tester.pumpWidget(
      repTrackerRawApp(
        home: Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: RepTrackerEntryRow(onOpen: () => taps++),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Tap to log reps'), findsNWidgets(2));
    expect(find.text('Daily goal 30'), findsOneWidget);
    expect(find.text('Daily goal 100'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Push-Up'));
    await tester.pump();
    expect(taps, 2);
  });
}
