import 'package:resolve/model/calisthenics_program.dart';

/// What the overload engine recommends for an exercise's next session.
enum OverloadAction {
  start,
  addReps,
  addSet,
  advanceLevel,
  hold,
  deload;

  String get label {
    switch (this) {
      case OverloadAction.start:
        return 'Start here';
      case OverloadAction.addReps:
        return 'Add reps';
      case OverloadAction.addSet:
        return 'Add a set';
      case OverloadAction.advanceLevel:
        return 'Level up';
      case OverloadAction.hold:
        return 'Repeat target';
      case OverloadAction.deload:
        return 'Back off';
    }
  }
}

/// The nominal prescription for one exercise in one program week.
class CalisthenicsPrescription {
  final int levelIndex;
  final String levelName;
  final int sets;
  final int minReps;
  final int maxReps;
  final int holdSeconds;

  const CalisthenicsPrescription({
    required this.levelIndex,
    required this.levelName,
    required this.sets,
    required this.minReps,
    required this.maxReps,
    required this.holdSeconds,
  });

  bool get isHold => holdSeconds > 0;

  String get targetLabel =>
      isHold ? '$sets sets x ${holdSeconds}s hold' : '$sets sets x $minReps–$maxReps reps';
}

/// Engine output: history-based next-session target for one exercise.
class OverloadSuggestion {
  final String exerciseId;
  final String exerciseName;
  final OverloadAction action;
  final int currentLevelIndex;
  final String currentLevelName;
  final int targetLevelIndex;
  final String targetLevelName;
  final int targetSets;
  final int targetMinReps;
  final int targetMaxReps;
  final int targetHoldSeconds;
  final String reason;

  const OverloadSuggestion({
    required this.exerciseId,
    required this.exerciseName,
    required this.action,
    required this.currentLevelIndex,
    required this.currentLevelName,
    required this.targetLevelIndex,
    required this.targetLevelName,
    required this.targetSets,
    required this.targetMinReps,
    required this.targetMaxReps,
    required this.targetHoldSeconds,
    required this.reason,
  });

  bool get isHold => targetHoldSeconds > 0;

  String get targetLabel {
    if (isHold) return '$targetSets sets x ${targetHoldSeconds}s hold';
    return '$targetSets sets x $targetMinReps–$targetMaxReps reps';
  }
}

/// Pure progressive-overload logic for calisthenics.
///
/// Two layers:
/// 1. [schedulePrescription] — the nominal week-by-week ramp written into
///    each program (+[CalisthenicsProgram.repsPerWeek] reps per week,
///    spilling into the next ladder level once a level tops out).
/// 2. [suggestForExercise] — the adaptive layer that reads the user's real
///    logged sets (reps reached + RPE) and decides the next target:
///    topped out with easy effort -> level up (or +1 set at the top level);
///    easy effort mid-range -> +2 reps; grinding/failed sets -> hold or
///    deload instead of forcing progression.
class ProgressiveOverloadEngine {
  ProgressiveOverloadEngine._();

  static const int repsIncrement = 2;
  static const int holdIncrementSeconds = 5;
  static const int maxSets = 6;

  /// Nominal prescription for [weekNumber] (1-based) of a program.
  static CalisthenicsPrescription schedulePrescription(
    CalisthenicsExercise exercise,
    int weekNumber, {
    int repsPerWeek = 2,
  }) {
    var levelIndex = exercise.clampedStartIndex;
    final level = exercise.levelAt(levelIndex);
    if (level.isHold) {
      var hold = level.holdSeconds +
          (weekNumber - 1) * repsPerWeek * 2; // holds ramp ~2x slower in s
      var idx = levelIndex;
      while (true) {
        final current = exercise.levelAt(idx);
        if (hold <= current.holdSeconds || idx >= exercise.levelCount - 1) {
          return CalisthenicsPrescription(
            levelIndex: idx,
            levelName: current.name,
            sets: current.sets,
            minReps: current.minReps,
            maxReps: current.maxReps,
            holdSeconds: hold < current.holdSeconds ? current.holdSeconds : hold,
          );
        }
        idx++;
        hold = exercise.levelAt(idx).holdSeconds +
            (hold - current.holdSeconds);
      }
    }

    var reps = level.minReps + (weekNumber - 1) * repsPerWeek;
    var idx = levelIndex;
    while (true) {
      final current = exercise.levelAt(idx);
      if (reps <= current.maxReps || idx >= exercise.levelCount - 1) {
        final capped = reps > current.maxReps ? current.maxReps : reps;
        return CalisthenicsPrescription(
          levelIndex: idx,
          levelName: current.name,
          sets: current.sets,
          minReps: capped,
          maxReps: current.maxReps,
          holdSeconds: 0,
        );
      }
      final overflow = reps - current.maxReps;
      idx++;
      reps = exercise.levelAt(idx).minReps + overflow;
    }
  }

