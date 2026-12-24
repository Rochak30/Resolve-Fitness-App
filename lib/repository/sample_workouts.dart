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

// ---------- Powerlifting workouts ----------
// Squat, bench press and deadlift are the three lifts done in competition.
final WorkoutSession squatDay = WorkoutSession(
  title: 'Squat Day',
  exercises: [
    _squat(sets: 5, reps: 5, kg: 70, rest: 180),
    _legPress(sets: 3, reps: 8, kg: 100, rest: 120),
    _russianTwist(sets: 3, reps: 16, kg: 10),
  ],
);

final WorkoutSession benchDay = WorkoutSession(
  title: 'Bench Day',
  exercises: [
    _benchPress(sets: 5, reps: 5, kg: 60, rest: 180),
    _overheadPress(sets: 3, reps: 6, kg: 35, rest: 120),
    _pushdown(sets: 3, reps: 10, kg: 25),
  ],
);

final WorkoutSession deadliftDay = WorkoutSession(
  title: 'Deadlift Day',
  exercises: [
    _deadlift(sets: 5, reps: 3, kg: 90, rest: 180),
    _row(sets: 4, reps: 6, kg: 55, rest: 120),
    _latPulldown(sets: 3, reps: 8, kg: 45, rest: 90),
  ],
);

final WorkoutSession volumeBenchDay = WorkoutSession(
  title: 'Volume Bench Day',
  exercises: [
    _benchPress(sets: 4, reps: 8, kg: 50, rest: 120),
    _row(sets: 4, reps: 8, kg: 45, rest: 90),
    _bicepCurl(sets: 3, reps: 10, kg: 20),
  ],
);

final WorkoutSession competitionSquat = WorkoutSession(
  title: 'Competition Squat',
  exercises: [
    _squat(sets: 5, reps: 3, kg: 90, rest: 210),
    _legPress(sets: 2, reps: 6, kg: 120, rest: 120),
  ],
);

final WorkoutSession competitionBench = WorkoutSession(
  title: 'Competition Bench',
  exercises: [
    _benchPress(sets: 5, reps: 3, kg: 70, rest: 210),
    _overheadPress(sets: 3, reps: 5, kg: 40, rest: 150),
  ],
);

final WorkoutSession competitionDeadlift = WorkoutSession(
  title: 'Competition Deadlift',
  exercises: [
    _deadlift(sets: 5, reps: 3, kg: 110, rest: 210),
    _row(sets: 3, reps: 5, kg: 60, rest: 120),
  ],
);

// ---------- Bodybuilding workouts ----------
final WorkoutSession upperBody = WorkoutSession(
  title: 'Upper Body',
  exercises: [
    _benchPress(sets: 4, reps: 8, kg: 50, rest: 90),
    _row(sets: 4, reps: 8, kg: 45, rest: 90),
    _overheadPress(sets: 3, reps: 10, kg: 25),
    _latPulldown(sets: 3, reps: 10, kg: 40),
    _bicepCurl(sets: 3, reps: 12, kg: 15),
    _pushdown(sets: 3, reps: 12, kg: 20),
  ],
);

final WorkoutSession lowerBody = WorkoutSession(
  title: 'Lower Body',
  exercises: [
    _squat(sets: 4, reps: 8, kg: 60, rest: 120),
    _deadlift(sets: 3, reps: 8, kg: 70, rest: 120),
    _legPress(sets: 4, reps: 12, kg: 90, rest: 90),
    _russianTwist(sets: 3, reps: 20, kg: 5),
  ],
);

final WorkoutSession chestDay = WorkoutSession(
  title: 'Chest Day',
  exercises: [
    _benchPress(sets: 4, reps: 10, kg: 45, rest: 90),
    _pushUps(sets: 4, reps: 15),
    _benchDips(sets: 3, reps: 12),
    _pushdown(sets: 3, reps: 12, kg: 20),
  ],
);

final WorkoutSession backDay = WorkoutSession(
  title: 'Back Day',
  exercises: [
    _deadlift(sets: 4, reps: 6, kg: 80, rest: 150),
    _row(sets: 4, reps: 10, kg: 40, rest: 90),
    _latPulldown(sets: 4, reps: 12, kg: 35),
  ],
);

final WorkoutSession shoulderDay = WorkoutSession(
  title: 'Shoulder Day',
  exercises: [
    _overheadPress(sets: 4, reps: 10, kg: 25, rest: 90),
    _lateralRaise(sets: 4, reps: 12, kg: 7.5),
    _facePull(sets: 3, reps: 15, kg: 15),
  ],
);

