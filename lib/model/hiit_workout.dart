import 'package:resolve/model/user_profile.dart';
import 'package:resolve/model/workout_exercise.dart';
import 'package:resolve/model/workout_session.dart';

/// Duration bucket filter on the HIIT & Functional screen.
enum HiitDurationFilter {
  all,
  short,
  long;

  String get label {
    switch (this) {
      case HiitDurationFilter.all:
        return 'All';
      case HiitDurationFilter.short:
        return 'Short ≤20m';
      case HiitDurationFilter.long:
        return 'Long 30m+';
    }
  }
}

/// Training style. The user's module covers all four: pure HIIT intervals,
/// functional strength/movement, calisthenics (bodyweight skill work) and
/// CrossFit-style WODs (AMRAP / EMOM / for-time/metcon).
enum HiitCategory {
  hiit,
  functional,
  calisthenics,
  crossfit;

  String get label {
    switch (this) {
      case HiitCategory.hiit:
        return 'HIIT';
      case HiitCategory.functional:
        return 'Functional';
      case HiitCategory.calisthenics:
        return 'Calisthenics';
      case HiitCategory.crossfit:
        return 'CrossFit WOD';
    }
  }

  String get badgeLabel => label.toUpperCase();

  static HiitCategory fromString(String? value) {
    if (value == null) return HiitCategory.hiit;
    final normalized = value.trim().toLowerCase().replaceAll(' ', '');
    return HiitCategory.values.firstWhere(
      (e) =>
          e.name.toLowerCase() == normalized ||
          e.label.toLowerCase().replaceAll(' ', '') == normalized ||
          (normalized == 'wod' && e == HiitCategory.crossfit) ||
          (normalized == 'crossfitwod' && e == HiitCategory.crossfit),
      orElse: () => HiitCategory.hiit,
    );
  }
}

/// One HIIT / functional / calisthenics / CrossFit workout.
///
/// Stored in Firestore collection `hiit_workouts` (catalog, seeded by
/// [HiitWorkoutRepositoryImpl]) and in `users/{uid}/hiit_workouts`
/// (workouts the signed-in user creates themselves, `isCustom == true`).
/// Converts directly into an active [WorkoutSession].
class HiitWorkout {
  final String id;
  final String title;
  final String subtitle;
  final int durationMinutes;
  final HiitCategory category;
  final FitnessLevel level;
  final int rounds;
  final int workSeconds;
  final int restSeconds;
  final List<String> equipment;
  final String recoveryTip;
  final bool isCustom;
  final String? ownerId;
  final List<WorkoutExercise> exercises;

  const HiitWorkout({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.durationMinutes,
    required this.category,
    required this.level,
    required this.rounds,
    required this.workSeconds,
    required this.restSeconds,
    required this.equipment,
    required this.recoveryTip,
    required this.exercises,
    this.isCustom = false,
    this.ownerId,
  });

  int get moveCount => exercises.length;

  int get totalSets => exercises.fold<int>(0, (sum, item) => sum + item.sets);

  bool get isShort => durationMinutes <= 20;

  bool get isLong => durationMinutes >= 30;

  /// e.g. `40s ON • 20s OFF`, matching the interval timer.
  String get intervalLabel => '${workSeconds}s ON • ${restSeconds}s OFF';

  String get workRestLabel =>
      restSeconds <= 0 ? '${workSeconds}s work' : intervalLabel;

  String get equipmentLabel =>
      equipment.isEmpty ? 'Bodyweight' : equipment.join(' • ');

  String get metaSummary =>
      '$moveCount moves • $rounds rounds • ${workSeconds}s/${restSeconds}s';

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

  /// Converts this workout into an active [WorkoutSession] compatible with
  /// [WorkoutSessionScreen] and [WorkoutViewModel].
  WorkoutSession toWorkoutSession() {
    return WorkoutSession(title: title, exercises: exercises);
  }

  HiitWorkout copyWith({String? id, bool? isCustom, String? ownerId}) {
    return HiitWorkout(
      id: id ?? this.id,
      title: title,
      subtitle: subtitle,
      durationMinutes: durationMinutes,
      category: category,
      level: level,
      rounds: rounds,
      workSeconds: workSeconds,
      restSeconds: restSeconds,
      equipment: equipment,
      recoveryTip: recoveryTip,
      exercises: exercises,
      isCustom: isCustom ?? this.isCustom,
      ownerId: ownerId ?? this.ownerId,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'subtitle': subtitle,
      'durationMinutes': durationMinutes,
      'category': category.name,
      'level': level.name,
      'rounds': rounds,
      'workSeconds': workSeconds,
      'restSeconds': restSeconds,
      'equipment': equipment,
      'recoveryTip': recoveryTip,
      'isCustom': isCustom,
      if (ownerId != null) 'ownerId': ownerId,
      'exercises': exercises.map((e) => e.toMap()).toList(),
    };
  }