  /// History-based suggestion for the next session of [exercise].
  /// Uses the sets from the most recent logged session containing it.
  static OverloadSuggestion suggestForExercise({
    required CalisthenicsExercise exercise,
    required List<CalisthenicsSessionLog> history,
  }) {
    final levelIndex = exercise.clampedStartIndex;
    final level = exercise.levelAt(levelIndex);

    OverloadSuggestion build({
      required OverloadAction action,
      required int targetLevelIndex,
      required int targetSets,
      required int targetMinReps,
      required int targetMaxReps,
      required int targetHoldSeconds,
      required String reason,
      required int currentIndex,
    }) {
      final target = exercise.levelAt(targetLevelIndex);
      return OverloadSuggestion(
        exerciseId: exercise.id,
        exerciseName: exercise.name,
        action: action,
        currentLevelIndex: currentIndex,
        currentLevelName: exercise.levelAt(currentIndex).name,
        targetLevelIndex: targetLevelIndex,
        targetLevelName: target.name,
        targetSets: targetSets,
        targetMinReps: targetMinReps,
        targetMaxReps: targetMaxReps,
        targetHoldSeconds: targetHoldSeconds,
        reason: reason,
      );
    }

    final lastSets = _latestSetsFor(exercise.id, history);
    if (lastSets.isEmpty) {
      return build(
        action: OverloadAction.start,
        targetLevelIndex: levelIndex,
        targetSets: level.sets,
        targetMinReps: level.minReps,
        targetMaxReps: level.maxReps,
        targetHoldSeconds: level.holdSeconds,
        reason: 'No sessions logged yet — start at ${level.name}.',
        currentIndex: levelIndex,
      );
    }

    final loggedLevelIndex = lastSets.first.levelIndex.clamp(
      0,
      exercise.levelCount == 0 ? 0 : exercise.levelCount - 1,
    );
    final loggedLevel = exercise.levelAt(loggedLevelIndex);
    final avgRpe =
        lastSets.fold<double>(0, (sum, s) => sum + s.rpe) / lastSets.length;

    if (loggedLevel.isHold) {
      final avgHold = lastSets.fold<double>(
            0,
            (sum, s) => sum + s.holdSeconds,
          ) /
          lastSets.length;
      final weakestHold = lastSets
          .map((s) => s.holdSeconds)
          .reduce((a, b) => a < b ? a : b);
      if (avgRpe >= 9.5 || avgHold < loggedLevel.holdSeconds * 0.8) {
        return build(
          action: OverloadAction.deload,
          targetLevelIndex: loggedLevelIndex,
          targetSets: loggedLevel.sets,
          targetMinReps: loggedLevel.minReps,
          targetMaxReps: loggedLevel.maxReps,
          targetHoldSeconds: loggedLevel.holdSeconds,
          reason:
              'Last hold was a grind (avg RPE ${avgRpe.toStringAsFixed(1)}). '
              'Repeat ${loggedLevel.holdSeconds}s with clean form before adding time.',
          currentIndex: loggedLevelIndex,
        );
      }
      if (weakestHold >= loggedLevel.holdSeconds && avgRpe <= 8.5) {
        if (loggedLevelIndex < exercise.levelCount - 1) {
          final next = exercise.levelAt(loggedLevelIndex + 1);
          return build(
            action: OverloadAction.advanceLevel,
            targetLevelIndex: loggedLevelIndex + 1,
            targetSets: next.sets,
            targetMinReps: next.minReps,
            targetMaxReps: next.maxReps,
            targetHoldSeconds: next.holdSeconds,
            reason:
                'You held every set with effort to spare — move to ${next.name}.',
            currentIndex: loggedLevelIndex,
          );
        }
        if (loggedLevel.sets < maxSets) {
          return build(
            action: OverloadAction.addSet,
            targetLevelIndex: loggedLevelIndex,
            targetSets: loggedLevel.sets + 1,
            targetMinReps: loggedLevel.minReps,
            targetMaxReps: loggedLevel.maxReps,
            targetHoldSeconds: loggedLevel.holdSeconds,
            reason: 'Top level reached — add one set instead of more time.',
            currentIndex: loggedLevelIndex,
          );
        }
      }
      if (avgRpe <= 8.0) {
        final nextHold = (avgHold.round() + holdIncrementSeconds);
        return build(
          action: OverloadAction.addReps,
          targetLevelIndex: loggedLevelIndex,
          targetSets: loggedLevel.sets,
          targetMinReps: loggedLevel.minReps,
          targetMaxReps: loggedLevel.maxReps,
          targetHoldSeconds: nextHold,
          reason: 'Holds felt controlled — add ${holdIncrementSeconds}s per set.',
          currentIndex: loggedLevelIndex,
        );
      }
      return build(
        action: OverloadAction.hold,
        targetLevelIndex: loggedLevelIndex,
        targetSets: loggedLevel.sets,
        targetMinReps: loggedLevel.minReps,
        targetMaxReps: loggedLevel.maxReps,
        targetHoldSeconds: loggedLevel.holdSeconds,
        reason: 'Effort is in the productive zone — repeat the same holds.',
        currentIndex: loggedLevelIndex,
      );
    }

    final avgReps =
        lastSets.fold<double>(0, (sum, s) => sum + s.reps) / lastSets.length;
    final weakestReps =
        lastSets.map((s) => s.reps).reduce((a, b) => a < b ? a : b);

    if (avgRpe >= 9.5 || avgReps < loggedLevel.minReps * 0.8) {
      final targetIndex = avgReps < loggedLevel.minReps * 0.8 &&
              loggedLevelIndex > 0 &&
              avgRpe >= 9.5
          ? loggedLevelIndex - 1
          : loggedLevelIndex;
      final target = exercise.levelAt(targetIndex);
      return build(
        action: OverloadAction.deload,
        targetLevelIndex: targetIndex,
        targetSets: target.sets,
        targetMinReps: target.minReps,
        targetMaxReps: target.maxReps,
        targetHoldSeconds: target.holdSeconds,
        reason: targetIndex < loggedLevelIndex
            ? 'Sets fell well short at high effort — step back to ${target.name} and rebuild.'
            : 'Last session was a grind (avg RPE ${avgRpe.toStringAsFixed(1)}). '
                'Repeat ${target.minReps}–${target.maxReps} reps before progressing.',
        currentIndex: loggedLevelIndex,
      );
    }

    if (weakestReps >= loggedLevel.maxReps && avgRpe <= 8.5) {
      if (loggedLevelIndex < exercise.levelCount - 1) {
        final next = exercise.levelAt(loggedLevelIndex + 1);
        return build(
          action: OverloadAction.advanceLevel,
          targetLevelIndex: loggedLevelIndex + 1,
          targetSets: next.sets,
          targetMinReps: next.minReps,
          targetMaxReps: next.maxReps,
          targetHoldSeconds: next.holdSeconds,
          reason:
              'Every set hit the top of the range easily — move to ${next.name}.',
          currentIndex: loggedLevelIndex,
        );
      }
      if (loggedLevel.sets < maxSets) {
        return build(
          action: OverloadAction.addSet,
          targetLevelIndex: loggedLevelIndex,
          targetSets: loggedLevel.sets + 1,
          targetMinReps: loggedLevel.minReps,
          targetMaxReps: loggedLevel.maxReps,
          targetHoldSeconds: 0,
          reason:
              'Top level and top reps reached — add one set at the same reps.',
          currentIndex: loggedLevelIndex,
        );
      }
      return build(
        action: OverloadAction.hold,
        targetLevelIndex: loggedLevelIndex,
        targetSets: loggedLevel.sets,
        targetMinReps: loggedLevel.maxReps,
        targetMaxReps: loggedLevel.maxReps,
        targetHoldSeconds: 0,
        reason: 'Peak prescription reached — maintain and polish form.',
        currentIndex: loggedLevelIndex,
      );
    }

    if (avgRpe <= 8.0) {
      final nextReps = (avgReps.round() + repsIncrement)
          .clamp(loggedLevel.minReps, loggedLevel.maxReps);
      return build(
        action: OverloadAction.addReps,
        targetLevelIndex: loggedLevelIndex,
        targetSets: loggedLevel.sets,
        targetMinReps: nextReps,
        targetMaxReps: loggedLevel.maxReps,
        targetHoldSeconds: 0,
        reason: 'Sets rated easy (avg RPE ${avgRpe.toStringAsFixed(1)}) — add $repsIncrement reps.',
        currentIndex: loggedLevelIndex,
      );
    }

    return build(
      action: OverloadAction.hold,
      targetLevelIndex: loggedLevelIndex,
      targetSets: loggedLevel.sets,
      targetMinReps: loggedLevel.minReps,
      targetMaxReps: loggedLevel.maxReps,
      targetHoldSeconds: 0,
      reason: 'Effort is in the productive zone — repeat the same target.',
      currentIndex: loggedLevelIndex,
    );
  }

  /// Suggestions for every distinct exercise in [program].
  static List<OverloadSuggestion> suggestForProgram(
    CalisthenicsProgram program,
    List<CalisthenicsSessionLog> history,
  ) {
    return program.allExercises
        .map((e) => suggestForExercise(exercise: e, history: history))
        .toList();
  }

  static List<CalisthenicsSetLog> _latestSetsFor(
    String exerciseId,
    List<CalisthenicsSessionLog> history,
  ) {
    final sorted = [...history]
      ..sort((a, b) => b.completedAt.compareTo(a.completedAt));
    for (final log in sorted) {
      final sets = log.sets.where((s) => s.exerciseId == exerciseId).toList();
      if (sets.isNotEmpty) return sets;
    }
    return const [];
  }
}
