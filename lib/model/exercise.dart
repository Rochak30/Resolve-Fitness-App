enum MuscleGroup {
  chest,
  back,
  shoulders,
  arms,
  legs,
  core;

  String get label {
    switch (this) {
      case MuscleGroup.chest:
        return 'Chest';
      case MuscleGroup.back:
        return 'Back';
      case MuscleGroup.shoulders:
        return 'Shoulders';
      case MuscleGroup.arms:
        return 'Arms';
      case MuscleGroup.legs:
        return 'Legs';
      case MuscleGroup.core:
        return 'Core';
    }
  }

  static MuscleGroup fromString(String? value) {
    if (value == null) return MuscleGroup.chest;
    final normalized = value.trim().toLowerCase();
    return MuscleGroup.values.firstWhere(
      (e) => e.name == normalized,
      orElse: () => MuscleGroup.chest,
    );
  }
}

enum Equipment {
  barbell,
  dumbbell,
  machine,
  cable,
  bodyweight;

  String get label {
    switch (this) {
      case Equipment.barbell:
        return 'Barbell';
      case Equipment.dumbbell:
        return 'Dumbbell';
      case Equipment.machine:
        return 'Machine';
      case Equipment.cable:
        return 'Cable';
      case Equipment.bodyweight:
        return 'Bodyweight';
    }
  }

  static Equipment fromString(String? value) {
    if (value == null) return Equipment.bodyweight;
    final normalized = value.trim().toLowerCase();
    return Equipment.values.firstWhere(
      (e) => e.name == normalized,
      orElse: () => Equipment.bodyweight,
    );
  }
}

enum ExerciseCategory {
  strength,
  cardio,
  mobility;

  String get label {
    switch (this) {
      case ExerciseCategory.strength:
        return 'Strength';
      case ExerciseCategory.cardio:
        return 'Cardio';
      case ExerciseCategory.mobility:
        return 'Mobility';
    }
  }

  static ExerciseCategory fromString(String? value) {
    if (value == null) return ExerciseCategory.strength;
    final normalized = value.trim().toLowerCase();
    return ExerciseCategory.values.firstWhere(
      (e) => e.name == normalized,
      orElse: () => ExerciseCategory.strength,
    );
  }
}

class Exercise {
  final String id;
  final String name;
  final MuscleGroup muscleGroup;
  final Equipment equipment;
  final ExerciseCategory category;

  const Exercise({
    required this.id,
    required this.name,
    required this.muscleGroup,
    required this.equipment,
    required this.category,
  });

  factory Exercise.fromMap(String id, Map<String, dynamic> map) {
    final trimmedId = id.trim();
    if (trimmedId.isEmpty) {
      throw const FormatException('Exercise id cannot be empty.');
    }

    final rawName = map['name'];
    if (rawName is! String || rawName.trim().isEmpty) {
      throw const FormatException('Exercise name must be a non-empty string.');
    }

    final rawMuscle = map['muscleGroup'];
    final rawEquipment = map['equipment'];
    final rawCategory = map['category'];

    if (rawMuscle is! String ||
        rawEquipment is! String ||
        rawCategory is! String) {
      throw const FormatException(
        'Exercise muscleGroup, equipment, and category must be strings.',
      );
    }

    return Exercise(
      id: trimmedId,
      name: rawName.trim(),
      muscleGroup: MuscleGroup.fromString(rawMuscle),
      equipment: Equipment.fromString(rawEquipment),
      category: ExerciseCategory.fromString(rawCategory),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'muscleGroup': muscleGroup.name,
      'equipment': equipment.name,
      'category': category.name,
    };
  }

  Exercise copyWith({
    String? id,
    String? name,
    MuscleGroup? muscleGroup,
    Equipment? equipment,
    ExerciseCategory? category,
  }) {
    return Exercise(
      id: id ?? this.id,
      name: name ?? this.name,
      muscleGroup: muscleGroup ?? this.muscleGroup,
      equipment: equipment ?? this.equipment,
      category: category ?? this.category,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Exercise &&
        other.id == id &&
        other.name == name &&
        other.muscleGroup == muscleGroup &&
        other.equipment == equipment &&
        other.category == category;
  }

  @override
  int get hashCode =>
      Object.hash(id, name, muscleGroup, equipment, category);
}
