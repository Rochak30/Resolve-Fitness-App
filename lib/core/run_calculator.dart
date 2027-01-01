import 'dart:math' as math;

import 'package:resolve/model/completed_run.dart';

class RunCalculator {
  RunCalculator._();

  static const double _earthRadiusMeters = 6371000.0;
  static const double maxAccuracyMeters = 25.0;
  static const double maxSpeedMetersPerSec = 12.0;
  static const double _splitDistanceMeters = 1000.0;

  static double distanceMeters(
    double lat1,
    double lng1,
    double lat2,
    double lng2,
  ) {
    final dLat = _toRadians(lat2 - lat1);
    final dLng = _toRadians(lng2 - lng1);
    final rLat1 = _toRadians(lat1);
    final rLat2 = _toRadians(lat2);

    final a =
        math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(rLat1) *
            math.cos(rLat2) *
            math.sin(dLng / 2) *
            math.sin(dLng / 2);
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return _earthRadiusMeters * c;
  }

  static double totalDistanceMeters(List<RoutePoint> points) {
    if (points.length < 2) return 0.0;
    double total = 0.0;
    for (int i = 1; i < points.length; i++) {
      final d = distanceMeters(
        points[i - 1].lat,
        points[i - 1].lng,
        points[i].lat,
        points[i].lng,
      );
      if (_isJumpSegment(points[i - 1], points[i], d)) continue;
      total += d;
    }
    return total;
  }

  static List<RoutePoint> filterPoints(List<RoutePoint> points) {
    final accurate = points.where((p) {
      final acc = p.accuracyMeters;
      return acc == null || acc <= maxAccuracyMeters;
    }).toList();

    if (accurate.isEmpty) return [];

    final List<RoutePoint> kept = [accurate.first];
    double acceptedDistance = 0.0;
    final List<RoutePoint> speedRejectBuffer = [];

    for (int i = 1; i < accurate.length; i++) {
      final prev = kept.last;
      final candidate = accurate[i];
      final dist = distanceMeters(
        prev.lat,
        prev.lng,
        candidate.lat,
        candidate.lng,
      );
      final dt = _effectiveDtSeconds(prev, candidate);

      if (dt <= 0) {
        if (dist > 0.5) continue;
        speedRejectBuffer.clear();
        kept.add(candidate);
        continue;
      }

      final speed = dist / dt;
      if (speed <= maxSpeedMetersPerSec) {
        speedRejectBuffer.clear();
        acceptedDistance += dist;
        kept.add(candidate);
        continue;
      }

      speedRejectBuffer.add(candidate);
      if (speedRejectBuffer.length >= 5) {
        final tail = speedRejectBuffer.sublist(speedRejectBuffer.length - 5);
        if (_arePointsSpeedConsistent(tail)) {
          if (acceptedDistance < 100.0) {
            kept
              ..clear()
              ..add(tail.first);
            acceptedDistance = 0.0;
            for (final p in tail.skip(1)) {
              acceptedDistance += distanceMeters(
                kept.last.lat,
                kept.last.lng,
                p.lat,
                p.lng,
              );
              kept.add(p);
            }
          } else {
            kept.add(tail.last);
          }
          speedRejectBuffer.clear();
        }
      }
    }

    return kept;
  }

  static List<RoutePoint> addCumulativeDistance(List<RoutePoint> points) {
    if (points.isEmpty) return [];

    final List<RoutePoint> result = [
      points.first.copyWith(cumulativeMeters: 0.0),
    ];
    double cumulative = 0.0;
    for (int i = 1; i < points.length; i++) {
      final d = distanceMeters(
        points[i - 1].lat,
        points[i - 1].lng,
        points[i].lat,
        points[i].lng,
      );
      if (!_isJumpSegment(points[i - 1], points[i], d)) {
        cumulative += d;
      }
      result.add(points[i].copyWith(cumulativeMeters: cumulative));
    }
    return result;
  }

  static double _effectiveDtSeconds(RoutePoint a, RoutePoint b) {
    final movingDt = b.elapsedSeconds - a.elapsedSeconds;
    if (movingDt > 0) return movingDt.toDouble();
    return b.time.difference(a.time).inMilliseconds / 1000.0;
  }

  static bool _isJumpSegment(RoutePoint prev, RoutePoint curr, double dist) {
    final dt = _effectiveDtSeconds(prev, curr);
    return dt > 0 && (dist / dt) > maxSpeedMetersPerSec;
  }

  static bool _arePointsSpeedConsistent(List<RoutePoint> group) {
    for (int i = 1; i < group.length; i++) {
      final prev = group[i - 1];
      final curr = group[i];
      final dist = distanceMeters(prev.lat, prev.lng, curr.lat, curr.lng);
      final dt = _effectiveDtSeconds(prev, curr);
      if (dt <= 0 && dist > 0.5) return false;
      if (dt > 0 && (dist / dt) > maxSpeedMetersPerSec) return false;
    }
    return true;
  }

