import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:resolve/model/completed_run.dart';
import 'package:resolve/repository/active_run_storage.dart';
import 'package:resolve/repository/location_repository.dart';
import 'package:resolve/repository/run_repository.dart';
import 'package:resolve/viewmodel/run_tracker_viewmodel.dart';

const double _startLat = 27.7172;
const double _startLng = 85.3240;
const double _metersPerLatDegree = math.pi * 6371000.0 / 180.0;

double _latAfterMeters(double meters) => _startLat + (meters / _metersPerLatDegree);

class _FakeLocationRepository implements LocationRepository {
  LocationPermission checkResult = LocationPermission.whileInUse;
  LocationPermission requestResult = LocationPermission.whileInUse;
  bool serviceEnabled = true;

  final StreamController<GpsFix> _controller =
      StreamController<GpsFix>.broadcast();

  @override
  Future<LocationPermission> checkPermission() async => checkResult;

  @override
  Future<LocationPermission> requestPermission() async => requestResult;

  @override
  Future<bool> isLocationServiceEnabled() async => serviceEnabled;

  @override
  Future<bool> openAppSettings() async => true;

  @override
  Future<bool> openLocationSettings() async => true;

  @override
  Stream<GpsFix> positions() => _controller.stream;

  void emit(GpsFix fix) => _controller.add(fix);

  Future<void> dispose() => _controller.close();
}

class _FakeActiveRunStorage extends ActiveRunStorage {
  ActiveRunSnapshot? stored;
  int saveCalls = 0;
  int clearCalls = 0;

  @override
  Future<void> save(ActiveRunSnapshot snapshot) async {
    saveCalls++;
    stored = snapshot;
  }

  @override
  Future<ActiveRunSnapshot?> load() async => stored;

  @override
  Future<void> clear() async {
    clearCalls++;
    stored = null;
  }
}

class _FakeRunRepository extends RunRepository {
  CompletedRun? savedRun;
  int saveCount = 0;

  @override
  Future<CompletedRun> save(CompletedRun run) async {
    saveCount++;
    savedRun = run.copyWith(id: 'run_1');
    return savedRun!;
  }
}

