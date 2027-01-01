import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:resolve/core/run_calculator.dart';
import 'package:resolve/model/completed_run.dart';

const double _startLat = 27.7172;
const double _startLng = 85.3240;
const double _metersPerLatDegree = math.pi * 6371000.0 / 180.0;

double _latAfterMeters(double meters) =>
    _startLat + (meters / _metersPerLatDegree);

List<RoutePoint> _buildSegmentRun({
  required List<({double meters, int secondsPerKm, int stepMeters})> segments,
  DateTime? startTime,
  int pauseSecondsAfterFirstSegment = 0,
}) {
  final baseTime = startTime ?? DateTime(2026, 12, 29, 7, 0, 0);
  final List<RoutePoint> points = [
    RoutePoint(
      lat: _startLat,
      lng: _startLng,
      elapsedSeconds: 0,
      time: baseTime,
      accuracyMeters: 5.0,
    ),
  ];

  double currentMeters = 0.0;
  double currentMovingSeconds = 0.0;
  double currentWallSeconds = 0.0;

  for (int segIdx = 0; segIdx < segments.length; segIdx++) {
    final seg = segments[segIdx];
    final steps = (seg.meters / seg.stepMeters).round();
    final stepMeters = seg.meters / steps;
    final stepSeconds = (stepMeters / 1000.0) * seg.secondsPerKm;

    if (segIdx == 1 && pauseSecondsAfterFirstSegment > 0) {
      currentWallSeconds += pauseSecondsAfterFirstSegment;
    }

    for (int i = 0; i < steps; i++) {
      currentMeters += stepMeters;
      currentMovingSeconds += stepSeconds;
      currentWallSeconds += stepSeconds;

      points.add(
        RoutePoint(
          lat: _latAfterMeters(currentMeters),
          lng: _startLng,
          elapsedSeconds: currentMovingSeconds.round(),
          time: baseTime.add(Duration(seconds: currentWallSeconds.round())),
          accuracyMeters: 6.0,
        ),
      );
    }
  }

  return points;
}

CompletedRun _runFromPoints(
  String id,
  List<RoutePoint> rawPoints, {
  DateTime? startedAt,
}) {
  final withDist = RunCalculator.addCumulativeDistance(rawPoints);
  final splits = RunCalculator.computeSplits(withDist);
  final dist = withDist.isEmpty ? 0.0 : withDist.last.cumulativeMeters;
  final duration = withDist.isEmpty ? 0 : withDist.last.elapsedSeconds;
  final avgPace = dist > 0 ? duration / (dist / 1000.0) : 0.0;

  return CompletedRun(
    id: id,
    startedAt: startedAt ?? DateTime(2026, 12, 29, 7, 0, 0),
    durationSeconds: duration,
    distanceMeters: dist,
    avgPaceSecPerKm: avgPace,
    route: withDist,
    splits: splits,
  );
}

