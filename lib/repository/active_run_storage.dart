import 'dart:convert';

import 'package:resolve/model/completed_run.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Snapshot of an in-progress run persisted locally for crash recovery.
class ActiveRunSnapshot {
  final DateTime startedAt;
  final String state;
  final int movingSeconds;
  final List<RoutePoint> points;

  const ActiveRunSnapshot({
    required this.startedAt,
    required this.state,
    required this.movingSeconds,
    required this.points,
  });

  Map<String, dynamic> toJsonMap() {
    return {
      'startedAt': startedAt.toIso8601String(),
      'state': state,
      'movingSeconds': movingSeconds,
      'points': points
          .map(
            (p) => {
              'lat': p.lat,
              'lng': p.lng,
              'elapsedSeconds': p.elapsedSeconds,
              'time': p.time.toIso8601String(),
              if (p.accuracyMeters != null) 'accuracyMeters': p.accuracyMeters,
              'cumulativeMeters': p.cumulativeMeters,
            },
          )
          .toList(),
    };
  }

  factory ActiveRunSnapshot.fromJsonMap(Map<String, dynamic> map) {
    final rawStartedAt = map['startedAt'] as String?;
    final startedAt =
        rawStartedAt != null ? DateTime.tryParse(rawStartedAt) : null;
    if (startedAt == null) {
      throw const FormatException('ActiveRunSnapshot missing startedAt.');
    }

    final rawPoints = (map['points'] as List<dynamic>?) ?? const [];
    final points = rawPoints
        .whereType<Map>()
        .map((p) => RoutePoint.fromMap(Map<String, dynamic>.from(p)))
        .toList();

    return ActiveRunSnapshot(
      startedAt: startedAt,
      state: (map['state'] as String?) ?? 'paused',
      movingSeconds: (map['movingSeconds'] as num?)?.toInt() ?? 0,
      points: points,
    );
  }
}

/// Crash-recovery persistence for an active run using `shared_preferences`.
class ActiveRunStorage {
  static const String _storageKey = 'resolve_active_run_snapshot';

  final Future<SharedPreferences> Function() _prefsProvider;

  ActiveRunStorage({Future<SharedPreferences> Function()? prefsProvider})
      : _prefsProvider = prefsProvider ?? SharedPreferences.getInstance;

  Future<void> save(ActiveRunSnapshot snapshot) async {
    final prefs = await _prefsProvider();
    final encoded = json.encode(snapshot.toJsonMap());
    await prefs.setString(_storageKey, encoded);
  }

  Future<ActiveRunSnapshot?> load() async {
    final prefs = await _prefsProvider();
    final raw = prefs.getString(_storageKey);
    if (raw == null || raw.trim().isEmpty) return null;

    try {
      final decoded = json.decode(raw);
      if (decoded is! Map) return null;
      return ActiveRunSnapshot.fromJsonMap(Map<String, dynamic>.from(decoded));
    } catch (_) {
      return null;
    }
  }

  Future<void> clear() async {
    final prefs = await _prefsProvider();
    await prefs.remove(_storageKey);
  }
}
