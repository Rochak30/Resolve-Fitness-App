// Owner: Rochak

import 'package:resolve/model/workout_exercise.dart';
import 'package:resolve/model/workout_session.dart';

// The sample workouts that the sample programs are made from.
// The exercise ids are the same ones used in the exercise library.

// ---------- Fat loss workouts ----------
final WorkoutSession fullBodyBurn = WorkoutSession(
  title: 'Full Body Burn',
  exercises: [
    _gobletSquat(sets: 3, reps: 12, kg: 10, rest: 45),
    _pushUps(sets: 3, reps: 10, rest: 45),
    _latPulldown(sets: 3, reps: 12, kg: 30, rest: 45),
    _climbers(sets: 3, reps: 20, rest: 45),
  ],
);

final WorkoutSession sweatCircuit = WorkoutSession(
  title: 'Sweat Circuit',
  exercises: [
    _climbers(sets: 4, reps: 30, rest: 30),
    _gobletSquat(sets: 4, reps: 15, kg: 12.5, rest: 30),
    _pushUps(sets: 4, reps: 12, rest: 30),
    _russianTwist(sets: 4, reps: 20, kg: 5, rest: 30),
  ],
);

final WorkoutSession coreAndCardio = WorkoutSession(
  title: 'Core and Cardio',
  exercises: [
    _climbers(sets: 3, reps: 25, rest: 30),
    _russianTwist(sets: 3, reps: 20, kg: 5, rest: 30),
    _pushUps(sets: 3, reps: 10, rest: 30),
  ],
);

// ---------- Muscle gain workouts ----------
final WorkoutSession fullBodyBuilder = WorkoutSession(
  title: 'Full Body Builder',
  exercises: [
    _squat(sets: 3, reps: 10, kg: 40, rest: 90),
    _benchPress(sets: 3, reps: 10, kg: 35, rest: 90),
    _row(sets: 3, reps: 10, kg: 30),
    _overheadPress(sets: 3, reps: 10, kg: 20),
  ],
);

final WorkoutSession pushDay = WorkoutSession(
  title: 'Push Day',
  exercises: [
    _benchPress(sets: 4, reps: 10, kg: 45, rest: 90),
    _overheadPress(sets: 3, reps: 10, kg: 25),
    _pushUps(sets: 3, reps: 12),
    _pushdown(sets: 3, reps: 12, kg: 20),
  ],
);

final WorkoutSession pullDay = WorkoutSession(
  title: 'Pull Day',
  exercises: [
    _row(sets: 4, reps: 10, kg: 40, rest: 90),
    _latPulldown(sets: 3, reps: 12, kg: 35),
    _bicepCurl(sets: 3, reps: 12, kg: 15),
  ],
);

final WorkoutSession legDay = WorkoutSession(
  title: 'Leg Day',
  exercises: [
    _squat(sets: 4, reps: 10, kg: 50, rest: 90),
    _legPress(sets: 3, reps: 12, kg: 80, rest: 90),
    _gobletSquat(sets: 3, reps: 12, kg: 15),
    _russianTwist(sets: 3, reps: 20, kg: 5),
  ],
);

// ---------- Strength workouts ----------
final WorkoutSession basicsA = WorkoutSession(
  title: 'Strength A',
  exercises: [
    _squat(sets: 5, reps: 5, kg: 40, rest: 120),
    _benchPress(sets: 5, reps: 5, kg: 35, rest: 120),
    _row(sets: 5, reps: 5, kg: 30, rest: 90),
  ],
);

final WorkoutSession basicsB = WorkoutSession(
  title: 'Strength B',
  exercises: [
    _squat(sets: 5, reps: 5, kg: 40, rest: 120),
    _overheadPress(sets: 5, reps: 5, kg: 20, rest: 120),
    _latPulldown(sets: 3, reps: 8, kg: 35, rest: 90),
  ],
);

final WorkoutSession heavySquat = WorkoutSession(
  title: 'Heavy Squat Day',
  exercises: [
    _squat(sets: 5, reps: 5, kg: 80, rest: 150),
    _legPress(sets: 3, reps: 8, kg: 120, rest: 120),
    _russianTwist(sets: 3, reps: 16, kg: 10),
  ],
);

final WorkoutSession heavyPress = WorkoutSession(
  title: 'Heavy Press Day',
  exercises: [
    _benchPress(sets: 5, reps: 5, kg: 65, rest: 150),
    _overheadPress(sets: 5, reps: 5, kg: 40, rest: 120),
    _pushUps(sets: 3, reps: 12),
  ],
);

final WorkoutSession heavyPull = WorkoutSession(
  title: 'Heavy Pull Day',
  exercises: [
    _row(sets: 5, reps: 5, kg: 60, rest: 150),
    _latPulldown(sets: 4, reps: 8, kg: 50, rest: 90),
    _bicepCurl(sets: 3, reps: 8, kg: 25, rest: 90),
  ],
);

