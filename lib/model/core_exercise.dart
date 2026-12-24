// Owner: Aayusha

class CoreExercise {
  final String id;
  final String name;
  final String description;
  final String tip;
  final String level;
  final bool isTimed;
  final int seconds;
  final int sets;
  final int reps;

  const CoreExercise({
    required this.id,
    required this.name,
    required this.description,
    required this.tip,
    required this.level,
    this.isTimed = false,
    this.seconds = 0,
    this.sets = 0,
    this.reps = 0,
  });
}