void main() {
  late _FakeLocationRepository locationRepo;
  late _FakeActiveRunStorage activeStorage;
  late _FakeRunRepository runRepo;
  String? currentUid;

  RunTrackerViewModel createVm() {
    return RunTrackerViewModel(
      locationRepository: locationRepo,
      runRepository: runRepo,
      activeRunStorage: activeStorage,
      currentUserIdProvider: () => currentUid,
    );
  }

  setUp(() {
    locationRepo = _FakeLocationRepository();
    activeStorage = _FakeActiveRunStorage();
    runRepo = _FakeRunRepository();
    currentUid = 'user-123';
  });

  tearDown(() async {
    await locationRepo.dispose();
  });

  group('RunTrackerViewModel', () {
    test('moving time excludes paused time', () async {
      final vm = createVm();
      await vm.prepare();
      await vm.start();

      await Future<void>.delayed(const Duration(milliseconds: 2200));
      final secondsBeforePause = vm.movingSeconds;
      expect(secondsBeforePause, greaterThanOrEqualTo(1));

      await vm.pause();
      expect(vm.state, RunTrackerState.paused);
      expect(activeStorage.saveCalls, 1);

      await Future<void>.delayed(const Duration(milliseconds: 2200));
      expect(vm.movingSeconds, secondsBeforePause);

      await vm.resume();
      expect(vm.state, RunTrackerState.tracking);
      await Future<void>.delayed(const Duration(milliseconds: 1200));
      expect(vm.movingSeconds, greaterThan(secondsBeforePause));

      vm.dispose();
    });

    test('distance accumulates from fake stream and ignores poor accuracy',
        () async {
      final vm = createVm();
      await vm.prepare();
      await vm.start();

      final t0 = DateTime(2026, 12, 29, 7, 0, 0);
      locationRepo.emit(
        GpsFix(
          lat: _startLat,
          lng: _startLng,
          accuracyMeters: 5.0,
          time: t0,
          speed: 3.0,
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(vm.gpsQuality, GpsQuality.good);
      expect(vm.points.length, 1);

      // Poor accuracy fix (> 25m) must be ignored.
      locationRepo.emit(
        GpsFix(
          lat: _latAfterMeters(100),
          lng: _startLng,
          accuracyMeters: 45.0,
          time: t0.add(const Duration(seconds: 20)),
          speed: 3.0,
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(vm.points.length, 1);
      expect(vm.distanceMeters, 0.0);
      expect(vm.gpsQuality, GpsQuality.weak);

      // Valid fix 60 m away in 20 s (3.0 m/s).
      locationRepo.emit(
        GpsFix(
          lat: _latAfterMeters(60),
          lng: _startLng,
          accuracyMeters: 6.0,
          time: t0.add(const Duration(seconds: 20)),
          speed: 3.0,
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(vm.points.length, 2);
      expect(vm.distanceMeters, closeTo(60.0, 0.5));
      expect(vm.gpsQuality, GpsQuality.good);

      vm.dispose();
    });

    test('too-short run is not saved and reports too short', () async {
      final vm = createVm();
      await vm.prepare();
      await vm.start();

      final t0 = DateTime(2026, 12, 29, 7, 0, 0);
      locationRepo.emit(
        GpsFix(
          lat: _startLat,
          lng: _startLng,
          accuracyMeters: 5.0,
          time: t0,
          speed: 2.5,
        ),
      );
      locationRepo.emit(
        GpsFix(
          lat: _latAfterMeters(40),
          lng: _startLng,
          accuracyMeters: 5.0,
          time: t0.add(const Duration(seconds: 15)),
          speed: 2.6,
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 20));

      final result = await vm.finish();

      expect(result, isNull);
      expect(runRepo.saveCount, 0);
      expect(vm.errorMessage?.toLowerCase(), contains('too short'));

      vm.dispose();
    });

    test('unfinished run is restored via recoverUnfinished', () async {
      final t0 = DateTime(2026, 12, 29, 7, 0, 0);
      activeStorage.stored = ActiveRunSnapshot(
        startedAt: t0,
        state: 'paused',
        movingSeconds: 185,
        points: [
          RoutePoint(
            lat: _startLat,
            lng: _startLng,
            elapsedSeconds: 0,
            time: t0,
          ),
          RoutePoint(
            lat: _latAfterMeters(500),
            lng: _startLng,
            elapsedSeconds: 185,
            time: t0.add(const Duration(seconds: 185)),
          ),
        ],
      );

      final vm = createVm();
      await vm.prepare();
      expect(vm.hasRecoverableRun, isTrue);

      await vm.recoverUnfinished();
      expect(vm.state, RunTrackerState.paused);
      expect(vm.movingSeconds, 185);
      expect(vm.distanceMeters, closeTo(500.0, 0.5));
      expect(vm.points.length, 2);
      expect(vm.hasRecoverableRun, isFalse);

      vm.dispose();
    });

    test('permission denied and location services off are reported', () async {
      locationRepo.serviceEnabled = false;
      final vm1 = createVm();
      await vm1.prepare();
      expect(vm1.state, RunTrackerState.locationServicesOff);
      vm1.dispose();

      locationRepo.serviceEnabled = true;
      locationRepo.checkResult = LocationPermission.denied;
      locationRepo.requestResult = LocationPermission.denied;
      final vm2 = createVm();
      await vm2.prepare();
      expect(vm2.state, RunTrackerState.needsRationale);
      await vm2.requestPermission();
      expect(vm2.state, RunTrackerState.permissionDenied);
      vm2.dispose();

      locationRepo.requestResult = LocationPermission.deniedForever;
      final vm3 = createVm();
      await vm3.prepare();
      await vm3.requestPermission();
      expect(vm3.state, RunTrackerState.permissionDeniedForever);
      vm3.dispose();

      currentUid = null;
      final vm4 = createVm();
      await vm4.prepare();
      expect(vm4.state, RunTrackerState.notSignedIn);
      vm4.dispose();
    });
  });
}
