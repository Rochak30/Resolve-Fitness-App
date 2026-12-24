import 'package:flutter/foundation.dart';
import 'package:resolve/model/calisthenics_program.dart';
import 'package:resolve/model/progressive_overload.dart';
import 'package:resolve/model/user_profile.dart';
import 'package:resolve/repository/calisthenics_repository.dart';
import 'package:resolve/repository/calisthenics_repository_impl.dart';

class CalisthenicsViewModel extends ChangeNotifier {
  final CalisthenicsRepository _repository;

  CalisthenicsViewModel({CalisthenicsRepository? repository})
      : _repository = repository ?? CalisthenicsRepositoryImpl();

  // ---------- State ----------
  List<CalisthenicsProgram> _allPrograms = [];
  Set<String> _favoriteIds = {};
  Set<String> _startedIds = {};
  List<CalisthenicsSessionLog> _logs = [];
  bool _isLoading = false;
  String? _errorMessage;

  CalisthenicsFocus? _selectedFocus;
  FitnessLevel? _selectedLevel;
  bool _favoritesOnly = false;
  bool _startedOnly = false;
  String _searchQuery = '';

  // ---------- Getters ----------
  List<CalisthenicsProgram> get allPrograms => List.unmodifiable(_allPrograms);
  Set<String> get favoriteIds => Set.unmodifiable(_favoriteIds);
  Set<String> get startedIds => Set.unmodifiable(_startedIds);
  List<CalisthenicsSessionLog> get logs => List.unmodifiable(_logs);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  CalisthenicsFocus? get selectedFocus => _selectedFocus;
  FitnessLevel? get selectedLevel => _selectedLevel;
  bool get favoritesOnly => _favoritesOnly;
  bool get startedOnly => _startedOnly;
  String get searchQuery => _searchQuery;

  int get totalProgramsCount => _allPrograms.length;
  int get startedCount => _startedIds.length;
  int get favoriteCount => _favoriteIds.length;

  bool get hasActiveFilters =>
      _selectedFocus != null ||
      _selectedLevel != null ||
      _favoritesOnly ||
      _startedOnly ||
      _searchQuery.trim().isNotEmpty;

  bool isFavorite(String programId) => _favoriteIds.contains(programId);

  bool isStarted(String programId) => _startedIds.contains(programId);

  List<CalisthenicsProgram> get filteredPrograms {
    final q = _searchQuery.trim().toLowerCase();
    final results = _allPrograms.where((program) {
      if (_favoritesOnly && !_favoriteIds.contains(program.id)) return false;
      if (_startedOnly && !_startedIds.contains(program.id)) return false;
      if (_selectedFocus != null && program.focus != _selectedFocus) {
        return false;
      }
      if (_selectedLevel != null && program.level != _selectedLevel) {
        return false;
      }
      if (q.isNotEmpty) {
        final haystack =
            '${program.title} ${program.subtitle} ${program.description} '
                    '${program.focus.label} ${program.goal.label} '
                    '${program.equipment.join(' ')} '
                    '${program.allExercises.map((e) => '${e.name} ${e.muscle}').join(' ')}'
                .toLowerCase();
        if (!haystack.contains(q)) return false;
      }
      return true;
    }).toList();
    return List.unmodifiable(results);
  }

  List<CalisthenicsProgram> programsForLevel(FitnessLevel level) =>
      List.unmodifiable(filteredPrograms.where((p) => p.level == level));

  // ---------- Volume tracking ----------
  /// Volume over every logged session.
  VolumeSummary get volumeSummary => VolumeSummary.fromLogs(_logs);

  /// Volume over the last 7 days (rolling window ending now).
  VolumeSummary get weeklyVolume {
    final cutoff = DateTime.now().subtract(const Duration(days: 7));
    return VolumeSummary.fromLogs(
      _logs.where((log) => !log.completedAt.isBefore(cutoff)).toList(),
    );
  }

  /// Total reps for each of the last 4 Monday-weeks, oldest first.
  List<int> get lastFourWeeksReps {
    final byWeek = VolumeSummary.repsByWeekStart(_logs);
    if (byWeek.isEmpty) return const [0, 0, 0, 0];
    final nowMonday = _mondayOf(DateTime.now());
    return List.generate(4, (i) {
      final weekStart = nowMonday.subtract(Duration(days: (3 - i) * 7));
      return byWeek[weekStart] ?? 0;
    });
  }

  int get sessionsThisWeek => weeklyVolume.sessions;

  /// Logged sets for one exercise, newest first.
  List<CalisthenicsSetLog> setsForExercise(String exerciseId) {
    final result = <CalisthenicsSetLog>[];
    for (final log in _logs) {
      result.addAll(log.sets.where((s) => s.exerciseId == exerciseId));
    }
    return List.unmodifiable(result);
  }

