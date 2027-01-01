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

double _latAfterMeters(double meters) =>
    _startLat + (meters / _metersPerLatDegree);

class _FakeLocationRepository implements LocationRepository {
  LocationPermission checkResult = LocationPermission.whileInUse;
  LocationPermission requestResult = LocationPermission.whileInUse;
  bool serviceEnabled = true;
  GpsFix? currentPositionFix;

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
  Future<GpsFix?> getCurrentPosition() async => currentPositionFix;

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
  late DateTime currentNow;

  RunTrackerViewModel createVm() {
    return RunTrackerViewModel(
      locationRepository: locationRepo,
      runRepository: runRepo,
      activeRunStorage: activeStorage,
      currentUserIdProvider: () => currentUid,
      clock: () => currentNow,
    );
  }

  setUp(() {
    locationRepo = _FakeLocationRepository();
    activeStorage = _FakeActiveRunStorage();
    runRepo = _FakeRunRepository();
    currentUid = 'user-123';
    currentNow = DateTime(2026, 12, 29, 7, 0, 0);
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

    test(
      'distance accumulates from fake stream and ignores poor accuracy',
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
      },
    );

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

    test('bad first fix far away followed by 20 good fixes measures only the good fixes', () async {
      final vm = createVm();
      await vm.prepare();
      await vm.start();

      // Bad first fix 5 km away.
      locationRepo.emit(
        GpsFix(
          lat: _latAfterMeters(5000),
          lng: _startLng,
          accuracyMeters: 6.0,
          time: currentNow,
          speed: 0.0,
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 10));
      expect(vm.points.length, 1);

      // 20 good fixes near start, 10 m every 3 s (3.33 m/s <= 12 m/s).
      for (var i = 0; i < 20; i++) {
        currentNow = currentNow.add(const Duration(seconds: 3));
        locationRepo.emit(
          GpsFix(
            lat: _latAfterMeters(i * 10.0),
            lng: _startLng,
            accuracyMeters: 5.0,
            time: currentNow,
            speed: 3.3,
          ),
        );
        await Future<void>.delayed(const Duration(milliseconds: 5));
      }

      // First good fix at 0 m -> 20th good fix at 190 m => 190 m total.
      expect(vm.points.length, 20);
      expect(vm.distanceMeters, closeTo(190.0, 1.5));

      vm.dispose();
    });

    test('2 km jump in the middle followed by 10 good fixes re-baselines without adding jump distance', () async {
      final vm = createVm();
      await vm.prepare();
      await vm.start();

      // Establish >= 100 m run first: 5 fixes, 30 m every 10 s -> 120 m.
      for (var i = 0; i < 5; i++) {
        if (i > 0) {
          currentNow = currentNow.add(const Duration(seconds: 10));
        }
        locationRepo.emit(
          GpsFix(
            lat: _latAfterMeters(i * 30.0),
            lng: _startLng,
            accuracyMeters: 5.0,
            time: currentNow,
            speed: 3.0,
          ),
        );
        await Future<void>.delayed(const Duration(milliseconds: 5));
      }
      expect(vm.distanceMeters, closeTo(120.0, 1.0));

      // Jump 2 km ahead and send 10 consistent good fixes (15 m every 5 s = 3 m/s).
      for (var i = 0; i < 10; i++) {
        currentNow = currentNow.add(const Duration(seconds: 5));
        locationRepo.emit(
          GpsFix(
            lat: _latAfterMeters(2120.0 + i * 15.0),
            lng: _startLng,
            accuracyMeters: 5.0,
            time: currentNow,
            speed: 3.0,
          ),
        );
        await Future<void>.delayed(const Duration(milliseconds: 5));
      }

      // Initial 120 m + re-baseline on 5th post-jump fix (no jump distance) +
      // remaining 5 fixes * 15 m = 195 m total.
      expect(vm.distanceMeters, closeTo(195.0, 1.5));
      // Jump point itself (at 2120 m) was not counted as distance; pre-jump +
      // new baseline + 5 subsequent fixes = 11 points.
      expect(vm.points.length, 11);

      vm.dispose();
    });

    test('stale fix with old timestamp is ignored', () async {
      final vm = createVm();
      await vm.prepare();
      await vm.start();

      // Fix older than start - 2 s.
      locationRepo.emit(
        GpsFix(
          lat: _latAfterMeters(5000),
          lng: _startLng,
          accuracyMeters: 5.0,
          time: currentNow.subtract(const Duration(seconds: 5)),
          speed: 0.0,
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 10));
      expect(vm.points, isEmpty);

      // Advance arrival clock by 15 s; fix timestamp at t0 is now > 10 s old.
      final staleWithinGrace = currentNow;
      currentNow = currentNow.add(const Duration(seconds: 15));
      locationRepo.emit(
        GpsFix(
          lat: _latAfterMeters(4000),
          lng: _startLng,
          accuracyMeters: 5.0,
          time: staleWithinGrace,
          speed: 0.0,
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 10));
      expect(vm.points, isEmpty);

      // Fresh fix works normally.
      locationRepo.emit(
        GpsFix(
          lat: _startLat,
          lng: _startLng,
          accuracyMeters: 5.0,
          time: currentNow,
          speed: 3.0,
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 10));
      expect(vm.points.length, 1);

      vm.dispose();
    });

    test('normal run is unchanged', () async {
      final vm = createVm();
      await vm.prepare();
      await vm.start();

      for (var i = 0; i < 10; i++) {
        if (i > 0) {
          currentNow = currentNow.add(const Duration(seconds: 5));
        }
        locationRepo.emit(
          GpsFix(
            lat: _latAfterMeters(i * 20.0),
            lng: _startLng,
            accuracyMeters: 5.0,
            time: currentNow,
            speed: 4.0,
          ),
        );
        await Future<void>.delayed(const Duration(milliseconds: 5));
      }

      expect(vm.points.length, 10);
      expect(vm.distanceMeters, closeTo(180.0, 1.0));

      vm.dispose();
    });

    test(
      'poor accuracy fixes do not count toward the 5-fix re-baseline counter',
      () async {
        final vm = createVm();
        await vm.prepare();
        await vm.start();

        // Bad first fix 5 km away.
        locationRepo.emit(
          GpsFix(
            lat: _latAfterMeters(5000),
            lng: _startLng,
            accuracyMeters: 5.0,
            time: currentNow,
            speed: 0.0,
          ),
        );
        await Future<void>.delayed(const Duration(milliseconds: 10));
        expect(vm.points.length, 1);

        // 4 good-accuracy consistent fixes + 3 poor-accuracy fixes interleaved.
        for (var i = 0; i < 4; i++) {
          currentNow = currentNow.add(const Duration(seconds: 3));
          locationRepo.emit(
            GpsFix(
              lat: _latAfterMeters(i * 10.0),
              lng: _startLng,
              accuracyMeters: 5.0,
              time: currentNow,
              speed: 3.3,
            ),
          );
          currentNow = currentNow.add(const Duration(seconds: 1));
          locationRepo.emit(
            GpsFix(
              lat: _latAfterMeters(i * 10.0 + 3.0),
              lng: _startLng,
              accuracyMeters: 50.0,
              time: currentNow,
              speed: 3.0,
            ),
          );
          await Future<void>.delayed(const Duration(milliseconds: 5));
        }

        // Only 4 speed-rejected fixes so far -> must NOT have re-baselined yet.
        expect(vm.points.length, 1);
        expect(vm.distanceMeters, 0.0);

        // 5th good-accuracy consistent fix triggers re-baseline.
        currentNow = currentNow.add(const Duration(seconds: 2));
        locationRepo.emit(
          GpsFix(
            lat: _latAfterMeters(40.0),
            lng: _startLng,
            accuracyMeters: 5.0,
            time: currentNow,
            speed: 3.3,
          ),
        );
        await Future<void>.delayed(const Duration(milliseconds: 10));

        expect(vm.points.length, 5);
        expect(vm.distanceMeters, closeTo(40.0, 0.5));

        vm.dispose();
      },
    );

    test('prepare warms up GPS and exposes the current position', () async {
      locationRepo.currentPositionFix = GpsFix(
        lat: _startLat,
        lng: _startLng,
        accuracyMeters: 8.0,
        time: currentNow,
        speed: 0.0,
      );

      final vm = createVm();
      await vm.prepare();

      expect(vm.state, RunTrackerState.ready);
      expect(vm.currentPosition, isNotNull);
      expect(vm.currentPosition!.lat, _startLat);
      expect(vm.lastAccuracyMeters, 8.0);
      expect(vm.gpsQuality, GpsQuality.good);

      vm.dispose();
    });

    test(
      'starting a fresh run clears any persisted unfinished snapshot',
      () async {
        final t0 = DateTime(2026, 12, 29, 7, 0, 0);
        activeStorage.stored = ActiveRunSnapshot(
          startedAt: t0,
          state: 'paused',
          movingSeconds: 60,
          points: [
            RoutePoint(
              lat: _startLat,
              lng: _startLng,
              elapsedSeconds: 0,
              time: t0,
            ),
          ],
        );

        final vm = createVm();
        await vm.prepare();
        expect(vm.hasRecoverableRun, isTrue);

        await vm.start();
        expect(activeStorage.clearCalls, greaterThanOrEqualTo(1));
        expect(activeStorage.stored, isNull);
        expect(vm.hasRecoverableRun, isFalse);

        vm.dispose();
      },
    );

    test('live derived values: speed, calories, elevation and km split update while tracking', () async {
      final vm = createVm();
      await vm.prepare();
      await vm.start();
      expect(vm.isWaitingForGps, isTrue);

      // 12 fixes: start + 11 steps of 100 m every 25 s (4 m/s), altitude
      // climbing 3 m per step.
      for (var i = 0; i <= 11; i++) {
        locationRepo.emit(
          GpsFix(
            lat: _latAfterMeters(i * 100.0),
            lng: _startLng,
            accuracyMeters: 5.0,
            time: currentNow,
            speed: 4.0,
            altitudeMeters: 100.0 + (i * 3.0),
          ),
        );
        await Future<void>.delayed(const Duration(milliseconds: 5));
        if (i < 11) {
          currentNow = currentNow.add(const Duration(seconds: 25));
        }
      }

      expect(vm.isWaitingForGps, isFalse);
      expect(vm.distanceMeters, closeTo(1100.0, 2.0));
      expect(vm.currentSpeedKmh, closeTo(14.4, 1.5));
      expect(vm.estimatedCaloriesKcal, closeTo(77.0, 2.0));
      expect(vm.elevationGainMeters, closeTo(33.0, 0.5));
      expect(vm.lastCompletedSplit, isNotNull);
      expect(vm.lastCompletedSplit!.km, 1);
      expect(vm.distanceToNextKmMeters, closeTo(900.0, 2.0));
      expect(vm.progressToNextKm, closeTo(0.1, 0.01));
      expect(vm.points.last.altitudeMeters, 133.0);

      vm.dispose();
    });
  });
}
