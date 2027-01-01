import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resolve/view/run/widgets/run_controls.dart';
import 'package:resolve/view/run/widgets/run_gps_badge.dart';
import 'package:resolve/view/run/widgets/run_live_stats.dart';
import 'package:resolve/viewmodel/run_tracker_viewmodel.dart';

Widget _wrap(Widget child) {
  return MaterialApp(
    home: Scaffold(body: SingleChildScrollView(child: child)),
  );
}

void main() {
  group('RunLiveStats', () {
    testWidgets('shows time, distance, pace, speed, calories and elevation', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          const RunLiveStats(
            movingSeconds: 3725,
            distanceMeters: 1100,
            currentPaceSecPerKm: 290,
            avgPaceSecPerKm: 300,
            currentSpeedKmh: 14.4,
            estimatedCaloriesKcal: 77,
            elevationGainMeters: 33,
            lastSplitPaceSecPerKm: 300,
            lastSplitKm: 1,
            progressToNextKm: 0.1,
            distanceToNextKmMeters: 900,
          ),
        ),
      );

      expect(find.text('1:02:05'), findsOneWidget);
      expect(find.text('1.10'), findsOneWidget);
      expect(find.text('SPEED'), findsOneWidget);
      expect(find.text('14.4'), findsOneWidget);
      expect(find.text('CALORIES'), findsOneWidget);
      expect(find.text('77'), findsOneWidget);
      expect(find.text('ELEVATION'), findsOneWidget);
      expect(find.text('33'), findsOneWidget);
      expect(find.textContaining('Km 1 done'), findsOneWidget);
      expect(find.textContaining('5:00/km'), findsOneWidget);
      expect(find.text('900 m to go'), findsWidgets);
    });

    testWidgets('shows next-km distance before the first split completes', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          const RunLiveStats(
            movingSeconds: 60,
            distanceMeters: 250,
            currentPaceSecPerKm: 240,
            avgPaceSecPerKm: 240,
            progressToNextKm: 0.25,
            distanceToNextKmMeters: 750,
          ),
        ),
      );

      expect(find.textContaining('Next km in 750 m'), findsOneWidget);
    });
  });

  group('RunGpsBadge', () {
    testWidgets('weak GPS shows the accuracy readout', (tester) async {
      await tester.pumpWidget(
        _wrap(const RunGpsBadge(quality: GpsQuality.weak, accuracyMeters: 42)),
      );

      expect(find.textContaining('GPS Weak'), findsOneWidget);
      expect(find.textContaining('42 m'), findsOneWidget);
    });

    testWidgets('good GPS shows GPS Good without accuracy noise', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(const RunGpsBadge(quality: GpsQuality.good, accuracyMeters: 5)),
      );

      expect(find.text('GPS Good'), findsOneWidget);
    });
  });

  group('RunControls', () {
    testWidgets('ready state offers Start Run', (tester) async {
      await tester.pumpWidget(
        _wrap(
          RunControls(
            state: RunTrackerState.ready,
            onStart: () {},
            onPause: () {},
            onResume: () {},
            onFinish: () {},
            onDiscard: () {},
          ),
        ),
      );

      expect(find.text('Start Run'), findsOneWidget);
    });

    testWidgets('tracking state offers Pause and Hold to Finish', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          RunControls(
            state: RunTrackerState.tracking,
            onStart: () {},
            onPause: () {},
            onResume: () {},
            onFinish: () {},
            onDiscard: () {},
          ),
        ),
      );

      expect(find.text('Pause'), findsOneWidget);
      expect(find.text('Hold to Finish'), findsOneWidget);
    });
  });
}
