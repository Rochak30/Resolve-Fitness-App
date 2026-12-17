import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:resolve/model/completed_workout.dart';
import 'package:resolve/model/training_preferences.dart';
import 'package:resolve/model/workout_exercise.dart';


class NotSignedInException implements Exception {
  final String message;

  const NotSignedInException([
    this.message = 'User is not signed in.',
  ]);

  @override
  String toString() => message;
}

class WorkoutHistoryRepository {
  static const String _usersCollection = 'users';
  static const String _historySubcollection = 'workout_history';

  final FirebaseAuth? _customAuth;
  final FirebaseFirestore? _customFirestore;

  WorkoutHistoryRepository({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
  })  : _customAuth = auth,
        _customFirestore = firestore;

  FirebaseAuth get _auth => _customAuth ?? FirebaseAuth.instance;
  FirebaseFirestore get _db => _customFirestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _historyCollection() {
    final uid = _auth.currentUser?.uid;
    if (uid == null || uid.trim().isEmpty) {
      throw const NotSignedInException();
    }
    return _db
        .collection(_usersCollection)
        .doc(uid)
        .collection(_historySubcollection);
  }

  
  Future<List<CompletedWorkout>> fetchAll() async {
    final col = _historyCollection();
    final snapshot = await col.orderBy('date', descending: true).get();

    final List<CompletedWorkout> workouts = [];
    for (final doc in snapshot.docs) {
      workouts.add(CompletedWorkout.fromMap(doc.id, doc.data()));
    }
    workouts.sort((a, b) => b.date.compareTo(a.date));
    return workouts;
  }


  Future<CompletedWorkout> save(CompletedWorkout workout) async {
    final col = _historyCollection();
    final docRef = await col.add(workout.toMap());
    return workout.copyWith(id: docRef.id);
  }

  
  Future<void> seedSampleHistory() async {
    final col = _historyCollection();
    final existing = await col.limit(1).get();
    if (existing.docs.isNotEmpty) return;

    final batch = _db.batch();
    for (final workout in _buildSampleWorkouts()) {
      final docRef = col.doc();
      batch.set(docRef, workout.toMap());
    }
    await batch.commit();
  }

