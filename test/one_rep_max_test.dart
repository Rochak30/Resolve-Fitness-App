// Owner: Rochak
// US-5.2 One-rep max estimator.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:resolve/model/one_rep_max.dart';
import 'package:resolve/repository/dashboard_repository_impl.dart';
import 'package:resolve/repository/one_rep_max_repository.dart';
import 'package:resolve/view/dashboard/dashboard_screen.dart';
import 'package:resolve/view/dashboard/widgets/section_header.dart';
import 'package:resolve/view/one_rep_max/one_rep_max_screen.dart';
import 'package:resolve/view/settings/settings_screen.dart';
import 'package:resolve/viewmodel/dashboard_viewmodel.dart';
import 'package:resolve/viewmodel/one_rep_max_viewmodel.dart';

// Stands in for Firestore, and can be told to fail.
class FakeOneRepMaxRepository implements OneRepMaxRepository {
  final Map<Lift, OneRepMaxRecord> saved = {};
  bool fails = false;

  void _check() {
    if (fails) throw Exception('No connection');
  }

  @override
  Future<List<OneRepMaxRecord>> getRecords() async {
    _check();
    return saved.values.toList();
  }

  @override
  Future<void> saveRecord(OneRepMaxRecord record) async {
    _check();
    saved[record.lift] = record;
  }

  @override
  Future<void> deleteRecord(Lift lift) async {
    _check();
    saved.remove(lift);
  }
}

// Opens a screen. The window is tall, so the whole page can be tapped.
Future<void> openScreen(
  WidgetTester tester,
  FakeOneRepMaxRepository repository, {
  Widget screen = const OneRepMaxScreen(),
  Size size = const Size(390, 1600),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) =>
              DashboardViewModel(repository: DashboardRepositoryImpl()),
        ),
        ChangeNotifierProvider(
          create: (_) => OneRepMaxViewModel(repository: repository),
        ),
      ],
      child: MaterialApp(home: screen),
    ),
  );
  await tester.pumpAndSettle();
}

// Types a set into the two boxes and asks for the estimate.
Future<void> estimateSet(WidgetTester tester, String kg, String reps) async {
  await tester.enterText(find.byType(TextField).first, kg);
  await tester.enterText(find.byType(TextField).last, reps);
  await tester.tap(find.text('Estimate'));
  await tester.pumpAndSettle();
}

