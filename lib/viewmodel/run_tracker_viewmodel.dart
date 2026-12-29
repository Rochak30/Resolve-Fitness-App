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

enum GpsQuality {
  good,
  weak,
  none,
}

class RunTrackerViewModel extends ChangeNotifier {
  static const double minSaveDistanceMeters = 100.0;
  static const int minSaveDurationSeconds = 30;
  static const int _autosaveIntervalSeconds = 10;

  final LocationRepository _locationRepository;
  final RunRepository _runRepository;
  final ActiveRunStorage _activeRunStorage;
  final String? Function() _currentUserIdProvider;

  RunTrackerViewModel({
    required this._locationRepository,
    required this._runRepository,
    required this._activeRunStorage,
    String? Function()? currentUserIdProvider,
  }) : _currentUserIdProvider =
            currentUserIdProvider ?? (() => FirebaseAuth.instance.currentUser?.uid);

  // ── State ──────────────────────────────────────────────────────────────────

  RunTrackerState _state = RunTrackerState.idle;
  String? _errorMessage;
  DateTime? _startedAt;
  int _movingSeconds = 0;
  double _distanceMeters = 0.0;
  GpsQuality _gpsQuality = GpsQuality.none;
  List<RoutePoint> _points = [];
  ActiveRunSnapshot? _recoverableRun;
  CompletedRun? _lastSavedRun;

  Timer? _movingTimer;
  StreamSubscription<GpsFix>? _positionSubscription;

  // ── Getters ────────────────────────────────────────────────────────────────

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

  /// Rolling pace over the last 30 seconds or 100 meters of recorded route.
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

  // ── Actions ────────────────────────────────────────────────────────────────

  Future<void> prepare() async {
    _errorMessage = null;

    final uid = _currentUserIdProvider();
    if (uid == null || uid.trim().isEmpty) {
      _state = RunTrackerState.notSignedIn;
      notifyListeners();
      return;
    }

    try {
      final servicesEnabled =
          await _locationRepository.isLocationServiceEnabled();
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
      final servicesEnabled =
          await _locationRepository.isLocationServiceEnabled();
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
    _startedAt = DateTime.now();
    _movingSeconds = 0;
    _distanceMeters = 0.0;
    _gpsQuality = GpsQuality.none;
    _points = [];
    _recoverableRun = null;
    _lastSavedRun = null;
    _errorMessage = null;
    _state = RunTrackerState.tracking;

    _startMovingTimer();
    _subscribeToPositions();
    notifyListeners();
  }

  Future<void> pause() async {
    if (_state != RunTrackerState.tracking) return;

    _stopTrackingSensors();
    _state = RunTrackerState.paused;
    notifyListeners();

    await _persistActiveSnapshot();
  }

  Future<void> resume() async {
    if (_state != RunTrackerState.paused) return;

    _errorMessage = null;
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
        route: List<RoutePoint>.from(_points),
        splits: const [],
      );

      final saved = await _runRepository.save(rawRun);
      await _activeRunStorage.clear();

      _lastSavedRun = saved;
      _recoverableRun = null;
      _movingSeconds = 0;
      _distanceMeters = 0.0;
      _points = [];
      _gpsQuality = GpsQuality.none;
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
    _recoverableRun = null;
    _errorMessage = null;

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
    _recoverableRun = null;
    _errorMessage = null;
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

  // ── Internal helpers ───────────────────────────────────────────────────────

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
      onError: (_) {
        _gpsQuality = GpsQuality.none;
        notifyListeners();
      },
    );
  }

  void _onGpsFix(GpsFix fix) {
    if (_state != RunTrackerState.tracking) return;

    if (fix.accuracyMeters > RunCalculator.maxAccuracyMeters) {
      _gpsQuality = GpsQuality.weak;
      notifyListeners();
      return;
    }

    final quality =
        fix.accuracyMeters <= 12.0 ? GpsQuality.good : GpsQuality.weak;

    if (_points.isEmpty) {
      _points = [
        RoutePoint(
          lat: fix.lat,
          lng: fix.lng,
          elapsedSeconds: _movingSeconds,
          time: fix.time,
          accuracyMeters: fix.accuracyMeters,
          cumulativeMeters: 0.0,
        ),
      ];
      _gpsQuality = quality;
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
      return;
    }
    if (effectiveDt > 0 &&
        (segDist / effectiveDt) > RunCalculator.maxSpeedMetersPerSec) {
      return;
    }

    _distanceMeters += segDist;
    _points = [
      ..._points,
      RoutePoint(
        lat: fix.lat,
        lng: fix.lng,
        elapsedSeconds: _movingSeconds,
        time: fix.time,
        accuracyMeters: fix.accuracyMeters,
        cumulativeMeters: _distanceMeters,
      ),
    ];
    _gpsQuality = quality;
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
