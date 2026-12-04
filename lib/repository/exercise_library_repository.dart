// Owner: Aayusha

import 'package:resolve/model/exercise_model.dart';

class ExerciseLibraryRepository {
  static const List<String> muscleGroups = [
    'Chest',
    'Back',
    'Legs',
    'Shoulders',
    'Arms',
    'Core',
  ];

  static const List<Exercise> _exercises = [
    Exercise(id: 'e1', name: 'Barbell Bench Press', muscleGroup: 'Chest', equipment: 'Barbell', difficulty: 'Intermediate'),
    Exercise(id: 'e2', name: 'Dumbbell Bench Press', muscleGroup: 'Chest', equipment: 'Dumbbell', difficulty: 'Beginner'),
    Exercise(id: 'e3', name: 'Push-ups', muscleGroup: 'Chest', equipment: 'Bodyweight', difficulty: 'Beginner'),
    Exercise(id: 'e4', name: 'Pull-ups', muscleGroup: 'Back', equipment: 'Bodyweight', difficulty: 'Advanced'),
    Exercise(id: 'e5', name: 'Lat Pull down', muscleGroup: 'Back', equipment: 'Machine', difficulty: 'Beginner'),
    Exercise(id: 'e6', name: 'Barbell Row', muscleGroup: 'Back', equipment: 'Barbell', difficulty: 'Intermediate'),
    Exercise(id: 'e7', name: 'Barbell Squat', muscleGroup: 'Legs', equipment: 'Barbell', difficulty: 'Intermediate'),
    Exercise(id: 'e8', name: 'Bodyweight Squat', muscleGroup: 'Legs', equipment: 'Bodyweight', difficulty: 'Beginner'),
    Exercise(id: 'e9', name: 'Lunges', muscleGroup: 'Legs', equipment: 'Bodyweight', difficulty: 'Beginner'),
    Exercise(id: 'e10', name: 'Overhead Press', muscleGroup: 'Shoulders', equipment: 'Dumbbell', difficulty: 'Intermediate'),
    Exercise(id: 'e11', name: 'Lateral Raise', muscleGroup: 'Shoulders', equipment: 'Dumbbell', difficulty: 'Beginner'),
    Exercise(id: 'e12', name: 'Bicep Curl', muscleGroup: 'Arms', equipment: 'Dumbbell', difficulty: 'Beginner'),
    Exercise(id: 'e13', name: 'Triceps Dips', muscleGroup: 'Arms', equipment: 'Bodyweight', difficulty: 'Intermediate'),
    Exercise(id: 'e14', name: 'Plank', muscleGroup: 'Core', equipment: 'Bodyweight', difficulty: 'Beginner'),
    Exercise(id: 'e15', name: 'Crunches', muscleGroup: 'Core', equipment: 'Bodyweight', difficulty: 'Beginner'),
  ];

  static List<Exercise> getAll() => _exercises;

  static List<Exercise> getByMuscle(String muscle) =>
      _exercises.where((e) => e.muscleGroup == muscle).toList();
}
