import 'package:resolve/model/user_profile.dart';
import 'package:resolve/model/workout_exercise.dart';
import 'package:resolve/model/workout_session.dart';

/// Body focus of a calisthenics program.
enum CalisthenicsFocus {
  push,
  pull,
  legs,
  core,
  fullBody;

  String get label {
    switch (this) {
      case CalisthenicsFocus.push:
        return 'Push';
      case CalisthenicsFocus.pull:
        return 'Pull';
      case CalisthenicsFocus.legs:
        return 'Legs';
      case CalisthenicsFocus.core:
        return 'Core';
      case CalisthenicsFocus.fullBody:
        return 'Full Body';
    }
  }

  String get badgeLabel => label.toUpperCase();

  static CalisthenicsFocus fromString(String? value) {
    if (value == null) return CalisthenicsFocus.fullBody;
    final normalized = value.trim().toLowerCase().replaceAll(' ', '');
    return CalisthenicsFocus.values.firstWhere(
      (e) =>
          e.name.toLowerCase() == normalized ||
          e.label.toLowerCase().replaceAll(' ', '') == normalized,
      orElse: () => CalisthenicsFocus.fullBody,
    );
  }
}

/// Main adaptation a calisthenics program is built for.
enum CalisthenicsGoal {
  strength,
  muscleGain,
  endurance,
  skill;

  String get label {
    switch (this) {
      case CalisthenicsGoal.strength:
        return 'Strength';
      case CalisthenicsGoal.muscleGain:
        return 'Muscle gain';
      case CalisthenicsGoal.endurance:
        return 'Endurance';
      case CalisthenicsGoal.skill:
        return 'Skill';
    }
  }

  static CalisthenicsGoal fromString(String? value) {
    if (value == null) return CalisthenicsGoal.strength;
    final normalized = value.trim().toLowerCase().replaceAll(' ', '');
    return CalisthenicsGoal.values.firstWhere(
      (e) =>
          e.name.toLowerCase() == normalized ||
          e.label.toLowerCase().replaceAll(' ', '') == normalized ||
          (normalized == 'hypertrophy' && e == CalisthenicsGoal.muscleGain),
      orElse: () => CalisthenicsGoal.strength,
    );
  }
}

/// One rung of an exercise's progression ladder (e.g. Wall Push-Up ->
/// Incline Push-Up -> Push-Up). [holdSeconds] is used for isometric holds
/// instead of reps when it is greater than zero.
class CalisthenicsLevel {
  final String name;
  final int sets;
  final int minReps;
  final int maxReps;
  final int holdSeconds;

  const CalisthenicsLevel({
    required this.name,
    required this.sets,
    required this.minReps,
    required this.maxReps,
    this.holdSeconds = 0,
  });

  bool get isHold => holdSeconds > 0;

  String get targetLabel =>
      isHold ? '$sets sets x ${holdSeconds}s hold' : '$sets sets x $minReps–$maxReps reps';

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'sets': sets,
      'minReps': minReps,
      'maxReps': maxReps,
      'holdSeconds': holdSeconds,
    };
  }

  factory CalisthenicsLevel.fromMap(Map<String, dynamic> map) {
    final rawName = (map['name'] as String?)?.trim() ?? '';
    final sets = _parseInt(map['sets'], defaultValue: 3);
    final holdSeconds = _parseInt(map['holdSeconds'], defaultValue: 0);
    final minReps = _parseInt(map['minReps'], defaultValue: holdSeconds > 0 ? 0 : 8);
    final maxReps = _parseInt(map['maxReps'], defaultValue: minReps + 4);
    return CalisthenicsLevel(
      name: rawName.isEmpty ? 'Level 1' : rawName,
      sets: sets < 1 ? 1 : sets,
      minReps: minReps < 0 ? 0 : minReps,
      maxReps: maxReps < minReps ? minReps : maxReps,
      holdSeconds: holdSeconds < 0 ? 0 : holdSeconds,
    );
  }

  CalisthenicsLevel copyWith({
    String? name,
    int? sets,
    int? minReps,
    int? maxReps,
    int? holdSeconds,
  }) {
    return CalisthenicsLevel(
      name: name ?? this.name,
      sets: sets ?? this.sets,
      minReps: minReps ?? this.minReps,
      maxReps: maxReps ?? this.maxReps,
      holdSeconds: holdSeconds ?? this.holdSeconds,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CalisthenicsLevel &&
        other.name == name &&
        other.sets == sets &&
        other.minReps == minReps &&
        other.maxReps == maxReps &&
        other.holdSeconds == holdSeconds;
  }

  @override
  int get hashCode => Object.hash(name, sets, minReps, maxReps, holdSeconds);
}

