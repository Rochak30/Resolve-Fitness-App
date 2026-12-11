// Owner: Rochak

import 'package:flutter/foundation.dart';
import 'package:resolve/model/workout_exercise.dart';
import 'package:resolve/model/workout_session.dart';
import 'package:resolve/repository/workout_repository.dart';

// Keeps track of the workout the user is doing right now.
class WorkoutViewModel extends ChangeNotifier {
  final WorkoutRepository _repository;

  WorkoutViewModel({required WorkoutRepository repository})
    : _repository = repository;

  // ---------- State ----------
  WorkoutSession? _session;
  bool _isLoading = false;
  String? _errorMessage;
  bool _isFinished = false;
  int _exerciseIndex = 0;

  // What is typed into the current set.
  double _kg = 0;
  int _reps = 0;
  int _rpe = 8;

  // One list of logged sets for each exercise.
  List<List<SetLog>> _logs = [];

  WorkoutSession? get session => _session;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isFinished => _isFinished;
  int get exerciseIndex => _exerciseIndex;
  double get kg => _kg;
  int get reps => _reps;
  int get rpe => _rpe;

  WorkoutExercise? get exercise {
    final exercises = _session?.exercises;
    if (exercises == null || exercises.isEmpty) return null;
    if (_exerciseIndex < 0 || _exerciseIndex >= exercises.length) return null;
    return exercises[_exerciseIndex];
  }

  WorkoutExercise? get nextExercise {
    final exercises = _session?.exercises ?? [];
    if (_exerciseIndex + 1 >= exercises.length) return null;
    return exercises[_exerciseIndex + 1];
  }

  List<SetLog> get currentLogs => _logs.isEmpty ? [] : _logs[_exerciseIndex];

  int get currentSet => currentLogs.length + 1;

  int get completedSets {
    int count = 0;
    for (final sets in _logs) {
      count += sets.length;
    }
    return count;
  }

  int get totalSets {
    int count = 0;
    for (final item in _session?.exercises ?? <WorkoutExercise>[]) {
      count += item.sets;
    }
    return count;
  }

  int get percentComplete {
    if (totalSets == 0) return 0;
    return (completedSets * 100 / totalSets).round();
  }

  // Total weight lifted: kg x reps, added up over every set.
  double get totalVolume {
    double total = 0;
    for (final sets in _logs) {
      for (final set in sets) {
        total += set.kg * set.reps;
      }
    }
    return total;
  }

  // ---------- Actions ----------
<<<<<<< HEAD
  // Opens the chosen workout. With none chosen, it opens today's workout.
  Future<void> load([WorkoutSession? chosen]) async {
=======
  void loadSession(WorkoutSession session) {
    _isLoading = false;
    _errorMessage = null;
    _session = session;
    _logs = List.generate(session.exercises.length, (_) => <SetLog>[]);
    _exerciseIndex = 0;
    _isFinished = session.exercises.isEmpty;
    if (session.exercises.isNotEmpty) {
      _fillTarget();
    }
    notifyListeners();
  }

  Future<void> load() async {
>>>>>>> 130c49b8d98ea6db91faa38f1245ef787926b31b
    if (_isLoading) return;

    _isLoading = true;
    _errorMessage = null;
    _session = null;
    _logs = [];
    _exerciseIndex = 0;
    _isFinished = false;
    notifyListeners();

    try {
      final session = chosen ?? await _repository.getTodayWorkout();
      _session = session;
      _logs = List.generate(session.exercises.length, (_) => <SetLog>[]);
      _fillTarget();
    } catch (e) {
      _errorMessage = 'Could not load your workout. Please try again.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void changeKg(double amount) {
    _kg = (_kg + amount).clamp(0, 500).toDouble();
    notifyListeners();
  }

  void changeReps(int amount) {
    _reps = (_reps + amount).clamp(1, 100).toInt();
    notifyListeners();
  }

  void selectRpe(int value) {
    _rpe = value;
    notifyListeners();
  }

  // Saves the current set. After the last set, moves to the next exercise.
  void logSet() {
    final current = exercise;
    if (current == null || _isFinished) return;

    _logs[_exerciseIndex].add(SetLog(kg: _kg, reps: _reps, rpe: _rpe));
    if (_logs[_exerciseIndex].length >= current.sets) _moveOn();
    notifyListeners();
  }

  void skipExercise() {
    if (_session == null || _isFinished) return;

    _moveOn();
    notifyListeners();
  }

  // ---------- Helpers ----------
  void _moveOn() {
    if (_exerciseIndex + 1 >= _session!.exercises.length) {
      _isFinished = true;
      return;
    }
    _exerciseIndex++;
    _fillTarget();
  }

  // Each new exercise starts with its target already filled in.
  void _fillTarget() {
    _kg = exercise!.targetKg;
    _reps = exercise!.targetReps;
    _rpe = 8;
  }
}
