import 'dart:async';

import 'package:flutter/material.dart';
import 'package:resolve/core/run_calculator.dart';
import 'package:resolve/model/completed_run.dart';
import 'package:resolve/repository/run_repository.dart';
import 'package:resolve/view/profile/profile_colors.dart';
import 'package:resolve/view/run/widgets/run_colors.dart';
import 'package:resolve/viewmodel/run_history_viewmodel.dart';

class RunDetailViewModel extends ChangeNotifier {
  final RunRepository _runRepository;
  final RunHistoryViewModel? _historyViewModel;

  RunDetailViewModel({
    RunRepository? runRepository,
    this._historyViewModel,
  }) : _runRepository = runRepository ?? RunRepository();

  // ── State ──────
  CompletedRun? _run;
  bool _isLoading = false;
  String? _errorMessage;
  bool _notSignedIn = false;

  int? _selectedKm;
  List<RunInsight> _insights = [];

  double _replayProgress = 0.0;
  int _replaySpeed = 1;
  bool _isReplaying = false;
  Timer? _replayTimer;

  // ── Getters ─────
  CompletedRun? get run => _run;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get notSignedIn => _notSignedIn;

  int? get selectedKm => _selectedKm;
  List<RunInsight> get insights => List.unmodifiable(_insights);

  double get replayProgress => _replayProgress;
  int get replaySpeed => _replaySpeed;
  bool get isReplaying => _isReplaying;

  int get replayElapsedSeconds {
    final current = _run;
    if (current == null || current.durationSeconds <= 0) return 0;
    return (_replayProgress * current.durationSeconds)
        .round()
        .clamp(0, current.durationSeconds);
  }


  RoutePoint? get replayPoint {
    final current = _run;
    if (current == null || current.route.isEmpty) return null;
    if (current.route.length == 1 || _replayProgress <= 0.0) {
      return current.route.first;
    }
    if (_replayProgress >= 1.0) {
      return current.route.last;
    }

    final route = current.route;
    final targetElapsed = _replayProgress * current.durationSeconds;

    if (current.durationSeconds <= 0 || route.last.elapsedSeconds <= 0) {
      final totalDist = route.last.cumulativeMeters;
      final targetDist = _replayProgress * totalDist;
      for (int i = 1; i < route.length; i++) {
        final prev = route[i - 1];
        final next = route[i];
        if (next.cumulativeMeters >= targetDist) {
          final span = next.cumulativeMeters - prev.cumulativeMeters;
          final t = span > 0
              ? ((targetDist - prev.cumulativeMeters) / span).clamp(0.0, 1.0)
              : 0.0;
          return _interpolatePoint(prev, next, t);
        }
      }
      return route.last;
    }

    for (int i = 1; i < route.length; i++) {
      final prev = route[i - 1];
      final next = route[i];
      if (next.elapsedSeconds >= targetElapsed) {
        final span = (next.elapsedSeconds - prev.elapsedSeconds).toDouble();
        final t = span > 0
            ? ((targetElapsed - prev.elapsedSeconds) / span).clamp(0.0, 1.0)
            : 0.0;
        return _interpolatePoint(prev, next, t);
      }
    }
    return route.last;
  }

  RunSplit? get replayCurrentSplit {
    final current = _run;
    final point = replayPoint;
    if (current == null || point == null || current.splits.isEmpty) {
      return null;
    }
    for (final split in current.splits) {
      if (point.cumulativeMeters <= split.endMeters + 0.5) {
        return split;
      }
    }
    return current.splits.last;
  }


  Color paceColorForSplit(RunSplit split) {
    final current = _run;
    if (current == null) return ProfileColors.accent;
    if (split.isPartial) return ProfileColors.mid;

    final full = current.splits.where((s) => !s.isPartial).toList();
    if (full.length < 2) return ProfileColors.accent;

    double minPace = full.first.paceSecPerKm;
    double maxPace = full.first.paceSecPerKm;
    for (final item in full.skip(1)) {
      if (item.paceSecPerKm < minPace) minPace = item.paceSecPerKm;
      if (item.paceSecPerKm > maxPace) maxPace = item.paceSecPerKm;
    }

    final range = maxPace - minPace;
    if (range <= 1e-6) return ProfileColors.accent;
    final t = ((split.paceSecPerKm - minPace) / range).clamp(0.0, 1.0);
    return Color.lerp(ProfileColors.accent, RunColors.slowOrange, t) ??
        ProfileColors.accent;
  }


  List<RoutePoint> pointsForSplit(RunSplit split) {
    final current = _run;
    if (current == null || current.route.isEmpty) return const [];

    final List<RoutePoint> segment = [];
    for (final point in current.route) {
      if (point.cumulativeMeters >= split.startMeters - 1.0 &&
          point.cumulativeMeters <= split.endMeters + 1.0) {
        segment.add(point);
      }
    }

    if (segment.isNotEmpty) return segment;
    return [
      RoutePoint(
        lat: split.endLat,
        lng: split.endLng,
        elapsedSeconds: 0,
        time: current.startedAt,
        cumulativeMeters: split.endMeters,
      ),
    ];
  }

