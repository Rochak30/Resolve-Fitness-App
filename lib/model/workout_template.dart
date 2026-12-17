// Owner: Rochak

import 'package:resolve/model/workout_exercise.dart';
import 'package:resolve/model/workout_session.dart';

// One exercise inside a template, with the sets, reps and weight the user chose.
class TemplateExercise {
  final String exerciseId;
  final String name;
  final String muscle;
  final String equipment;
  final String category;
  final int sets;
  final int reps;
  final double kg;
  final int restSeconds;

  const TemplateExercise({
    required this.exerciseId,
    required this.name,
    required this.muscle,
    required this.equipment,
    required this.category,
    this.sets = 3,
    this.reps = 10,
    this.kg = 0,
    this.restSeconds = 60,
  });

  TemplateExercise copyWith({
    int? sets,
    int? reps,
    double? kg,
    int? restSeconds,
  }) {
    return TemplateExercise(
      exerciseId: exerciseId,
      name: name,
      muscle: muscle,
      equipment: equipment,
      category: category,
      sets: sets ?? this.sets,
      reps: reps ?? this.reps,
      kg: kg ?? this.kg,
      restSeconds: restSeconds ?? this.restSeconds,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'exerciseId': exerciseId,
      'name': name,
      'muscle': muscle,
      'equipment': equipment,
      'category': category,
      'sets': sets,
      'reps': reps,
      'kg': kg,
      'restSeconds': restSeconds,
    };
  }

  factory TemplateExercise.fromMap(Map<String, dynamic> map) {
    return TemplateExercise(
      exerciseId: map['exerciseId'] as String,
      name: map['name'] as String,
      muscle: map['muscle'] as String,
      equipment: map['equipment'] as String,
      category: map['category'] as String,
      sets: map['sets'] as int,
      reps: map['reps'] as int,
      kg: (map['kg'] as num).toDouble(),
      restSeconds: map['restSeconds'] as int,
    );
  }

  // ---------- Turn it into an exercise the workout screen understands ----------
  WorkoutExercise toWorkoutExercise() {
    return WorkoutExercise(
      id: exerciseId,
      name: name,
      category: category,
      muscle: muscle,
      equipment: equipment,
      cue: 'Your own plan. Keep every rep controlled.',
      tempo: 'Your own pace',
      imagePath:
          'assets/images/exercise_${exerciseId.replaceAll('_', '')}_1.jpg',
      sets: sets,
      targetKg: kg,
      targetReps: reps,
      benchmarkKg: kg,
      benchmarkReps: reps,
      restSeconds: restSeconds,
    );
  }
}

// A workout the user built and saved, such as "Push Day".
class WorkoutTemplate {
  final String id;
  final String name;
  final List<TemplateExercise> exercises;
  final int createdAt;

  const WorkoutTemplate({
    required this.id,
    required this.name,
    required this.exercises,
    required this.createdAt,
  });

  WorkoutTemplate copyWith({
    String? id,
    String? name,
    List<TemplateExercise>? exercises,
    int? createdAt,
  }) {
    return WorkoutTemplate(
      id: id ?? this.id,
      name: name ?? this.name,
      exercises: exercises ?? this.exercises,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'exercises': exercises.map((exercise) => exercise.toMap()).toList(),
      'createdAt': createdAt,
    };
  }

  factory WorkoutTemplate.fromMap(String id, Map<String, dynamic> map) {
    final List<dynamic> rawExercises = map['exercises'] as List<dynamic>;
    return WorkoutTemplate(
      id: id,
      name: map['name'] as String,
      exercises: rawExercises
          .map(
            (item) => TemplateExercise.fromMap(
              Map<String, dynamic>.from(item as Map),
            ),
          )
          .toList(),
      createdAt: map['createdAt'] as int,
    );
  }

  // ---------- Facts shown on the card ----------
  int get totalSets {
    return exercises.fold(0, (total, exercise) => total + exercise.sets);
  }

  // Each set takes about 40 seconds, plus the rest after it.
  int get estimatedMinutes {
    final int seconds = exercises.fold(
      0,
      (total, exercise) => total + exercise.sets * (40 + exercise.restSeconds),
    );
    return (seconds / 60).ceil();
  }

  // The muscles used, each one listed once, in the order they appear.
  List<String> get muscles {
    final List<String> found = [];
    for (final TemplateExercise exercise in exercises) {
      if (!found.contains(exercise.muscle)) {
        found.add(exercise.muscle);
      }
    }
    return found;
  }

  // ---------- Start it as a workout ----------
  WorkoutSession toSession() {
    return WorkoutSession(
      title: name,
      exercises: exercises
          .map((exercise) => exercise.toWorkoutExercise())
          .toList(),
    );
  }
}
