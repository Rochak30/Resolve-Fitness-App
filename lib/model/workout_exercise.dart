// Owner: Rochak

// One exercise inside a workout, with the target the user should aim for.
class WorkoutExercise {
  final String id;
  final String name;
  final String category;
  final String muscle;
  final String equipment;
  final String cue;
  final String tempo;
  final String imagePath;
  final int sets;
  final double targetKg;
  final int targetReps;
  final double benchmarkKg;
  final int benchmarkReps;
  final int restSeconds;

  const WorkoutExercise({
    required this.id,
    required this.name,
    required this.category,
    required this.muscle,
    required this.equipment,
    required this.cue,
    required this.tempo,
    required this.imagePath,
    required this.sets,
    required this.targetKg,
    required this.targetReps,
    required this.benchmarkKg,
    required this.benchmarkReps,
    this.restSeconds = 60,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'category': category,
      'muscle': muscle,
      'equipment': equipment,
      'cue': cue,
      'tempo': tempo,
      'imagePath': imagePath,
      'sets': sets,
      'targetKg': targetKg,
      'targetReps': targetReps,
      'benchmarkKg': benchmarkKg,
      'benchmarkReps': benchmarkReps,
      'restSeconds': restSeconds,
    };
  }

  factory WorkoutExercise.fromMap(Map<String, dynamic> map) {
    return WorkoutExercise(
      id: map['id'] as String,
      name: map['name'] as String,
      category: map['category'] as String,
      muscle: map['muscle'] as String,
      equipment: map['equipment'] as String,
      cue: map['cue'] as String,
      tempo: map['tempo'] as String,
      imagePath: map['imagePath'] as String,
      sets: map['sets'] as int,
      targetKg: (map['targetKg'] as num).toDouble(),
      targetReps: map['targetReps'] as int,
      benchmarkKg: (map['benchmarkKg'] as num).toDouble(),
      benchmarkReps: map['benchmarkReps'] as int,
      restSeconds: map['restSeconds'] as int,
    );
  }
}