  // ---------- Progressive overload ----------
  OverloadSuggestion suggestionForExercise(CalisthenicsExercise exercise) {
    return ProgressiveOverloadEngine.suggestForExercise(
      exercise: exercise,
      history: _logs,
    );
  }

  List<OverloadSuggestion> suggestionsForProgram(CalisthenicsProgram program) {
    return ProgressiveOverloadEngine.suggestForProgram(program, _logs);
  }

  List<OverloadSuggestion> suggestionsForDay(
    CalisthenicsProgram program,
    CalisthenicsDay day,
  ) {
    return day.exercises
        .map((e) => suggestionForExercise(e))
        .toList(growable: false);
  }

  CalisthenicsPrescription prescriptionFor(
    CalisthenicsExercise exercise,
    int weekNumber, {
    int repsPerWeek = 2,
  }) {
    return ProgressiveOverloadEngine.schedulePrescription(
      exercise,
      weekNumber,
      repsPerWeek: repsPerWeek,
    );
  }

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
        _repository.loadStartedIds(),
        _repository.loadSessionLogs(),
      ]);
      _allPrograms = results[0] as List<CalisthenicsProgram>;
      _favoriteIds = Set<String>.from(results[1] as Set<String>);
      _startedIds = Set<String>.from(results[2] as Set<String>);
      _logs = results[3] as List<CalisthenicsSessionLog>;
    } catch (e) {
      _errorMessage = _friendlyError(e);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void toggleFocus(CalisthenicsFocus focus) {
    _selectedFocus = _selectedFocus == focus ? null : focus;
    notifyListeners();
  }

  void setLevel(FitnessLevel? level) {
    if (_selectedLevel == level) return;
    _selectedLevel = level;
    notifyListeners();
  }

  void toggleFavoritesOnly() {
    _favoritesOnly = !_favoritesOnly;
    notifyListeners();
  }

  void toggleStartedOnly() {
    _startedOnly = !_startedOnly;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    if (_searchQuery == query) return;
    _searchQuery = query;
    notifyListeners();
  }

  void clearFilters() {
    if (!hasActiveFilters) return;
    _selectedFocus = null;
    _selectedLevel = null;
    _favoritesOnly = false;
    _startedOnly = false;
    _searchQuery = '';
    notifyListeners();
  }

  Future<void> toggleFavorite(String programId) async {
    final previous = Set<String>.from(_favoriteIds);
    if (!_favoriteIds.remove(programId)) {
      _favoriteIds.add(programId);
    }
    notifyListeners();

    try {
      await _repository.saveFavoriteIds(_favoriteIds);
    } catch (_) {
      _favoriteIds = previous;
      notifyListeners();
    }
  }

  /// Enrolls the user in a program (or unenrolls when already started).
  Future<void> toggleStarted(String programId) async {
    final previous = Set<String>.from(_startedIds);
    if (!_startedIds.remove(programId)) {
      _startedIds.add(programId);
    }
    notifyListeners();

    try {
      await _repository.saveStartedIds(_startedIds);
    } catch (_) {
      _startedIds = previous;
      notifyListeners();
    }
  }

  /// Persists a logged session and refreshes volume + overload state.
  /// Returns the saved log (with its backend id when available).
  Future<CalisthenicsSessionLog> logSession(CalisthenicsSessionLog log) async {
    final saved = await _repository.logSession(log);
    _logs = [saved, ..._logs];
    if (saved.programId.isNotEmpty) {
      _startedIds.add(saved.programId);
    }
    notifyListeners();
    return saved;
  }

  /// Creates a user program in the backend and adds it to the list.
  Future<CalisthenicsProgram?> createCustomProgram(
    CalisthenicsProgram program,
  ) async {
    try {
      final saved = await _repository.createCustomProgram(program);
      _allPrograms = [..._allPrograms, saved]
        ..sort((a, b) => a.id.compareTo(b.id));
      notifyListeners();
      return saved;
    } catch (e) {
      _errorMessage = _friendlyError(e);
      notifyListeners();
      return null;
    }
  }

  Future<void> deleteCustomProgram(String programId) async {
    final previous = _allPrograms;
    _allPrograms = _allPrograms.where((p) => p.id != programId).toList();
    _favoriteIds.remove(programId);
    notifyListeners();

    try {
      await _repository.deleteCustomProgram(programId);
      await _repository.saveFavoriteIds(_favoriteIds);
    } catch (_) {
      _allPrograms = previous;
      notifyListeners();
    }
  }

  static DateTime _mondayOf(DateTime date) {
    final day = DateTime(date.year, date.month, date.day);
    return day.subtract(Duration(days: day.weekday - 1));
  }

  String _friendlyError(Object e) {
    if (kDebugMode) {
      return 'Could not load calisthenics programs: $e';
    }
    return 'Could not load calisthenics programs. Please try again.';
  }
}