  static List<RunSplit> computeSplits(List<RoutePoint> points) {
    if (points.length < 2) return [];

    final pts = addCumulativeDistance(points);
    final totalDist = pts.last.cumulativeMeters;
    if (totalDist < 1.0) return [];

    final List<RunSplit> splits = [];
    int kmIndex = 1;
    double splitStartMeters = 0.0;
    double splitStartElapsed = pts.first.elapsedSeconds.toDouble();
    double nextTargetMeters = _splitDistanceMeters;

    for (int i = 1; i < pts.length; i++) {
      final prev = pts[i - 1];
      final curr = pts[i];
      final segStartDist = prev.cumulativeMeters;
      final segEndDist = curr.cumulativeMeters;
      final segDist = segEndDist - segStartDist;
      if (segDist <= 0) continue;

      final segStartElapsed = prev.elapsedSeconds.toDouble();
      final segEndElapsed = curr.elapsedSeconds.toDouble();

      while (segEndDist >= nextTargetMeters - 1e-3) {
        final fraction = ((nextTargetMeters - segStartDist) / segDist).clamp(
          0.0,
          1.0,
        );
        final crossingElapsed =
            segStartElapsed + fraction * (segEndElapsed - segStartElapsed);
        final crossingLat = prev.lat + fraction * (curr.lat - prev.lat);
        final crossingLng = prev.lng + fraction * (curr.lng - prev.lng);

        final splitDist = nextTargetMeters - splitStartMeters;
        final exactDuration = (crossingElapsed - splitStartElapsed).clamp(
          0.0,
          double.infinity,
        );
        final pace = splitDist > 0 ? exactDuration * 1000.0 / splitDist : 0.0;

        splits.add(
          RunSplit(
            km: kmIndex,
            distanceMeters: splitDist,
            durationSeconds: exactDuration.round(),
            paceSecPerKm: pace,
            isPartial: false,
            startMeters: splitStartMeters,
            endMeters: nextTargetMeters,
            endLat: crossingLat,
            endLng: crossingLng,
          ),
        );

        kmIndex++;
        splitStartMeters = nextTargetMeters;
        splitStartElapsed = crossingElapsed;
        nextTargetMeters += _splitDistanceMeters;
      }
    }

    final remainingMeters = totalDist - splitStartMeters;
    if (remainingMeters >= 1.0) {
      final last = pts.last;
      final remainingDuration = (last.elapsedSeconds - splitStartElapsed).clamp(
        0.0,
        double.infinity,
      );
      final pace = remainingDuration * 1000.0 / remainingMeters;
      splits.add(
        RunSplit(
          km: kmIndex,
          distanceMeters: remainingMeters,
          durationSeconds: remainingDuration.round(),
          paceSecPerKm: pace,
          isPartial: true,
          startMeters: splitStartMeters,
          endMeters: totalDist,
          endLat: last.lat,
          endLng: last.lng,
        ),
      );
    }

    return splits;
  }

  static List<RoutePoint> simplifyRoute(
    List<RoutePoint> points, {
    int maxPoints = 1500,
  }) {
    if (points.length <= maxPoints) return List<RoutePoint>.from(points);
    if (maxPoints <= 0) return [];
    if (maxPoints == 1) return [points.first];
    if (maxPoints == 2) return [points.first, points.last];

    final List<RoutePoint> simplified = [points.first];
    final double step = (points.length - 1) / (maxPoints - 1);
    int lastIndex = 0;

    for (int i = 1; i < maxPoints - 1; i++) {
      final int idx = (i * step).round().clamp(1, points.length - 2);
      if (idx > lastIndex) {
        simplified.add(points[idx]);
        lastIndex = idx;
      }
    }
    simplified.add(points.last);
    return simplified;
  }

  /// Total uphill gain in metres from point altitudes.
  ///
  /// A 1 m deadband around the last counted altitude suppresses GPS
  /// altitude jitter on flat ground. Points without altitude are skipped.
  static double elevationGainMeters(List<RoutePoint> points) {
    double? baseline;
    double gain = 0.0;
    for (final point in points) {
      final altitude = point.altitudeMeters;
      if (altitude == null) continue;
      if (baseline == null) {
        baseline = altitude;
        continue;
      }
      final delta = altitude - baseline;
      if (delta >= 1.0) {
        gain += delta;
        baseline = altitude;
      } else if (delta <= -1.0) {
        baseline = altitude;
      }
    }
    return gain;
  }

  /// Rough running energy estimate: ~1 kcal per kg per km travelled.
  static double estimateCaloriesKcal(
    double distanceMeters, {
    double weightKg = 70.0,
  }) {
    if (!distanceMeters.isFinite || distanceMeters <= 0) return 0.0;
    if (!weightKg.isFinite || weightKg <= 0) return 0.0;
    return (distanceMeters / 1000.0) * weightKg;
  }

  static String formatPace(double secPerKm) {
    if (!secPerKm.isFinite || secPerKm <= 0) return '--:--';
    final totalSeconds = secPerKm.round();
    final minutes = totalSeconds ~/ 60;
    final seconds = totalSeconds % 60;
    return '$minutes:${seconds.toString().padLeft(2, '0')}';
  }

