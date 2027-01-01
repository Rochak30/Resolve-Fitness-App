import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:resolve/core/run_calculator.dart';
import 'package:resolve/model/completed_run.dart';
import 'package:resolve/repository/active_run_storage.dart';
import 'package:resolve/repository/location_repository.dart';
import 'package:resolve/repository/run_repository.dart';

enum RunTrackerState {
  idle,
  needsRationale,
  permissionDenied,
  permissionDeniedForever,
  locationServicesOff,
  notSignedIn,
  ready,
  tracking,
  paused,
  saving,
  error,
}

enum GpsQuality { good, weak, none }

class RunTrackerViewModel extends ChangeNotifier {
  static const double minSaveDistanceMeters = 100.0;
  static const int minSaveDurationSeconds = 30;
  static const int _autosaveIntervalSeconds = 10;
  static const int _rebaselineThreshold = 5;
  static const Duration _stalePreStartGrace = Duration(seconds: 2);
  static const Duration _staleMaxAge = Duration(seconds: 10);

  final LocationRepository _locationRepository;
  final RunRepository _runRepository;
  final ActiveRunStorage _activeRunStorage;
  final String? Function() _currentUserIdProvider;
  final DateTime Function() _clock;

  RunTrackerViewModel({
    required this._locationRepository,
    required this._runRepository,
    required this._activeRunStorage,
    String? Function()? currentUserIdProvider,
    DateTime Function()? clock,
  }) : _currentUserIdProvider =
           currentUserIdProvider ??
           (() => FirebaseAuth.instance.currentUser?.uid),
       _clock = clock ?? DateTime.now;

  // ── State ────

  RunTrackerState _state = RunTrackerState.idle;
  String? _errorMessage;
  DateTime? _startedAt;
  int _movingSeconds = 0;
  double _distanceMeters = 0.0;
  GpsQuality _gpsQuality = GpsQuality.none;
  List<RoutePoint> _points = [];
  GpsFix? _currentPosition;
  double? _lastAccuracyMeters;
  double? _currentSpeedMetersPerSec;
  double _elevationGainMeters = 0.0;
  List<RunSplit> _liveSplits = [];
  int _liveSplitKmCount = 0;
  final List<({GpsFix fix, int movingSeconds})> _speedRejectBuffer = [];
  ActiveRunSnapshot? _recoverableRun;
  CompletedRun? _lastSavedRun;

  Timer? _movingTimer;
  StreamSubscription<GpsFix>? _positionSubscription;

  // ── Getters ─────

  RunTrackerState get state => _state;
  String? get errorMessage => _errorMessage;
  DateTime? get startedAt => _startedAt;
  int get movingSeconds => _movingSeconds;
  double get distanceMeters => _distanceMeters;
  GpsQuality get gpsQuality => _gpsQuality;
  List<RoutePoint> get points => List.unmodifiable(_points);
  ActiveRunSnapshot? get recoverableRun => _recoverableRun;
  CompletedRun? get lastSavedRun => _lastSavedRun;

  bool get hasRecoverableRun => _recoverableRun != null;

  double get avgPaceSecPerKm {
    if (_distanceMeters <= 0 || _movingSeconds <= 0) return 0.0;
    return _movingSeconds / (_distanceMeters / 1000.0);
  }

  /// Latest known position from the GPS warm-up (before a run starts),
  /// used to centre the live map preview on the runner.
  GpsFix? get currentPosition => _currentPosition;

  /// Accuracy (metres) of the most recent GPS fix, accepted or not.
  double? get lastAccuracyMeters => _lastAccuracyMeters;

  /// Smoothed current speed from accepted segments; null until GPS locks.
  double? get currentSpeedMetersPerSec => _currentSpeedMetersPerSec;

  double get currentSpeedKmh => (_currentSpeedMetersPerSec ?? 0.0) * 3.6;

  double get estimatedCaloriesKcal =>
      RunCalculator.estimateCaloriesKcal(_distanceMeters);

  double get elevationGainMeters => _elevationGainMeters;

