import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:resolve/core/app_routes.dart';
import 'package:resolve/model/rep_tracker.dart';
import 'package:resolve/repository/rep_tracker_repository_impl.dart';
import 'package:resolve/view/trackers/rep_trackers_hub_screen.dart';
import 'package:resolve/viewmodel/rep_tracker_viewmodel.dart';

DateTime get testNow => DateTime(2026, 12, 24, 10);

RepSession makeRepSession({
  required String id,
  RepExerciseType type = RepExerciseType.pullUp,
  required List<int> reps,
  required DateTime completedAt,
  int durationSeconds = 120,
}) {
  return RepSession(
    id: id,
    type: type,
    sets: reps.map((value) => RepSet(reps: value)).toList(),
    durationSeconds: durationSeconds,
    completedAt: completedAt,
  );
}

Future<RepTrackerViewModel> makeTrackerVm(
  List<RepSession> sessions, {
  RepTrackerSettings? settings,
}) async {
  final repo = RepTrackerRepositoryImpl(useFirestore: false);
  for (final session in sessions) {
    await repo.saveSession(session);
  }
  if (settings != null) {
    await repo.saveSettings(settings);
  }
  final vm = RepTrackerViewModel(
    repository: repo,
    clock: () => testNow,
  );
  await vm.load();
  return vm;
}

void useMobileViewport(WidgetTester tester) {
  tester.view.physicalSize = const Size(320, 568);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Widget _withTextScale(Widget child) {
  return Builder(
    builder: (context) => MediaQuery(
      data: MediaQuery.of(context).copyWith(
        textScaler: const TextScaler.linear(1.3),
      ),
      child: child,
    ),
  );
}

Widget repTrackerApp({
  required RepTrackerViewModel vm,
  required Widget home,
}) {
  return ChangeNotifierProvider<RepTrackerViewModel>.value(
    value: vm,
    child: MaterialApp(
      home: home,
      routes: {
        AppRoutes.dashboard: (_) => const Scaffold(body: Text('Dashboard')),
        AppRoutes.profile: (_) => const Scaffold(body: Text('Profile')),
        AppRoutes.exerciseSelection: (_) =>
            const Scaffold(body: Text('Exercises')),
        AppRoutes.meals: (_) => const Scaffold(body: Text('Meals')),
        AppRoutes.repTrackers: (_) => const RepTrackersHubScreen(),
      },
      onGenerateRoute: AppRoutes.onGenerateRoute,
      builder: (context, child) => _withTextScale(child!),
    ),
  );
}

Widget repTrackerRawApp({required Widget home}) {
  return MaterialApp(
    home: home,
    builder: (context, child) => _withTextScale(child!),
  );
}

Widget trackerHost() => const Scaffold(body: Center(child: Text('Host')));

Future<void> pushTrackerScreen(
  WidgetTester tester,
  RepTrackerViewModel vm,
  Widget screen,
) async {
  await tester.pumpWidget(repTrackerApp(vm: vm, home: trackerHost()));
  await tester.pumpAndSettle();
  final navigator = tester.state<NavigatorState>(find.byType(Navigator).first);
  navigator.push(MaterialPageRoute(builder: (_) => screen));
  await tester.pumpAndSettle();
}

Future<void> flushSnackBars(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 5));
  await tester.pumpAndSettle();
}

Future<void> tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pump();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}
