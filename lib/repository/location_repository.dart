import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';

/// A single GPS position fix emitted during run tracking.
class GpsFix {
  final double lat;
  final double lng;
  final double accuracyMeters;
  final DateTime time;
  final double speed;

  const GpsFix({
    required this.lat,
    required this.lng,
    required this.accuracyMeters,
    required this.time,
    required this.speed,
  });
}

/// Abstraction over platform location permissions, services, and GPS stream.
abstract class LocationRepository {
  Future<LocationPermission> checkPermission();
  Future<LocationPermission> requestPermission();
  Future<bool> isLocationServiceEnabled();
  Future<bool> openAppSettings();
  Future<bool> openLocationSettings();
  Stream<GpsFix> positions();
}

/// Production [LocationRepository] backed by the `geolocator` plugin.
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

    return Geolocator.getPositionStream(locationSettings: settings).map(
      (position) => GpsFix(
        lat: position.latitude,
        lng: position.longitude,
        accuracyMeters: position.accuracy,
        time: position.timestamp,
        speed: position.speed,
      ),
    );
  }
}
