// Owner: Rochak

import 'package:resolve/model/workout_exercise.dart';

// A whole workout, such as "Arms Day".
class WorkoutSession {
  final String title;
  final List<WorkoutExercise> exercises;

  const WorkoutSession({required this.title, required this.exercises});
}

// What the user actually did in one set.
class SetLog {
  final double kg;
  final int reps;
  final int rpe;

  const SetLog({required this.kg, required this.reps, required this.rpe});
}
