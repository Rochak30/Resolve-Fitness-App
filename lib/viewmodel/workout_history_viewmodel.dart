import 'package:flutter/foundation.dart';
import 'package:resolve/model/completed_workout.dart';
import 'package:resolve/model/training_preferences.dart';
import 'package:resolve/repository/workout_history_repository.dart';

class WorkoutHistoryViewModel extends ChangeNotifier {
  final WorkoutHistoryRepository _repository;

  WorkoutHistoryViewModel({WorkoutHistoryRepository? repository})
      : _repository = repository ?? WorkoutHistoryRepository();



  List<CompletedWorkout> _allWorkouts = [];
  bool _isLoading = false;
  String? _errorMessage;
  bool _notSignedIn = false;

  TrainingType? _selectedTrainingType;
  DateTime? _selectedDate;



  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get notSignedIn => _notSignedIn;

  TrainingType? get selectedTrainingType => _selectedTrainingType;
  DateTime? get selectedDate => _selectedDate;

  int get totalWorkouts => _allWorkouts.length;

  int get totalDurationSeconds => _allWorkouts.fold<int>(
        0,
        (sum, workout) => sum + workout.durationSeconds,
      );

  bool get hasFilters =>
      _selectedTrainingType != null || _selectedDate != null;

  bool get isEmpty =>
      !_isLoading &&
      !_notSignedIn &&
      _errorMessage == null &&
      _allWorkouts.isEmpty;

  bool get noResults =>
      !_isLoading &&
      !_notSignedIn &&
      _errorMessage == null &&
      _allWorkouts.isNotEmpty &&
      workouts.isEmpty;

  List<CompletedWorkout> get workouts {
    final results = _allWorkouts.where((workout) {
      if (_selectedTrainingType != null &&
          workout.trainingType != _selectedTrainingType) {
        return false;
      }
      final filterDate = _selectedDate;
      if (filterDate != null && !_isSameCalendarDay(workout.date, filterDate)) {
        return false;
      }
      return true;
    }).toList()
      ..sort((a, b) => b.date.compareTo(a.date));

    return List.unmodifiable(results);
  }

  Map<DateTime, List<CompletedWorkout>> get groupedByDate {
    final Map<DateTime, List<CompletedWorkout>> grouped = {};
    for (final workout in workouts) {
      final dayKey = DateTime(
        workout.date.year,
        workout.date.month,
        workout.date.day,
      );
      grouped.putIfAbsent(dayKey, () => <CompletedWorkout>[]).add(workout);
    }

    return Map.unmodifiable({
      for (final entry in grouped.entries)
        entry.key: List<CompletedWorkout>.unmodifiable(entry.value),
    });
  }

  

  Future<void> load() async {
    if (_isLoading) return;

    _isLoading = true;
    _errorMessage = null;
    _notSignedIn = false;
    notifyListeners();

    try {
      final fetched = await _repository.fetchAll();
      _allWorkouts = List<CompletedWorkout>.from(fetched)
        ..sort((a, b) => b.date.compareTo(a.date));
    } catch (e) {
      if (_isNotSignedInError(e)) {
        _allWorkouts = [];
        _notSignedIn = true;
        _errorMessage = 'Please log in to view your workout history.';
      } else {
        _errorMessage = _friendlyError('loading', e);
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> saveCompleted(CompletedWorkout workout) async {
    _errorMessage = null;
    _notSignedIn = false;
    notifyListeners();

    try {
      final saved = await _repository.save(workout);
      _allWorkouts = [saved, ..._allWorkouts]
        ..sort((a, b) => b.date.compareTo(a.date));
    } catch (e) {
      if (_isNotSignedInError(e)) {
        _notSignedIn = true;
        _errorMessage = 'Please log in to save your workout history.';
      } else {
        _errorMessage = _friendlyError('saving', e);
      }
    } finally {
      notifyListeners();
    }
  }

  void selectTrainingType(TrainingType? type) {
    if (_selectedTrainingType == type) return;
    _selectedTrainingType = type;
    notifyListeners();
  }

  void selectDate(DateTime? date) {
    final normalized =
        date == null ? null : DateTime(date.year, date.month, date.day);
    if (_selectedDate == normalized) return;
    _selectedDate = normalized;
    notifyListeners();
  }

  void clearFilters() {
    if (!hasFilters) return;
    _selectedTrainingType = null;
    _selectedDate = null;
    notifyListeners();
  }

  void clearError() {
    if (_errorMessage == null && !_notSignedIn) return;
    _errorMessage = null;
    _notSignedIn = false;
    notifyListeners();
  }

  

  bool _isSameCalendarDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  bool _isNotSignedInError(Object error) {
    if (error is NotSignedInException) return true;
    return error.toString().toLowerCase().contains('not signed in');
  }

  String _friendlyError(String operation, Object e) {
    if (kDebugMode) {
      return 'An error occurred while $operation workout history: $e';
    }
    return 'Something went wrong while $operation your workout history. '
        'Please try again.';
  }
}