final WorkoutSession armDay = WorkoutSession(
  title: 'Arm Day',
  exercises: [
    _bicepCurl(sets: 4, reps: 10, kg: 20),
    _hammerCurl(sets: 3, reps: 12, kg: 10),
    _preacherCurl(sets: 3, reps: 12, kg: 20),
    _pushdown(sets: 4, reps: 12, kg: 20),
    _tricepExtension(sets: 3, reps: 12, kg: 10),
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

WorkoutExercise _deadlift({
  required int sets,
  required int reps,
  required double kg,
  int rest = 60,
}) {
  return WorkoutExercise(
    id: 'ex_038',
    name: 'Barbell Deadlift',
    category: 'Compound',
    muscle: 'Back',
    equipment: 'Barbell',
    cue: 'Keep the bar close to your legs and your back flat.',
    tempo: '2-0-1-0',
    imagePath: '',
    sets: sets,
    targetKg: kg,
    targetReps: reps,
    benchmarkKg: kg - 2.5,
    benchmarkReps: reps,
    restSeconds: rest,
  );
}

WorkoutExercise _lateralRaise({
  required int sets,
  required int reps,
  required double kg,
  int rest = 60,
}) {
  return WorkoutExercise(
    id: 'ex_014',
    name: 'Dumbbell Lateral Raise',
    category: 'Isolation',
    muscle: 'Shoulders',
    equipment: 'Dumbbells',
    cue: 'Lift out to the sides until your arms are level with your shoulders.',
    tempo: '2-0-1-1',
    imagePath: '',
    sets: sets,
    targetKg: kg,
    targetReps: reps,
    benchmarkKg: kg - 2.5,
    benchmarkReps: reps,
    restSeconds: rest,
  );
}

WorkoutExercise _facePull({
  required int sets,
  required int reps,
  required double kg,
  int rest = 60,
}) {
  return WorkoutExercise(
    id: 'ex_015',
    name: 'Cable Face Pull',
    category: 'Isolation',
    muscle: 'Shoulders',
    equipment: 'Cable machine',
    cue: 'Pull the rope to your face with your elbows high.',
    tempo: '2-0-1-1',
    imagePath: '',
    sets: sets,
    targetKg: kg,
    targetReps: reps,
    benchmarkKg: kg - 2.5,
    benchmarkReps: reps,
    restSeconds: rest,
  );
}

WorkoutExercise _hammerCurl({
  required int sets,
  required int reps,
  required double kg,
  int rest = 60,
}) {
  return WorkoutExercise(
    id: 'ex_020',
    name: 'Dumbbell Hammer Curl',
    category: 'Isolation',
    muscle: 'Biceps',
    equipment: 'Dumbbells',
    cue: 'Keep your palms facing each other and your elbows still.',
    tempo: '2-0-1-1',
    imagePath: 'assets/images/exercise_ex020_1.jpg',
    sets: sets,
    targetKg: kg,
    targetReps: reps,
    benchmarkKg: kg - 2.5,
    benchmarkReps: reps,
    restSeconds: rest,
  );
}

WorkoutExercise _preacherCurl({
  required int sets,
  required int reps,
  required double kg,
  int rest = 60,
}) {
  return WorkoutExercise(
    id: 'ex_022',
    name: 'Preacher Curl Machine',
    category: 'Isolation',
    muscle: 'Biceps',
    equipment: 'Machine',
    cue: 'Keep the backs of your arms flat on the pad.',
    tempo: '3-0-1-1',
    imagePath: 'assets/images/exercise_ex022_1.jpg',
    sets: sets,
    targetKg: kg,
    targetReps: reps,
    benchmarkKg: kg - 2.5,
    benchmarkReps: reps,
    restSeconds: rest,
  );
}

WorkoutExercise _tricepExtension({
  required int sets,
  required int reps,
  required double kg,
  int rest = 60,
}) {
  return WorkoutExercise(
    id: 'ex_037',
    name: 'Overhead Tricep Extension',
    category: 'Isolation',
    muscle: 'Triceps',
    equipment: 'Dumbbell',
    cue: 'Elbows point to the ceiling and stay close to your head.',
    tempo: '3-0-1-0',
    imagePath: 'assets/images/exercise_ex037_1.jpg',
    sets: sets,
    targetKg: kg,
    targetReps: reps,
    benchmarkKg: kg - 2.5,
    benchmarkReps: reps,
    restSeconds: rest,
  );
}

WorkoutExercise _benchDips({
  required int sets,
  required int reps,
  int rest = 60,
}) {
  return WorkoutExercise(
    id: 'ex_023',
    name: 'Tricep Bench Dips',
    category: 'Finisher',
    muscle: 'Triceps',
    equipment: 'Bench',
    cue: 'Keep your back close to the bench and shoulders down.',
    tempo: '2-0-1-0',
    imagePath: 'assets/images/exercise_ex023_1.jpg',
    sets: sets,
    targetKg: 0,
    targetReps: reps,
    benchmarkKg: 0,
    benchmarkReps: reps - 2,
    restSeconds: rest,
  );
}
