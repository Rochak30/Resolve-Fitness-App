import 'package:flutter/foundation.dart';
import 'package:resolve/model/rep_tracker.dart';
import 'package:resolve/model/rep_tracker_stats.dart';
import 'package:resolve/repository/rep_tracker_repository.dart';
import 'package:resolve/repository/rep_tracker_repository_impl.dart';

class RepTrackerViewModel extends ChangeNotifier {
  final RepTrackerRepository _repository;
  final DateTime Function() _clock;

  RepTrackerViewModel({
    RepTrackerRepository? repository,
    DateTime Function()? clock,
  })  : _repository = repository ?? RepTrackerRepositoryImpl(),
        _clock = clock ?? DateTime.now;

  List<RepSession> _sessions = [];
  RepTrackerSettings _settings = RepTrackerSettings.defaults;
  bool _isLoading = false;
  bool _isLoaded = false;
  String? _errorMessage;

  bool get isLoading => _isLoading;

  bool get isLoaded => _isLoaded;

  String? get errorMessage => _errorMessage;

  RepTrackerSettings get settings => _settings;

  List<RepSession> get allSessions => List<RepSession>.unmodifiable(_sessions);

  bool get hasAnySessions => _sessions.isNotEmpty;

  int get restSeconds => _settings.restSeconds;

  int get totalRepsAll =>
      _sessions.fold<int>(0, (total, item) => total + item.totalReps);

  int dailyGoalFor(RepExerciseType type) => _settings.dailyGoalFor(type);

  RepTrackerStats statsFor(RepExerciseType type) =>
      RepTrackerStats.from(_sessions, type, now: _clock());

  RepTrackerOverview get overview =>
      RepTrackerOverview.from(_sessions, now: _clock());

  List<RepSession> sessionsFor(RepExerciseType type) => List<RepSession>.unmodifiable(
        _sessions.where((item) => item.type == type),
      );

  List<RepSession> recentSessions({int limit = 5}) =>
      List<RepSession>.unmodifiable(_sessions.take(limit));

  Future<void> load({bool force = false}) async {
    if (_isLoading) return;
    if (_isLoaded && !force) return;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final results = await Future.wait<Object>([
        _repository.fetchSessions(),
        _repository.loadSettings(),
      ]);
      final fetched = results[0] as List<RepSession>;
      final sorted = List<RepSession>.from(fetched)
        ..sort((a, b) => b.completedAt.compareTo(a.completedAt));
      _sessions = List<RepSession>.unmodifiable(sorted);
      _settings = results[1] as RepTrackerSettings;
      _isLoaded = true;
    } catch (error) {
      if (!_isLoaded) {
        _errorMessage = _friendlyError('load', error);
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> refresh() => load(force: true);

  Future<RepSessionOutcome?> saveSession({
    required RepExerciseType type,
    required List<RepSet> sets,
    required int durationSeconds,
    DateTime? completedAt,
  }) async {
    final validSets =
        sets.where((item) => item.reps > 0).toList(growable: false);
    if (validSets.isEmpty) {
      _errorMessage = 'Log at least one rep before finishing.';
      notifyListeners();
      return null;
    }

    final now = _clock();
    final sessionDate = completedAt ?? now;
    final prior = statsFor(type);
    final totalReps = validSets.fold<int>(0, (total, item) => total + item.reps);
    final bestSet = validSets.fold<int>(
      0,
      (best, item) => item.reps > best ? item.reps : best,
    );
    final goal = dailyGoalFor(type);
    final todayAfter = _sameDay(sessionDate, now)
        ? prior.todayReps + totalReps
        : prior.todayReps;
    final session = RepSession(
      id: '',
      type: type,
      sets: List<RepSet>.unmodifiable(validSets),
      durationSeconds: durationSeconds < 0 ? 0 : durationSeconds,
      completedAt: sessionDate,
    );

    _errorMessage = null;
    try {
      final saved = await _repository.saveSession(session);
      final updated = <RepSession>[
        saved,
        ..._sessions.where((item) => item.id != saved.id),
      ]..sort((a, b) => b.completedAt.compareTo(a.completedAt));
      _sessions = List<RepSession>.unmodifiable(updated);
      notifyListeners();
      return RepSessionOutcome(
        session: saved,
        isNewBestSet: bestSet > prior.personalBestSet,
        isNewBestSession: totalReps > prior.bestSessionReps,
        isGoalReached: todayAfter >= goal,
        todayReps: todayAfter,
        dailyGoal: goal,
      );
    } catch (error) {
      _errorMessage = _friendlyError('save', error);
      notifyListeners();
      return null;
    }
  }

  Future<bool> deleteSession(String sessionId) async {
    final previous = _sessions;
    _sessions = List<RepSession>.unmodifiable(
      _sessions.where((item) => item.id != sessionId),
    );
    _errorMessage = null;
    notifyListeners();

    try {
      await _repository.deleteSession(sessionId);
      return true;
    } catch (error) {
      _sessions = previous;
      _errorMessage = _friendlyError('delete', error);
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateDailyGoal(RepExerciseType type, int goal) async {
    final clamped = goal
        .clamp(RepTrackerSettings.minDailyGoal, RepTrackerSettings.maxDailyGoal)
        .toInt();
    if (clamped == dailyGoalFor(type)) return true;

    final previous = _settings;
    final updated = type == RepExerciseType.pullUp
        ? previous.copyWith(pullUpDailyGoal: clamped)
        : previous.copyWith(pushUpDailyGoal: clamped);
    _settings = updated;
    _errorMessage = null;
    notifyListeners();

    try {
      _settings = await _repository.saveSettings(updated);
      notifyListeners();
      return true;
    } catch (error) {
      _settings = previous;
      _errorMessage = _friendlyError('update', error);
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateRestSeconds(int seconds) async {
    final clamped = seconds
        .clamp(
          RepTrackerSettings.minRestSeconds,
          RepTrackerSettings.maxRestSeconds,
        )
        .toInt();
    if (clamped == _settings.restSeconds) return true;

    final previous = _settings;
    _settings = previous.copyWith(restSeconds: clamped);
    _errorMessage = null;
    notifyListeners();

    try {
      _settings = await _repository.saveSettings(_settings);
      notifyListeners();
      return true;
    } catch (error) {
      _settings = previous;
      _errorMessage = _friendlyError('update', error);
      notifyListeners();
      return false;
    }
  }

  void clearError() {
    if (_errorMessage == null) return;
    _errorMessage = null;
    notifyListeners();
  }

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  String _friendlyError(String operation, Object error) {
    if (kDebugMode) {
      return 'Could not $operation rep tracker data: $error';
    }
    return 'Something went wrong while trying to $operation rep tracker '
        'data. Please try again.';
  }
}