void main() {
  // ---------- Formula ----------
  test('The one-rep max is estimated from a set', () {
    expect(estimateOneRepMax(100, 5), closeTo(116.67, 0.01));
    expect(estimateOneRepMax(100, 10), closeTo(133.33, 0.01));
    expect(estimateOneRepMax(100, 1), 100);
  });

  test('Working weights are rounded to 2.5 kg', () {
    expect(workingWeight(estimateOneRepMax(100, 5), 80), 92.5);
    expect(workingWeight(100, 75), 75);
  });

  test('A saved lift is read back the same', () {
    const record = OneRepMaxRecord(lift: Lift.deadlift, kg: 142.5, reps: 3);

    final copy = OneRepMaxRecord.fromMap(record.lift.name, record.toMap());

    expect(copy.lift, Lift.deadlift);
    expect(copy.kg, 142.5);
    expect(copy.reps, 3);
    expect(copy.oneRepMax, record.oneRepMax);
  });

  // ---------- Viewmodel ----------
  test('A set that cannot be used is refused', () {
    final viewModel = OneRepMaxViewModel(repository: FakeOneRepMaxRepository());

    for (final (kg, reps) in [
      ('', '5'),
      ('abc', '5'),
      ('0', '5'),
      ('100', ''),
      ('100', '0'),
      ('100', '13'),
    ]) {
      expect(viewModel.estimate(kg, reps), false, reason: '$kg x $reps');
      expect(viewModel.inputError, isNotNull);
      expect(viewModel.result, isNull);
    }

    // A comma works as the decimal point.
    expect(viewModel.estimate('62,5', '3'), true);
    expect(viewModel.result!.kg, 62.5);
    expect(viewModel.inputError, isNull);
  });

  test('Saving again replaces the same lift', () async {
    final repository = FakeOneRepMaxRepository();
    final viewModel = OneRepMaxViewModel(repository: repository);

    viewModel.selectLift(Lift.deadlift);
    viewModel.estimate('140', '3');
    await viewModel.save();
    viewModel.selectLift(Lift.squat);
    viewModel.estimate('100', '5');
    await viewModel.save();
    viewModel.estimate('105', '5');
    await viewModel.save();

    expect(viewModel.records.map((record) => record.lift), [
      Lift.squat,
      Lift.deadlift,
    ]);
    expect(viewModel.records.first.kg, 105);
    expect(viewModel.isResultSaved, true);
  });

  test('A saved lift can be removed', () async {
    final repository = FakeOneRepMaxRepository();
    final viewModel = OneRepMaxViewModel(repository: repository);
    viewModel.estimate('100', '5');
    await viewModel.save();

    expect(await viewModel.delete(Lift.squat), true);

    expect(viewModel.records, isEmpty);
    expect(repository.saved, isEmpty);
  });

  test('A failed save or remove leaves the list alone', () async {
    final repository = FakeOneRepMaxRepository();
    final viewModel = OneRepMaxViewModel(repository: repository);
    viewModel.estimate('100', '5');
    await viewModel.save();

    repository.fails = true;
    viewModel.estimate('110', '5');

    expect(await viewModel.save(), false);
    expect(await viewModel.delete(Lift.squat), false);
    expect(viewModel.records.single.kg, 100);
  });

  test('Opening the screen again starts with an empty form', () async {
    final repository = FakeOneRepMaxRepository();
    final viewModel = OneRepMaxViewModel(repository: repository);
    viewModel.selectLift(Lift.benchPress);
    viewModel.estimate('80', '5');

    await viewModel.load();

    expect(viewModel.lift, Lift.squat);
    expect(viewModel.result, isNull);
  });

  // ---------- Screen ----------
  testWidgets('A set shows the max and the working weights', (tester) async {
    await openScreen(tester, FakeOneRepMaxRepository());

    await estimateSet(tester, '100', '5');

    expect(find.text('116.7 kg'), findsOneWidget);
    expect(find.text('Working weights'), findsOneWidget);
    expect(find.text('92.5 kg'), findsOneWidget);
  });

  testWidgets('Too many reps shows a message', (tester) async {
    await openScreen(tester, FakeOneRepMaxRepository());

    await estimateSet(tester, '100', '20');

    expect(find.text('Enter your reps, from 1 to 12.'), findsOneWidget);
    expect(find.text('Working weights'), findsNothing);
  });

  testWidgets('Changing the weight clears the old estimate', (tester) async {
    await openScreen(tester, FakeOneRepMaxRepository());
    await estimateSet(tester, '100', '5');

    await tester.enterText(find.byType(TextField).first, '120');
    await tester.pump();

    expect(find.text('Working weights'), findsNothing);
  });

  testWidgets('A lift can be saved, shown again and removed', (tester) async {
    await openScreen(tester, FakeOneRepMaxRepository());
    await tester.tap(find.text('Bench press'));
    await estimateSet(tester, '80', '5');

    await tester.tap(find.text('Save to my lifts'));
    await tester.pumpAndSettle();
    expect(find.text('Saved'), findsOneWidget);
    expect(find.text('80.0 kg × 5'), findsOneWidget);

    // Clear the form, then bring the lift back from the list.
    await tester.enterText(find.byType(TextField).first, '');
    await tester.pump();
    await tester.tap(find.text('80.0 kg × 5'));
    await tester.pump();
    expect(find.text('Working weights'), findsOneWidget);

    await tester.tap(find.byTooltip('Remove Bench press'));
    await tester.pumpAndSettle();
    expect(find.text('80.0 kg × 5'), findsNothing);
  });

  testWidgets('The estimate works when saved lifts cannot load', (
    tester,
  ) async {
    await openScreen(tester, FakeOneRepMaxRepository()..fails = true);

    expect(find.text('Could not load your saved lifts.'), findsOneWidget);
    await estimateSet(tester, '100', '5');
    expect(find.text('116.7 kg'), findsOneWidget);
  });

  testWidgets('The screen fits a small phone with large text', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await openScreen(
      tester,
      FakeOneRepMaxRepository(),
      size: const Size(320, 2400),
    );

    await estimateSet(tester, '100', '5');
    await tester.tap(find.text('Save to my lifts'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });

  // ---------- Links ----------
  testWidgets('The dashboard opens the estimator', (tester) async {
    await openScreen(
      tester,
      FakeOneRepMaxRepository(),
      screen: const DashboardScreen(),
    );
    final open = find.descendant(
      of: find.widgetWithText(SectionHeader, 'One-rep max estimator'),
      matching: find.text('Open'),
    );

    await tester.ensureVisible(open);
    await tester.tap(open);
    await tester.pumpAndSettle();

    expect(find.byType(OneRepMaxScreen), findsOneWidget);
  });

  testWidgets('Settings opens the estimator', (tester) async {
    await openScreen(
      tester,
      FakeOneRepMaxRepository(),
      screen: const SettingsScreen(),
    );

    await tester.tap(find.text('One-Rep Max'));
    await tester.pumpAndSettle();

    expect(find.byType(OneRepMaxScreen), findsOneWidget);
  });
}