  List<CompletedWorkout> _buildSampleWorkouts() {
    final now = DateTime.now();

    return [
      
      CompletedWorkout(
        id: '',
        title: 'Push Day',
        trainingType: TrainingType.weightTraining,
        date: now.subtract(const Duration(days: 1)),
        durationSeconds: 2880,
        exercises: [
          CompletedExercise(
            exercise: const WorkoutExercise(
              id: 'ex_001',
              name: 'Barbell Bench Press',
              category: 'Compound',
              muscle: 'Chest',
              equipment: 'Barbell',
              cue: 'Lower the bar to mid-chest with elbows tucked at 45 degrees.',
              tempo: '2-0-1-0',
              imagePath: 'assets/images/exercise_ex001_1.jpg',
              sets: 3,
              targetKg: 60,
              targetReps: 10,
              benchmarkKg: 57.5,
              benchmarkReps: 10,
              restSeconds: 90,
            ),
            sets: const [
              CompletedSet(kg: 60, reps: 10, rpe: 7),
              CompletedSet(kg: 65, reps: 8, rpe: 8),
              CompletedSet(kg: 65, reps: 8, rpe: 9),
            ],
          ),
          CompletedExercise(
            exercise: const WorkoutExercise(
              id: 'ex_013',
              name: 'Barbell Overhead Press',
              category: 'Compound',
              muscle: 'Shoulders',
              equipment: 'Barbell',
              cue: 'Squeeze your glutes and press the bar straight up.',
              tempo: '2-0-1-0',
              imagePath: 'assets/images/exercise_ex013_1.jpg',
              sets: 3,
              targetKg: 35,
              targetReps: 10,
              benchmarkKg: 32.5,
              benchmarkReps: 10,
            ),
            sets: const [
              CompletedSet(kg: 35, reps: 10, rpe: 7),
              CompletedSet(kg: 35, reps: 10, rpe: 8),
              CompletedSet(kg: 37.5, reps: 8, rpe: 9),
            ],
          ),
          CompletedExercise(
            exercise: const WorkoutExercise(
              id: 'ex_021',
              name: 'Cable Tricep Pushdown',
              category: 'Isolation',
              muscle: 'Triceps',
              equipment: 'Cable machine',
              cue: 'Only your forearms move. Press until your arms are straight.',
              tempo: '2-0-1-1',
              imagePath: 'assets/images/exercise_ex021_1.jpg',
              sets: 3,
              targetKg: 22.5,
              targetReps: 12,
              benchmarkKg: 20,
              benchmarkReps: 12,
            ),
            sets: const [
              CompletedSet(kg: 22.5, reps: 12, rpe: 7),
              CompletedSet(kg: 25, reps: 12, rpe: 8),
              CompletedSet(kg: 25, reps: 10, rpe: 8),
            ],
          ),
        ],
      ),

      
      CompletedWorkout(
        id: '',
        title: 'Bodyweight Upper & Core',
        trainingType: TrainingType.calisthenics,
        date: now.subtract(const Duration(days: 3)),
        durationSeconds: 1920,
        exercises: [
          CompletedExercise(
            exercise: const WorkoutExercise(
              id: 'ex_005',
              name: 'Push-Ups',
              category: 'Compound',
              muscle: 'Chest',
              equipment: 'Bodyweight',
              cue: 'Keep a straight line from your head to your heels.',
              tempo: '2-0-1-0',
              imagePath: 'assets/images/exercise_ex005_1.jpg',
              sets: 3,
              targetKg: 0,
              targetReps: 15,
              benchmarkKg: 0,
              benchmarkReps: 12,
            ),
            sets: const [
              CompletedSet(kg: 0, reps: 15, rpe: 7),
              CompletedSet(kg: 0, reps: 15, rpe: 8),
              CompletedSet(kg: 0, reps: 13, rpe: 9),
            ],
          ),
          CompletedExercise(
            exercise: const WorkoutExercise(
              id: 'ex_017',
              name: 'Pike Push-Ups',
              category: 'Compound',
              muscle: 'Shoulders',
              equipment: 'Bodyweight',
              cue: 'Hinge at the hips and lower your head toward the floor.',
              tempo: '2-0-1-0',
              imagePath: 'assets/images/exercise_ex017_1.jpg',
              sets: 3,
              targetKg: 0,
              targetReps: 10,
              benchmarkKg: 0,
              benchmarkReps: 8,
            ),
            sets: const [
              CompletedSet(kg: 0, reps: 10, rpe: 8),
              CompletedSet(kg: 0, reps: 10, rpe: 8),
              CompletedSet(kg: 0, reps: 9, rpe: 9),
            ],
          ),
          CompletedExercise(
            exercise: const WorkoutExercise(
              id: 'ex_023',
              name: 'Tricep Bench Dips',
              category: 'Isolation',
              muscle: 'Arms',
              equipment: 'Bodyweight',
              cue: 'Keep your back close to the bench and elbows pointing back.',
              tempo: '2-0-1-0',
              imagePath: 'assets/images/exercise_ex023_1.jpg',
              sets: 3,
              targetKg: 0,
              targetReps: 12,
              benchmarkKg: 0,
              benchmarkReps: 10,
            ),
            sets: const [
              CompletedSet(kg: 0, reps: 14, rpe: 7),
              CompletedSet(kg: 0, reps: 12, rpe: 8),
              CompletedSet(kg: 0, reps: 12, rpe: 8),
            ],
          ),
          CompletedExercise(
            exercise: const WorkoutExercise(
              id: 'ex_034',
              name: 'Forearm Plank',
              category: 'Core',
              muscle: 'Core',
              equipment: 'Bodyweight',
              cue: 'Brace your abs and squeeze glutes without letting hips sag.',
              tempo: '1-0-1-0',
              imagePath: 'assets/images/exercise_ex034_1.jpg',
              sets: 3,
              targetKg: 0,
              targetReps: 45,
              benchmarkKg: 0,
              benchmarkReps: 40,
              restSeconds: 45,
            ),
            sets: const [
              CompletedSet(kg: 0, reps: 45, rpe: 7),
              CompletedSet(kg: 0, reps: 45, rpe: 8),
              CompletedSet(kg: 0, reps: 40, rpe: 9),
            ],
          ),
        ],
      ),

      
      CompletedWorkout(
        id: '',
        title: 'Tempo & Conditioning',
        trainingType: TrainingType.running,
        date: now.subtract(const Duration(days: 5)),
        durationSeconds: 2100,
        exercises: [
          CompletedExercise(
            exercise: const WorkoutExercise(
              id: 'ex_029',
              name: 'High Knees',
              category: 'Cardio',
              muscle: 'Legs',
              equipment: 'Bodyweight',
              cue: 'Drive knees up to hip height on the balls of your feet.',
              tempo: '1-0-1-0',
              imagePath: 'assets/images/exercise_ex029_1.jpg',
              sets: 4,
              targetKg: 0,
              targetReps: 30,
              benchmarkKg: 0,
              benchmarkReps: 25,
              restSeconds: 30,
            ),
            sets: const [
              CompletedSet(kg: 0, reps: 30, rpe: 7),
              CompletedSet(kg: 0, reps: 30, rpe: 8),
              CompletedSet(kg: 0, reps: 28, rpe: 8),
              CompletedSet(kg: 0, reps: 28, rpe: 9),
            ],
          ),
          CompletedExercise(
            exercise: const WorkoutExercise(
              id: 'ex_028',
              name: 'Stationary Bike Sprint',
              category: 'Cardio',
              muscle: 'Legs',
              equipment: 'Machine',
              cue: 'Maintain fast cadence with controlled breathing.',
              tempo: '1-0-1-0',
              imagePath: 'assets/images/exercise_ex028_1.jpg',
              sets: 3,
              targetKg: 0,
              targetReps: 20,
              benchmarkKg: 0,
              benchmarkReps: 18,
              restSeconds: 45,
            ),
            sets: const [
              CompletedSet(kg: 0, reps: 20, rpe: 8),
              CompletedSet(kg: 0, reps: 20, rpe: 8),
              CompletedSet(kg: 0, reps: 20, rpe: 9),
            ],
          ),
          CompletedExercise(
            exercise: const WorkoutExercise(
              id: 'ex_030',
              name: "World's Greatest Stretch",
              category: 'Mobility',
              muscle: 'Legs',
              equipment: 'Bodyweight',
              cue: 'Sink into the lunge and rotate chest toward the front knee.',
              tempo: '2-1-2-1',
              imagePath: 'assets/images/exercise_ex030_1.jpg',
              sets: 2,
              targetKg: 0,
              targetReps: 8,
              benchmarkKg: 0,
              benchmarkReps: 6,
              restSeconds: 30,
            ),
            sets: const [
              CompletedSet(kg: 0, reps: 8, rpe: 6),
              CompletedSet(kg: 0, reps: 8, rpe: 6),
            ],
          ),
        ],
      ),

      
      CompletedWorkout(
        id: '',
        title: 'Sweat Circuit',
        trainingType: TrainingType.functionalHiit,
        date: now.subtract(const Duration(days: 7)),
        durationSeconds: 1620,
        exercises: [
          CompletedExercise(
            exercise: const WorkoutExercise(
              id: 'ex_025',
              name: 'Dumbbell Goblet Squat',
              category: 'Compound',
              muscle: 'Legs',
              equipment: 'Dumbbell',
              cue: 'Hold the dumbbell close to your chest and sit straight down.',
              tempo: '2-0-1-0',
              imagePath: 'assets/images/exercise_ex025_1.jpg',
              sets: 3,
              targetKg: 14,
              targetReps: 15,
              benchmarkKg: 12,
              benchmarkReps: 15,
              restSeconds: 30,
            ),
            sets: const [
              CompletedSet(kg: 14, reps: 15, rpe: 7),
              CompletedSet(kg: 16, reps: 15, rpe: 8),
              CompletedSet(kg: 16, reps: 14, rpe: 9),
            ],
          ),
          CompletedExercise(
            exercise: const WorkoutExercise(
              id: 'ex_035',
              name: 'Mountain Climbers',
              category: 'Cardio',
              muscle: 'Core',
              equipment: 'Bodyweight',
              cue: 'Keep your hips low and drive your knees to your chest.',
              tempo: '1-0-1-0',
              imagePath: 'assets/images/exercise_ex035_1.jpg',
              sets: 3,
              targetKg: 0,
              targetReps: 30,
              benchmarkKg: 0,
              benchmarkReps: 25,
              restSeconds: 30,
            ),
            sets: const [
              CompletedSet(kg: 0, reps: 30, rpe: 8),
              CompletedSet(kg: 0, reps: 30, rpe: 8),
              CompletedSet(kg: 0, reps: 26, rpe: 9),
            ],
          ),
          CompletedExercise(
            exercise: const WorkoutExercise(
              id: 'ex_031',
              name: 'Dumbbell Russian Twist',
              category: 'Core',
              muscle: 'Core',
              equipment: 'Dumbbell',
              cue: 'Lean back a little and turn your shoulders, not only your arms.',
              tempo: '1-0-1-0',
              imagePath: 'assets/images/exercise_ex031_1.jpg',
              sets: 3,
              targetKg: 6,
              targetReps: 20,
              benchmarkKg: 5,
              benchmarkReps: 20,
              restSeconds: 30,
            ),
            sets: const [
              CompletedSet(kg: 6, reps: 20, rpe: 7),
              CompletedSet(kg: 6, reps: 20, rpe: 8),
              CompletedSet(kg: 8, reps: 18, rpe: 9),
            ],
          ),
          CompletedExercise(
            exercise: const WorkoutExercise(
              id: 'ex_011',
              name: 'Rowing Machine Intervals',
              category: 'Cardio',
              muscle: 'Back',
              equipment: 'Machine',
              cue: 'Drive through your legs first, then pull handle to lower ribs.',
              tempo: '1-0-1-0',
              imagePath: 'assets/images/exercise_ex011_1.jpg',
              sets: 3,
              targetKg: 0,
              targetReps: 20,
              benchmarkKg: 0,
              benchmarkReps: 18,
              restSeconds: 45,
            ),
            sets: const [
              CompletedSet(kg: 0, reps: 20, rpe: 8),
              CompletedSet(kg: 0, reps: 20, rpe: 8),
              CompletedSet(kg: 0, reps: 20, rpe: 9),
            ],
          ),
        ],
      ),

      
      CompletedWorkout(
        id: '',
        title: 'Pull Day',
        trainingType: TrainingType.weightTraining,
        date: now.subtract(const Duration(days: 10)),
        durationSeconds: 2640,
        exercises: [
          CompletedExercise(
            exercise: const WorkoutExercise(
              id: 'ex_007',
              name: 'Barbell Bent-Over Row',
              category: 'Compound',
              muscle: 'Back',
              equipment: 'Barbell',
              cue: 'Keep your back flat and pull the bar to your stomach.',
              tempo: '2-0-1-1',
              imagePath: 'assets/images/exercise_ex007_1.jpg',
              sets: 4,
              targetKg: 50,
              targetReps: 10,
              benchmarkKg: 47.5,
              benchmarkReps: 10,
              restSeconds: 90,
            ),
            sets: const [
              CompletedSet(kg: 50, reps: 10, rpe: 7),
              CompletedSet(kg: 55, reps: 10, rpe: 8),
              CompletedSet(kg: 55, reps: 8, rpe: 8),
              CompletedSet(kg: 55, reps: 8, rpe: 9),
            ],
          ),
          CompletedExercise(
            exercise: const WorkoutExercise(
              id: 'ex_009',
              name: 'Lat Pulldown',
              category: 'Compound',
              muscle: 'Back',
              equipment: 'Cable machine',
              cue: 'Pull your elbows down to your sides. Do not lean far back.',
              tempo: '2-0-1-1',
              imagePath: 'assets/images/exercise_ex009_1.jpg',
              sets: 3,
              targetKg: 40,
              targetReps: 12,
              benchmarkKg: 37.5,
              benchmarkReps: 12,
            ),
            sets: const [
              CompletedSet(kg: 40, reps: 12, rpe: 7),
              CompletedSet(kg: 45, reps: 10, rpe: 8),
              CompletedSet(kg: 45, reps: 10, rpe: 9),
            ],
          ),
          CompletedExercise(
            exercise: const WorkoutExercise(
              id: 'ex_019',
              name: 'Barbell Bicep Curl',
              category: 'Isolation',
              muscle: 'Biceps',
              equipment: 'Barbell',
              cue: 'Pin your elbows to your ribs. No swinging.',
              tempo: '3-0-1-1',
              imagePath: 'assets/images/exercise_ex019_1.jpg',
              sets: 3,
              targetKg: 20,
              targetReps: 12,
              benchmarkKg: 17.5,
              benchmarkReps: 12,
            ),
            sets: const [
              CompletedSet(kg: 20, reps: 12, rpe: 7),
              CompletedSet(kg: 22.5, reps: 10, rpe: 8),
              CompletedSet(kg: 22.5, reps: 10, rpe: 9),
            ],
          ),
        ],
      ),

    
      CompletedWorkout(
        id: '',
        title: 'Leg Day',
        trainingType: TrainingType.weightTraining,
        date: now.subtract(const Duration(days: 14)),
        durationSeconds: 3060,
        exercises: [
          CompletedExercise(
            exercise: const WorkoutExercise(
              id: 'ex_024',
              name: 'Barbell Back Squat',
              category: 'Compound',
              muscle: 'Legs',
              equipment: 'Barbell',
              cue: 'Brace your core and sit down until thighs are parallel.',
              tempo: '3-0-1-0',
              imagePath: 'assets/images/exercise_ex024_1.jpg',
              sets: 4,
              targetKg: 70,
              targetReps: 8,
              benchmarkKg: 67.5,
              benchmarkReps: 8,
              restSeconds: 120,
            ),
            sets: const [
              CompletedSet(kg: 70, reps: 8, rpe: 7),
              CompletedSet(kg: 75, reps: 8, rpe: 8),
              CompletedSet(kg: 80, reps: 6, rpe: 9),
              CompletedSet(kg: 80, reps: 6, rpe: 9),
            ],
          ),
          CompletedExercise(
            exercise: const WorkoutExercise(
              id: 'ex_026',
              name: 'Leg Press Machine',
              category: 'Compound',
              muscle: 'Legs',
              equipment: 'Machine',
              cue: 'Lower the sled under control without lifting your lower back.',
              tempo: '2-0-1-0',
              imagePath: 'assets/images/exercise_ex026_1.jpg',
              sets: 3,
              targetKg: 100,
              targetReps: 12,
              benchmarkKg: 95,
              benchmarkReps: 12,
              restSeconds: 90,
            ),
            sets: const [
              CompletedSet(kg: 100, reps: 12, rpe: 7),
              CompletedSet(kg: 110, reps: 10, rpe: 8),
              CompletedSet(kg: 110, reps: 10, rpe: 8),
            ],
          ),
          CompletedExercise(
            exercise: const WorkoutExercise(
              id: 'ex_036',
              name: 'Thoracic Spine Rotation',
              category: 'Mobility',
              muscle: 'Core',
              equipment: 'Bodyweight',
              cue: 'Keep hips stacked and open your upper chest smoothly.',
              tempo: '2-1-2-1',
              imagePath: 'assets/images/exercise_ex036_1.jpg',
              sets: 2,
              targetKg: 0,
              targetReps: 10,
              benchmarkKg: 0,
              benchmarkReps: 10,
              restSeconds: 30,
            ),
            sets: const [
              CompletedSet(kg: 0, reps: 10, rpe: 6),
              CompletedSet(kg: 0, reps: 10, rpe: 6),
            ],
          ),
        ],
      ),
    ];
  }
}