  /// Splits computed from the points recorded so far in this run.
  List<RunSplit> get liveSplits => List.unmodifiable(_liveSplits);

  /// Most recently completed full kilometre split, if any.
  RunSplit? get lastCompletedSplit {
    for (var i = _liveSplits.length - 1; i >= 0; i--) {
      if (!_liveSplits[i].isPartial) return _liveSplits[i];
    }
    return null;
  }

  /// Metres remaining until the next kilometre marker.
  double get distanceToNextKmMeters {
    final intoKm = _distanceMeters % 1000.0;
    return intoKm == 0 && _distanceMeters > 0 ? 0.0 : 1000.0 - intoKm;
  }

  /// 0..1 progress through the current kilometre.
  double get progressToNextKm => (_distanceMeters % 1000.0) / 1000.0;

  /// True while recording but no GPS point has been accepted yet.
  bool get isWaitingForGps =>
      _state == RunTrackerState.tracking && _points.isEmpty;

  double get currentPaceSecPerKm {
    if (_points.length < 2) return 0.0;

    final last = _points.last;
    RoutePoint anchor = _points.first;

    for (int i = _points.length - 2; i >= 0; i--) {
      final candidate = _points[i];
      final dt = last.elapsedSeconds - candidate.elapsedSeconds;
      final dMeters = last.cumulativeMeters - candidate.cumulativeMeters;
      if (dt >= 30 || dMeters >= 100.0) {
        anchor = candidate;
        break;
      }
    }

    final dMeters = last.cumulativeMeters - anchor.cumulativeMeters;
    final dSeconds = last.elapsedSeconds - anchor.elapsedSeconds;
    if (dMeters < 5.0 || dSeconds <= 0) return 0.0;
    return dSeconds / (dMeters / 1000.0);
  }

  // ── Actions ─────

  Future<void> prepare() async {
    _errorMessage = null;

    final uid = _currentUserIdProvider();
    if (uid == null || uid.trim().isEmpty) {
      _state = RunTrackerState.notSignedIn;
      notifyListeners();
      return;
    }

    try {
      final servicesEnabled = await _locationRepository
          .isLocationServiceEnabled();
      if (!servicesEnabled) {
        _state = RunTrackerState.locationServicesOff;
        notifyListeners();
        return;
      }

      final permission = await _locationRepository.checkPermission();
      switch (permission) {
        case LocationPermission.always:
        case LocationPermission.whileInUse:
          _state = RunTrackerState.ready;
          await _checkForRecoverableRun();
          await _warmUpGps();
        case LocationPermission.deniedForever:
          _state = RunTrackerState.permissionDeniedForever;
        case LocationPermission.denied:
        case LocationPermission.unableToDetermine:
          _state = RunTrackerState.needsRationale;
      }
    } catch (e) {
      _state = RunTrackerState.error;
      _errorMessage = _friendlyError('checking location access', e);
    }

    notifyListeners();
  }

  Future<void> requestPermission() async {
    _errorMessage = null;

    final uid = _currentUserIdProvider();
    if (uid == null || uid.trim().isEmpty) {
      _state = RunTrackerState.notSignedIn;
      notifyListeners();
      return;
    }

    try {
      final servicesEnabled = await _locationRepository
          .isLocationServiceEnabled();
      if (!servicesEnabled) {
        _state = RunTrackerState.locationServicesOff;
        notifyListeners();
        return;
      }

      final permission = await _locationRepository.requestPermission();
      switch (permission) {
        case LocationPermission.always:
        case LocationPermission.whileInUse:
          _state = RunTrackerState.ready;
          await _checkForRecoverableRun();
          await _warmUpGps();
        case LocationPermission.deniedForever:
          _state = RunTrackerState.permissionDeniedForever;
        case LocationPermission.denied:
        case LocationPermission.unableToDetermine:
          _state = RunTrackerState.permissionDenied;
      }
    } catch (e) {
      _state = RunTrackerState.error;
      _errorMessage = _friendlyError('requesting location permission', e);
    }

    notifyListeners();
  }

