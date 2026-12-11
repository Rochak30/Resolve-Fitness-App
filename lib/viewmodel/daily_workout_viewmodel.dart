

import 'package:flutter/foundation.dart';

import '../model/exercise.dart';
import '../model/workout_program.dart';
import '../repository/exercise_repository.dart';
import '../repository/workout_program_repository.dart';


class DailyWorkoutExercise {
  final ScheduledExercise scheduled;
  final Exercise exercise;

  const DailyWorkoutExercise({
    required this.scheduled,
    required this.exercise,
  });

  String get id => exercise.id;
  String get name => exercise.name;
  MuscleGroup get muscleGroup => exercise.muscleGroup;
  Equipment get equipment => exercise.equipment;
  ExerciseCategory get category => exercise.category;

  int get order => scheduled.order;
  int get sets => scheduled.sets;
  int get reps => scheduled.reps;
  int get restSeconds => scheduled.restSeconds;
}

class DailyWorkoutViewModel extends ChangeNotifier {
  final WorkoutProgramRepository _programRepository;
  final ExerciseRepository _exerciseRepository;
  final int Function() _weekdayProvider;

  DailyWorkoutViewModel({
    WorkoutProgramRepository? programRepository,
    ExerciseRepository? exerciseRepository,
    int Function()? weekdayProvider,
  })  : _programRepository = programRepository ?? WorkoutProgramRepository(),
        _exerciseRepository = exerciseRepository ?? ExerciseRepository(),
        _weekdayProvider = weekdayProvider ?? (() => DateTime.now().weekday);

  // â”€â”€ State â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

  WorkoutWeekPlan? _program;
  Map<String, Exercise> _exercisesById = const {};
  bool _isLoading = false;
  String? _errorMessage;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  WorkoutPlanDay? get todayPlan {
    final program = _program;
    if (program == null) return null;
    return program.dayForWeekday(_weekdayProvider());
  }

  bool get isRestDay => todayPlan?.isRest ?? false;

  List<DailyWorkoutExercise> get todayExercises {
    final plan = todayPlan;
    if (plan == null || plan.isRest) return const [];

    final List<DailyWorkoutExercise> joined = [];
    for (final slot in plan.exercises) {
      final exercise = _exercisesById[slot.exerciseId];
      if (exercise != null) {
        joined.add(
          DailyWorkoutExercise(scheduled: slot, exercise: exercise),
        );
      }
    }
    joined.sort((a, b) => a.order.compareTo(b.order));
    return List.unmodifiable(joined);
  }

  int get totalExercises => todayExercises.length;

  int get estimatedMinutes => todayPlan?.estimatedMinutes ?? 0;

  bool get isEmpty =>
      !_isLoading && _errorMessage == null && !isRestDay && todayExercises.isEmpty;

  // â”€â”€ Actions â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

  Future<void> load() async {
    if (_isLoading) return;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final results = await Future.wait<Object>([
        _programRepository.fetchProgram(),
        _exerciseRepository.fetchAll(),
      ]);

      final program = results[0] as WorkoutWeekPlan;
      final exercises = results[1] as List<Exercise>;

      _program = program;
      _exercisesById = {
        for (final exercise in exercises) exercise.id: exercise,
      };
    } catch (e) {
      _errorMessage = _friendlyError(e);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearError() {
    if (_errorMessage == null) return;
    _errorMessage = null;
    notifyListeners();
  }

  // â”€â”€ Helpers â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

  String _friendlyError(Object e) {
    if (kDebugMode) {
      return 'An error occurred while loading today\'s workout: $e';
    }
    return 'Something went wrong while loading today\'s workout. '
        'Please try again.';
  }
}
