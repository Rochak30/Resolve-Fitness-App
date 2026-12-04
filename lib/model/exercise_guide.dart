// Owner: Nirajan

// How to do one exercise: two demo photos and written instructions.
class ExerciseGuide {
  final String id;
  final String name;
  final String muscle;
  final String equipment;
  final String startImage; // Where the movement begins.
  final String endImage; // The other end of the movement.
  final List<String> steps;
  final List<String> mistakes;
  final String breathing;
  final String safety;

  ExerciseGuide({
    required this.id,
    required this.name,
    required this.muscle,
    required this.equipment,
    required this.startImage,
    required this.endImage,
    required this.steps,
    required this.mistakes,
    required this.breathing,
    required this.safety,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'muscle': muscle,
      'equipment': equipment,
      'startImage': startImage,
      'endImage': endImage,
      'steps': steps,
      'mistakes': mistakes,
      'breathing': breathing,
      'safety': safety,
    };
  }

  factory ExerciseGuide.fromMap(Map<String, dynamic> map) {
    return ExerciseGuide(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      muscle: map['muscle'] ?? '',
      equipment: map['equipment'] ?? '',
      startImage: map['startImage'] ?? '',
      endImage: map['endImage'] ?? '',
      steps: List<String>.from(map['steps'] ?? []),
      mistakes: List<String>.from(map['mistakes'] ?? []),
      breathing: map['breathing'] ?? '',
      safety: map['safety'] ?? '',
    );
  }
}