  Future<void> openAppSettings() async {
    await _locationRepository.openAppSettings();
  }

  Future<void> openLocationSettings() async {
    await _locationRepository.openLocationSettings();
  }

  Future<void> start() async {
    if (_state == RunTrackerState.tracking) return;

    _stopTrackingSensors();
    _startedAt = _clock();
    _movingSeconds = 0;
    _distanceMeters = 0.0;
    _gpsQuality = GpsQuality.none;
    _points = [];
    _speedRejectBuffer.clear();
    _recoverableRun = null;
    _lastSavedRun = null;
    _errorMessage = null;
    _currentSpeedMetersPerSec = null;
    _elevationGainMeters = 0.0;
    _liveSplits = [];
    _liveSplitKmCount = 0;
    // A fresh run supersedes any persisted unfinished snapshot; clear it
    // now so a crash before the first autosave cannot resurrect the old run.
    unawaited(_activeRunStorage.clear());
    _state = RunTrackerState.tracking;

    _startMovingTimer();
    _subscribeToPositions();
    notifyListeners();
  }

  Future<void> pause() async {
    if (_state != RunTrackerState.tracking) return;

    _stopTrackingSensors();
    _speedRejectBuffer.clear();
    _currentSpeedMetersPerSec = null;
    _state = RunTrackerState.paused;
    notifyListeners();

    await _persistActiveSnapshot();
  }

  Future<void> resume() async {
    if (_state != RunTrackerState.paused) return;

    _errorMessage = null;
    _speedRejectBuffer.clear();
    _state = RunTrackerState.tracking;
    _startMovingTimer();
    _subscribeToPositions();
    notifyListeners();
  }

  Future<CompletedRun?> finish() async {
    _stopTrackingSensors();

    if (_distanceMeters < minSaveDistanceMeters ||
        _movingSeconds < minSaveDurationSeconds) {
      _state = RunTrackerState.paused;
      _errorMessage =
          'Run is too short to save (need at least 100 m and 30 s).';
      notifyListeners();
      return null;
    }

    _state = RunTrackerState.saving;
    _errorMessage = null;
    notifyListeners();

    try {
      final rawRun = CompletedRun(
        id: '',
        startedAt: _startedAt ?? DateTime.now(),
        durationSeconds: _movingSeconds,
        distanceMeters: _distanceMeters,
        avgPaceSecPerKm: avgPaceSecPerKm,
        elevationGainMeters: _elevationGainMeters,
        route: List<RoutePoint>.from(_points),
        splits: List<RunSplit>.from(_liveSplits),
      );

      final saved = await _runRepository.save(rawRun);
      await _activeRunStorage.clear();

      _lastSavedRun = saved;
      _recoverableRun = null;
      _movingSeconds = 0;
      _distanceMeters = 0.0;
      _points = [];
      _gpsQuality = _currentPosition == null
          ? GpsQuality.none
          : (_currentPosition!.accuracyMeters <= 12.0
                ? GpsQuality.good
                : GpsQuality.weak);
      _currentSpeedMetersPerSec = null;
      _elevationGainMeters = 0.0;
      _liveSplits = [];
      _liveSplitKmCount = 0;
      _startedAt = null;
      _state = RunTrackerState.ready;
      notifyListeners();
      return saved;
    } catch (e) {
      if (_isNotSignedInError(e)) {
        _state = RunTrackerState.notSignedIn;
        _errorMessage = 'Please log in to save your run.';
      } else {
        _state = RunTrackerState.error;
        _errorMessage = _friendlyError('saving your run', e);
      }
      notifyListeners();
      return null;
    }
  }

  Future<void> discard() async {
    _stopTrackingSensors();
    _startedAt = null;
    _movingSeconds = 0;
    _distanceMeters = 0.0;
    _gpsQuality = GpsQuality.none;
    _points = [];
    _speedRejectBuffer.clear();
    _recoverableRun = null;
    _errorMessage = null;
    _currentSpeedMetersPerSec = null;
    _elevationGainMeters = 0.0;
    _liveSplits = [];
    _liveSplitKmCount = 0;

    await _activeRunStorage.clear();

    final uid = _currentUserIdProvider();
    _state = (uid == null || uid.trim().isEmpty)
        ? RunTrackerState.notSignedIn
        : RunTrackerState.ready;
    notifyListeners();
  }

