import 'package:flutter/foundation.dart';
import 'package:resolve/model/running_program.dart';
import 'package:resolve/model/running_progress.dart';
import 'package:resolve/model/user_profile.dart';
import 'package:resolve/repository/running_program_repository.dart';
import 'package:resolve/repository/running_program_repository_impl.dart';

class RunningProgramsViewModel extends ChangeNotifier {
  final RunningProgramRepository _repository;

  RunningProgramsViewModel({RunningProgramRepository? repository})
    : _repository = repository ?? RunningProgramRepositoryImpl();

  // ---------- State ----------
  List<RunningProgram> _programs = [];
  String? _activeProgramId;
  Map<String, RunningProgress> _progressByProgram = {};
  FitnessLevel? _selectedLevel;
  bool _isLoading = false;
  bool _hasLoaded = false;
  bool _requiresSignIn = false;
  bool _isActionBusy = false;
  String? _errorMessage;
  String? _actionError;
  final Set<String> _busySessions = {};

  // ---------- Getters ----------
  List<RunningProgram> get programs => List.unmodifiable(_programs);
  FitnessLevel? get selectedLevel => _selectedLevel;
  bool get isLoading => _isLoading;
  bool get hasLoaded => _hasLoaded;
  bool get requiresSignIn => _requiresSignIn;
  bool get isActionBusy => _isActionBusy;
  String? get errorMessage => _errorMessage;
  String? get actionError => _actionError;
  String? get currentUserId => _repository.currentUserId;
  String? get activeProgramId => _activeProgramId;

  List<RunningProgram> get filteredPrograms {
    final level = _selectedLevel;
    if (level == null) return programs;
    return List.unmodifiable(
      _programs.where((program) => program.level == level),
    );
  }

  RunningProgram? get activeProgram => programById(_activeProgramId);

  RunningProgram? programById(String? programId) {
    if (programId == null) return null;
    for (final program in _programs) {
      if (program.id == programId) return program;
    }
    return null;
  }

  RunningProgress? progressFor(String programId) =>
      _progressByProgram[programId];

  bool isActive(String programId) => _activeProgramId == programId;

  bool isCompleted(String programId, String sessionKey) =>
      _progressByProgram[programId]?.isCompleted(sessionKey) ?? false;

  int completedCount(String programId) =>
      _progressByProgram[programId]?.completedCount ?? 0;

  int totalSessions(String programId) =>
      programById(programId)?.totalSessions ?? 0;

  double progressRatio(String programId) {
    final total = totalSessions(programId);
    if (total == 0) return 0;
    return completedCount(programId) / total;
  }

  bool isSessionBusy(String programId, String sessionKey) =>
      _busySessions.contains('$programId|$sessionKey');

  /// First week that still has an incomplete training day (or the last week).
  int currentWeekNumber(RunningProgram program) {
    for (final week in program.schedule) {
      for (final day in week.days) {
        if (day.isRestDay) continue;
        final key = RunningProgram.sessionKey(week.weekNumber, day.dayOfWeek);
        if (!isCompleted(program.id, key)) return week.weekNumber;
      }
    }
    return program.schedule.isEmpty ? 1 : program.schedule.last.weekNumber;
  }

  /// Key of the next incomplete training day, or null when all are done.
  String? nextSessionKey(RunningProgram program) {
    for (final week in program.schedule) {
      for (final day in week.days) {
        if (day.isRestDay) continue;
        final key = RunningProgram.sessionKey(week.weekNumber, day.dayOfWeek);
        if (!isCompleted(program.id, key)) return key;
      }
    }
    return null;
  }

  // ---------- Load ----------
  Future<void> load() async {
    if (_isLoading) return;
    _isLoading = true;
    _errorMessage = null;
    _requiresSignIn = false;
    notifyListeners();

    try {
      final snapshot = await _repository.load();
      _applySnapshot(snapshot);
    } on RunningAuthRequiredException {
      _requiresSignIn = true;
      _hasLoaded = true;
      _programs = [];
      _activeProgramId = null;
      _progressByProgram = {};
    } catch (_) {
      _errorMessage =
          'Could not load running programs. Check your connection and try again.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void selectLevel(FitnessLevel? level) {
    if (_selectedLevel == level) return;
    _selectedLevel = level;
    notifyListeners();
  }

  void clearActionError() {
    if (_actionError == null) return;
    _actionError = null;
    notifyListeners();
  }

  // ---------- Actions ----------
  Future<bool> startProgram(String programId) async {
    if (_isActionBusy) return false;
    _isActionBusy = true;
    _actionError = null;
    notifyListeners();

    try {
      await _repository.startProgram(programId);
      _activeProgramId = programId;
      final snapshot = await _tryFetchSnapshot();
      if (snapshot != null) _applySnapshot(snapshot);
      return true;
    } on RunningAuthRequiredException {
      _requiresSignIn = true;
      return false;
    } on RunningProgramException catch (e) {
      _actionError = e.message;
      return false;
    } catch (_) {
      _actionError = 'Could not start the program. Please try again.';
      return false;
    } finally {
      _isActionBusy = false;
      notifyListeners();
    }
  }

  Future<bool> leaveProgram() async {
    if (_isActionBusy) return false;
    _isActionBusy = true;
    _actionError = null;
    notifyListeners();

    try {
      await _repository.leaveProgram();
      _activeProgramId = null;
      final snapshot = await _tryFetchSnapshot();
      if (snapshot != null) _applySnapshot(snapshot);
      return true;
    } on RunningAuthRequiredException {
      _requiresSignIn = true;
      return false;
    } on RunningProgramException catch (e) {
      _actionError = e.message;
      return false;
    } catch (_) {
      _actionError = 'Could not leave the program. Please try again.';
      return false;
    } finally {
      _isActionBusy = false;
      notifyListeners();
    }
  }

  Future<bool> setSessionCompleted({
    required String programId,
    required String sessionKey,
    required bool completed,
  }) async {
    final busyKey = '$programId|$sessionKey';
    if (_busySessions.contains(busyKey)) return false;
    _busySessions.add(busyKey);
    _actionError = null;
    notifyListeners();

    try {
      final updated = await _repository.setSessionCompleted(
        programId: programId,
        sessionKey: sessionKey,
        completed: completed,
      );
      _progressByProgram = Map.unmodifiable({
        ..._progressByProgram,
        programId: updated,
      });
      return true;
    } on RunningAuthRequiredException {
      _requiresSignIn = true;
      return false;
    } on RunningProgramException catch (e) {
      _actionError = e.message;
      return false;
    } catch (_) {
      _actionError = 'Could not save your progress. Please try again.';
      return false;
    } finally {
      _busySessions.remove(busyKey);
      notifyListeners();
    }
  }

  // ---------- Helpers ----------
  void _applySnapshot(RunningProgramsSnapshot snapshot) {
    _programs = List.unmodifiable(snapshot.programs);
    _activeProgramId = snapshot.activeProgramId;
    _progressByProgram = Map.unmodifiable(
      Map<String, RunningProgress>.from(snapshot.progressByProgram),
    );
    _hasLoaded = true;
    _requiresSignIn = false;
    _errorMessage = null;
  }

  Future<RunningProgramsSnapshot?> _tryFetchSnapshot() async {
    try {
      return await _repository.load();
    } catch (_) {
      return null;
    }
  }
}
