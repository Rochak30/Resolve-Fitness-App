import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resolve/model/rep_tracker.dart';
import 'package:resolve/view/trackers/rep_session_detail_screen.dart';
import 'package:resolve/view/trackers/rep_tracker_session_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/rep_tracker_test_helpers.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets(
      'session logs sets, runs rest timer, undoes, confirms finish, and Done pops',
      (tester) async {
    useMobileViewport(tester);
    final vm = await makeTrackerVm([]);
    await pushTrackerScreen(
      tester,
      vm,
      const RepTrackerSessionScreen(type: RepExerciseType.pullUp),
    );

    expect(find.byType(RepTrackerSessionScreen), findsOneWidget);
    expect(find.text('Pull-Up Session'), findsOneWidget);
    expect(find.text('8'), findsOneWidget);
    expect(find.text('00:00'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.byKey(const ValueKey('rep-plus-button')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('rep-plus-button')));
    await tester.pump();
    expect(find.text('10'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('rep-minus-button')));
    await tester.pump();
    expect(find.text('9'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('rep-plus-button')));
    await tester.pump();
    expect(find.text('10'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('rep-log-set-button')));
    await tester.pump();
    expect(find.text('Rest • 60s'), findsOneWidget);
    expect(find.text('Next up: set 2'), findsOneWidget);
    expect(find.text('1 set • 10 reps'), findsOneWidget);
    expect(find.byKey(const ValueKey('rep-add-rest-button')), findsOneWidget);
    expect(find.byKey(const ValueKey('rep-skip-rest-button')), findsOneWidget);

    await tester.pump(const Duration(seconds: 1));
    await tester.pump();
    expect(find.text('Rest • 59s'), findsOneWidget);
    expect(find.text('00:01'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('rep-add-rest-button')));
    await tester.pump();
    expect(find.text('Rest • 74s'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('rep-skip-rest-button')));
    await tester.pump();
    expect(find.textContaining('Rest • '), findsNothing);
    expect(find.byKey(const ValueKey('rep-add-rest-button')), findsNothing);

    await tester.tap(find.byKey(const ValueKey('rep-log-set-button')));
    await tester.pump();
    expect(find.text('2 sets • 20 reps'), findsOneWidget);

    await tapVisible(
      tester,
      find.byKey(const ValueKey('rep-undo-set-button')),
    );
    expect(find.text('1 set • 10 reps'), findsOneWidget);
    expect(find.byKey(const ValueKey('rep-add-rest-button')), findsNothing);

    await tapVisible(
      tester,
      find.byKey(const ValueKey('rep-log-set-button')),
    );
    expect(find.text('2 sets • 20 reps'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('rep-skip-rest-button')));
    await tester.pump();

    await tapVisible(
      tester,
      find.byKey(const ValueKey('rep-finish-button')),
    );
    expect(find.text('Finish session?'), findsOneWidget);
    expect(
      find.text('Save 2 sets (20 reps) to your Pull-Up history?'),
      findsOneWidget,
    );
    await tester.tap(find.text('Keep going'));
    await tester.pumpAndSettle();
    expect(find.text('Finish session?'), findsNothing);
    expect(find.byType(RepTrackerSessionScreen), findsOneWidget);

    await tapVisible(
      tester,
      find.byKey(const ValueKey('rep-finish-button')),
    );
    await tester.tap(find.byKey(const ValueKey('confirm-finish-button')));
    await tester.pumpAndSettle();

    expect(find.text('Pull-Up summary'), findsOneWidget);
    expect(find.text('SESSION COMPLETE'), findsOneWidget);
    expect(find.text('20 / 30 reps'), findsOneWidget);
    expect(find.text('New best set'), findsOneWidget);
    expect(find.text('New best session'), findsOneWidget);
    expect(
      find.text("10 more reps to hit today's goal of 30."),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('rep-done-button')), findsOneWidget);
    expect(find.byKey(const ValueKey('rep-another-button')), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.byKey(const ValueKey('rep-done-button')));
    await tester.pumpAndSettle();
    expect(find.text('Host'), findsOneWidget);
    expect(find.byType(RepTrackerSessionScreen), findsNothing);
    expect(vm.allSessions.length, 1);
    expect(vm.allSessions.first.totalReps, 20);
  });

  testWidgets('session discard prompts and keeps or pops the active session',
      (tester) async {
    useMobileViewport(tester);
    final vm = await makeTrackerVm([]);
    await pushTrackerScreen(
      tester,
      vm,
      const RepTrackerSessionScreen(type: RepExerciseType.pullUp),
    );

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byType(RepTrackerSessionScreen), findsNothing);
    expect(find.text('Host'), findsOneWidget);
    expect(tester.takeException(), isNull);

    final navigator = tester.state<NavigatorState>(find.byType(Navigator).first);
    navigator.push(
      MaterialPageRoute(
        builder: (_) =>
            const RepTrackerSessionScreen(type: RepExerciseType.pullUp),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('rep-log-set-button')));
    await tester.pump();
    expect(find.text('1 set • 8 reps'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Discard session?'), findsOneWidget);
    expect(find.text('Your 1 logged set will not be saved.'), findsOneWidget);

    await tester.tap(find.text('Keep going'));
    await tester.pumpAndSettle();
    expect(find.text('Discard session?'), findsNothing);
    expect(find.byType(RepTrackerSessionScreen), findsOneWidget);
    expect(find.text('1 set • 8 reps'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Discard session?'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('confirm-discard-button')));
    await tester.pumpAndSettle();

    expect(find.byType(RepTrackerSessionScreen), findsNothing);
    expect(find.text('Host'), findsOneWidget);
    expect(vm.allSessions, isEmpty);
    expect(tester.takeException(), isNull);
  });

  testWidgets('summary shows goal hit and Log another resets the session',
      (tester) async {
    useMobileViewport(tester);
    final vm = await makeTrackerVm([
      makeRepSession(
        id: 'prior',
        type: RepExerciseType.pushUp,
        reps: const [95],
        completedAt: DateTime(2026, 12, 24, 7),
      ),
    ]);
    await pushTrackerScreen(
      tester,
      vm,
      const RepTrackerSessionScreen(type: RepExerciseType.pushUp),
    );

    expect(find.text('Push-Up Session'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('rep-plus-button')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('rep-plus-button')));
    await tester.pump();
    expect(find.text('10'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('rep-log-set-button')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('rep-skip-rest-button')));
    await tester.pump();

    await tapVisible(
      tester,
      find.byKey(const ValueKey('rep-finish-button')),
    );
    expect(
      find.text('Save 1 set (10 reps) to your Push-Up history?'),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const ValueKey('confirm-finish-button')));
    await tester.pumpAndSettle();

    expect(find.text('Push-Up summary'), findsOneWidget);
    expect(find.text('SESSION COMPLETE'), findsOneWidget);
    expect(find.text('105 / 100 reps'), findsOneWidget);
    expect(find.text('Daily goal hit'), findsOneWidget);
    expect(find.text('Goal hit'), findsOneWidget);
    expect(
      find.text('Daily goal reached — 105 push-ups today.'),
      findsOneWidget,
    );
    expect(find.text('New best set'), findsNothing);
    expect(find.text('New best session'), findsNothing);
    expect(tester.takeException(), isNull);

    await tester.tap(find.byKey(const ValueKey('rep-another-button')));
    await tester.pumpAndSettle();
    expect(find.text('Push-Up Session'), findsOneWidget);
    expect(find.text('SESSION COMPLETE'), findsNothing);
    expect(find.text('105 / 100 reps'), findsNothing);
    expect(find.text('8'), findsOneWidget);
    expect(find.text('00:00'), findsOneWidget);
    expect(
      find.text('Nothing logged yet. Finish a set and tap Log set.'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(const SizedBox());
    await tester.pump();
    expect(vm.statsFor(RepExerciseType.pushUp).todayReps, 105);
  });

  testWidgets('session detail shows records and deletes after confirmation',
      (tester) async {
    useMobileViewport(tester);
    final best = makeRepSession(
      id: 'best',
      reps: const [15, 10, 5],
      completedAt: DateTime(2026, 12, 24, 8),
      durationSeconds: 125,
    );
    final vm = await makeTrackerVm([
      best,
      makeRepSession(
        id: 'other',
        reps: const [10, 10],
        completedAt: DateTime(2026, 12, 23, 8),
      ),
      makeRepSession(
        id: 'push',
        type: RepExerciseType.pushUp,
        reps: const [40],
        completedAt: DateTime(2026, 12, 24, 9),
      ),
    ]);
    await pushTrackerScreen(
      tester,
      vm,
      RepSessionDetailScreen(session: best),
    );

    expect(find.text('Pull-Up Session'), findsOneWidget);
    expect(find.text('Best session record'), findsOneWidget);
    expect(find.text('Best set record'), findsOneWidget);
    expect(find.text('SETS BREAKDOWN'), findsOneWidget);
    expect(find.text('SESSION STATS'), findsOneWidget);
    expect(find.text('15 reps'), findsNWidgets(2));
    expect(find.text('10 reps'), findsOneWidget);
    expect(find.text('5 reps'), findsOneWidget);
    expect(find.text('02:05'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('delete-session-button')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);

    await tapVisible(
      tester,
      find.byKey(const ValueKey('delete-session-button')),
    );
    expect(find.text('Delete this session?'), findsOneWidget);
    expect(
      find.text(
        'This removes 30 reps from your Pull-Up history. '
        'This cannot be undone.',
      ),
      findsOneWidget,
    );
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('Delete this session?'), findsNothing);
    expect(find.byType(RepSessionDetailScreen), findsOneWidget);
    expect(vm.allSessions.length, 3);

    await tapVisible(
      tester,
      find.byKey(const ValueKey('delete-session-button')),
    );
    await tester.tap(
      find.byKey(const ValueKey('confirm-delete-session-button')),
    );
    await tester.pumpAndSettle();

    expect(find.byType(RepSessionDetailScreen), findsNothing);
    expect(find.text('Host'), findsOneWidget);
    expect(vm.allSessions.any((item) => item.id == 'best'), isFalse);
    expect(vm.allSessions.length, 2);
    expect(tester.takeException(), isNull);
  });
}