  Future<void> recoverUnfinished() async {
    final snapshot = _recoverableRun ?? await _activeRunStorage.load();
    if (snapshot == null) return;

    _stopTrackingSensors();
    _startedAt = snapshot.startedAt;
    _movingSeconds = snapshot.movingSeconds;
    _points = RunCalculator.addCumulativeDistance(snapshot.points);
    _distanceMeters = _points.isEmpty ? 0.0 : _points.last.cumulativeMeters;
    _gpsQuality = GpsQuality.none;
    _speedRejectBuffer.clear();
    _recoverableRun = null;
    _errorMessage = null;
    _currentSpeedMetersPerSec = null;
    _elevationGainMeters = RunCalculator.elevationGainMeters(_points);
    _liveSplits = RunCalculator.computeSplits(_points);
    _liveSplitKmCount = _liveSplits.where((s) => !s.isPartial).length;
    _state = RunTrackerState.paused;
    notifyListeners();
  }

  Future<void> dismissRecoverable() async {
    _recoverableRun = null;
    await _activeRunStorage.clear();
    notifyListeners();
  }

  void clearError() {
    if (_errorMessage == null) return;
    _errorMessage = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _stopTrackingSensors();
    super.dispose();
  }

  // ── Internal helpers ─────

  /// Best-effort one-shot fix so the map can centre on the runner and the
  /// GPS badge can show signal quality before Start is pressed.
  /// Failures are non-fatal: tracking still works without a warm-up fix.
  Future<void> _warmUpGps() async {
    try {
      final fix = await _locationRepository.getCurrentPosition();
      if (fix == null) return;
      _currentPosition = fix;
      _lastAccuracyMeters = fix.accuracyMeters;
      if (_state == RunTrackerState.ready) {
        _gpsQuality = fix.accuracyMeters <= 12.0
            ? GpsQuality.good
            : GpsQuality.weak;
      }
    } catch (_) {
      // Ignore warm-up failures; the live stream is the source of truth.
    }
  }

  /// Recomputes derived live values (speed smoothing, elevation gain and
  /// kilometre splits) after points change. Splits are recomputed only
  /// when a kilometre boundary is crossed.
  void _updateLiveDerived({double? instantaneousSpeedMetersPerSec}) {
    if (instantaneousSpeedMetersPerSec != null &&
        instantaneousSpeedMetersPerSec.isFinite &&
        instantaneousSpeedMetersPerSec >= 0) {
      final previous = _currentSpeedMetersPerSec;
      _currentSpeedMetersPerSec = previous == null
          ? instantaneousSpeedMetersPerSec
          : (previous * 0.7) + (instantaneousSpeedMetersPerSec * 0.3);
    }
    _elevationGainMeters = RunCalculator.elevationGainMeters(_points);
    final kmCount = (_distanceMeters / 1000.0).floor();
    if (kmCount >= 1 && kmCount != _liveSplitKmCount) {
      _liveSplitKmCount = kmCount;
      _liveSplits = RunCalculator.computeSplits(_points);
    }
  }

  Future<void> _checkForRecoverableRun() async {
    final snapshot = await _activeRunStorage.load();
    if (snapshot != null &&
        (snapshot.movingSeconds > 0 || snapshot.points.isNotEmpty)) {
      _recoverableRun = snapshot;
    } else {
      _recoverableRun = null;
    }
  }

