// Owner: Rochak
// US-7.3 Run history.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:resolve/core/app_routes.dart';
import 'package:resolve/model/completed_run.dart';
import 'package:resolve/model/run_period.dart';
import 'package:resolve/model/run_records.dart';
import 'package:resolve/model/run_week.dart';
import 'package:resolve/repository/dashboard_repository_impl.dart';
import 'package:resolve/repository/run_repository.dart';
import 'package:resolve/view/dashboard/dashboard_screen.dart';
import 'package:resolve/view/dashboard/widgets/section_header.dart';
import 'package:resolve/view/run/widgets/run_route_preview.dart';
import 'package:resolve/view/run_history/run_details_screen.dart';
import 'package:resolve/view/run_history/run_history_screen.dart';
import 'package:resolve/view/run_history/widgets/format_run.dart';
import 'package:resolve/view/run_history/widgets/run_card.dart';
import 'package:resolve/viewmodel/dashboard_viewmodel.dart';
import 'package:resolve/viewmodel/run_history_viewmodel.dart';

// Stands in for Firestore, and can be told to fail.
class FakeRunRepository extends RunRepository {
  final List<CompletedRun> saved;
  bool fails = false;
  bool signedIn = true;

  FakeRunRepository(this.saved);

  void _check() {
    if (!signedIn) throw const RunNotSignedInException();
    if (fails) throw Exception('No connection');
  }

  @override
  Future<List<CompletedRun>> fetchAll() async {
    _check();
    return List.of(saved);
  }

  @override
  Future<void> delete(String id) async {
    _check();
    saved.removeWhere((run) => run.id == id);
  }
}

// A run with one pace (in seconds) per full kilometre.
CompletedRun makeRun(String id, DateTime date, List<double> paces) {
  final double total = paces.fold(0, (sum, pace) => sum + pace);

  return CompletedRun(
    id: id,
    startedAt: date,
    durationSeconds: total.round(),
    distanceMeters: paces.length * 1000,
    avgPaceSecPerKm: paces.isEmpty ? 0 : total / paces.length,
    route: [
      for (int i = 0; i <= paces.length; i++)
        RoutePoint(
          lat: 27.70 + i * 0.009,
          lng: 85.30 + (i % 2) * 0.004,
          elapsedSeconds: i * 300,
          time: date,
        ),
    ],
    splits: [
      for (int i = 0; i < paces.length; i++)
        RunSplit(
          km: i + 1,
          distanceMeters: 1000,
          durationSeconds: paces[i].round(),
          paceSecPerKm: paces[i],
          isPartial: false,
          startMeters: i * 1000,
          endMeters: (i + 1) * 1000,
          endLat: 27.70,
          endLng: 85.30,
        ),
    ],
  );
}

DateTime daysAgo(int days) {
  final DateTime now = DateTime.now();
  return DateTime(now.year, now.month, now.day - days);
}

