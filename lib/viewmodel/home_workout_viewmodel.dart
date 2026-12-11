import 'package:flutter/foundation.dart';
import 'package:resolve/model/home_workout.dart';
import 'package:resolve/repository/home_workout_repository.dart';
import 'package:resolve/repository/home_workout_repository_impl.dart';

class HomeWorkoutViewModel extends ChangeNotifier {
  final HomeWorkoutRepository _repository;

  HomeWorkoutViewModel({HomeWorkoutRepository? repository})
      : _repository = repository ?? HomeWorkoutRepositoryImpl();

  // ---------- State ----------
  List<HomeWorkout> _allWorkouts = [];
  Set<String> _favoriteIds = {};
  Set<String> _completedIds = {};
  bool _isLoading = false;
  String? _errorMessage;

  HomeWorkoutDurationFilter _durationFilter = HomeWorkoutDurationFilter.all;
  HomeWorkoutFocus? _selectedFocus;
  bool _favoritesOnly = false;

  // ---------- Getters ----------
  List<HomeWorkout> get allWorkouts => List.unmodifiable(_allWorkouts);
  Set<String> get favoriteIds => Set.unmodifiable(_favoriteIds);
  Set<String> get completedIds => Set.unmodifiable(_completedIds);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  HomeWorkoutDurationFilter get durationFilter => _durationFilter;
  HomeWorkoutFocus? get selectedFocus => _selectedFocus;
  bool get favoritesOnly => _favoritesOnly;

  int get totalSessionsCount => _allWorkouts.length;
  int get completedCount => _completedIds.length;

  String get durationRangeLabel {
    if (_allWorkouts.isEmpty) return '8–45m';
    int minMin = _allWorkouts.first.durationMinutes;
    int maxMin = _allWorkouts.first.durationMinutes;
    for (final w in _allWorkouts) {
      if (w.durationMinutes < minMin) minMin = w.durationMinutes;
      if (w.durationMinutes > maxMin) maxMin = w.durationMinutes;
    }
    return '$minMin–${maxMin}m';
  }

  bool get hasActiveFilters =>
      _durationFilter != HomeWorkoutDurationFilter.all ||
      _selectedFocus != null ||
      _favoritesOnly;

  bool isFavorite(String workoutId) => _favoriteIds.contains(workoutId);

  bool isCompleted(String workoutId) => _completedIds.contains(workoutId);

  List<HomeWorkout> get filteredWorkouts {
    final results = _allWorkouts.where((workout) {
      if (_favoritesOnly && !_favoriteIds.contains(workout.id)) {
        return false;
      }
      if (_selectedFocus != null && workout.focus != _selectedFocus) {
        return false;
      }
      switch (_durationFilter) {
        case HomeWorkoutDurationFilter.all:
          break;
        case HomeWorkoutDurationFilter.short:
          if (!workout.isShort) return false;
        case HomeWorkoutDurationFilter.long:
          if (!workout.isLong) return false;
      }
      return true;
    }).toList();

    return List.unmodifiable(results);
  }

  List<HomeWorkout> get shortWorkouts => List.unmodifiable(
        filteredWorkouts.where((w) => w.isShort),
      );

  List<HomeWorkout> get longWorkouts => List.unmodifiable(
        filteredWorkouts.where((w) => w.isLong),
      );

  List<HomeWorkout> get mediumWorkouts => List.unmodifiable(
        filteredWorkouts.where((w) => !w.isShort && !w.isLong),
      );

  // ---------- Actions ----------
  Future<void> load() async {
    if (_isLoading) return;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final results = await Future.wait([
        _repository.fetchAll(),
        _repository.loadFavoriteIds(),
        _repository.loadCompletedIds(),
      ]);
      _allWorkouts = results[0] as List<HomeWorkout>;
      _favoriteIds = Set<String>.from(results[1] as Set<String>);
      _completedIds = Set<String>.from(results[2] as Set<String>);
    } catch (e) {
      _errorMessage = _friendlyError(e);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void setDurationFilter(HomeWorkoutDurationFilter filter) {
    if (_durationFilter == filter) return;
    _durationFilter = filter;
    notifyListeners();
  }

  void toggleFocus(HomeWorkoutFocus focus) {
    _selectedFocus = _selectedFocus == focus ? null : focus;
    notifyListeners();
  }

  void toggleFavoritesOnly() {
    _favoritesOnly = !_favoritesOnly;
    notifyListeners();
  }

  void clearFilters() {
    if (!hasActiveFilters) return;
    _durationFilter = HomeWorkoutDurationFilter.all;
    _selectedFocus = null;
    _favoritesOnly = false;
    notifyListeners();
  }

  Future<void> toggleFavorite(String workoutId) async {
    final previous = Set<String>.from(_favoriteIds);
    if (!_favoriteIds.remove(workoutId)) {
      _favoriteIds.add(workoutId);
    }
    notifyListeners();

    try {
      await _repository.saveFavoriteIds(_favoriteIds);
    } catch (_) {
      _favoriteIds = previous;
      notifyListeners();
    }
  }

  Future<void> recordSessionCompletion({
    required HomeWorkout workout,
    required int durationSeconds,
    required int completedSets,
    required double totalVolume,
  }) async {
    _completedIds.add(workout.id);
    notifyListeners();

    try {
      await _repository.logCompletion(
        HomeWorkoutCompletionLog(
          workoutId: workout.id,
          title: workout.title,
          completedAt: DateTime.now(),
          durationSeconds: durationSeconds,
          completedSets: completedSets,
          totalVolume: totalVolume,
        ),
      );
    } catch (_) {
      // Keep local completion state updated even if storage fails.
    }
  }

  String _friendlyError(Object e) {
    if (kDebugMode) {
      return 'Could not load home workouts: $e';
    }
    return 'Could not load home workouts. Please try again.';
  }
}