  // ── Initialization ─────

  Future<void> initWithRun(CompletedRun run) async {
    _stopReplayTimer();
    _run = run;
    _selectedKm = null;
    _replayProgress = 0.0;
    _isReplaying = false;
    _errorMessage = null;
    _notSignedIn = false;
    notifyListeners();

    await _loadInsightsForRun(run);
  }

  Future<void> loadById(String runId) async {
    if (_isLoading) return;

    _stopReplayTimer();
    _isLoading = true;
    _errorMessage = null;
    _notSignedIn = false;
    notifyListeners();

    try {
      final fetched = await _runRepository.fetchById(runId);
      if (fetched == null) {
        _run = null;
        _errorMessage = 'This run could not be found.';
      } else {
        _run = fetched;
        _selectedKm = null;
        _replayProgress = 0.0;
        _isReplaying = false;
        await _loadInsightsForRun(fetched);
      }
    } catch (e) {
      if (_isNotSignedInError(e)) {
        _notSignedIn = true;
        _errorMessage = 'Please log in to view run details.';
      } else {
        _errorMessage = 'Could not load run details. Please try again.';
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _loadInsightsForRun(CompletedRun currentRun) async {
    try {
      final historyVm = _historyViewModel;
      if (historyVm != null) {
        if (historyVm.runs.isEmpty && !historyVm.isLoading) {
          await historyVm.load();
        }
        _insights = historyVm.insightsFor(currentRun);
        notifyListeners();
        return;
      }

      final allRuns = await _runRepository.fetchAll();
      final previousRuns = allRuns
          .where(
            (r) =>
                r.id != currentRun.id &&
                r.startedAt.isBefore(currentRun.startedAt),
          )
          .toList();
      _insights = RunCalculator.buildInsights(
        currentRun,
        previousRuns: previousRuns,
      );
    } catch (_) {
      _insights = RunCalculator.buildInsights(currentRun);
    }
    notifyListeners();
  }

  // ── Interaction & Replay ─────
  void selectKm(int? km) {
    _selectedKm = _selectedKm == km ? null : km;
    notifyListeners();
  }

  void setReplaySpeed(int speed) {
    if (speed != 1 && speed != 4 && speed != 8) return;
    if (_replaySpeed == speed) return;
    _replaySpeed = speed;
    notifyListeners();
  }

  void cycleReplaySpeed() {
    switch (_replaySpeed) {
      case 1:
        _replaySpeed = 4;
      case 4:
        _replaySpeed = 8;
      default:
        _replaySpeed = 1;
    }
    notifyListeners();
  }

  void toggleReplay() {
    if (_isReplaying) {
      pauseReplay();
    } else {
      startReplay();
    }
  }

  void startReplay() {
    final current = _run;
    if (current == null || current.route.length < 2) return;
    if (_replayProgress >= 1.0) {
      _replayProgress = 0.0;
    }
    _isReplaying = true;
    _startReplayTimer();
    notifyListeners();
  }

  void pauseReplay() {
    _stopReplayTimer();
    if (!_isReplaying) return;
    _isReplaying = false;
    notifyListeners();
  }

  void seekReplay(double progress) {
    _replayProgress = progress.clamp(0.0, 1.0);
    notifyListeners();
  }

  void _startReplayTimer() {
    _stopReplayTimer();
    const tickMs = 50;
    _replayTimer = Timer.periodic(const Duration(milliseconds: tickMs), (_) {
      final current = _run;
      if (current == null || !_isReplaying) {
        _stopReplayTimer();
        return;
      }
      final durationSec =
          current.durationSeconds > 0 ? current.durationSeconds.toDouble() : 60.0;
      final step = (tickMs / 1000.0) * _replaySpeed / durationSec;
      final next = _replayProgress + step;
      if (next >= 1.0) {
        _replayProgress = 1.0;
        _isReplaying = false;
        _stopReplayTimer();
      } else {
        _replayProgress = next;
      }
      notifyListeners();
    });
  }

  void _stopReplayTimer() {
    _replayTimer?.cancel();
    _replayTimer = null;
  }

  RoutePoint _interpolatePoint(RoutePoint a, RoutePoint b, double t) {
    return RoutePoint(
      lat: a.lat + (b.lat - a.lat) * t,
      lng: a.lng + (b.lng - a.lng) * t,
      elapsedSeconds:
          (a.elapsedSeconds + (b.elapsedSeconds - a.elapsedSeconds) * t).round(),
      time: a.time,
      cumulativeMeters:
          a.cumulativeMeters + (b.cumulativeMeters - a.cumulativeMeters) * t,
    );
  }

  bool _isNotSignedInError(Object error) {
    if (error is RunNotSignedInException) return true;
    return error.toString().toLowerCase().contains('not signed in');
  }

  @override
  void dispose() {
    _stopReplayTimer();
    super.dispose();
  }
}
