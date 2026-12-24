// Owner: Rochak

import 'package:resolve/model/workout_session.dart';

// The goals a user can pick from.
enum ProgramGoal {
  fatLoss,
  muscleGain,
  strength,
  endurance,
  powerlifting,
  bodybuilding;

  String get label {
    switch (this) {
      case ProgramGoal.fatLoss:
        return 'Fat loss';
      case ProgramGoal.muscleGain:
        return 'Muscle gain';
      case ProgramGoal.strength:
        return 'Strength';
      case ProgramGoal.endurance:
        return 'Endurance';
      case ProgramGoal.powerlifting:
        return 'Powerlifting';
      case ProgramGoal.bodybuilding:
        return 'Bodybuilding';
    }
  }
}

// One day of a program's week.
class ProgramDay {
  final String day; // "Mon", "Tue" and so on.
  final WorkoutSession? workout; // Empty on a rest day.

  const ProgramDay({required this.day, this.workout});

  bool get isRestDay => workout == null;
}

// A few weeks of a program that use the same weights. The weight is given
// as a share of the user's one-rep max.
class ProgramPhase {
  final int firstWeek;
  final int lastWeek;
  final String title; // "Build", "Deload" and so on.
  final int percent;

  const ProgramPhase({
    required this.firstWeek,
    required this.lastWeek,
    required this.title,
    required this.percent,
  });

  String get weeksLabel {
    if (firstWeek == lastWeek) return 'Week $firstWeek';
    return 'Weeks $firstWeek to $lastWeek';
  }
}

// A ready-made plan, such as "Strong Basics".
// Every week of the program follows the same seven days.
class WorkoutProgram {
  final String id;
  final String name;
  final ProgramGoal goal;
  final String level;
  final int weeks;
  final int minutes; // How long one workout takes.
  final String description;
  final String imagePath; // The photo shown for the program.
  final List<ProgramDay> week;
  final List<ProgramPhase> phases; // Empty when the weights never change.

  const WorkoutProgram({
    required this.id,
    required this.name,
    required this.goal,
    required this.level,
    required this.weeks,
    required this.minutes,
    required this.description,
    required this.imagePath,
    required this.week,
    this.phases = const [],
  });

  int get daysPerWeek => week.where((day) => !day.isRestDay).length;
}

class ScheduledExercise {
  final String exerciseId;
  final int order;
  final int sets;
  final int reps;
  final int restSeconds;

  const ScheduledExercise({
    required this.exerciseId,
    required this.order,
    required this.sets,
    required this.reps,
    required this.restSeconds,
  });

  factory ScheduledExercise.fromMap(Map<String, dynamic> map) {
    final rawId = map['exerciseId'];
    if (rawId is! String || rawId.trim().isEmpty) {
      throw const FormatException('ScheduledExercise exerciseId is required.');
    }

    return ScheduledExercise(
      exerciseId: rawId.trim(),
      order: _parseInt(map['order'], defaultValue: 1),
      sets: _parseInt(map['sets'], defaultValue: 3),
      reps: _parseInt(map['reps'], defaultValue: 10),
      restSeconds: _parseInt(map['restSeconds'], defaultValue: 60),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'exerciseId': exerciseId,
      'order': order,
      'sets': sets,
      'reps': reps,
      'restSeconds': restSeconds,
    };
  }

  ScheduledExercise copyWith({
    String? exerciseId,
    int? order,
    int? sets,
    int? reps,
    int? restSeconds,
  }) {
    return ScheduledExercise(
      exerciseId: exerciseId ?? this.exerciseId,
      order: order ?? this.order,
      sets: sets ?? this.sets,
      reps: reps ?? this.reps,
      restSeconds: restSeconds ?? this.restSeconds,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ScheduledExercise &&
        other.exerciseId == exerciseId &&
        other.order == order &&
        other.sets == sets &&
        other.reps == reps &&
        other.restSeconds == restSeconds;
  }

  @override
  int get hashCode =>
      Object.hash(exerciseId, order, sets, reps, restSeconds);
}

///  (weekday: 1 = Monday .. 7 = Sunday).
class WorkoutPlanDay {
  final int weekday;
  final String title;
  final String description;
  final bool isRest;
  final int estimatedMinutes;
  final String level;
  final List<ScheduledExercise> exercises;

  const WorkoutPlanDay({
    required this.weekday,
    required this.title,
    required this.description,
    required this.isRest,
    required this.estimatedMinutes,
    required this.level,
    required this.exercises,
  });

