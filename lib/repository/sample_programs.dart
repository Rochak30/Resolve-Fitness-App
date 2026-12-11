// Owner: Rochak

import 'package:resolve/model/workout_program.dart';
import 'package:resolve/model/workout_session.dart';
import 'package:resolve/repository/sample_workouts.dart';

// Two sample programs for each goal.
final List<WorkoutProgram> samplePrograms = [
  // ---------- Fat loss ----------
  WorkoutProgram(
    id: 'prog_fat_01',
    name: 'Fat Burn Starter',
    goal: ProgramGoal.fatLoss,
    level: 'Beginner',
    weeks: 4,
    minutes: 30,
    description:
        'Three short full body workouts a week, with rest days in between.',
    imagePath: 'assets/images/exercise_ex025_1.jpg',
    week: _week(mon: fullBodyBurn, wed: coreAndCardio, fri: fullBodyBurn),
  ),
  WorkoutProgram(
    id: 'prog_fat_02',
    name: 'Sweat Circuit',
    goal: ProgramGoal.fatLoss,
    level: 'Intermediate',
    weeks: 6,
    minutes: 40,
    description: 'Fast circuits with short rests to burn more in less time.',
    imagePath: 'assets/images/exercise_ex035_1.jpg',
    week: _week(
      mon: sweatCircuit,
      tue: coreAndCardio,
      thu: sweatCircuit,
      sat: fullBodyBurn,
    ),
  ),
  // ---------- Muscle gain ----------
  WorkoutProgram(
    id: 'prog_muscle_01',
    name: 'New to Muscle',
    goal: ProgramGoal.muscleGain,
    level: 'Beginner',
    weeks: 8,
    minutes: 45,
    description: 'Learn the main lifts while training the whole body three times a week.',
    imagePath: 'assets/images/exercise_ex001_1.jpg',
    week: _week(
      mon: fullBodyBuilder,
      wed: fullBodyBuilder,
      fri: fullBodyBuilder,
    ),
  ),
  WorkoutProgram(
    id: 'prog_muscle_02',
    name: 'Push Pull Legs',
    goal: ProgramGoal.muscleGain,
    level: 'Intermediate',
    weeks: 8,
    minutes: 60,
    description: 'Push, pull and leg days, each done twice a week.',
    imagePath: 'assets/images/exercise_ex007_1.jpg',
    week: _week(
      mon: pushDay,
      tue: pullDay,
      wed: legDay,
      thu: pushDay,
      fri: pullDay,
      sat: legDay,
    ),
  ),
  // ---------- Strength ----------
  WorkoutProgram(
    id: 'prog_strength_01',
    name: 'Strong Basics',
    goal: ProgramGoal.strength,
    level: 'Beginner',
    weeks: 8,
    minutes: 45,
    description:
        'Five sets of five on the big lifts. Add a little weight each week.',
    imagePath: 'assets/images/exercise_ex024_1.jpg',
    week: _week(mon: basicsA, wed: basicsB, fri: basicsA),
  ),
  WorkoutProgram(
    id: 'prog_strength_02',
    name: 'Heavy Lifts',
    goal: ProgramGoal.strength,
    level: 'Advanced',
    weeks: 10,
    minutes: 60,
    description: 'Heavy weights and long rests for people who already lift.',
    imagePath: 'assets/images/exercise_ex013_1.jpg',
    week: _week(
      mon: heavySquat,
      tue: heavyPress,
      thu: heavyPull,
      sat: heavySquat,
    ),
  ),
  // ---------- Endurance ----------
  WorkoutProgram(
    id: 'prog_endurance_01',
    name: 'Endurance Base',
    goal: ProgramGoal.endurance,
    level: 'Beginner',
    weeks: 4,
    minutes: 30,
    description: 'Light weights and more reps to build up your stamina.',
    imagePath: 'assets/images/exercise_ex005_1.jpg',
    week: _week(mon: steadyCircuit, wed: steadyCircuit, sat: steadyCircuit),
  ),
  WorkoutProgram(
    id: 'prog_endurance_02',
    name: 'Long Haul',
    goal: ProgramGoal.endurance,
    level: 'Intermediate',
    weeks: 6,
    minutes: 45,
    description:
        'Long circuits five days a week for people who want to last longer.',
    imagePath: 'assets/images/exercise_ex026_1.jpg',
    week: _week(
      mon: longCircuit,
      tue: coreEndurance,
      wed: longCircuit,
      fri: coreEndurance,
      sat: longCircuit,
    ),
  ),
];

// Puts the seven days in order. A day that is left out is a rest day.
List<ProgramDay> _week({
  WorkoutSession? mon,
  WorkoutSession? tue,
  WorkoutSession? wed,
  WorkoutSession? thu,
  WorkoutSession? fri,
  WorkoutSession? sat,
  WorkoutSession? sun,
}) {
  return [
    ProgramDay(day: 'Mon', workout: mon),
    ProgramDay(day: 'Tue', workout: tue),
    ProgramDay(day: 'Wed', workout: wed),
    ProgramDay(day: 'Thu', workout: thu),
    ProgramDay(day: 'Fri', workout: fri),
    ProgramDay(day: 'Sat', workout: sat),
    ProgramDay(day: 'Sun', workout: sun),
  ];
}