/// A bodyweight exercise with a progression ladder. The user starts at
/// [startLevelIndex] and the progressive-overload engine moves them up the
/// ladder (or adds reps/sets) based on logged performance.
class CalisthenicsExercise {
  final String id;
  final String name;
  final String category;
  final String muscle;
  final String cue;
  final String tempo;
  final int restSeconds;
  final bool isHold;
  final List<CalisthenicsLevel> levels;
  final int startLevelIndex;

  const CalisthenicsExercise({
    required this.id,
    required this.name,
    required this.category,
    required this.muscle,
    required this.cue,
    required this.tempo,
    required this.restSeconds,
    required this.isHold,
    required this.levels,
    this.startLevelIndex = 0,
  });

  int get levelCount => levels.length;

  CalisthenicsLevel levelAt(int index) {
    if (levels.isEmpty) {
      return const CalisthenicsLevel(name: 'Level 1', sets: 3, minReps: 8, maxReps: 12);
    }
    final clamped = index.clamp(0, levels.length - 1);
    return levels[clamped];
  }

  CalisthenicsLevel get startLevel => levelAt(startLevelIndex);

  int get clampedStartIndex =>
      levels.isEmpty ? 0 : startLevelIndex.clamp(0, levels.length - 1);

  /// Converts to the shared [WorkoutExercise] shape used by the active
  /// session screen, at the given ladder level.
  WorkoutExercise toWorkoutExercise(int levelIndex, {int? targetReps}) {
    final level = levelAt(levelIndex);
    final reps = targetReps ?? (level.isHold ? level.holdSeconds : level.minReps);
    return WorkoutExercise(
      id: id,
      name: name,
      category: category,
      muscle: muscle,
      equipment: 'Bodyweight',
      cue: cue,
      tempo: tempo,
      imagePath: '',
      sets: level.sets,
      targetKg: 0,
      targetReps: reps,
      benchmarkKg: 0,
      benchmarkReps: level.isHold ? level.holdSeconds : level.maxReps,
      restSeconds: restSeconds,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'category': category,
      'muscle': muscle,
      'cue': cue,
      'tempo': tempo,
      'restSeconds': restSeconds,
      'isHold': isHold,
      'startLevelIndex': startLevelIndex,
      'levels': levels.map((e) => e.toMap()).toList(),
    };
  }

  factory CalisthenicsExercise.fromMap(Map<String, dynamic> map) {
    final rawId = (map['id'] as String?)?.trim() ?? '';
    if (rawId.isEmpty) {
      throw const FormatException('CalisthenicsExercise id cannot be empty.');
    }
    final rawLevels = (map['levels'] as List<dynamic>?) ?? const [];
    final levels = rawLevels
        .whereType<Map>()
        .map((e) => CalisthenicsLevel.fromMap(Map<String, dynamic>.from(e)))
        .toList();
    final isHold = map['isHold'] == true ||
        levels.any((l) => l.isHold);
    return CalisthenicsExercise(
      id: rawId,
      name: (map['name'] as String?)?.trim().isNotEmpty == true
          ? (map['name'] as String).trim()
          : 'Exercise',
      category: (map['category'] as String?)?.trim() ?? 'Bodyweight',
      muscle: (map['muscle'] as String?)?.trim() ?? '',
      cue: (map['cue'] as String?)?.trim() ?? '',
      tempo: (map['tempo'] as String?)?.trim() ?? '2-0-1-0',
      restSeconds: _parseInt(map['restSeconds'], defaultValue: 60),
      isHold: isHold,
      levels: List.unmodifiable(levels),
      startLevelIndex: _parseInt(map['startLevelIndex'], defaultValue: 0),
    );
  }
}

const List<String> calisthenicsWeekdayLabels = [
  'Mon',
  'Tue',
  'Wed',
  'Thu',
  'Fri',
  'Sat',
  'Sun',
];

/// One day of a program's repeating week. Empty [exercises] + [isRest]
/// means a rest/mobility day.
class CalisthenicsDay {
  final int weekday; // 1 = Monday .. 7 = Sunday
  final String title;
  final bool isRest;
  final List<CalisthenicsExercise> exercises;