// ---------- Endurance workouts ----------
final WorkoutSession steadyCircuit = WorkoutSession(
  title: 'Steady Circuit',
  exercises: [
    _gobletSquat(sets: 3, reps: 20, kg: 8, rest: 45),
    _pushUps(sets: 3, reps: 12, rest: 45),
    _climbers(sets: 3, reps: 30, rest: 45),
    _russianTwist(sets: 3, reps: 24, kg: 4, rest: 45),
  ],
);

final WorkoutSession longCircuit = WorkoutSession(
  title: 'Long Circuit',
  exercises: [
    _legPress(sets: 4, reps: 20, kg: 50, rest: 45),
    _latPulldown(sets: 4, reps: 20, kg: 25, rest: 45),
    _pushUps(sets: 4, reps: 15, rest: 45),
    _climbers(sets: 4, reps: 40, rest: 45),
  ],
);

final WorkoutSession coreEndurance = WorkoutSession(
  title: 'Core Endurance',
  exercises: [
    _russianTwist(sets: 4, reps: 30, kg: 4, rest: 30),
    _climbers(sets: 4, reps: 40, rest: 30),
    _gobletSquat(sets: 3, reps: 20, kg: 8, rest: 45),
  ],
);

// ---------- Exercises ----------
// Each one keeps the details that never change. A workout only has to
// say the sets, reps and weight.

WorkoutExercise _squat({
  required int sets,
  required int reps,
  required double kg,
  int rest = 60,
}) {
  return WorkoutExercise(
    id: 'ex_024',
    name: 'Barbell Back Squat',
    category: 'Compound',
    muscle: 'Legs',
    equipment: 'Barbell',
    cue: 'Brace your core and push your knees out as you go down.',
    tempo: '3-0-1-0',
    imagePath: 'assets/images/exercise_ex024_1.jpg',
    sets: sets,
    targetKg: kg,
    targetReps: reps,
    benchmarkKg: kg - 2.5,
    benchmarkReps: reps,
    restSeconds: rest,
  );
}

WorkoutExercise _gobletSquat({
  required int sets,
  required int reps,
  required double kg,
  int rest = 60,
}) {
  return WorkoutExercise(
    id: 'ex_025',
    name: 'Dumbbell Goblet Squat',
    category: 'Compound',
    muscle: 'Legs',
    equipment: 'Dumbbell',
    cue: 'Hold the weight at your chest and keep it up as you sit down.',
    tempo: '3-0-1-0',
    imagePath: 'assets/images/exercise_ex025_1.jpg',
    sets: sets,
    targetKg: kg,
    targetReps: reps,
    benchmarkKg: kg - 2.5,
    benchmarkReps: reps,
    restSeconds: rest,
  );
}

WorkoutExercise _legPress({
  required int sets,
  required int reps,
  required double kg,
  int rest = 60,
}) {
  return WorkoutExercise(
    id: 'ex_026',
    name: 'Leg Press Machine',
    category: 'Compound',
    muscle: 'Legs',
    equipment: 'Machine',
    cue: 'Push through your heels and do not lock your knees.',
    tempo: '2-0-1-0',
    imagePath: 'assets/images/exercise_ex026_1.jpg',
    sets: sets,
    targetKg: kg,
    targetReps: reps,
    benchmarkKg: kg - 2.5,
    benchmarkReps: reps,
    restSeconds: rest,
  );
}

WorkoutExercise _benchPress({
  required int sets,
  required int reps,
  required double kg,
  int rest = 60,
}) {
  return WorkoutExercise(
    id: 'ex_001',
    name: 'Barbell Bench Press',
    category: 'Compound',
    muscle: 'Chest',
    equipment: 'Barbell',
    cue: 'Feet flat, shoulder blades back. Lower the bar to your chest.',
    tempo: '3-0-1-0',
    imagePath: 'assets/images/exercise_ex001_1.jpg',
    sets: sets,
    targetKg: kg,
    targetReps: reps,
    benchmarkKg: kg - 2.5,
    benchmarkReps: reps,
    restSeconds: rest,
  );
}

WorkoutExercise _pushUps({
  required int sets,
  required int reps,
  int rest = 60,
}) {
  return WorkoutExercise(
    id: 'ex_005',
    name: 'Push-Ups',
    category: 'Compound',
    muscle: 'Chest',
    equipment: 'Bodyweight',
    cue: 'Keep a straight line from your head to your heels.',
    tempo: '2-0-1-0',
    imagePath: 'assets/images/exercise_ex005_1.jpg',
    sets: sets,
    targetKg: 0,
    targetReps: reps,
    benchmarkKg: 0,
    benchmarkReps: reps - 2,
    restSeconds: rest,
  );
}