  void _startMovingTimer() {
    _movingTimer?.cancel();
    _movingTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_state != RunTrackerState.tracking) return;
      _movingSeconds++;
      if (_movingSeconds % _autosaveIntervalSeconds == 0) {
        unawaited(_persistActiveSnapshot());
      }
      notifyListeners();
    });
  }

  void _subscribeToPositions() {
    _positionSubscription?.cancel();
    _positionSubscription = _locationRepository.positions().listen(
      _onGpsFix,
      onError: (Object error) {
        _gpsQuality = GpsQuality.none;
        _currentSpeedMetersPerSec = null;
        // TEMPORARY debug logging
        if (kDebugMode) {
          debugPrint(
            '[RunTrackerViewModel] position stream error: $error | '
            'gpsQuality=$_gpsQuality, acceptedPoints=${_points.length}',
          );
        }
        notifyListeners();
      },
    );
  }

  void _onGpsFix(GpsFix fix) {
    // TEMPORARY debug logging
    if (kDebugMode) {
      debugPrint(
        '[RunTrackerViewModel] fix received: '
        'lat=${fix.lat}, lng=${fix.lng}, '
        'accuracy=${fix.accuracyMeters}, speed=${fix.speed} | '
        'gpsQuality=$_gpsQuality, acceptedPoints=${_points.length}',
      );
    }

    if (_state != RunTrackerState.tracking) {
      // TEMPORARY debug logging
      if (kDebugMode) {
        debugPrint(
          '[RunTrackerViewModel] fix rejected: state=$_state (not tracking) | '
          'gpsQuality=$_gpsQuality, acceptedPoints=${_points.length}',
        );
      }
      return;
    }

    final now = _clock();
    final startedAt = _startedAt;
    final isBeforeStart =
        startedAt != null &&
        fix.time.isBefore(startedAt.subtract(_stalePreStartGrace));
    final isTooOld = now.difference(fix.time) > _staleMaxAge;
    if (isBeforeStart || isTooOld) {
      // TEMPORARY debug logging
      if (kDebugMode) {
        debugPrint(
          '[RunTrackerViewModel] fix rejected: stale fix '
          '(fixTime=${fix.time.toIso8601String()}, now=${now.toIso8601String()}, '
          'startedAt=${startedAt?.toIso8601String()}) | '
          'gpsQuality=$_gpsQuality, acceptedPoints=${_points.length}',
        );
      }
      return;
    }

    if (fix.accuracyMeters > RunCalculator.maxAccuracyMeters) {
      _gpsQuality = GpsQuality.weak;
      _lastAccuracyMeters = fix.accuracyMeters;
      // TEMPORARY debug logging
      if (kDebugMode) {
        debugPrint(
          '[RunTrackerViewModel] fix rejected: accuracy ${fix.accuracyMeters} m > '
          '${RunCalculator.maxAccuracyMeters} m | '
          'gpsQuality=$_gpsQuality, acceptedPoints=${_points.length}',
        );
      }
      notifyListeners();
      return;
    }

    final quality = fix.accuracyMeters <= 12.0
        ? GpsQuality.good
        : GpsQuality.weak;

    if (_points.isEmpty) {
      _speedRejectBuffer.clear();
      _points = [
        RoutePoint(
          lat: fix.lat,
          lng: fix.lng,
          elapsedSeconds: _movingSeconds,
          time: fix.time,
          accuracyMeters: fix.accuracyMeters,
          altitudeMeters: fix.altitudeMeters,
          cumulativeMeters: 0.0,
        ),
      ];
      _gpsQuality = quality;
      _currentPosition = fix;
      _lastAccuracyMeters = fix.accuracyMeters;
      _updateLiveDerived(
        instantaneousSpeedMetersPerSec: fix.speed >= 0 ? fix.speed : null,
      );
      // TEMPORARY debug logging
      if (kDebugMode) {
        debugPrint(
          '[RunTrackerViewModel] first fix accepted | '
          'gpsQuality=$_gpsQuality, acceptedPoints=${_points.length}',
        );
      }
      notifyListeners();
      return;
    }

    final prev = _points.last;
    final segDist = RunCalculator.distanceMeters(
      prev.lat,
      prev.lng,
      fix.lat,
      fix.lng,
    );

    final movingDt = _movingSeconds - prev.elapsedSeconds;
    final wallDt = fix.time.difference(prev.time).inMilliseconds / 1000.0;
    final effectiveDt = movingDt > 0 ? movingDt.toDouble() : wallDt;

    if (effectiveDt <= 0 && segDist > 0.5) {
      // TEMPORARY debug logging
      if (kDebugMode) {
        debugPrint(
          '[RunTrackerViewModel] fix rejected: effectiveDt=$effectiveDt <= 0 '
          'with segDist=${segDist.toStringAsFixed(2)} m | '
          'gpsQuality=$_gpsQuality, acceptedPoints=${_points.length}',
        );
      }
      return;
    }
    if (effectiveDt > 0 &&
        (segDist / effectiveDt) > RunCalculator.maxSpeedMetersPerSec) {
      _speedRejectBuffer.add((fix: fix, movingSeconds: _movingSeconds));
      // TEMPORARY debug logging
      if (kDebugMode) {
        final impliedSpeed = segDist / effectiveDt;
        debugPrint(
          '[RunTrackerViewModel] fix rejected: speed ${impliedSpeed.toStringAsFixed(2)} m/s > '
          '${RunCalculator.maxSpeedMetersPerSec} m/s '
          '(segDist=${segDist.toStringAsFixed(2)} m, effectiveDt=${effectiveDt.toStringAsFixed(2)} s, '
          'consecutiveSpeedRejects=${_speedRejectBuffer.length}) | '
          'gpsQuality=$_gpsQuality, acceptedPoints=${_points.length}',
        );
      }
      if (_speedRejectBuffer.length >= _rebaselineThreshold) {
        final candidate = _speedRejectBuffer.sublist(
          _speedRejectBuffer.length - _rebaselineThreshold,
        );
        if (_areRejectedFixesConsistent(candidate)) {
          _applyRebaseline(candidate);
        }
      }
      return;
    }

    _speedRejectBuffer.clear();
    _distanceMeters += segDist;
    _points = [
      ..._points,
      RoutePoint(
        lat: fix.lat,
        lng: fix.lng,
        elapsedSeconds: _movingSeconds,
        time: fix.time,
        accuracyMeters: fix.accuracyMeters,
        altitudeMeters: fix.altitudeMeters,
        cumulativeMeters: _distanceMeters,
      ),
    ];
    _gpsQuality = quality;
    _currentPosition = fix;
    _lastAccuracyMeters = fix.accuracyMeters;
    _updateLiveDerived(
      instantaneousSpeedMetersPerSec: effectiveDt > 0
          ? segDist / effectiveDt
          : (fix.speed >= 0 ? fix.speed : null),
    );
    // TEMPORARY debug logging
    if (kDebugMode) {
      debugPrint(
        '[RunTrackerViewModel] fix accepted (+${segDist.toStringAsFixed(2)} m) | '
        'gpsQuality=$_gpsQuality, acceptedPoints=${_points.length}',
      );
    }
    notifyListeners();
  }

  bool _areRejectedFixesConsistent(
    List<({GpsFix fix, int movingSeconds})> group,
  ) {
    for (var i = 1; i < group.length; i++) {
      final prev = group[i - 1];
      final curr = group[i];
      final dist = RunCalculator.distanceMeters(
        prev.fix.lat,
        prev.fix.lng,
        curr.fix.lat,
        curr.fix.lng,
      );
      final movingDt = curr.movingSeconds - prev.movingSeconds;
      final wallDt =
          curr.fix.time.difference(prev.fix.time).inMilliseconds / 1000.0;
      final effectiveDt = movingDt > 0 ? movingDt.toDouble() : wallDt;

      if (effectiveDt <= 0 && dist > 0.5) return false;
      if (effectiveDt > 0 &&
          (dist / effectiveDt) > RunCalculator.maxSpeedMetersPerSec) {
        return false;
      }
    }
    return true;
  }

  void _applyRebaseline(List<({GpsFix fix, int movingSeconds})> group) {
    if (_distanceMeters < minSaveDistanceMeters) {
      // Initial baseline was bad (accepted distance < 100 m): restart from the
      // first fix of the consistent group.
      final rebuilt = <RoutePoint>[];
      var cumulative = 0.0;
      for (var i = 0; i < group.length; i++) {
        final item = group[i];
        if (i > 0) {
          final prev = group[i - 1];
          cumulative += RunCalculator.distanceMeters(
            prev.fix.lat,
            prev.fix.lng,
            item.fix.lat,
            item.fix.lng,
          );
        }
        rebuilt.add(
          RoutePoint(
            lat: item.fix.lat,
            lng: item.fix.lng,
            elapsedSeconds: item.movingSeconds,
            time: item.fix.time,
            accuracyMeters: item.fix.accuracyMeters,
            altitudeMeters: item.fix.altitudeMeters,
            cumulativeMeters: cumulative,
          ),
        );
      }
      _points = rebuilt;
      _distanceMeters = cumulative;
      _gpsQuality = group.last.fix.accuracyMeters <= 12.0
          ? GpsQuality.good
          : GpsQuality.weak;
      _currentPosition = group.last.fix;
      _lastAccuracyMeters = group.last.fix.accuracyMeters;
      _liveSplits = [];
      _liveSplitKmCount = 0;
      _updateLiveDerived(
        instantaneousSpeedMetersPerSec: group.last.fix.speed >= 0
            ? group.last.fix.speed
            : null,
      );
      _speedRejectBuffer.clear();
      // TEMPORARY debug logging
      if (kDebugMode) {
        debugPrint(
          '[RunTrackerViewModel] re-baselined initial fix from consistent group '
          '(distance=${_distanceMeters.toStringAsFixed(2)} m, '
          'acceptedPoints=${_points.length})',
        );
      }
      notifyListeners();
      return;
    }

    // Mid-run jump (>= 100 m already accepted): accept the latest fix as the
    // new baseline without adding the jump distance.
    final latest = group.last;
    _points = [
      ..._points,
      RoutePoint(
        lat: latest.fix.lat,
        lng: latest.fix.lng,
        elapsedSeconds: latest.movingSeconds,
        time: latest.fix.time,
        accuracyMeters: latest.fix.accuracyMeters,
        altitudeMeters: latest.fix.altitudeMeters,
        cumulativeMeters: _distanceMeters,
      ),
    ];
    _gpsQuality = latest.fix.accuracyMeters <= 12.0
        ? GpsQuality.good
        : GpsQuality.weak;
    _currentPosition = latest.fix;
    _lastAccuracyMeters = latest.fix.accuracyMeters;
    _updateLiveDerived(
      instantaneousSpeedMetersPerSec: latest.fix.speed >= 0
          ? latest.fix.speed
          : null,
    );
    _speedRejectBuffer.clear();
    // TEMPORARY debug logging
    if (kDebugMode) {
      debugPrint(
        '[RunTrackerViewModel] re-baselined mid-run without adding jump distance '
        '(distance=${_distanceMeters.toStringAsFixed(2)} m, '
        'acceptedPoints=${_points.length})',
      );
    }
    notifyListeners();
  }

  Future<void> _persistActiveSnapshot() async {
    final startedAt = _startedAt;
    if (startedAt == null) return;

    await _activeRunStorage.save(
      ActiveRunSnapshot(
        startedAt: startedAt,
        state: _state.name,
        movingSeconds: _movingSeconds,
        points: List<RoutePoint>.from(_points),
      ),
    );
  }

  void _stopTrackingSensors() {
    _movingTimer?.cancel();
    _movingTimer = null;
    _positionSubscription?.cancel();
    _positionSubscription = null;
  }

  bool _isNotSignedInError(Object error) {
    if (error is RunNotSignedInException) return true;
    return error.toString().toLowerCase().contains('not signed in');
  }

  String _friendlyError(String action, Object error) {
    if (kDebugMode) {
      return 'Error while $action: $error';
    }
    return 'Something went wrong while $action. Please try again.';
  }
}