  factory HiitWorkout.fromMap(String id, Map<String, dynamic> map) {
    final trimmedId = id.trim();
    if (trimmedId.isEmpty) {
      throw const FormatException('HiitWorkout id cannot be empty.');
    }

    final rawTitle = map['title'];
    if (rawTitle is! String || rawTitle.trim().isEmpty) {
      throw const FormatException('HiitWorkout title must be non-empty.');
    }

    final rawExercises = (map['exercises'] as List<dynamic>?) ?? const [];
    final exercises = rawExercises
        .whereType<Map>()
        .map((e) => _exerciseFromMap(Map<String, dynamic>.from(e)))
        .toList();

    final rawEquipment = (map['equipment'] as List<dynamic>?) ?? const [];
    final equipment = rawEquipment
        .whereType<Object>()
        .map((e) => e.toString().trim())
        .where((e) => e.isNotEmpty)
        .toList();

    return HiitWorkout(
      id: trimmedId,
      title: rawTitle.trim(),
      subtitle: (map['subtitle'] as String?)?.trim() ?? '',
      durationMinutes: (map['durationMinutes'] as num?)?.toInt() ?? 20,
      category: HiitCategory.fromString(map['category'] as String?),
      level: FitnessLevel.fromString(map['level'] as String?),
      rounds: (map['rounds'] as num?)?.toInt() ?? 4,
      workSeconds: (map['workSeconds'] as num?)?.toInt() ?? 40,
      restSeconds: (map['restSeconds'] as num?)?.toInt() ?? 20,
      equipment: equipment,
      recoveryTip: (map['recoveryTip'] as String?)?.trim() ?? 'Sip water between rounds and keep breathing through your nose during work intervals.',
      isCustom: map['isCustom'] == true,
      ownerId: (map['ownerId'] as String?)?.trim(),
      exercises: exercises,
    );
  }

  /// Firestore may return numbers as `num` while [WorkoutExercise.fromMap]
  /// casts strictly, so normalize every numeric field first.
  static WorkoutExercise _exerciseFromMap(Map<String, dynamic> map) {
    int asInt(Object? v, int fallback) =>
        v is num ? v.toInt() : int.tryParse('$v') ?? fallback;
    double asDouble(Object? v, double fallback) =>
        v is num ? v.toDouble() : double.tryParse('$v') ?? fallback;

    return WorkoutExercise.fromMap({
      'id': (map['id'] as String?) ?? '',
      'name': (map['name'] as String?) ?? 'Exercise',
      'category': (map['category'] as String?) ?? 'Conditioning',
      'muscle': (map['muscle'] as String?) ?? '',
      'equipment': (map['equipment'] as String?) ?? 'Bodyweight',
      'cue': (map['cue'] as String?) ?? '',
      'tempo': (map['tempo'] as String?) ?? 'Fast',
      'imagePath': (map['imagePath'] as String?) ?? '',
      'sets': asInt(map['sets'], 3),
      'targetKg': asDouble(map['targetKg'], 0),
      'targetReps': asInt(map['targetReps'], 10),
      'benchmarkKg': asDouble(map['benchmarkKg'], 0),
      'benchmarkReps': asInt(
        map['benchmarkReps'],
        asInt(map['targetReps'], 10),
      ),
      'restSeconds': asInt(map['restSeconds'], 20),
    });
  }
}

/// Summary record of a completed HIIT/functional session.
class HiitWorkoutCompletionLog {
  final String workoutId;
  final String title;
  final String category;
  final DateTime completedAt;
  final int durationSeconds;
  final int completedSets;
  final double totalVolume;

  const HiitWorkoutCompletionLog({
    required this.workoutId,
    required this.title,
    required this.category,
    required this.completedAt,
    required this.durationSeconds,
    required this.completedSets,
    required this.totalVolume,
  });

  Map<String, dynamic> toMap() {
    return {
      'workoutId': workoutId,
      'title': title,
      'category': category,
      'completedAt': completedAt.toIso8601String(),
      'durationSeconds': durationSeconds,
      'completedSets': completedSets,
      'totalVolume': totalVolume,
    };
  }

  factory HiitWorkoutCompletionLog.fromMap(Map<String, dynamic> map) {
    return HiitWorkoutCompletionLog(
      workoutId: (map['workoutId'] as String?) ?? '',
      title: (map['title'] as String?) ?? '',
      category: (map['category'] as String?) ?? HiitCategory.hiit.name,
      completedAt:
          DateTime.tryParse((map['completedAt'] as String?) ?? '') ??
          DateTime.now(),
      durationSeconds: (map['durationSeconds'] as num?)?.toInt() ?? 0,
      completedSets: (map['completedSets'] as num?)?.toInt() ?? 0,
      totalVolume: (map['totalVolume'] as num?)?.toDouble() ?? 0,
    );
  }
}
