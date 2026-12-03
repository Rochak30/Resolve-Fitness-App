

import 'package:cloud_firestore/cloud_firestore.dart';

import '../model/exercise.dart';

class ExerciseRepository {
  static const String _collection = 'exercises';

  final FirebaseFirestore? _customFirestore;

  ExerciseRepository({FirebaseFirestore? firestore})
      : _customFirestore = firestore;

  FirebaseFirestore get _db => _customFirestore ?? FirebaseFirestore.instance;


  Future<List<Exercise>> fetchAll() async {
    final snapshot = await _db.collection(_collection).get();
    final List<Exercise> exercises = [];

    for (final doc in snapshot.docs) {
      try {
        exercises.add(Exercise.fromMap(doc.id, doc.data()));
      } catch (_) {
        // Skip documents that fail to parse instead of crashing.
      }
    }

    return exercises;
  }

  Future<void> seedIfEmpty() async {
    final col = _db.collection(_collection);
    final existing = await col.limit(1).get();
    if (existing.docs.isNotEmpty) return;

    final batch = _db.batch();
    for (final exercise in _seedExercises) {
      batch.set(col.doc(exercise.id), exercise.toMap());
    }
    await batch.commit();
  }

  static const List<Exercise> _seedExercises = [
    Exercise(
      id: 'ex_001',
      name: 'Barbell Bench Press',
      muscleGroup: MuscleGroup.chest,
      equipment: Equipment.barbell,
      category: ExerciseCategory.strength,
    ),
    Exercise(
      id: 'ex_002',
      name: 'Incline Dumbbell Press',
      muscleGroup: MuscleGroup.chest,
      equipment: Equipment.dumbbell,
      category: ExerciseCategory.strength,
    ),
    Exercise(
      id: 'ex_003',
      name: 'Cable Chest Fly',
      muscleGroup: MuscleGroup.chest,
      equipment: Equipment.cable,
      category: ExerciseCategory.strength,
    ),
    Exercise(
      id: 'ex_004',
      name: 'Chest Press Machine',
      muscleGroup: MuscleGroup.chest,
      equipment: Equipment.machine,
      category: ExerciseCategory.strength,
    ),
    Exercise(
      id: 'ex_005',
      name: 'Push-Ups',
      muscleGroup: MuscleGroup.chest,
      equipment: Equipment.bodyweight,
      category: ExerciseCategory.strength,
    ),
    Exercise(
      id: 'ex_006',
      name: 'Doorway Chest Opener Stretch',
      muscleGroup: MuscleGroup.chest,
      equipment: Equipment.bodyweight,
      category: ExerciseCategory.mobility,
    ),

    Exercise(
      id: 'ex_007',
      name: 'Barbell Bent-Over Row',
      muscleGroup: MuscleGroup.back,
      equipment: Equipment.barbell,
      category: ExerciseCategory.strength,
    ),
    Exercise(
      id: 'ex_008',
      name: 'Single-Arm Dumbbell Row',
      muscleGroup: MuscleGroup.back,
      equipment: Equipment.dumbbell,
      category: ExerciseCategory.strength,
    ),
    Exercise(
      id: 'ex_009',
      name: 'Lat Pulldown',
      muscleGroup: MuscleGroup.back,
      equipment: Equipment.cable,
      category: ExerciseCategory.strength,
    ),
    Exercise(
      id: 'ex_010',
      name: 'Seated Row Machine',
      muscleGroup: MuscleGroup.back,
      equipment: Equipment.machine,
      category: ExerciseCategory.strength,
    ),
    Exercise(
      id: 'ex_011',
      name: 'Rowing Machine Intervals',
      muscleGroup: MuscleGroup.back,
      equipment: Equipment.machine,
      category: ExerciseCategory.cardio,
    ),
    Exercise(
      id: 'ex_012',
      name: 'Cat-Cow Thoracic Mobility',
      muscleGroup: MuscleGroup.back,
      equipment: Equipment.bodyweight,
      category: ExerciseCategory.mobility,
    ),

    Exercise(
      id: 'ex_013',
      name: 'Barbell Overhead Press',
      muscleGroup: MuscleGroup.shoulders,
      equipment: Equipment.barbell,
      category: ExerciseCategory.strength,
    ),
    Exercise(
      id: 'ex_014',
      name: 'Dumbbell Lateral Raise',
      muscleGroup: MuscleGroup.shoulders,
      equipment: Equipment.dumbbell,
      category: ExerciseCategory.strength,
    ),
    Exercise(
      id: 'ex_015',
      name: 'Cable Face Pull',
      muscleGroup: MuscleGroup.shoulders,
      equipment: Equipment.cable,
      category: ExerciseCategory.strength,
    ),
    Exercise(
      id: 'ex_016',
      name: 'Shoulder Press Machine',
      muscleGroup: MuscleGroup.shoulders,
      equipment: Equipment.machine,
      category: ExerciseCategory.strength,
    ),
    Exercise(
      id: 'ex_017',
      name: 'Pike Push-Ups',
      muscleGroup: MuscleGroup.shoulders,
      equipment: Equipment.bodyweight,
      category: ExerciseCategory.strength,
    ),
    Exercise(
      id: 'ex_018',
      name: 'Scapular Wall Slides',
      muscleGroup: MuscleGroup.shoulders,
      equipment: Equipment.bodyweight,
      category: ExerciseCategory.mobility,
    ),

    Exercise(
      id: 'ex_019',
      name: 'Barbell Bicep Curl',
      muscleGroup: MuscleGroup.arms,
      equipment: Equipment.barbell,
      category: ExerciseCategory.strength,
    ),
    Exercise(
      id: 'ex_020',
      name: 'Dumbbell Hammer Curl',
      muscleGroup: MuscleGroup.arms,
      equipment: Equipment.dumbbell,
      category: ExerciseCategory.strength,
    ),
    Exercise(
      id: 'ex_021',
      name: 'Cable Tricep Pushdown',
      muscleGroup: MuscleGroup.arms,
      equipment: Equipment.cable,
      category: ExerciseCategory.strength,
    ),
    Exercise(
      id: 'ex_022',
      name: 'Preacher Curl Machine',
      muscleGroup: MuscleGroup.arms,
      equipment: Equipment.machine,
      category: ExerciseCategory.strength,
    ),
    Exercise(
      id: 'ex_023',
      name: 'Tricep Bench Dips',
      muscleGroup: MuscleGroup.arms,
      equipment: Equipment.bodyweight,
      category: ExerciseCategory.strength,
    ),

    Exercise(
      id: 'ex_024',
      name: 'Barbell Back Squat',
      muscleGroup: MuscleGroup.legs,
      equipment: Equipment.barbell,
      category: ExerciseCategory.strength,
    ),
    Exercise(
      id: 'ex_025',
      name: 'Dumbbell Goblet Squat',
      muscleGroup: MuscleGroup.legs,
      equipment: Equipment.dumbbell,
      category: ExerciseCategory.strength,
    ),
    Exercise(
      id: 'ex_026',
      name: 'Leg Press Machine',
      muscleGroup: MuscleGroup.legs,
      equipment: Equipment.machine,
      category: ExerciseCategory.strength,
    ),
    Exercise(
      id: 'ex_027',
      name: 'Cable Pull-Through',
      muscleGroup: MuscleGroup.legs,
      equipment: Equipment.cable,
      category: ExerciseCategory.strength,
    ),
    Exercise(
      id: 'ex_028',
      name: 'Stationary Bike Sprint',
      muscleGroup: MuscleGroup.legs,
      equipment: Equipment.machine,
      category: ExerciseCategory.cardio,
    ),
    Exercise(
      id: 'ex_029',
      name: 'High Knees',
      muscleGroup: MuscleGroup.legs,
      equipment: Equipment.bodyweight,
      category: ExerciseCategory.cardio,
    ),
    Exercise(
      id: 'ex_030',
      name: "World's Greatest Stretch",
      muscleGroup: MuscleGroup.legs,
      equipment: Equipment.bodyweight,
      category: ExerciseCategory.mobility,
    ),

    Exercise(
      id: 'ex_031',
      name: 'Dumbbell Russian Twist',
      muscleGroup: MuscleGroup.core,
      equipment: Equipment.dumbbell,
      category: ExerciseCategory.strength,
    ),
    Exercise(
      id: 'ex_032',
      name: 'Cable Woodchopper',
      muscleGroup: MuscleGroup.core,
      equipment: Equipment.cable,
      category: ExerciseCategory.strength,
    ),
    Exercise(
      id: 'ex_033',
      name: 'Ab Crunch Machine',
      muscleGroup: MuscleGroup.core,
      equipment: Equipment.machine,
      category: ExerciseCategory.strength,
    ),
    Exercise(
      id: 'ex_034',
      name: 'Forearm Plank',
      muscleGroup: MuscleGroup.core,
      equipment: Equipment.bodyweight,
      category: ExerciseCategory.strength,
    ),
    Exercise(
      id: 'ex_035',
      name: 'Mountain Climbers',
      muscleGroup: MuscleGroup.core,
      equipment: Equipment.bodyweight,
      category: ExerciseCategory.cardio,
    ),
    Exercise(
      id: 'ex_036',
      name: 'Thoracic Spine Rotation',
      muscleGroup: MuscleGroup.core,
      equipment: Equipment.bodyweight,
      category: ExerciseCategory.mobility,
    ),
  ];
}
