// Owner: Aayusha

import 'package:resolve/model/core_exercise.dart';

class CoreTrainingRepository {
  static const List<String> levels = [
    'All',
    'Beginner',
    'Intermediate',
    'Advanced',
  ];

  static const List<CoreExercise> _exercises = [
    CoreExercise(
      id: 'c1',
      name: 'Plank',
      description: 'A static hold that strengthens the whole core.',
      tip: 'Keep your body in one straight line and squeeze your glutes.',
      level: 'Beginner',
      isTimed: true,
      seconds: 30,
    ),
    CoreExercise(
      id: 'c2',
      name: 'Dead Bug',
      description: 'A slow, controlled move that trains core stability.',
      tip: 'Press your lower back into the floor throughout.',
      level: 'Beginner',
      sets: 3,
      reps: 10,
    ),
    CoreExercise(
      id: 'c3',
      name: 'Crunches',
      description: 'A simple exercise for the upper abs.',
      tip: 'Lift with your abs, not by pulling on your neck.',
      level: 'Beginner',
      sets: 3,
      reps: 15,
    ),
    CoreExercise(
      id: 'c4',
      name: 'Bird Dog',
      description: 'Balance and core control with opposite arm and leg.',
      tip: 'Keep your hips level and move slowly.',
      level: 'Beginner',
      sets: 3,
      reps: 10,
    ),
    CoreExercise(
      id: 'c5',
      name: 'Side Plank',
      description: 'Targets the obliques and the side of the core.',
      tip: 'Stack your feet and lift your hips high.',
      level: 'Intermediate',
      isTimed: true,
      seconds: 30,
    ),
    CoreExercise(
      id: 'c6',
      name: 'Boat Pose Hold',
      description: 'A V-shaped hold for abs and hip flexors.',
      tip: 'Keep your chest tall and your legs lifted.',
      level: 'Intermediate',
      isTimed: true,
      seconds: 30,
    ),
    CoreExercise(
      id: 'c7',
      name: 'Leg Raises',
      description: 'Builds strength in the lower abs.',
      tip: 'Do not let your lower back lift off the floor.',
      level: 'Intermediate',
      sets: 3,
      reps: 12,
    ),
    CoreExercise(
      id: 'c8',
      name: 'Russian Twist',
      description: 'A rotation exercise for obliques.',
      tip: 'Twist from your torso, not just your arms.',
      level: 'Intermediate',
      sets: 3,
      reps: 20,
    ),
    CoreExercise(
      id: 'c9',
      name: 'Hollow Hold',
      description: 'A gymnastics hold for deep core strength.',
      tip: 'Press your lower back down and reach long.',
      level: 'Advanced',
      isTimed: true,
      seconds: 45,
    ),
    CoreExercise(
      id: 'c10',
      name: 'L-Sit Hold',
      description: 'An advanced hold that needs core and shoulder strength.',
      tip: 'Push the floor away and keep your legs straight.',
      level: 'Advanced',
      isTimed: true,
      seconds: 20,
    ),
    CoreExercise(
      id: 'c11',
      name: 'Hanging Leg Raise',
      description: 'A tough lower ab exercise on the pull-up bar.',
      tip: 'Avoid swinging and lift with control.',
      level: 'Advanced',
      sets: 3,
      reps: 10,
    ),
  ];

  static List<CoreExercise> getAll() => _exercises;

  static List<CoreExercise> getByLevel(String level) => level == 'All'
      ? _exercises
      : _exercises.where((e) => e.level == level).toList();
}