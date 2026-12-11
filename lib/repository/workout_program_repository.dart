

import 'package:cloud_firestore/cloud_firestore.dart';

import '../model/workout_program.dart';

class WorkoutProgramRepository {
  static const String _collection = 'workout_programs';
  static const String _defaultDocId = 'default';

  final FirebaseFirestore? _customFirestore;

  WorkoutProgramRepository({FirebaseFirestore? firestore})
      : _customFirestore = firestore;

  FirebaseFirestore get _db => _customFirestore ?? FirebaseFirestore.instance;


  Future<WorkoutWeekPlan> fetchProgram() async {
    final snapshot =
        await _db.collection(_collection).doc(_defaultDocId).get();

    final data = snapshot.data();
    if (!snapshot.exists || data == null) {
      // Fallback: built-in default week used when Firestore has no "default" doc yet.
      return _defaultWeekProgram;
    }

    final parsed = WorkoutWeekPlan.fromMap(data);
    if (parsed.days.isEmpty) {
      // Fallback: built-in default week if the stored document has no valid days.
      return _defaultWeekProgram;
    }

    return parsed;
  }


  Future<void> seedProgramIfMissing() async {
    final docRef = _db.collection(_collection).doc(_defaultDocId);
    final snapshot = await docRef.get();
    if (snapshot.exists) return;

    await docRef.set(_defaultWeekProgram.toMap());
  }


  static const WorkoutWeekPlan _defaultWeekProgram = WorkoutWeekPlan(
    days: [
      WorkoutPlanDay(
        weekday: DateTime.monday,
        title: 'Arms Day',
        description:
            'Biceps peak tension & tricep horseshoe overload protocol.',
        isRest: false,
        estimatedMinutes: 50,
        level: 'Intermediate',
        exercises: [
          ScheduledExercise(
            exerciseId: 'ex_019',
            order: 1,
            sets: 3,
            reps: 12,
            restSeconds: 60,
          ),
          ScheduledExercise(
            exerciseId: 'ex_020',
            order: 2,
            sets: 3,
            reps: 12,
            restSeconds: 60,
          ),
          ScheduledExercise(
            exerciseId: 'ex_022',
            order: 3,
            sets: 3,
            reps: 10,
            restSeconds: 60,
          ),
          ScheduledExercise(
            exerciseId: 'ex_021',
            order: 4,
            sets: 3,
            reps: 12,
            restSeconds: 60,
          ),
          ScheduledExercise(
            exerciseId: 'ex_023',
            order: 5,
            sets: 3,
            reps: 15,
            restSeconds: 60,
          ),
        ],
      ),
      WorkoutPlanDay(
        weekday: DateTime.tuesday,
        title: 'Chest Day',
        description:
            'Upper-pectoral incline drive & controlled eccentric chest flyes.',
        isRest: false,
        estimatedMinutes: 55,
        level: 'Intermediate',
        exercises: [
          ScheduledExercise(
            exerciseId: 'ex_001',
            order: 1,
            sets: 4,
            reps: 8,
            restSeconds: 90,
          ),
          ScheduledExercise(
            exerciseId: 'ex_002',
            order: 2,
            sets: 3,
            reps: 10,
            restSeconds: 75,
          ),
          ScheduledExercise(
            exerciseId: 'ex_003',
            order: 3,
            sets: 3,
            reps: 12,
            restSeconds: 60,
          ),
          ScheduledExercise(
            exerciseId: 'ex_004',
            order: 4,
            sets: 3,
            reps: 12,
            restSeconds: 60,
          ),
          ScheduledExercise(
            exerciseId: 'ex_005',
            order: 5,
            sets: 2,
            reps: 15,
            restSeconds: 60,
          ),
        ],
      ),
      WorkoutPlanDay(
        weekday: DateTime.wednesday,
        title: 'Back Day',
        description:
            'Vertical lat width & mid-back thickness rowing sequence.',
        isRest: false,
        estimatedMinutes: 55,
        level: 'Intermediate',
        exercises: [
          ScheduledExercise(
            exerciseId: 'ex_007',
            order: 1,
            sets: 4,
            reps: 8,
            restSeconds: 90,
          ),
          ScheduledExercise(
            exerciseId: 'ex_009',
            order: 2,
            sets: 3,
            reps: 12,
            restSeconds: 60,
          ),
          ScheduledExercise(
            exerciseId: 'ex_008',
            order: 3,
            sets: 3,
            reps: 10,
            restSeconds: 60,
          ),
          ScheduledExercise(
            exerciseId: 'ex_010',
            order: 4,
            sets: 3,
            reps: 12,
            restSeconds: 60,
          ),
          ScheduledExercise(
            exerciseId: 'ex_012',
            order: 5,
            sets: 2,
            reps: 10,
            restSeconds: 45,
          ),
        ],
      ),
      WorkoutPlanDay(
        weekday: DateTime.thursday,
        title: 'Rest Day',
        description: 'Active recovery, light walking, and hydration.',
        isRest: true,
        estimatedMinutes: 0,
        level: 'Recovery',
        exercises: [],
      ),
      WorkoutPlanDay(
        weekday: DateTime.friday,
        title: 'Delts Day',
        description:
            'Overhead pressing power & 3D lateral-rear shoulder sculpting.',
        isRest: false,
        estimatedMinutes: 45,
        level: 'Intermediate',
        exercises: [
          ScheduledExercise(
            exerciseId: 'ex_013',
            order: 1,
            sets: 4,
            reps: 8,
            restSeconds: 90,
          ),
          ScheduledExercise(
            exerciseId: 'ex_014',
            order: 2,
            sets: 4,
            reps: 15,
            restSeconds: 60,
          ),
          ScheduledExercise(
            exerciseId: 'ex_015',
            order: 3,
            sets: 3,
            reps: 15,
            restSeconds: 60,
          ),
          ScheduledExercise(
            exerciseId: 'ex_016',
            order: 4,
            sets: 3,
            reps: 12,
            restSeconds: 60,
          ),
          ScheduledExercise(
            exerciseId: 'ex_018',
            order: 5,
            sets: 2,
            reps: 12,
            restSeconds: 45,
          ),
        ],
      ),
      WorkoutPlanDay(
        weekday: DateTime.saturday,
        title: 'Legs Day',
        description:
            'Lower-body squat mechanics, quad drive, and glute-hamstring balance.',
        isRest: false,
        estimatedMinutes: 60,
        level: 'Intermediate',
        exercises: [
          ScheduledExercise(
            exerciseId: 'ex_024',
            order: 1,
            sets: 4,
            reps: 8,
            restSeconds: 120,
          ),
          ScheduledExercise(
            exerciseId: 'ex_026',
            order: 2,
            sets: 3,
            reps: 12,
            restSeconds: 90,
          ),
          ScheduledExercise(
            exerciseId: 'ex_025',
            order: 3,
            sets: 3,
            reps: 12,
            restSeconds: 60,
          ),
          ScheduledExercise(
            exerciseId: 'ex_027',
            order: 4,
            sets: 3,
            reps: 15,
            restSeconds: 60,
          ),
          ScheduledExercise(
            exerciseId: 'ex_030',
            order: 5,
            sets: 2,
            reps: 8,
            restSeconds: 45,
          ),
        ],
      ),
      WorkoutPlanDay(
        weekday: DateTime.sunday,
        title: 'Rest Day',
        description: 'Full rest and recovery before the next weekly cycle.',
        isRest: true,
        estimatedMinutes: 0,
        level: 'Recovery',
        exercises: [],
      ),
    ],
  );
}
