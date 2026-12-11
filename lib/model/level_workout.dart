// Owner: Aayusha

import 'package:resolve/model/difficulty_level.dart';

class LevelWorkout {
  final String id;
  final String name;
  final String focus;
  final int minutes;
  final DifficultyLevel level;

  const LevelWorkout({
    required this.id,
    required this.name,
    required this.focus,
    required this.minutes,
    required this.level,
  });
}