// Opens a screen. The window is tall, so the whole page can be tapped.
Future<void> openScreen(
  WidgetTester tester,
  FakeRunRepository repository, {
  Widget screen = const RunHistoryScreen(),
  Size size = const Size(390, 2400),
  double textScale = 1,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) =>
              DashboardViewModel(repository: DashboardRepositoryImpl()),
        ),
        ChangeNotifierProvider(
          create: (_) => RunHistoryViewModel(repository: repository),
        ),
      ],
      child: MaterialApp(
        home: screen,
        routes: AppRoutes.routes,
        onGenerateRoute: AppRoutes.onGenerateRoute,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  // ---------- Formats ----------
  test('Distance and time are written for people', () {
    expect(formatKm(5240), '5.24');
    expect(formatRunTime(45), '0:45');
    expect(formatRunTime(1725), '28:45');
    expect(formatRunTime(3725), '1:02:05');
  });

  // ---------- Records ----------
  test('Records come from the best run, not the latest', () {
    final long = makeRun('long', daysAgo(9), [340, 330, 320, 330, 340, 350]);
    final fast = makeRun('fast', daysAgo(4), [290, 280]);
    final easy = makeRun('easy', daysAgo(1), [400]);

    final records = RunRecords.fromRuns([easy, fast, long]);

    expect(records.longestDistance!.run.id, 'long');
    expect(records.longestTime!.run.id, 'long');
    expect(records.fastestKm!.run.id, 'fast');
    expect(records.fastestKm!.value, 280);
    // The best five in a row: kilometres 1 to 5.
    expect(records.fastest5Km!.value, 1660);
    expect(records.heldBy(fast), ['Fastest 1 km']);
    expect(records.heldBy(easy), isEmpty);
  });

  test('The first run keeps a record on a tie', () {
    final first = makeRun('first', daysAgo(5), [300]);
    final second = makeRun('second', daysAgo(1), [300]);

    final records = RunRecords.fromRuns([second, first]);

    expect(records.longestDistance!.run.id, 'first');
    expect(records.fastestKm!.run.id, 'first');
  });

  test('A short run sets no kilometre records', () {
    final records = RunRecords.fromRuns([makeRun('a', daysAgo(1), [300])]);

    expect(records.fastestKm, isNotNull);
    expect(records.fastest5Km, isNull);
    expect(RunRecords.fromRuns([]).longestDistance, isNull);
  });

  // ---------- Weeks ----------
  test('Runs are added up per week, starting on Sunday', () {
    final today = DateTime(2027, 1, 1); // A Friday.
    final weeks = RunWeek.lastWeeks([
      makeRun('this week', DateTime(2026, 12, 27), [300, 300]),
      makeRun('last week', DateTime(2026, 12, 26, 23, 59), [300]),
      makeRun('too old', DateTime(2026, 10, 1), [300]),
    ], today);

    expect(weeks.length, 8);
    expect(weeks.last.start, DateTime(2026, 12, 27));
    expect(weeks.last.distanceMeters, 2000);
    expect(weeks[6].distanceMeters, 1000);
    expect(weeks.first.distanceMeters, 0);
  });

  // ---------- Viewmodel ----------
  test('Totals follow the chosen period', () async {
    final viewModel = RunHistoryViewModel(
      repository: FakeRunRepository([
        makeRun('new', daysAgo(6), [300, 360]),
        makeRun('old', daysAgo(7), [300]),
        makeRun('older', daysAgo(40), [300]),
      ]),
    );
    await viewModel.load();

    expect(viewModel.periodRuns.length, 3);

    viewModel.selectPeriod(RunPeriod.month);
    expect(viewModel.periodDistanceMeters, 3000);

    viewModel.selectPeriod(RunPeriod.week);
    expect(viewModel.periodRuns.single.id, 'new');
    expect(viewModel.periodSeconds, 660);
    expect(viewModel.periodPaceSecPerKm, 330);
  });

  // ---------- Screens ----------
  testWidgets('The history shows totals, records and runs', (tester) async {
    await openScreen(
      tester,
      FakeRunRepository([
        makeRun('a', daysAgo(1), [300, 310]),
        makeRun('b', daysAgo(50), [290]),
      ]),
    );

    expect(find.text('3.00 km'), findsOneWidget);
    expect(find.text('Personal records'), findsOneWidget);
    expect(find.text('Run at least 5 km to set this'), findsOneWidget);
    expect(find.byType(RunCard), findsNWidgets(2));

    await tester.tap(find.text('Last 7 days'));
    await tester.pumpAndSettle();

    expect(find.byType(RunCard), findsOneWidget);
  });

  testWidgets('A run opens with its route and can be deleted', (tester) async {
    final repository = FakeRunRepository([
      makeRun('a', daysAgo(1), [300, 310]),
      makeRun('b', daysAgo(2), [290]),
    ]);
    await openScreen(tester, repository);

    await tester.tap(find.byType(RunCard).first);
    await tester.pumpAndSettle();

    expect(find.byType(RunDetailsScreen), findsOneWidget);
    expect(find.byType(RunRoutePreview), findsOneWidget);
    expect(find.text('Kilometre 2'), findsOneWidget);
    expect(
      find.text('Personal record: Longest run, Longest time'),
      findsOneWidget,
    );

    await tester.tap(find.byTooltip('Delete run'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();

    expect(repository.saved.single.id, 'b');
    expect(find.text('Run deleted'), findsOneWidget);
    expect(find.byType(RunCard), findsOneWidget);
  });

  testWidgets('A run that cannot be deleted stays', (tester) async {
    final repository = FakeRunRepository([
      makeRun('a', daysAgo(1), [300]),
    ]);
    await openScreen(tester, repository);
    repository.fails = true;

    await tester.tap(find.byType(RunCard));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Delete run'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();

    expect(find.text('Could not delete the run.'), findsOneWidget);
    expect(find.byType(RunCard), findsOneWidget);
  });

  testWidgets('Empty, failed and signed out are explained', (tester) async {
    final repository = FakeRunRepository([]);
    await openScreen(tester, repository);
    expect(find.text('No runs yet'), findsOneWidget);

    final viewModel = tester
        .element(find.byType(RunHistoryScreen))
        .read<RunHistoryViewModel>();

    repository.fails = true;
    await viewModel.load();
    await tester.pumpAndSettle();
    expect(find.text('Could not load your runs.'), findsOneWidget);

    repository.signedIn = false;
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.text('Please log in to view your runs.'), findsOneWidget);
  });

  testWidgets('The screens fit a small phone with large text', (tester) async {
    final run = makeRun('a', daysAgo(1), [
      for (int i = 0; i < 21; i++) 400,
    ]);
    final repository = FakeRunRepository([run]);
    const Size small = Size(320, 2400);

    await openScreen(tester, repository, size: small, textScale: 1.3);
    expect(tester.takeException(), isNull);

    await tester.tap(find.byType(RunCard));
    await tester.pumpAndSettle();
    expect(find.byType(RunDetailsScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('The dashboard opens the run history', (tester) async {
    await openScreen(
      tester,
      FakeRunRepository([]),
      screen: const DashboardScreen(),
    );

    await tester.tap(
      find.descendant(
        of: find.widgetWithText(SectionHeader, 'Run history'),
        matching: find.text('Open'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(RunHistoryScreen), findsOneWidget);
  });
}
