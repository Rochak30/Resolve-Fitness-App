// Owner: Rochak

import 'package:resolve/model/workout_session.dart';

// The goals a user can pick from.
enum ProgramGoal {
  fatLoss,
  muscleGain,
  strength,
  endurance;

  String get label {
    switch (this) {
      case ProgramGoal.fatLoss:
        return 'Fat loss';
      case ProgramGoal.muscleGain:
        return 'Muscle gain';
      case ProgramGoal.strength:
        return 'Strength';
      case ProgramGoal.endurance:
        return 'Endurance';
    }
  }
}

// One day of a program's week.
class ProgramDay {
  final String day; // "Mon", "Tue" and so on.
  final WorkoutSession? workout; // Empty on a rest day.

  const ProgramDay({required this.day, this.workout});

  bool get isRestDay => workout == null;
}

// A ready-made plan, such as "Strong Basics".
// Every week of the program follows the same seven days.
class WorkoutProgram {
  final String id;
  final String name;
  final ProgramGoal goal;
  final String level;
  final int weeks;
  final int minutes; // How long one workout takes.
  final String description;
  final String imagePath; // The photo shown for the program.
  final List<ProgramDay> week;

  const WorkoutProgram({
    required this.id,
    required this.name,
    required this.goal,
    required this.level,
    required this.weeks,
    required this.minutes,
    required this.description,
    required this.imagePath,
    required this.week,
  });

  int get daysPerWeek => week.where((day) => !day.isRestDay).length;
}