  const CalisthenicsDay({
    required this.weekday,
    required this.title,
    this.isRest = false,
    this.exercises = const [],
  });

  String get dayLabel {
    if (weekday >= 1 && weekday <= 7) return calisthenicsWeekdayLabels[weekday - 1];
    return 'Day $weekday';
  }

  int get totalSets =>
      exercises.fold<int>(0, (sum, e) => sum + e.startLevel.sets);

  Map<String, dynamic> toMap() {
    return {
      'weekday': weekday,
      'title': title,
      'isRest': isRest,
      'exercises': exercises.map((e) => e.toMap()).toList(),
    };
  }

  factory CalisthenicsDay.fromMap(Map<String, dynamic> map) {
    final weekday = _parseInt(map['weekday'], defaultValue: 0);
    if (weekday < 1 || weekday > 7) {
      throw const FormatException('CalisthenicsDay weekday must be 1..7.');
    }
    final rawExercises = (map['exercises'] as List<dynamic>?) ?? const [];
    final exercises = <CalisthenicsExercise>[];
    for (final item in rawExercises) {
      if (item is Map) {
        try {
          exercises.add(
            CalisthenicsExercise.fromMap(Map<String, dynamic>.from(item)),
          );
        } catch (_) {
          // Skip malformed exercise entries instead of crashing.
        }
      }
    }
    final isRest = map['isRest'] == true || exercises.isEmpty;
    return CalisthenicsDay(
      weekday: weekday,
      title: (map['title'] as String?)?.trim().isNotEmpty == true
          ? (map['title'] as String).trim()
          : (isRest ? 'Rest' : 'Workout'),
      isRest: isRest,
      exercises: List.unmodifiable(exercises),
    );
  }
}

/// A multi-week calisthenics program: a repeating 7-day split plus a
/// progression rule ([repsPerWeek] nominal weekly overload) that the
/// history-based [ProgressiveOverloadEngine] refines from real logs.
///
/// Stored in Firestore `calisthenics_programs` (shared catalog, seeded by
/// CalisthenicsRepositoryImpl) and `users/{uid}/calisthenics_programs`
/// for programs the signed-in user creates themselves.
class CalisthenicsProgram {
  final String id;
  final String title;
  final String subtitle;
  final String description;
  final int durationMinutes;
  final int weeks;
  final CalisthenicsFocus focus;
  final CalisthenicsGoal goal;
  final FitnessLevel level;
  final List<String> equipment;
  final String recoveryTip;
  final String progressionNote;
  final int repsPerWeek;
  final List<CalisthenicsDay> week;
  final bool isCustom;
  final String? ownerId;

  const CalisthenicsProgram({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.description,
    required this.durationMinutes,
    required this.weeks,
    required this.focus,
    required this.goal,
    required this.level,
    required this.equipment,
    required this.recoveryTip,
    required this.progressionNote,
    required this.repsPerWeek,
    required this.week,
    this.isCustom = false,
    this.ownerId,
  });

  List<CalisthenicsDay> get trainingDays =>
      List.unmodifiable(week.where((d) => !d.isRest));

  int get daysPerWeek => trainingDays.length;

  /// Distinct exercises across the whole week, in first-seen order.
  List<CalisthenicsExercise> get allExercises {
    final seen = <String>{};
    final result = <CalisthenicsExercise>[];
    for (final day in week) {
      for (final exercise in day.exercises) {
        if (seen.add(exercise.id)) result.add(exercise);
      }
    }
    return List.unmodifiable(result);
  }

  int get moveCount => allExercises.length;

  String get equipmentLabel =>
      equipment.isEmpty ? 'Bodyweight' : equipment.join(' • ');

  String get metaSummary =>
      '$daysPerWeek days/wk • $weeks weeks • $equipmentLabel';

  String get levelCode {
    switch (level) {
      case FitnessLevel.beginner:
        return 'BEG';
      case FitnessLevel.intermediate:
        return 'INT';
      case FitnessLevel.advanced:
        return 'ADV';
    }
  }

  CalisthenicsDay? dayForWeekday(int weekday) {
    for (final day in week) {
      if (day.weekday == weekday) return day;
    }
    return null;
  }