  factory WorkoutPlanDay.fromMap(Map<String, dynamic> map) {
    final weekday = _parseInt(map['weekday'], defaultValue: 0);
    if (weekday < 1 || weekday > 7) {
      throw const FormatException('WorkoutPlanDay weekday must be 1..7.');
    }

    final rawTitle = map['title'];
    if (rawTitle is! String || rawTitle.trim().isEmpty) {
      throw const FormatException('WorkoutPlanDay title is required.');
    }

    final rawExercises = map['exercises'] as List<dynamic>? ?? const [];
    final List<ScheduledExercise> parsedExercises = [];
    for (final item in rawExercises) {
      if (item is Map) {
        try {
          parsedExercises.add(
            ScheduledExercise.fromMap(Map<String, dynamic>.from(item)),
          );
        } catch (_) {
          // Skip malformed exercise entries instead of crashing.
        }
      }
    }
    parsedExercises.sort((a, b) => a.order.compareTo(b.order));

    final isRest = map['isRest'] as bool? ?? false;

    return WorkoutPlanDay(
      weekday: weekday,
      title: rawTitle.trim(),
      description: (map['description'] as String?)?.trim() ?? '',
      isRest: isRest,
      estimatedMinutes:
          _parseInt(map['estimatedMinutes'], defaultValue: isRest ? 0 : 45),
      level: (map['level'] as String?)?.trim().isNotEmpty == true
          ? (map['level'] as String).trim()
          : 'Intermediate',
      exercises: List.unmodifiable(parsedExercises),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'weekday': weekday,
      'title': title,
      'description': description,
      'isRest': isRest,
      'estimatedMinutes': estimatedMinutes,
      'level': level,
      'exercises': exercises.map((e) => e.toMap()).toList(),
    };
  }

  WorkoutPlanDay copyWith({
    int? weekday,
    String? title,
    String? description,
    bool? isRest,
    int? estimatedMinutes,
    String? level,
    List<ScheduledExercise>? exercises,
  }) {
    return WorkoutPlanDay(
      weekday: weekday ?? this.weekday,
      title: title ?? this.title,
      description: description ?? this.description,
      isRest: isRest ?? this.isRest,
      estimatedMinutes: estimatedMinutes ?? this.estimatedMinutes,
      level: level ?? this.level,
      exercises: exercises ?? this.exercises,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is WorkoutPlanDay &&
        other.weekday == weekday &&
        other.title == title &&
        other.description == description &&
        other.isRest == isRest &&
        other.estimatedMinutes == estimatedMinutes &&
        other.level == level &&
        _listEquals(other.exercises, exercises);
  }

  @override
  int get hashCode => Object.hash(
        weekday,
        title,
        description,
        isRest,
        estimatedMinutes,
        level,
        Object.hashAll(exercises),
      );
}

/// Weekly workout schedule containing up to 7 WorkoutPlanDay entries.
class WorkoutWeekPlan {
  final List<WorkoutPlanDay> days;

  const WorkoutWeekPlan({required this.days});

  factory WorkoutWeekPlan.fromMap(Map<String, dynamic> map) {
    final rawDays = map['days'] as List<dynamic>? ?? const [];
    final List<WorkoutPlanDay> parsedDays = [];
    for (final item in rawDays) {
      if (item is Map) {
        try {
          parsedDays.add(
            WorkoutPlanDay.fromMap(Map<String, dynamic>.from(item)),
          );
        } catch (_) {
          // Skip malformed day entries instead of crashing.
        }
      }
    }
    parsedDays.sort((a, b) => a.weekday.compareTo(b.weekday));

    return WorkoutWeekPlan(days: List.unmodifiable(parsedDays));
  }

  Map<String, dynamic> toMap() {
    return {
      'days': days.map((d) => d.toMap()).toList(),
    };
  }

  WorkoutPlanDay? dayForWeekday(int weekday) {
    for (final day in days) {
      if (day.weekday == weekday) return day;
    }
    return null;
  }

  WorkoutWeekPlan copyWith({List<WorkoutPlanDay>? days}) {
    return WorkoutWeekPlan(days: days ?? this.days);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is WorkoutWeekPlan && _listEquals(other.days, days);
  }

  @override
  int get hashCode => Object.hashAll(days);
}

int _parseInt(dynamic value, {required int defaultValue}) {
  if (value == null) return defaultValue;
  if (value is int) return value;
  if (value is num) return value.round();
  return int.tryParse(value.toString()) ?? defaultValue;
}

bool _listEquals<T>(List<T> a, List<T> b) {
  if (identical(a, b)) return true;
  if (a.length != b.length) return false;
  for (int i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}
