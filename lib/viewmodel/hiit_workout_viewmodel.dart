import 'package:flutter/foundation.dart';
import 'package:resolve/model/hiit_workout.dart';
import 'package:resolve/repository/hiit_workout_repository.dart';
import 'package:resolve/repository/hiit_workout_repository_impl.dart';

class HiitWorkoutViewModel extends ChangeNotifier {
  final HiitWorkoutRepository _repository;

  HiitWorkoutViewModel({HiitWorkoutRepository? repository})
    : _repository = repository ?? HiitWorkoutRepositoryImpl();

  // ---------- State ----------
  List<HiitWorkout> _allWorkouts = [];
  Set<String> _favoriteIds = {};
  Set<String> _completedIds = {};
  List<HiitWorkoutCompletionLog> _logs = [];
  bool _isLoading = false;
  String? _errorMessage;

  HiitDurationFilter _durationFilter = HiitDurationFilter.all;
  HiitCategory? _selectedCategory;
  bool _favoritesOnly = false;
  bool _mineOnly = false;
  String _searchQuery = '';

  // ---------- Getters ----------
  List<HiitWorkout> get allWorkouts => List.unmodifiable(_allWorkouts);
  Set<String> get favoriteIds => Set.unmodifiable(_favoriteIds);
  Set<String> get completedIds => Set.unmodifiable(_completedIds);
  List<HiitWorkoutCompletionLog> get logs => List.unmodifiable(_logs);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  HiitDurationFilter get durationFilter => _durationFilter;
  HiitCategory? get selectedCategory => _selectedCategory;
  bool get favoritesOnly => _favoritesOnly;
  bool get mineOnly => _mineOnly;
  String get searchQuery => _searchQuery;

  int get totalSessionsCount => _allWorkouts.length;
  int get completedCount => _completedIds.length;
  int get customCount => _allWorkouts.where((w) => w.isCustom).length;

  String get durationRangeLabel {
    if (_allWorkouts.isEmpty) return '12–35m';
    int minMin = _allWorkouts.first.durationMinutes;
    int maxMin = _allWorkouts.first.durationMinutes;
    for (final w in _allWorkouts) {
      if (w.durationMinutes < minMin) minMin = w.durationMinutes;
      if (w.durationMinutes > maxMin) maxMin = w.durationMinutes;
    }
    return '$minMin–${maxMin}m';
  }

  bool get hasActiveFilters =>
      _durationFilter != HiitDurationFilter.all ||
      _selectedCategory != null ||
      _favoritesOnly ||
      _mineOnly ||
      _searchQuery.trim().isNotEmpty;

  bool isFavorite(String workoutId) => _favoriteIds.contains(workoutId);

  bool isCompleted(String workoutId) => _completedIds.contains(workoutId);

  List<HiitWorkout> get filteredWorkouts {
    final q = _searchQuery.trim().toLowerCase();
    final results = _allWorkouts.where((workout) {
      if (_favoritesOnly && !_favoriteIds.contains(workout.id)) {
        return false;
      }
      if (_mineOnly && !workout.isCustom) return false;
      if (_selectedCategory != null && workout.category != _selectedCategory) {
        return false;
      }
      switch (_durationFilter) {
        case HiitDurationFilter.all:
          break;
        case HiitDurationFilter.short:
          if (!workout.isShort) return false;
        case HiitDurationFilter.long:
          if (!workout.isLong) return false;
      }
      if (q.isNotEmpty) {
        final haystack =
            '${workout.title} ${workout.subtitle} ${workout.category.label} '
                    '${workout.equipment.join(' ')} '
                    '${workout.exercises.map((e) => e.name).join(' ')}'
                .toLowerCase();
        if (!haystack.contains(q)) return false;
      }
      return true;
    }).toList();

    return List.unmodifiable(results);
  }

  List<HiitWorkout> workoutsFor(HiitCategory category) =>
      List.unmodifiable(filteredWorkouts.where((w) => w.category == category));

  // ---------- Actions ----------
  Future<void> load() async {
    if (_isLoading) return;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final results = await Future.wait<dynamic>([
        _repository.fetchAll(),
        _repository.loadFavoriteIds(),
        _repository.loadCompletedIds(),
        _repository.loadCompletionLogs(),
      ]);
      _allWorkouts = results[0] as List<HiitWorkout>;
      _favoriteIds = Set<String>.from(results[1] as Set<String>);
      _completedIds = Set<String>.from(results[2] as Set<String>);
      _logs = results[3] as List<HiitWorkoutCompletionLog>;
    } catch (e) {
      _errorMessage = _friendlyError(e);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void setDurationFilter(HiitDurationFilter filter) {
    if (_durationFilter == filter) return;
    _durationFilter = filter;
    notifyListeners();
  }

  void toggleCategory(HiitCategory category) {
    _selectedCategory = _selectedCategory == category ? null : category;
    notifyListeners();
  }

  void toggleFavoritesOnly() {
    _favoritesOnly = !_favoritesOnly;
    notifyListeners();
  }

  void toggleMineOnly() {
    _mineOnly = !_mineOnly;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    if (_searchQuery == query) return;
    _searchQuery = query;
    notifyListeners();
  }

  void clearFilters() {
    if (!hasActiveFilters) return;
    _durationFilter = HiitDurationFilter.all;
    _selectedCategory = null;
    _favoritesOnly = false;
    _mineOnly = false;
    _searchQuery = '';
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

  /// Creates a user workout in the database and adds it to the list.
  /// Returns the saved workout, or null if validation/storage failed.
  Future<HiitWorkout?> createCustomWorkout(HiitWorkout workout) async {
    try {
      final saved = await _repository.createCustomWorkout(workout);
      _allWorkouts = [..._allWorkouts, saved]
        ..sort((a, b) => a.id.compareTo(b.id));
      notifyListeners();
      return saved;
    } catch (e) {
      _errorMessage = _friendlyError(e);
      notifyListeners();
      return null;
    }
  }

  Future<void> deleteCustomWorkout(String workoutId) async {
    final previous = _allWorkouts;
    _allWorkouts = _allWorkouts.where((w) => w.id != workoutId).toList();
    _favoriteIds.remove(workoutId);
    notifyListeners();

    try {
      await _repository.deleteCustomWorkout(workoutId);
      await _repository.saveFavoriteIds(_favoriteIds);
    } catch (_) {
      _allWorkouts = previous;
      notifyListeners();
    }
  }

  Future<void> recordSessionCompletion({
    required HiitWorkout workout,
    required int durationSeconds,
    required int completedSets,
    required double totalVolume,
  }) async {
    _completedIds.add(workout.id);
    notifyListeners();

    try {
      final log = HiitWorkoutCompletionLog(
        workoutId: workout.id,
        title: workout.title,
        category: workout.category.name,
        completedAt: DateTime.now(),
        durationSeconds: durationSeconds,
        completedSets: completedSets,
        totalVolume: totalVolume,
      );
      _logs = [log, ..._logs];
      if (_logs.length > 50) _logs.removeRange(50, _logs.length);
      await _repository.logCompletion(log);
    } catch (_) {
      // Keep local completion state updated even if storage fails.
    }
  }

  String _friendlyError(Object e) {
    if (kDebugMode) {
      return 'Could not load HIIT workouts: $e';
    }
    return 'Could not load HIIT workouts. Please try again.';
  }
}