  static List<RunInsight> buildInsights(
    CompletedRun run, {
    List<CompletedRun> previousRuns = const [],
  }) {
    final List<RunInsight> insights = [];
    final fullSplits = run.splits.where((s) => !s.isPartial).toList();

    if (fullSplits.length >= 2) {
      final firstPace = fullSplits.first.paceSecPerKm;
      final lastPace = fullSplits.last.paceSecPerKm;
      if (firstPace > 0) {
        final slowdown = (lastPace - firstPace) / firstPace;
        if (slowdown >= 0.08) {
          final pct = (slowdown * 100).round();
          insights.add(
            RunInsight(
              kind: RunInsightKind.fade,
              title: 'Late-run fade',
              message:
                  'Your pace slowed by $pct% in km ${fullSplits.last.km} compared to km ${fullSplits.first.km}. Starting a little easier can help you finish stronger.',
            ),
          );
        }
      }

      final mid = fullSplits.length ~/ 2;
      final firstHalf = fullSplits.sublist(0, mid);
      final secondHalf = fullSplits.sublist(mid);
      final firstAvg =
          firstHalf.fold<double>(0.0, (total, s) => total + s.paceSecPerKm) /
          firstHalf.length;
      final secondAvg =
          secondHalf.fold<double>(0.0, (total, s) => total + s.paceSecPerKm) /
          secondHalf.length;

      if (secondAvg < firstAvg - 1e-6) {
        insights.add(
          RunInsight(
            kind: RunInsightKind.pacing,
            title: 'Negative split',
            message:
                'Nice negative split! Your second half averaged ${formatPace(secondAvg)}/km compared to ${formatPace(firstAvg)}/km in the first half.',
          ),
        );
      }

      final mean =
          fullSplits.fold<double>(0.0, (total, s) => total + s.paceSecPerKm) /
          fullSplits.length;
      if (mean > 0) {
        final variance =
            fullSplits.fold<double>(
              0.0,
              (total, s) => total + math.pow(s.paceSecPerKm - mean, 2),
            ) /
            fullSplits.length;
        final cv = math.sqrt(variance) / mean;
        if (cv < 0.05) {
          insights.add(
            RunInsight(
              kind: RunInsightKind.consistency,
              title: 'Steady pacing',
              message:
                  'Consistent pacing across the run — your full splits varied by only ${(cv * 100).toStringAsFixed(1)}%.',
            ),
          );
        }
      }

      final slowest = run.slowestSplit;
      final fastest = run.fastestSplit;
      if (slowest != null &&
          fastest != null &&
          slowest.km != fullSplits.last.km &&
          slowest.paceSecPerKm > fastest.paceSecPerKm + 1e-6) {
        insights.add(
          RunInsight(
            kind: RunInsightKind.pacing,
            title: 'Slowest kilometre: km ${slowest.km}',
            message:
                'Kilometre ${slowest.km} was your slowest full split at ${formatPace(slowest.paceSecPerKm)}/km.',
          ),
        );
      }
    }

    if (previousRuns.isEmpty) {
      insights.add(
        const RunInsight(
          kind: RunInsightKind.achievement,
          title: 'First recorded run',
          message: 'You completed your first recorded run! Every kilometre builds momentum.',
        ),
      );
    } else {
      final maxPreviousDistance = previousRuns.fold<double>(
        0.0,
        (best, prev) => prev.distanceMeters > best ? prev.distanceMeters : best,
      );
      if (run.distanceMeters > maxPreviousDistance) {
        final kmText = (run.distanceMeters / 1000.0).toStringAsFixed(2);
        insights.add(
          RunInsight(
            kind: RunInsightKind.achievement,
            title: 'Longest run yet',
            message:
                'New distance milestone! $kmText km is your longest recorded run so far.',
          ),
        );
      }

      final prevFullSplits = previousRuns
          .expand((prev) => prev.splits.where((s) => !s.isPartial))
          .toList();
      if (fullSplits.isNotEmpty && prevFullSplits.isNotEmpty) {
        double fastestCurrent = fullSplits.first.paceSecPerKm;
        for (final split in fullSplits.skip(1)) {
          if (split.paceSecPerKm < fastestCurrent) {
            fastestCurrent = split.paceSecPerKm;
          }
        }

        double fastestPrevious = prevFullSplits.first.paceSecPerKm;
        for (final split in prevFullSplits.skip(1)) {
          if (split.paceSecPerKm < fastestPrevious) {
            fastestPrevious = split.paceSecPerKm;
          }
        }

        if (fastestCurrent < fastestPrevious - 1e-6) {
          insights.add(
            RunInsight(
              kind: RunInsightKind.achievement,
              title: 'Fastest kilometre yet',
              message:
                  'You hit a new personal best split of ${formatPace(fastestCurrent)}/km!',
            ),
          );
        }
      }
    }

    return insights;
  }

  static double _toRadians(double degrees) => degrees * math.pi / 180.0;
}
