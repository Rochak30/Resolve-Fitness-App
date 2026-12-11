import 'package:resolve/model/user_profile.dart';
import 'package:resolve/model/workout_exercise.dart';
import 'package:resolve/model/workout_session.dart';

/// Duration bucket filter on the Home Workouts screen.
enum HomeWorkoutDurationFilter {
  all,
  short,
  long;

  String get label {
    switch (this) {
      case HomeWorkoutDurationFilter.all:
        return 'All';
      case HomeWorkoutDurationFilter.short:
        return 'Short ≤15m';
      case HomeWorkoutDurationFilter.long:
        return 'Long 30m+';
    }
  }
}

/// Target body focus for bodyweight home sessions.
enum HomeWorkoutFocus {
  fullBody,
  core,
  upper,
  legs,
  cardio;

  String get label {
    switch (this) {
      case HomeWorkoutFocus.fullBody:
        return 'Full Body';
      case HomeWorkoutFocus.core:
        return 'Core';
      case HomeWorkoutFocus.upper:
        return 'Upper';
      case HomeWorkoutFocus.legs:
        return 'Legs';
      case HomeWorkoutFocus.cardio:
        return 'Cardio';
    }
  }

  String get badgeLabel => label.toUpperCase();

  static HomeWorkoutFocus fromString(String? value) {
    if (value == null) return HomeWorkoutFocus.fullBody;
    final normalized = value.trim().toLowerCase().replaceAll(' ', '');
    return HomeWorkoutFocus.values.firstWhere(
      (e) =>
          e.name.toLowerCase() == normalized ||
          e.label.toLowerCase().replaceAll(' ', '') == normalized,
      orElse: () => HomeWorkoutFocus.fullBody,
    );
  }
}

/// A zero-equipment home workout session that converts directly into an
/// active [WorkoutSession].
class HomeWorkout {
  final String id;
  final String title;
  final String subtitle;
  final int durationMinutes;
  final HomeWorkoutFocus focus;
  final FitnessLevel level;
  final int rounds;
  final int restSeconds;
  final String recoveryTip;
  final List<WorkoutExercise> exercises;

  const HomeWorkout({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.durationMinutes,
    required this.focus,
    required this.level,
    required this.rounds,
    required this.restSeconds,
    required this.recoveryTip,
    required this.exercises,
  });

  int get moveCount => exercises.length;

  int get totalSets => exercises.fold<int>(0, (sum, item) => sum + item.sets);

  bool get isShort => durationMinutes <= 15;

  bool get isLong => durationMinutes >= 30;

  String get restLabel => restSeconds <= 0 ? 'no rest' : '${restSeconds}s rest';

  String get metaSummary => '$moveCount moves • $rounds rounds • $restLabel';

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

  /// Converts this home workout into an active [WorkoutSession] compatible
  /// with [WorkoutSessionScreen] and [WorkoutViewModel].
  WorkoutSession toWorkoutSession() {
    return WorkoutSession(title: title, exercises: exercises);
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'subtitle': subtitle,
      'durationMinutes': durationMinutes,
      'focus': focus.name,
      'level': level.name,
      'rounds': rounds,
      'restSeconds': restSeconds,
      'recoveryTip': recoveryTip,
      'exercises': exercises.map((e) => e.toMap()).toList(),
    };
  }

  factory HomeWorkout.fromMap(String id, Map<String, dynamic> map) {
    final trimmedId = id.trim();
    if (trimmedId.isEmpty) {
      throw const FormatException('HomeWorkout id cannot be empty.');
    }

    final rawTitle = map['title'];
    if (rawTitle is! String || rawTitle.trim().isEmpty) {
      throw const FormatException('HomeWorkout title must be non-empty.');
    }

    final rawExercises = (map['exercises'] as List<dynamic>?) ?? const [];
    final exercises = rawExercises
        .whereType<Map>()
        .map((e) => WorkoutExercise.fromMap(Map<String, dynamic>.from(e)))
        .toList();

    return HomeWorkout(
      id: trimmedId,
      title: rawTitle.trim(),
      subtitle: (map['subtitle'] as String?)?.trim() ?? '',
      durationMinutes: (map['durationMinutes'] as num?)?.toInt() ?? 15,
      focus: HomeWorkoutFocus.fromString(map['focus'] as String?),
      level: FitnessLevel.fromString(map['level'] as String?),
      rounds: (map['rounds'] as num?)?.toInt() ?? 3,
      restSeconds: (map['restSeconds'] as num?)?.toInt() ?? 20,
      recoveryTip: (map['recoveryTip'] as String?)?.trim() ??
          'Sip water between rounds and breathe smoothly through your nose.',
      exercises: exercises,
    );
  }
}

/// Summary record of a completed home workout session.
class HomeWorkoutCompletionLog {
  final String workoutId;
  final String title;
  final DateTime completedAt;
  final int durationSeconds;
  final int completedSets;
  final double totalVolume;

  const HomeWorkoutCompletionLog({
    required this.workoutId,
    required this.title,
    required this.completedAt,
    required this.durationSeconds,
    required this.completedSets,
    required this.totalVolume,
  });

  Map<String, dynamic> toMap() {
    return {
      'workoutId': workoutId,
      'title': title,
      'completedAt': completedAt.toIso8601String(),
      'durationSeconds': durationSeconds,
      'completedSets': completedSets,
      'totalVolume': totalVolume,
    };
  }

  factory HomeWorkoutCompletionLog.fromMap(Map<String, dynamic> map) {
    return HomeWorkoutCompletionLog(
      workoutId: (map['workoutId'] as String?) ?? '',
      title: (map['title'] as String?) ?? '',
      completedAt: DateTime.tryParse((map['completedAt'] as String?) ?? '') ??
          DateTime.now(),
      durationSeconds: (map['durationSeconds'] as num?)?.toInt() ?? 0,
      completedSets: (map['completedSets'] as num?)?.toInt() ?? 0,
      totalVolume: (map['totalVolume'] as num?)?.toDouble() ?? 0,
    );
  }
}
