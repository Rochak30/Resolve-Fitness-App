import 'package:flutter/foundation.dart';
import 'package:resolve/core/run_calculator.dart';
import 'package:resolve/model/completed_run.dart';
import 'package:resolve/repository/run_repository.dart';

class RunHistoryViewModel extends ChangeNotifier {
  final RunRepository _repository;

  RunHistoryViewModel({RunRepository? repository})
      : _repository = repository ?? RunRepository();

  // ── State ───

  List<CompletedRun> _runs = [];
  bool _isLoading = false;
  String? _errorMessage;
  bool _notSignedIn = false;

  // ── Getters ───

  List<CompletedRun> get runs => List.unmodifiable(_runs);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get notSignedIn => _notSignedIn;

  int get totalRuns => _runs.length;

  double get totalDistanceMeters => _runs.fold<double>(
        0.0,
        (total, run) => total + run.distanceMeters,
      );

  // ── Actions ────

  Future<void> load() async {
    if (_isLoading) return;

    _isLoading = true;
    _errorMessage = null;
    _notSignedIn = false;
    notifyListeners();

    try {
      final fetched = await _repository.fetchAll();
      _runs = List<CompletedRun>.from(fetched)
        ..sort((a, b) => b.startedAt.compareTo(a.startedAt));
    } catch (e) {
      if (_isNotSignedInError(e)) {
        _runs = [];
        _notSignedIn = true;
        _errorMessage = 'Please log in to view your runs.';
      } else {
        _errorMessage = _friendlyError('loading', e);
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }


  Future<void> deleteRun(String id) async {
    final index = _runs.indexWhere((run) => run.id == id);
    if (index == -1) return;

    final previous = List<CompletedRun>.from(_runs);
    _runs = List<CompletedRun>.from(_runs)..removeAt(index);
    _errorMessage = null;
    _notSignedIn = false;
    notifyListeners();

    try {
      await _repository.delete(id);
    } catch (e) {
      _runs = previous;
      if (_isNotSignedInError(e)) {
        _notSignedIn = true;
        _errorMessage = 'Please log in to manage your runs.';
      } else {
        _errorMessage = _friendlyError('deleting', e);
      }
      notifyListeners();
    }
  }

  
  List<RunInsight> insightsFor(CompletedRun run) {
    final previousRuns = _runs
        .where((r) => r.id != run.id && r.startedAt.isBefore(run.startedAt))
        .toList();
    return RunCalculator.buildInsights(run, previousRuns: previousRuns);
  }

  void clearError() {
    if (_errorMessage == null && !_notSignedIn) return;
    _errorMessage = null;
    _notSignedIn = false;
    notifyListeners();
  }

  // ── Helpers ────

  bool _isNotSignedInError(Object error) {
    if (error is RunNotSignedInException) return true;
    return error.toString().toLowerCase().contains('not signed in');
  }

  String _friendlyError(String operation, Object e) {
    if (kDebugMode) {
      return 'An error occurred while $operation runs: $e';
    }
    return 'Something went wrong while $operation your runs. Please try again.';
  }
}
