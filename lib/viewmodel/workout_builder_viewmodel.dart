// Owner: Rochak

import 'package:flutter/foundation.dart';
import 'package:resolve/model/exercise.dart';
import 'package:resolve/model/workout_template.dart';
import 'package:resolve/repository/exercise_repository.dart';
import 'package:resolve/repository/workout_template_repository.dart';

// Holds the workout being built, and the exercises the user can pick from.
class WorkoutBuilderViewModel extends ChangeNotifier {
  final WorkoutTemplateRepository _templateRepository;
  final ExerciseRepository _exerciseRepository;

  WorkoutBuilderViewModel({
    required WorkoutTemplateRepository templateRepository,
    required ExerciseRepository exerciseRepository,
  }) : _templateRepository = templateRepository,
       _exerciseRepository = exerciseRepository;

  // ---------- State of the workout being built ----------
  String _id = '';
  String _name = '';
  int _createdAt = 0;
  List<TemplateExercise> _exercises = [];
  bool _isSaving = false;
  String? _errorMessage;

  String get name => _name;
  List<TemplateExercise> get exercises => _exercises;
  bool get isSaving => _isSaving;
  String? get errorMessage => _errorMessage;
  bool get isEditing => _id.isNotEmpty;

  // A template needs a name and at least one exercise.
  bool get canSave => _name.trim().isNotEmpty && _exercises.isNotEmpty;

  // ---------- State of the exercise list ----------
  List<Exercise> _library = [];
  bool _isLibraryLoading = false;
  String? _libraryError;
  String _search = '';
  MuscleGroup? _muscleFilter;

  bool get isLibraryLoading => _isLibraryLoading;
  String? get libraryError => _libraryError;
  MuscleGroup? get muscleFilter => _muscleFilter;

  // The library, narrowed by the search words and the muscle chip.
  List<Exercise> get results {
    final String words = _search.trim().toLowerCase();
    return _library.where((exercise) {
      final bool matchesMuscle =
          _muscleFilter == null || exercise.muscleGroup == _muscleFilter;
      final bool matchesSearch =
          words.isEmpty || exercise.name.toLowerCase().contains(words);
      return matchesMuscle && matchesSearch;
    }).toList();
  }

  // ---------- Start a new workout, or edit a saved one ----------
  void start([WorkoutTemplate? template]) {
    _id = template?.id ?? '';
    _name = template?.name ?? '';
    _createdAt = template?.createdAt ?? 0;
    _exercises = List<TemplateExercise>.from(template?.exercises ?? []);
    _isSaving = false;
    _errorMessage = null;
    _search = '';
    _muscleFilter = null;
    notifyListeners();
  }

  void setName(String value) {
    _name = value;
    notifyListeners();
  }

  // ---------- Add, remove and reorder exercises ----------
  bool isAdded(String exerciseId) {
    return _exercises.any((exercise) => exercise.exerciseId == exerciseId);
  }

  void addExercise(Exercise exercise) {
    if (isAdded(exercise.id)) return;
    _exercises = [
      ..._exercises,
      TemplateExercise(
        exerciseId: exercise.id,
        name: exercise.name,
        muscle: exercise.muscleGroup.label,
        equipment: exercise.equipment.label,
        category: exercise.category.label,
        kg: exercise.equipment == Equipment.bodyweight ? 0 : 20,
      ),
    ];
    notifyListeners();
  }

  void removeExercise(String exerciseId) {
    _exercises = _exercises
        .where((exercise) => exercise.exerciseId != exerciseId)
        .toList();
    notifyListeners();
  }

  // newIndex is where the exercise ends up once it has been taken out.
  void moveExercise(int oldIndex, int newIndex) {
    if (oldIndex < 0 || oldIndex >= _exercises.length) return;
    if (newIndex < 0 || newIndex >= _exercises.length) return;

    final List<TemplateExercise> moved = List.of(_exercises);
    final TemplateExercise item = moved.removeAt(oldIndex);
    moved.insert(newIndex, item);
    _exercises = moved;
    notifyListeners();
  }

  // ---------- Change sets, reps, weight and rest ----------
  void changeSets(String exerciseId, int change) {
    _update(
      exerciseId,
      (exercise) =>
          exercise.copyWith(sets: (exercise.sets + change).clamp(1, 10)),
    );
  }

  void changeReps(String exerciseId, int change) {
    _update(
      exerciseId,
      (exercise) =>
          exercise.copyWith(reps: (exercise.reps + change).clamp(1, 50)),
    );
  }

  void changeKg(String exerciseId, double change) {
    _update(
      exerciseId,
      (exercise) =>
          exercise.copyWith(kg: (exercise.kg + change).clamp(0.0, 500.0)),
    );
  }

  void changeRest(String exerciseId, int change) {
    _update(
      exerciseId,
      (exercise) => exercise.copyWith(
        restSeconds: (exercise.restSeconds + change).clamp(0, 300),
      ),
    );
  }

  void _update(
    String exerciseId,
    TemplateExercise Function(TemplateExercise exercise) change,
  ) {
    _exercises = _exercises
        .map(
          (exercise) =>
              exercise.exerciseId == exerciseId ? change(exercise) : exercise,
        )
        .toList();
    notifyListeners();
  }

  // ---------- Save ----------
  Future<bool> save() async {
    if (!canSave || _isSaving) return false;

    _isSaving = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _templateRepository.saveTemplate(
        WorkoutTemplate(
          id: _id,
          name: _name.trim(),
          exercises: _exercises,
          createdAt: _createdAt == 0
              ? DateTime.now().millisecondsSinceEpoch
              : _createdAt,
        ),
      );
      return true;
    } catch (e) {
      _errorMessage = 'Could not save the template. Please try again.';
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  // ---------- Exercise list ----------
  Future<void> loadLibrary() async {
    if (_isLibraryLoading) return;

    _isLibraryLoading = true;
    _libraryError = null;
    notifyListeners();

    try {
      _library = await _exerciseRepository.fetchAll();
    } catch (e) {
      _libraryError = 'Could not load the exercises. Please try again.';
    } finally {
      _isLibraryLoading = false;
      notifyListeners();
    }
  }

  void setSearch(String value) {
    _search = value;
    notifyListeners();
  }

  // Picking the chip that is already picked shows every muscle again.
  void setMuscleFilter(MuscleGroup? muscle) {
    _muscleFilter = muscle == _muscleFilter ? null : muscle;
    notifyListeners();
  }
}