  /// Converts one training day into an active [WorkoutSession] at the
  /// exercise start levels (shared with the session screen).
  WorkoutSession toWorkoutSession(CalisthenicsDay day) {
    return WorkoutSession(
      title: '$title — ${day.title}',
      exercises: day.exercises
          .map((e) => e.toWorkoutExercise(e.clampedStartIndex))
          .toList(),
    );
  }

  CalisthenicsProgram copyWith({String? id, bool? isCustom, String? ownerId}) {
    return CalisthenicsProgram(
      id: id ?? this.id,
      title: title,
      subtitle: subtitle,
      description: description,
      durationMinutes: durationMinutes,
      weeks: weeks,
      focus: focus,
      goal: goal,
      level: level,
      equipment: equipment,
      recoveryTip: recoveryTip,
      progressionNote: progressionNote,
      repsPerWeek: repsPerWeek,
      week: week,
      isCustom: isCustom ?? this.isCustom,
      ownerId: ownerId ?? this.ownerId,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'subtitle': subtitle,
      'description': description,
      'durationMinutes': durationMinutes,
      'weeks': weeks,
      'focus': focus.name,
      'goal': goal.name,
      'level': level.name,
      'equipment': equipment,
      'recoveryTip': recoveryTip,
      'progressionNote': progressionNote,
      'repsPerWeek': repsPerWeek,
      'isCustom': isCustom,
      if (ownerId != null) 'ownerId': ownerId,
      'week': week.map((d) => d.toMap()).toList(),
    };
  }

  factory CalisthenicsProgram.fromMap(String id, Map<String, dynamic> map) {
    final trimmedId = id.trim();
    if (trimmedId.isEmpty) {
      throw const FormatException('CalisthenicsProgram id cannot be empty.');
    }
    final rawTitle = map['title'];
    if (rawTitle is! String || rawTitle.trim().isEmpty) {
      throw const FormatException('CalisthenicsProgram title must be non-empty.');
    }

    final rawWeek = (map['week'] as List<dynamic>?) ?? const [];
    final days = <CalisthenicsDay>[];
    for (final item in rawWeek) {
      if (item is Map) {
        try {
          days.add(CalisthenicsDay.fromMap(Map<String, dynamic>.from(item)));
        } catch (_) {
          // Skip malformed day entries instead of crashing the whole list.
        }
      }
    }
    days.sort((a, b) => a.weekday.compareTo(b.weekday));

    final rawEquipment = (map['equipment'] as List<dynamic>?) ?? const [];
    final equipment = rawEquipment
        .map((e) => e.toString().trim())
        .where((e) => e.isNotEmpty)
        .toList();

    return CalisthenicsProgram(
      id: trimmedId,
      title: rawTitle.trim(),
      subtitle: (map['subtitle'] as String?)?.trim() ?? '',
      description: (map['description'] as String?)?.trim() ?? '',
      durationMinutes: _parseInt(map['durationMinutes'], defaultValue: 40),
      weeks: _parseInt(map['weeks'], defaultValue: 6),
      focus: CalisthenicsFocus.fromString(map['focus'] as String?),
      goal: CalisthenicsGoal.fromString(map['goal'] as String?),
      level: FitnessLevel.fromString(map['level'] as String?),
      equipment: equipment,
      recoveryTip: (map['recoveryTip'] as String?)?.trim() ??
          'Sleep, water and protein drive calisthenics gains between sessions.',
      progressionNote: (map['progressionNote'] as String?)?.trim() ??
          'Add reps each week; move up a level when you top out the reps with good form.',
      repsPerWeek: _parseInt(map['repsPerWeek'], defaultValue: 2),
      week: List.unmodifiable(days),
      isCustom: map['isCustom'] == true,
      ownerId: (map['ownerId'] as String?)?.trim(),
    );
  }
}

/// One set the user actually performed inside a calisthenics session.
class CalisthenicsSetLog {
  final String exerciseId;
  final String exerciseName;
  final String muscle;
  final int levelIndex;
  final String levelName;
  final int reps;
  final int holdSeconds;
  final double addedKg;
  final int rpe; // 6..10 perceived effort

  const CalisthenicsSetLog({
    required this.exerciseId,
    required this.exerciseName,
    required this.muscle,
    required this.levelIndex,
    required this.levelName,
    required this.reps,
    this.holdSeconds = 0,
    this.addedKg = 0,
    required this.rpe,
  });

  /// Weighted volume of this set (bodyweight reps contribute 0 here; see
  /// [CalisthenicsSessionLog.loadVolumeKg] for bodyweight-inclusive load).
  double get weightedVolumeKg => reps * addedKg;