void main() {
  group('RunCalculator', () {
    test('3 km at constant pace gives 3 equal splits', () {
      final points = _buildSegmentRun(
        segments: [(meters: 3000, secondsPerKm: 300, stepMeters: 100)],
      );

      final splits = RunCalculator.computeSplits(points);

      expect(splits.length, 3);
      for (int i = 0; i < 3; i++) {
        expect(splits[i].km, i + 1);
        expect(splits[i].isPartial, isFalse);
        expect(splits[i].distanceMeters, closeTo(1000.0, 0.01));
        expect(splits[i].durationSeconds, 300);
        expect(splits[i].paceSecPerKm, closeTo(300.0, 0.5));
      }
    });

    test('faster second kilometre is the fastest split', () {
      final points = _buildSegmentRun(
        segments: [
          (meters: 1000, secondsPerKm: 360, stepMeters: 100),
          (meters: 1000, secondsPerKm: 280, stepMeters: 100),
          (meters: 1000, secondsPerKm: 330, stepMeters: 100),
        ],
      );

      final run = _runFromPoints('r1', points);

      expect(run.fastestSplit, isNotNull);
      expect(run.fastestSplit!.km, 2);
      expect(run.slowestSplit, isNotNull);
      expect(run.slowestSplit!.km, 1);
    });

    test(
      'final 0.5 km gives a partial split that is never fastest or slowest',
      () {
        final points = _buildSegmentRun(
          segments: [
            (meters: 1000, secondsPerKm: 360, stepMeters: 100),
            (meters: 1000, secondsPerKm: 320, stepMeters: 100),
            (meters: 500, secondsPerKm: 200, stepMeters: 100),
          ],
        );

        final run = _runFromPoints('r_partial', points);

        expect(run.splits.length, 3);
        expect(run.splits[2].isPartial, isTrue);
        expect(run.splits[2].km, 3);
        expect(run.splits[2].distanceMeters, closeTo(500.0, 0.01));
        expect(run.fastestSplit!.km, 2);
        expect(run.slowestSplit!.km, 1);
      },
    );

    test('paused time is excluded from split duration and pace', () {
      final points = _buildSegmentRun(
        segments: [
          (meters: 1000, secondsPerKm: 300, stepMeters: 100),
          (meters: 1000, secondsPerKm: 300, stepMeters: 100),
        ],
        pauseSecondsAfterFirstSegment: 600,
      );

      final splits = RunCalculator.computeSplits(points);

      expect(splits.length, 2);
      expect(splits[0].durationSeconds, 300);
      expect(splits[1].durationSeconds, 300);
      expect(splits[1].paceSecPerKm, closeTo(300.0, 0.5));
    });

    test('GPS jump (> 12 m/s) and poor accuracy (> 25 m) are filtered out', () {
      final t0 = DateTime(2026, 12, 29, 7, 0, 0);
      final raw = [
        RoutePoint(
          lat: _startLat,
          lng: _startLng,
          elapsedSeconds: 0,
          time: t0,
          accuracyMeters: 5.0,
        ),

        RoutePoint(
          lat: _latAfterMeters(100),
          lng: _startLng,
          elapsedSeconds: 20,
          time: t0.add(const Duration(seconds: 20)),
          accuracyMeters: 40.0,
        ),

        RoutePoint(
          lat: _latAfterMeters(100),
          lng: _startLng,
          elapsedSeconds: 30,
          time: t0.add(const Duration(seconds: 30)),
          accuracyMeters: 8.0,
        ),

        RoutePoint(
          lat: _latAfterMeters(600),
          lng: _startLng,
          elapsedSeconds: 35,
          time: t0.add(const Duration(seconds: 35)),
          accuracyMeters: 5.0,
        ),

        RoutePoint(
          lat: _latAfterMeters(200),
          lng: _startLng,
          elapsedSeconds: 60,
          time: t0.add(const Duration(seconds: 60)),
          accuracyMeters: 6.0,
        ),
      ];

      final filtered = RunCalculator.filterPoints(raw);

      expect(filtered.length, 3);
      expect(filtered[0].elapsedSeconds, 0);
      expect(filtered[1].elapsedSeconds, 30);
      expect(filtered[2].elapsedSeconds, 60);
    });

    test('under 1 km gives no full splits and no fastest or slowest', () {
      final points = _buildSegmentRun(
        segments: [(meters: 800, secondsPerKm: 330, stepMeters: 100)],
      );

      final run = _runFromPoints('r_short', points);

      expect(run.splits.length, 1);
      expect(run.splits.first.isPartial, isTrue);
      expect(run.splits.where((s) => !s.isPartial), isEmpty);
      expect(run.fastestSplit, isNull);
      expect(run.slowestSplit, isNull);
    });

    test('formatPace gives "5:30" for 330 sec/km', () {
      expect(RunCalculator.formatPace(330), '5:30');
      expect(RunCalculator.formatPace(305), '5:05');
      expect(RunCalculator.formatPace(0), '--:--');
    });

    test('estimateCaloriesKcal is ~1 kcal per kg per km', () {
      expect(RunCalculator.estimateCaloriesKcal(1000), closeTo(70.0, 0.001));
      expect(
        RunCalculator.estimateCaloriesKcal(5000, weightKg: 80),
        closeTo(400.0, 0.001),
      );
      expect(RunCalculator.estimateCaloriesKcal(0), 0.0);
      expect(RunCalculator.estimateCaloriesKcal(-5), 0.0);
      expect(RunCalculator.estimateCaloriesKcal(1000, weightKg: 0), 0.0);
    });

    test('elevationGainMeters sums climbs above the 1 m deadband', () {
      final t0 = DateTime(2026, 12, 29, 7, 0, 0);
      RoutePoint at(double altitude, int i) => RoutePoint(
        lat: _latAfterMeters(i * 50.0),
        lng: _startLng,
        elapsedSeconds: i * 10,
        time: t0.add(Duration(seconds: i * 10)),
        altitudeMeters: altitude,
      );

      // Flat jitter within +/-1 m counts nothing.
      expect(
        RunCalculator.elevationGainMeters([
          at(100, 0),
          at(100.5, 1),
          at(99.6, 2),
          at(100.4, 3),
        ]),
        0.0,
      );
      // +20 m climb, -15 m dip (re-baselines), +5 m climb = 25 m gain.
      expect(
        RunCalculator.elevationGainMeters([
          at(100, 0),
          at(120, 1),
          at(105, 2),
          at(110, 3),
        ]),
        closeTo(25.0, 0.001),
      );
      // Points without altitude are ignored.
      expect(
        RunCalculator.elevationGainMeters([
          RoutePoint(
            lat: _startLat,
            lng: _startLng,
            elapsedSeconds: 0,
            time: t0,
          ),
          at(100, 1),
        ]),
        0.0,
      );
      expect(RunCalculator.elevationGainMeters(const []), 0.0);
    });

    test(
      'cumulativeMeters increases along the route and survives simplification',
      () {
        final points = _buildSegmentRun(
          segments: [(meters: 2000, secondsPerKm: 300, stepMeters: 10)],
        );

        final withDist = RunCalculator.addCumulativeDistance(points);
        for (int i = 1; i < withDist.length; i++) {
          expect(
            withDist[i].cumulativeMeters,
            greaterThan(withDist[i - 1].cumulativeMeters),
          );
        }

        final simplified = RunCalculator.simplifyRoute(withDist, maxPoints: 25);

        expect(simplified.length, lessThanOrEqualTo(25));
        expect(simplified.first.lat, withDist.first.lat);
        expect(simplified.last.lat, withDist.last.lat);
        expect(simplified.first.cumulativeMeters, 0.0);
        expect(
          simplified.last.cumulativeMeters,
          closeTo(withDist.last.cumulativeMeters, 0.001),
        );
        for (int i = 1; i < simplified.length; i++) {
          expect(
            simplified[i].cumulativeMeters,
            greaterThan(simplified[i - 1].cumulativeMeters),
          );
        }
      },
    );

    test('endLat/endLng sits between the two surrounding points', () {
      final t0 = DateTime(2026, 12, 29, 7, 0, 0);

      final points = [
        RoutePoint(lat: _startLat, lng: _startLng, elapsedSeconds: 0, time: t0),
        RoutePoint(
          lat: _latAfterMeters(800),
          lng: _startLng + 0.001,
          elapsedSeconds: 240,
          time: t0.add(const Duration(seconds: 240)),
        ),
        RoutePoint(
          lat: _latAfterMeters(1200),
          lng: _startLng + 0.003,
          elapsedSeconds: 360,
          time: t0.add(const Duration(seconds: 360)),
        ),
      ];

      final splits = RunCalculator.computeSplits(points);
      final km1 = splits.first;

      expect(km1.isPartial, isFalse);
      expect(km1.endLat, greaterThan(points[1].lat));
      expect(km1.endLat, lessThan(points[2].lat));
      expect(km1.endLng, greaterThan(points[1].lng));
      expect(km1.endLng, lessThan(points[2].lng));
    });

    group('buildInsights', () {
      test('fade case detects >= 8% slowdown with percentage and km', () {
        final points = _buildSegmentRun(
          segments: [
            (meters: 1000, secondsPerKm: 300, stepMeters: 100),
            (meters: 1000, secondsPerKm: 360, stepMeters: 100), // +20% slower
          ],
        );
        final run = _runFromPoints('fade', points);

        final insights = RunCalculator.buildInsights(run, previousRuns: [run]);
        final fadeInsights = insights
            .where((i) => i.kind == RunInsightKind.fade)
            .toList();

        expect(fadeInsights, hasLength(1));
        expect(fadeInsights.first.message, contains('20%'));
        expect(fadeInsights.first.message, contains('km 2'));
      });

      test('negative-split case detects faster second half', () {
        final points = _buildSegmentRun(
          segments: [
            (meters: 1000, secondsPerKm: 340, stepMeters: 100),
            (meters: 1000, secondsPerKm: 300, stepMeters: 100),
          ],
        );
        final run = _runFromPoints('neg', points);

        final insights = RunCalculator.buildInsights(run, previousRuns: [run]);
        final pacingInsights = insights
            .where((i) => i.kind == RunInsightKind.pacing)
            .toList();

        expect(
          pacingInsights.any(
            (i) => i.message.toLowerCase().contains('negative split'),
          ),
          isTrue,
        );
      });

      test('consistent case detects CV < 5%', () {
        final points = _buildSegmentRun(
          segments: [
            (meters: 1000, secondsPerKm: 300, stepMeters: 100),
            (meters: 1000, secondsPerKm: 305, stepMeters: 100),
            (meters: 1000, secondsPerKm: 302, stepMeters: 100),
          ],
        );
        final run = _runFromPoints('consistent', points);

        final insights = RunCalculator.buildInsights(run, previousRuns: [run]);
        expect(
          insights.any((i) => i.kind == RunInsightKind.consistency),
          isTrue,
        );
      });

      test('three achievement cases: first run, longest run, fastest km', () {
        final run1 = _runFromPoints(
          'run1',
          _buildSegmentRun(
            segments: [
              (meters: 1000, secondsPerKm: 360, stepMeters: 100),
              (meters: 1000, secondsPerKm: 350, stepMeters: 100),
            ],
          ),
          startedAt: DateTime(2026, 12, 27, 7),
        );

        final firstInsights = RunCalculator.buildInsights(run1);
        expect(
          firstInsights.any(
            (i) =>
                i.kind == RunInsightKind.achievement &&
                i.title.toLowerCase().contains('first recorded run'),
          ),
          isTrue,
        );

        final run2 = _runFromPoints(
          'run2',
          _buildSegmentRun(
            segments: [
              (meters: 1000, secondsPerKm: 340, stepMeters: 100),
              (meters: 1000, secondsPerKm: 310, stepMeters: 100),
              (meters: 1000, secondsPerKm: 320, stepMeters: 100),
            ],
          ),
          startedAt: DateTime(2026, 12, 29, 7),
        );

        final nextInsights = RunCalculator.buildInsights(
          run2,
          previousRuns: [run1],
        );
        expect(
          nextInsights.any(
            (i) =>
                i.kind == RunInsightKind.achievement &&
                i.title.toLowerCase().contains('longest run yet'),
          ),
          isTrue,
        );
        expect(
          nextInsights.any(
            (i) =>
                i.kind == RunInsightKind.achievement &&
                i.title.toLowerCase().contains('fastest kilometre yet'),
          ),
          isTrue,
        );
      });
    });

    group('re-baseline protection', () {
      test('bad first point far away followed by 20 good points keeps only good points', () {
        final t0 = DateTime(2026, 12, 29, 7, 0, 0);
        final raw = <RoutePoint>[
          RoutePoint(
            lat: _latAfterMeters(5000),
            lng: _startLng,
            elapsedSeconds: 0,
            time: t0,
            accuracyMeters: 5.0,
          ),
          for (var i = 0; i < 20; i++)
            RoutePoint(
              lat: _latAfterMeters(i * 10.0),
              lng: _startLng,
              elapsedSeconds: (i + 1) * 3,
              time: t0.add(Duration(seconds: (i + 1) * 3)),
              accuracyMeters: 5.0,
            ),
        ];

        final filtered = RunCalculator.filterPoints(raw);
        final cumulated = RunCalculator.addCumulativeDistance(filtered);

        expect(filtered.length, 20);
        expect(cumulated.last.cumulativeMeters, closeTo(190.0, 1.5));
        expect(
          RunCalculator.totalDistanceMeters(filtered),
          closeTo(190.0, 1.5),
        );
      });

      test('2 km jump in the middle followed by 10 good points adds no jump distance', () {
        final t0 = DateTime(2026, 12, 29, 7, 0, 0);
        final raw = <RoutePoint>[
          for (var i = 0; i < 5; i++)
            RoutePoint(
              lat: _latAfterMeters(i * 30.0),
              lng: _startLng,
              elapsedSeconds: i * 10,
              time: t0.add(Duration(seconds: i * 10)),
              accuracyMeters: 5.0,
            ),
          for (var i = 0; i < 10; i++)
            RoutePoint(
              lat: _latAfterMeters(2120.0 + i * 15.0),
              lng: _startLng,
              elapsedSeconds: 40 + (i + 1) * 5,
              time: t0.add(Duration(seconds: 40 + (i + 1) * 5)),
              accuracyMeters: 5.0,
            ),
        ];

        final filtered = RunCalculator.filterPoints(raw);
        final cumulated = RunCalculator.addCumulativeDistance(filtered);
        final splits = RunCalculator.computeSplits(cumulated);

        // 120 m before jump + 5 * 15 m after re-baseline = 195 m (no 2 km jump).
        expect(filtered.length, 11);
        expect(cumulated.last.cumulativeMeters, closeTo(195.0, 1.5));
        expect(
          RunCalculator.totalDistanceMeters(filtered),
          closeTo(195.0, 1.5),
        );
        expect(splits.length, 1);
        expect(splits.first.isPartial, isTrue);
        expect(splits.first.distanceMeters, closeTo(195.0, 1.5));
      });

      test('poor accuracy points do not count toward filterPoints re-baseline counter', () {
        final t0 = DateTime(2026, 12, 29, 7, 0, 0);
        final raw = <RoutePoint>[
          RoutePoint(
            lat: _latAfterMeters(5000),
            lng: _startLng,
            elapsedSeconds: 0,
            time: t0,
            accuracyMeters: 5.0,
          ),
          // 4 good-accuracy consistent points + 3 poor-accuracy points -> no re-baseline yet.
          for (var i = 0; i < 4; i++) ...[
            RoutePoint(
              lat: _latAfterMeters(i * 10.0),
              lng: _startLng,
              elapsedSeconds: i * 4 + 3,
              time: t0.add(Duration(seconds: i * 4 + 3)),
              accuracyMeters: 5.0,
            ),
            if (i < 3)
              RoutePoint(
                lat: _latAfterMeters(i * 10.0 + 3.0),
                lng: _startLng,
                elapsedSeconds: i * 4 + 4,
                time: t0.add(Duration(seconds: i * 4 + 4)),
                accuracyMeters: 45.0,
              ),
          ],
        ];

        final beforeFifth = RunCalculator.filterPoints(raw);
        expect(beforeFifth.length, 1);

        // Adding a 5th good-accuracy consistent point triggers re-baseline.
        final withFifth = [
          ...raw,
          RoutePoint(
            lat: _latAfterMeters(40.0),
            lng: _startLng,
            elapsedSeconds: 18,
            time: t0.add(const Duration(seconds: 18)),
            accuracyMeters: 5.0,
          ),
        ];

        final afterFifth = RunCalculator.filterPoints(withFifth);
        final cumulated = RunCalculator.addCumulativeDistance(afterFifth);
        expect(afterFifth.length, 5);
        expect(cumulated.last.cumulativeMeters, closeTo(40.0, 0.5));
      });
    });
  });
}
