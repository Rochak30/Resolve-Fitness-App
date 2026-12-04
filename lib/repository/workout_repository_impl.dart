// Owner: Rochak

import 'package:resolve/model/workout_exercise.dart';
import 'package:resolve/model/workout_session.dart';
import 'package:resolve/repository/workout_repository.dart';

// No backend yet, so this returns a sample workout.
// A later sprint can read the real plan here without changing the screen.
class WorkoutRepositoryImpl implements WorkoutRepository {
  @override
  Future<WorkoutSession> getTodayWorkout() async {
    return const WorkoutSession(
      title: 'Arms Day',
      exercises: [
        WorkoutExercise(
          id: 'ex_019',
          name: 'Barbell Bicep Curl',
          category: 'Hypertrophy',
          muscle: 'Biceps',
          equipment: 'Barbell',
          cue: 'Pin your elbows to your ribs. No swinging. Squeeze at the top.',
          tempo: '3-0-1-1',
          imagePath: 'assets/images/exercise_ex019_1.jpg',
          sets: 3,
          targetKg: 15,
          targetReps: 12,
          benchmarkKg: 12.5,
          benchmarkReps: 12,
        ),
        WorkoutExercise(
          id: 'ex_020',
          name: 'Dumbbell Hammer Curl',
          category: 'Hypertrophy',
          muscle: 'Biceps and forearms',
          equipment: 'Dumbbells',
          cue: 'Keep your palms facing each other and your elbows still.',
          tempo: '2-0-1-1',
          imagePath: 'assets/images/exercise_ex020_1.jpg',
          sets: 3,
          targetKg: 7.5,
          targetReps: 12,
          benchmarkKg: 5,
          benchmarkReps: 12,
        ),
        WorkoutExercise(
          id: 'ex_021',
          name: 'Cable Tricep Pushdown',
          category: 'Hypertrophy',
          muscle: 'Triceps',
          equipment: 'Cable machine',
          cue: 'Only your forearms move. Press down until your arms are straight.',
          tempo: '2-0-1-1',
          imagePath: 'assets/images/exercise_ex021_1.jpg',
          sets: 3,
          targetKg: 20,
          targetReps: 12,
          benchmarkKg: 17.5,
          benchmarkReps: 12,
        ),
        WorkoutExercise(
          id: 'ex_022',
          name: 'Preacher Curl Machine',
          category: 'Isolation',
          muscle: 'Biceps',
          equipment: 'Machine',
          cue: 'Keep the backs of your arms flat on the pad the whole time.',
          tempo: '3-0-1-1',
          imagePath: 'assets/images/exercise_ex022_1.jpg',
          sets: 3,
          targetKg: 20,
          targetReps: 10,
          benchmarkKg: 20,
          benchmarkReps: 8,
        ),
        WorkoutExercise(
          id: 'ex_037',
          name: 'Overhead Tricep Extension',
          category: 'Isolation',
          muscle: 'Triceps',
          equipment: 'Dumbbell',
          cue: 'Elbows point to the ceiling and stay close to your head.',
          tempo: '3-0-1-0',
          imagePath: 'assets/images/exercise_ex037_1.jpg',
          sets: 3,
          targetKg: 10,
          targetReps: 12,
          benchmarkKg: 7.5,
          benchmarkReps: 12,
        ),
        WorkoutExercise(
          id: 'ex_023',
          name: 'Tricep Bench Dips',
          category: 'Finisher',
          muscle: 'Triceps',
          equipment: 'Bench',
          cue: 'Keep your back close to the bench and shoulders down.',
          tempo: '2-0-1-0',
          imagePath: 'assets/images/exercise_ex023_1.jpg',
          sets: 3,
          targetKg: 0,
          targetReps: 12,
          benchmarkKg: 0,
          benchmarkReps: 10,
        ),
      ],
    );
  }
}