WorkoutExercise _row({
  required int sets,
  required int reps,
  required double kg,
  int rest = 60,
}) {
  return WorkoutExercise(
    id: 'ex_007',
    name: 'Barbell Bent-Over Row',
    category: 'Compound',
    muscle: 'Back',
    equipment: 'Barbell',
    cue: 'Keep your back flat and pull the bar to your stomach.',
    tempo: '2-0-1-1',
    imagePath: 'assets/images/exercise_ex007_1.jpg',
    sets: sets,
    targetKg: kg,
    targetReps: reps,
    benchmarkKg: kg - 2.5,
    benchmarkReps: reps,
    restSeconds: rest,
  );
}

WorkoutExercise _latPulldown({
  required int sets,
  required int reps,
  required double kg,
  int rest = 60,
}) {
  return WorkoutExercise(
    id: 'ex_009',
    name: 'Lat Pulldown',
    category: 'Compound',
    muscle: 'Back',
    equipment: 'Cable machine',
    cue: 'Pull your elbows down to your sides. Do not lean far back.',
    tempo: '2-0-1-1',
    imagePath: 'assets/images/exercise_ex009_1.jpg',
    sets: sets,
    targetKg: kg,
    targetReps: reps,
    benchmarkKg: kg - 2.5,
    benchmarkReps: reps,
    restSeconds: rest,
  );
}

WorkoutExercise _overheadPress({
  required int sets,
  required int reps,
  required double kg,
  int rest = 60,
}) {
  return WorkoutExercise(
    id: 'ex_013',
    name: 'Barbell Overhead Press',
    category: 'Compound',
    muscle: 'Shoulders',
    equipment: 'Barbell',
    cue: 'Squeeze your glutes and press the bar straight up.',
    tempo: '2-0-1-0',
    imagePath: 'assets/images/exercise_ex013_1.jpg',
    sets: sets,
    targetKg: kg,
    targetReps: reps,
    benchmarkKg: kg - 2.5,
    benchmarkReps: reps,
    restSeconds: rest,
  );
}

WorkoutExercise _bicepCurl({
  required int sets,
  required int reps,
  required double kg,
  int rest = 60,
}) {
  return WorkoutExercise(
    id: 'ex_019',
    name: 'Barbell Bicep Curl',
    category: 'Isolation',
    muscle: 'Biceps',
    equipment: 'Barbell',
    cue: 'Pin your elbows to your ribs. No swinging.',
    tempo: '3-0-1-1',
    imagePath: 'assets/images/exercise_ex019_1.jpg',
    sets: sets,
    targetKg: kg,
    targetReps: reps,
    benchmarkKg: kg - 2.5,
    benchmarkReps: reps,
    restSeconds: rest,
  );
}

WorkoutExercise _pushdown({
  required int sets,
  required int reps,
  required double kg,
  int rest = 60,
}) {
  return WorkoutExercise(
    id: 'ex_021',
    name: 'Cable Tricep Pushdown',
    category: 'Isolation',
    muscle: 'Triceps',
    equipment: 'Cable machine',
    cue: 'Only your forearms move. Press until your arms are straight.',
    tempo: '2-0-1-1',
    imagePath: 'assets/images/exercise_ex021_1.jpg',
    sets: sets,
    targetKg: kg,
    targetReps: reps,
    benchmarkKg: kg - 2.5,
    benchmarkReps: reps,
    restSeconds: rest,
  );
}

WorkoutExercise _russianTwist({
  required int sets,
  required int reps,
  required double kg,
  int rest = 60,
}) {
  return WorkoutExercise(
    id: 'ex_031',
    name: 'Dumbbell Russian Twist',
    category: 'Core',
    muscle: 'Core',
    equipment: 'Dumbbell',
    cue: 'Lean back a little and turn your shoulders, not only your arms.',
    tempo: '1-0-1-0',
    imagePath: 'assets/images/exercise_ex031_1.jpg',
    sets: sets,
    targetKg: kg,
    targetReps: reps,
    benchmarkKg: kg - 2.5,
    benchmarkReps: reps,
    restSeconds: rest,
  );
}

WorkoutExercise _climbers({
  required int sets,
  required int reps,
  int rest = 60,
}) {
  return WorkoutExercise(
    id: 'ex_035',
    name: 'Mountain Climbers',
    category: 'Cardio',
    muscle: 'Core',
    equipment: 'Bodyweight',
    cue: 'Keep your hips low and drive your knees to your chest.',
    tempo: '1-0-1-0',
    imagePath: 'assets/images/exercise_ex035_1.jpg',
    sets: sets,
    targetKg: 0,
    targetReps: reps,
    benchmarkKg: 0,
    benchmarkReps: reps - 2,
    restSeconds: rest,
  );
}
