

import 'package:flutter/foundation.dart';

import '../model/exercise.dart';
import '../repository/exercise_repository.dart';

class ExerciseViewModel extends ChangeNotifier {
  final ExerciseRepository _repository;

  ExerciseViewModel({ExerciseRepository? repository})
      : _repository = repository ?? ExerciseRepository();

  // ── State ──────────────────────────────────────────────────────────────────

  List<Exercise> _allExercises = [];
  bool _isLoading = false;
  String? _errorMessage;

  String _searchQuery = '';
  final Set<MuscleGroup> _selectedMuscles = {};
  final Set<Equipment> _selectedEquipment = {};
  final Set<ExerciseCategory> _selectedCategories = {};
  bool _showAllEquipment = false;


  final Set<Equipment> _myEquipment = {
    Equipment.dumbbell,
    Equipment.bodyweight,
  };

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  String get searchQuery => _searchQuery;
  Set<MuscleGroup> get selectedMuscles => Set.unmodifiable(_selectedMuscles);
  Set<Equipment> get selectedEquipment => Set.unmodifiable(_selectedEquipment);
  Set<ExerciseCategory> get selectedCategories =>
      Set.unmodifiable(_selectedCategories);
  bool get showAllEquipment => _showAllEquipment;
  Set<Equipment> get myEquipment => Set.unmodifiable(_myEquipment);

  bool get hasActiveFilters =>
      _searchQuery.trim().isNotEmpty ||
      _selectedMuscles.isNotEmpty ||
      _selectedEquipment.isNotEmpty ||
      _selectedCategories.isNotEmpty;

  List<Exercise> get filteredExercises {
    final normalizedQuery = _searchQuery.trim().toLowerCase();
    final results = _allExercises.where((exercise) {
      if (!_matchesSearchAndChips(exercise, normalizedQuery)) return false;
      if (!_showAllEquipment && !_isEquipmentAvailable(exercise.equipment)) {
        return false;
      }
      return true;
    }).toList();

    results.sort((a, b) {
      final cmp = a.name.toLowerCase().compareTo(b.name.toLowerCase());
      return cmp != 0 ? cmp : a.name.compareTo(b.name);
    });

    return List.unmodifiable(results);
  }

  int get hiddenByEquipmentCount {
    if (_showAllEquipment) return 0;

    final normalizedQuery = _searchQuery.trim().toLowerCase();
    int count = 0;
    for (final exercise in _allExercises) {
      if (_matchesSearchAndChips(exercise, normalizedQuery) &&
          !_isEquipmentAvailable(exercise.equipment)) {
        count++;
      }
    }
    return count;
  }

  // ── Actions ────────────────────────────────────────────────────────────────

  Future<void> load() async {
    if (_isLoading) return;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _allExercises = await _repository.fetchAll();
    } catch (e) {
      _errorMessage = _friendlyError(e);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void setSearch(String value) {
    if (_searchQuery == value) return;
    _searchQuery = value;
    notifyListeners();
  }

  void toggleMuscle(MuscleGroup m) {
    if (!_selectedMuscles.remove(m)) {
      _selectedMuscles.add(m);
    }
    notifyListeners();
  }

  void toggleEquipment(Equipment e) {
    if (!_selectedEquipment.remove(e)) {
      _selectedEquipment.add(e);
    }
    notifyListeners();
  }

  void toggleCategory(ExerciseCategory c) {
    if (!_selectedCategories.remove(c)) {
      _selectedCategories.add(c);
    }
    notifyListeners();
  }

  void setShowAllEquipment(bool value) {
    if (_showAllEquipment == value) return;
    _showAllEquipment = value;
    notifyListeners();
  }

  void clearFilters() {
    if (!hasActiveFilters && _searchQuery.isEmpty) return;
    _searchQuery = '';
    _selectedMuscles.clear();
    _selectedEquipment.clear();
    _selectedCategories.clear();
    notifyListeners();
  }

  // ── Helpers ────────────────────────────────────────────────────────────────

  bool _matchesSearchAndChips(Exercise exercise, String normalizedQuery) {
    if (normalizedQuery.isNotEmpty &&
        !exercise.name.toLowerCase().contains(normalizedQuery)) {
      return false;
    }
    if (_selectedMuscles.isNotEmpty &&
        !_selectedMuscles.contains(exercise.muscleGroup)) {
      return false;
    }
    if (_selectedEquipment.isNotEmpty &&
        !_selectedEquipment.contains(exercise.equipment)) {
      return false;
    }
    if (_selectedCategories.isNotEmpty &&
        !_selectedCategories.contains(exercise.category)) {
      return false;
    }
    return true;
  }

  bool _isEquipmentAvailable(Equipment equipment) {
    if (equipment == Equipment.bodyweight) return true;
    return _myEquipment.contains(equipment);
  }

  String _friendlyError(Object e) {
    if (kDebugMode) {
      return 'An error occurred while loading exercises: $e';
    }
    return 'Something went wrong while loading exercises. Please try again.';
  }
}