  Map<String, dynamic> toMap() {
    return {
      'exerciseId': exerciseId,
      'exerciseName': exerciseName,
      'muscle': muscle,
      'levelIndex': levelIndex,
      'levelName': levelName,
      'reps': reps,
      'holdSeconds': holdSeconds,
      'addedKg': addedKg,
      'rpe': rpe,
    };
  }

  factory CalisthenicsSetLog.fromMap(Map<String, dynamic> map) {
    return CalisthenicsSetLog(
      exerciseId: (map['exerciseId'] as String?)?.trim() ?? '',
      exerciseName: (map['exerciseName'] as String?)?.trim() ?? 'Exercise',
      muscle: (map['muscle'] as String?)?.trim() ?? '',
      levelIndex: _parseInt(map['levelIndex'], defaultValue: 0),
      levelName: (map['levelName'] as String?)?.trim() ?? '',
      reps: _parseInt(map['reps'], defaultValue: 0),
      holdSeconds: _parseInt(map['holdSeconds'], defaultValue: 0),
      addedKg: _parseDouble(map['addedKg'], defaultValue: 0),
      rpe: _parseInt(map['rpe'], defaultValue: 8),
    );
  }
}

/// A logged calisthenics session: the raw input for volume tracking and
/// progressive overload. Stored in Firestore `calisthenics_logs` and in
/// SharedPreferences (offline-first, same pattern as HIIT/home logs).
class CalisthenicsSessionLog {
  final String id;
  final String programId;
  final String programTitle;
  final String dayTitle;
  final int weekNumber;
  final DateTime completedAt;
  final int durationSeconds;
  final double bodyweightKg;
  final List<CalisthenicsSetLog> sets;

  const CalisthenicsSessionLog({
    this.id = '',
    required this.programId,
    required this.programTitle,
    required this.dayTitle,
    required this.weekNumber,
    required this.completedAt,
    required this.durationSeconds,
    this.bodyweightKg = 0,
    required this.sets,
  });

  int get totalReps => sets.fold<int>(0, (sum, s) => sum + s.reps);

  int get totalSets => sets.length;

  int get totalHoldSeconds => sets.fold<int>(0, (sum, s) => sum + s.holdSeconds);

  /// Volume from added load only (vest/weights), in kg·reps.
  double get weightedVolumeKg =>
      sets.fold<double>(0, (sum, s) => sum + s.weightedVolumeKg);

  /// Bodyweight-inclusive load volume: reps x (bodyweight + added kg).
  /// Zero when no bodyweight was recorded (pure rep volume still tracked).
  double get loadVolumeKg => sets.fold<double>(
        0,
        (sum, s) => sum + s.reps * (bodyweightKg + s.addedKg),
      );

  double get averageRpe {
    if (sets.isEmpty) return 0;
    return sets.fold<double>(0, (sum, s) => sum + s.rpe) / sets.length;
  }

  Map<String, int> repsByMuscle() {
    final result = <String, int>{};
    for (final set in sets) {
      final key = set.muscle.trim().isEmpty ? 'Other' : set.muscle.trim();
      result[key] = (result[key] ?? 0) + set.reps;
    }
    return result;
  }

  Map<String, int> setsByMuscle() {
    final result = <String, int>{};
    for (final set in sets) {
      final key = set.muscle.trim().isEmpty ? 'Other' : set.muscle.trim();
      result[key] = (result[key] ?? 0) + 1;
    }
    return result;
  }

  CalisthenicsSessionLog copyWith({String? id}) {
    return CalisthenicsSessionLog(
      id: id ?? this.id,
      programId: programId,
      programTitle: programTitle,
      dayTitle: dayTitle,
      weekNumber: weekNumber,
      completedAt: completedAt,
      durationSeconds: durationSeconds,
      bodyweightKg: bodyweightKg,
      sets: sets,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'programId': programId,
      'programTitle': programTitle,
      'dayTitle': dayTitle,
      'weekNumber': weekNumber,
      'completedAt': completedAt.toIso8601String(),
      'durationSeconds': durationSeconds,
      'bodyweightKg': bodyweightKg,
      'sets': sets.map((s) => s.toMap()).toList(),
    };
  }

