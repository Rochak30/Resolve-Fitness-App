import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:resolve/model/training_preferences.dart';
import 'package:resolve/model/workout_exercise.dart';
import 'package:resolve/model/workout_session.dart';


class CompletedSet {
  final double kg;
  final int reps;
  final int rpe;

  const CompletedSet({
    required this.kg,
    required this.reps,
    required this.rpe,
  });

  factory CompletedSet.fromSetLog(SetLog log) {
    return CompletedSet(
      kg: log.kg,
      reps: log.reps,
      rpe: log.rpe,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'kg': kg,
      'reps': reps,
      'rpe': rpe,
    };
  }

  factory CompletedSet.fromMap(Map<String, dynamic> map) {
    return CompletedSet(
      kg: (map['kg'] as num?)?.toDouble() ?? 0.0,
      reps: (map['reps'] as num?)?.toInt() ?? 0,
      rpe: (map['rpe'] as num?)?.toInt() ?? 8,
    );
  }
}


class CompletedExercise {
  final WorkoutExercise exercise;
  final List<CompletedSet> sets;

  const CompletedExercise({
    required this.exercise,
    required this.sets,
  });

  Map<String, dynamic> toMap() {
    return {
      'exercise': exercise.toMap(),
      'sets': sets.map((s) => s.toMap()).toList(),
    };
  }

  factory CompletedExercise.fromMap(Map<String, dynamic> map) {
    final rawExercise = map['exercise'];
    if (rawExercise is! Map) {
      throw const FormatException('CompletedExercise exercise must be a map.');
    }

    final rawSets = (map['sets'] as List<dynamic>?) ?? const [];
    final sets = rawSets
        .whereType<Map>()
        .map((s) => CompletedSet.fromMap(Map<String, dynamic>.from(s)))
        .toList();

    return CompletedExercise(
      exercise: WorkoutExercise.fromMap(Map<String, dynamic>.from(rawExercise)),
      sets: sets,
    );
  }
}


class CompletedWorkout {
  final String id;
  final String title;
  final TrainingType trainingType;
  final DateTime date;
  final int durationSeconds;
  final List<CompletedExercise> exercises;

  const CompletedWorkout({
    required this.id,
    required this.title,
    required this.trainingType,
    required this.date,
    required this.durationSeconds,
    required this.exercises,
  });

  int get totalSets =>
      exercises.fold<int>(0, (sum, item) => sum + item.sets.length);

  double get totalVolumeKg => exercises.fold<double>(
        0.0,
        (sum, item) =>
            sum +
            item.sets.fold<double>(
              0.0,
              (setSum, set) => setSum + (set.kg * set.reps),
            ),
      );

  int get exerciseCount => exercises.length;


  factory CompletedWorkout.fromFinishedSession({
    required WorkoutSession session,
    required List<List<SetLog>> logs,
    required int durationSeconds,
    required TrainingType trainingType,
    DateTime? date,
  }) {
    final List<CompletedExercise> completedExercises = [];
    for (int i = 0; i < session.exercises.length; i++) {
      final exerciseLogs = i < logs.length ? logs[i] : const <SetLog>[];
      completedExercises.add(
        CompletedExercise(
          exercise: session.exercises[i],
          sets: exerciseLogs.map(CompletedSet.fromSetLog).toList(),
        ),
      );
    }

    return CompletedWorkout(
      id: '',
      title: session.title,
      trainingType: trainingType,
      date: date ?? DateTime.now(),
      durationSeconds: durationSeconds,
      exercises: completedExercises,
    );
  }


  WorkoutSession toWorkoutSession() {
    return WorkoutSession(
      title: title,
      exercises: exercises.map((item) {
        final ex = item.exercise;
        final loggedSets = item.sets;
        if (loggedSets.isEmpty) {
          return ex;
        }
        final lastSet = loggedSets.last;
        return WorkoutExercise(
          id: ex.id,
          name: ex.name,
          category: ex.category,
          muscle: ex.muscle,
          equipment: ex.equipment,
          cue: ex.cue,
          tempo: ex.tempo,
          imagePath: ex.imagePath,
          sets: loggedSets.length,
          targetKg: lastSet.kg,
          targetReps: lastSet.reps,
          benchmarkKg: ex.benchmarkKg,
          benchmarkReps: ex.benchmarkReps,
          restSeconds: ex.restSeconds,
        );
      }).toList(),
    );
  }

  CompletedWorkout copyWith({
    String? id,
    String? title,
    TrainingType? trainingType,
    DateTime? date,
    int? durationSeconds,
    List<CompletedExercise>? exercises,
  }) {
    return CompletedWorkout(
      id: id ?? this.id,
      title: title ?? this.title,
      trainingType: trainingType ?? this.trainingType,
      date: date ?? this.date,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      exercises: exercises ?? this.exercises,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'trainingType': trainingType.name,
      'date': Timestamp.fromDate(date),
      'durationSeconds': durationSeconds,
      'exercises': exercises.map((e) => e.toMap()).toList(),
    };
  }

  factory CompletedWorkout.fromMap(String id, Map<String, dynamic> map) {
    final trimmedId = id.trim();
    if (trimmedId.isEmpty) {
      throw const FormatException('CompletedWorkout id cannot be empty.');
    }

    final rawTitle = map['title'];
    if (rawTitle is! String || rawTitle.trim().isEmpty) {
      throw const FormatException('CompletedWorkout title must be non-empty.');
    }

    final trainingType = TrainingType.fromString(map['trainingType'] as String?);
    if (trainingType == null) {
      throw FormatException(
        'Invalid TrainingType "${map['trainingType']}" in CompletedWorkout.',
      );
    }

    final rawDate = map['date'];
    final DateTime parsedDate;
    if (rawDate is Timestamp) {
      parsedDate = rawDate.toDate();
    } else if (rawDate is DateTime) {
      parsedDate = rawDate;
    } else if (rawDate is String) {
      final parsed = DateTime.tryParse(rawDate);
      if (parsed == null) {
        throw FormatException('Invalid date "$rawDate" in CompletedWorkout.');
      }
      parsedDate = parsed;
    } else {
      throw const FormatException(
        'CompletedWorkout date must be a Firestore Timestamp.',
      );
    }

    final rawExercises = (map['exercises'] as List<dynamic>?) ?? const [];
    final exercises = rawExercises
        .whereType<Map>()
        .map((e) => CompletedExercise.fromMap(Map<String, dynamic>.from(e)))
        .toList();

    return CompletedWorkout(
      id: trimmedId,
      title: rawTitle.trim(),
      trainingType: trainingType,
      date: parsedDate,
      durationSeconds: (map['durationSeconds'] as num?)?.toInt() ?? 0,
      exercises: exercises,
    );
  }
}
