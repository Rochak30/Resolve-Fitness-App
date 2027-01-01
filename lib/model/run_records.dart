// Owner: Rochak
// US-7.3 Run history.

import 'package:resolve/model/completed_run.dart';

// One personal record: the best value and the run it came from.
class RunRecord {
  final double value;
  final CompletedRun run;

  const RunRecord({required this.value, required this.run});
}

// The user's best efforts, worked out from every saved run.
// A record is null until a run is long enough to set it.
class RunRecords {
  final RunRecord? longestDistance;
  final RunRecord? longestTime;
  final RunRecord? fastestKm;
  final RunRecord? fastest5Km;

  const RunRecords({
    this.longestDistance,
    this.longestTime,
    this.fastestKm,
    this.fastest5Km,
  });

  factory RunRecords.fromRuns(List<CompletedRun> runs) {
    RunRecord? longestDistance;
    RunRecord? longestTime;
    RunRecord? fastestKm;
    RunRecord? fastest5Km;

    // Oldest first, so the first run to reach a record keeps it on a tie.
    final List<CompletedRun> oldestFirst = List.of(runs)
      ..sort((a, b) => a.startedAt.compareTo(b.startedAt));

    for (final CompletedRun run in oldestFirst) {
      longestDistance = _higher(longestDistance, run.distanceMeters, run);
      longestTime = _higher(longestTime, run.durationSeconds.toDouble(), run);
      fastestKm = _lower(fastestKm, fastestSeconds(run, 1), run);
      fastest5Km = _lower(fastest5Km, fastestSeconds(run, 5), run);
    }

    return RunRecords(
      longestDistance: longestDistance,
      longestTime: longestTime,
      fastestKm: fastestKm,
      fastest5Km: fastest5Km,
    );
  }

  // ---------- Which records a run holds ----------
  List<String> heldBy(CompletedRun run) {
    return [
      if (longestDistance?.run.id == run.id) 'Longest run',
      if (longestTime?.run.id == run.id) 'Longest time',
      if (fastestKm?.run.id == run.id) 'Fastest 1 km',
      if (fastest5Km?.run.id == run.id) 'Fastest 5 km',
    ];
  }

  // ---------- Fastest full kilometres in a row ----------
  static double? fastestSeconds(CompletedRun run, int kilometres) {
    final List<RunSplit> full = run.splits
        .where((split) => !split.isPartial && split.paceSecPerKm > 0)
        .toList();

    double? best;
    for (int start = 0; start + kilometres <= full.length; start++) {
      double seconds = 0;
      for (int i = start; i < start + kilometres; i++) {
        seconds += full[i].paceSecPerKm;
      }
      if (best == null || seconds < best) best = seconds;
    }
    return best;
  }

  // ---------- Keep the better of two ----------
  static RunRecord? _higher(RunRecord? best, double value, CompletedRun run) {
    if (value <= 0) return best;
    if (best != null && value <= best.value) return best;
    return RunRecord(value: value, run: run);
  }

  static RunRecord? _lower(RunRecord? best, double? value, CompletedRun run) {
    if (value == null) return best;
    if (best != null && value >= best.value) return best;
    return RunRecord(value: value, run: run);
  }
}