  factory CalisthenicsSessionLog.fromMap(Map<String, dynamic> map) {
    final rawSets = (map['sets'] as List<dynamic>?) ?? const [];
    final sets = rawSets
        .whereType<Map>()
        .map((e) => CalisthenicsSetLog.fromMap(Map<String, dynamic>.from(e)))
        .toList();
    return CalisthenicsSessionLog(
      id: (map['_id'] as String?) ?? (map['id'] as String?) ?? '',
      programId: (map['programId'] as String?)?.trim() ?? '',
      programTitle: (map['programTitle'] as String?)?.trim() ?? '',
      dayTitle: (map['dayTitle'] as String?)?.trim() ?? '',
      weekNumber: _parseInt(map['weekNumber'], defaultValue: 1),
      completedAt:
          DateTime.tryParse((map['completedAt'] as String?) ?? '') ??
          DateTime.now(),
      durationSeconds: _parseInt(map['durationSeconds'], defaultValue: 0),
      bodyweightKg: _parseDouble(map['bodyweightKg'], defaultValue: 0),
      sets: sets,
    );
  }
}

/// Aggregated training volume over a set of session logs.
class VolumeSummary {
  final int sessions;
  final int totalSets;
  final int totalReps;
  final int totalHoldSeconds;
  final double weightedVolumeKg;
  final Map<String, int> repsByMuscle;
  final Map<String, int> setsByMuscle;

  const VolumeSummary({
    required this.sessions,
    required this.totalSets,
    required this.totalReps,
    required this.totalHoldSeconds,
    required this.weightedVolumeKg,
    required this.repsByMuscle,
    required this.setsByMuscle,
  });

  static const VolumeSummary empty = VolumeSummary(
    sessions: 0,
    totalSets: 0,
    totalReps: 0,
    totalHoldSeconds: 0,
    weightedVolumeKg: 0,
    repsByMuscle: {},
    setsByMuscle: {},
  );

  factory VolumeSummary.fromLogs(List<CalisthenicsSessionLog> logs) {
    if (logs.isEmpty) return empty;
    final repsByMuscle = <String, int>{};
    final setsByMuscle = <String, int>{};
    var totalSets = 0;
    var totalReps = 0;
    var totalHoldSeconds = 0;
    var weighted = 0.0;
    for (final log in logs) {
      totalSets += log.totalSets;
      totalReps += log.totalReps;
      totalHoldSeconds += log.totalHoldSeconds;
      weighted += log.weightedVolumeKg;
      log.repsByMuscle().forEach((muscle, reps) {
        repsByMuscle[muscle] = (repsByMuscle[muscle] ?? 0) + reps;
      });
      log.setsByMuscle().forEach((muscle, sets) {
        setsByMuscle[muscle] = (setsByMuscle[muscle] ?? 0) + sets;
      });
    }
    return VolumeSummary(
      sessions: logs.length,
      totalSets: totalSets,
      totalReps: totalReps,
      totalHoldSeconds: totalHoldSeconds,
      weightedVolumeKg: weighted,
      repsByMuscle: Map.unmodifiable(repsByMuscle),
      setsByMuscle: Map.unmodifiable(setsByMuscle),
    );
  }

  /// Total reps grouped by the Monday of each log's week, oldest first.
  /// Useful for the weekly volume trend chart.
  static Map<DateTime, int> repsByWeekStart(List<CalisthenicsSessionLog> logs) {
    final result = <DateTime, int>{};
    for (final log in logs) {
      final monday = _mondayOf(log.completedAt);
      result[monday] = (result[monday] ?? 0) + log.totalReps;
    }
    final entries = result.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));
    return Map.fromEntries(entries);
  }

  static DateTime _mondayOf(DateTime date) {
    final day = DateTime(date.year, date.month, date.day);
    return day.subtract(Duration(days: day.weekday - 1));
  }
}

/// Arguments for the log-session route.
class CalisthenicsLogArgs {
  final CalisthenicsProgram program;
  final int dayIndex;
  final int weekNumber;

  const CalisthenicsLogArgs({
    required this.program,
    required this.dayIndex,
    required this.weekNumber,
  });
}

int _parseInt(dynamic value, {required int defaultValue}) {
  if (value == null) return defaultValue;
  if (value is int) return value;
  if (value is num) return value.round();
  return int.tryParse(value.toString()) ?? defaultValue;
}

double _parseDouble(dynamic value, {required double defaultValue}) {
  if (value == null) return defaultValue;
  if (value is num) return value.toDouble();
  return double.tryParse(value.toString()) ?? defaultValue;
}
