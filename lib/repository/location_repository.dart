import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';

class GpsFix {
  final double lat;
  final double lng;
  final double accuracyMeters;
  final DateTime time;
  final double speed;
  final double? altitudeMeters;

  const GpsFix({
    required this.lat,
    required this.lng,
    required this.accuracyMeters,
    required this.time,
    required this.speed,
    this.altitudeMeters,
  });
}

abstract class LocationRepository {
  Future<LocationPermission> checkPermission();
  Future<LocationPermission> requestPermission();
  Future<bool> isLocationServiceEnabled();
  Future<bool> openAppSettings();
  Future<bool> openLocationSettings();

  /// One-shot best fix, used to warm up GPS and centre the live map
  /// before a run starts. Returns null when no fix is available.
  Future<GpsFix?> getCurrentPosition();

  Stream<GpsFix> positions();
}

class GeolocatorLocationRepository implements LocationRepository {
  @override
  Future<LocationPermission> checkPermission() {
    return Geolocator.checkPermission();
  }

  @override
  Future<LocationPermission> requestPermission() {
    return Geolocator.requestPermission();
  }

  @override
  Future<bool> isLocationServiceEnabled() {
    return Geolocator.isLocationServiceEnabled();
  }

  @override
  Future<bool> openAppSettings() {
    return Geolocator.openAppSettings();
  }

  @override
  Future<bool> openLocationSettings() {
    return Geolocator.openLocationSettings();
  }

  @override
  Future<GpsFix?> getCurrentPosition() async {
    try {
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.best,
          timeLimit: Duration(seconds: 10),
        ),
      );
      return GpsFix(
        lat: position.latitude,
        lng: position.longitude,
        accuracyMeters: position.accuracy,
        time: position.timestamp,
        speed: position.speed,
        altitudeMeters: position.altitude,
      );
    } catch (_) {
      return null;
    }
  }

  @override
  Stream<GpsFix> positions() {
    final LocationSettings settings;
    if (defaultTargetPlatform == TargetPlatform.android) {
      settings = AndroidSettings(
        accuracy: LocationAccuracy.best,
        distanceFilter: 5,
        intervalDuration: const Duration(seconds: 2),
        foregroundNotificationConfig: const ForegroundNotificationConfig(
          notificationTitle: 'Resolve',
          notificationText: 'Recording your run',
          enableWakeLock: true,
          setOngoing: true,
        ),
      );
    } else if (defaultTargetPlatform == TargetPlatform.iOS ||
        defaultTargetPlatform == TargetPlatform.macOS) {
      settings = AppleSettings(
        accuracy: LocationAccuracy.best,
        distanceFilter: 5,
        activityType: ActivityType.fitness,
        pauseLocationUpdatesAutomatically: false,
        allowBackgroundLocationUpdates: true,
        showBackgroundLocationIndicator: true,
      );
    } else {
      settings = const LocationSettings(
        accuracy: LocationAccuracy.best,
        distanceFilter: 5,
      );
    }

    return Geolocator.getPositionStream(locationSettings: settings).transform(
      StreamTransformer<Position, GpsFix>.fromHandlers(
        handleData: (position, sink) {
          // TEMPORARY debug logging
          if (kDebugMode) {
            debugPrint(
              '[LocationRepository] position received: '
              'lat=${position.latitude}, lng=${position.longitude}, '
              'accuracy=${position.accuracy}, speed=${position.speed}',
            );
          }
          sink.add(
            GpsFix(
              lat: position.latitude,
              lng: position.longitude,
              accuracyMeters: position.accuracy,
              time: position.timestamp,
              speed: position.speed,
              altitudeMeters: position.altitude,
            ),
          );
        },
        handleError: (error, stackTrace, sink) {
          // TEMPORARY debug logging
          if (kDebugMode) {
            debugPrint('[LocationRepository] stream error: $error');
          }
          sink.addError(error, stackTrace);
        },
      ),
    );
  }
}
