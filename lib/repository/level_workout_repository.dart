// Owner: Aayusha

import 'package:resolve/model/difficulty_level.dart';
import 'package:resolve/model/level_workout.dart';

class LevelWorkoutRepository {
  static const List<LevelWorkout> _workouts = [
    LevelWorkout(id: 'w1', name: 'Full Body Starter', focus: 'Full body', minutes: 25, level: DifficultyLevel.beginner),
    LevelWorkout(id: 'w2', name: 'Easy Core Basics', focus: 'Core', minutes: 15, level: DifficultyLevel.beginner),
    LevelWorkout(id: 'w3', name: 'Beginner Leg Day', focus: 'Legs', minutes: 30, level: DifficultyLevel.beginner),
    LevelWorkout(id: 'w4', name: 'Upper Body Builder', focus: 'Chest and back', minutes: 40, level: DifficultyLevel.intermediate),
    LevelWorkout(id: 'w5', name: 'Push Pull Split', focus: 'Upper body', minutes: 45, level: DifficultyLevel.intermediate),
    LevelWorkout(id: 'w6', name: 'Leg Strength', focus: 'Legs', minutes: 45, level: DifficultyLevel.intermediate),
    LevelWorkout(id: 'w7', name: 'Heavy Compound Day', focus: 'Full body', minutes: 60, level: DifficultyLevel.advanced),
    LevelWorkout(id: 'w8', name: 'Advanced HIIT Burn', focus: 'Cardio', minutes: 35, level: DifficultyLevel.advanced),
    LevelWorkout(id: 'w9', name: 'Power Lifting Session', focus: 'Strength', minutes: 70, level: DifficultyLevel.advanced),
  ];

  static List<LevelWorkout> getByLevel(DifficultyLevel level) =>
      _workouts.where((w) => w.level == level).toList();
}