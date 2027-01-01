import 'package:cloud_firestore/cloud_firestore.dart';

class RoutePoint {
  final double lat;
  final double lng;
  final int elapsedSeconds;
  final DateTime time;
  final double? accuracyMeters;
  final double? altitudeMeters;
  final double cumulativeMeters;

  const RoutePoint({
    required this.lat,
    required this.lng,
    required this.elapsedSeconds,
    required this.time,
    this.accuracyMeters,
    this.altitudeMeters,
    this.cumulativeMeters = 0.0,
  });

  RoutePoint copyWith({
    double? lat,
    double? lng,
    int? elapsedSeconds,
    DateTime? time,
    double? accuracyMeters,
    double? altitudeMeters,
    double? cumulativeMeters,
  }) {
    return RoutePoint(
      lat: lat ?? this.lat,
      lng: lng ?? this.lng,
      elapsedSeconds: elapsedSeconds ?? this.elapsedSeconds,
      time: time ?? this.time,
      accuracyMeters: accuracyMeters ?? this.accuracyMeters,
      altitudeMeters: altitudeMeters ?? this.altitudeMeters,
      cumulativeMeters: cumulativeMeters ?? this.cumulativeMeters,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'lat': lat,
      'lng': lng,
      'elapsedSeconds': elapsedSeconds,
      'time': Timestamp.fromDate(time),
      if (accuracyMeters != null) 'accuracyMeters': accuracyMeters,
      if (altitudeMeters != null) 'altitudeMeters': altitudeMeters,
      'cumulativeMeters': cumulativeMeters,
    };
  }

  factory RoutePoint.fromMap(Map<String, dynamic> map) {
    return RoutePoint(
      lat: (map['lat'] as num).toDouble(),
      lng: (map['lng'] as num).toDouble(),
      elapsedSeconds: (map['elapsedSeconds'] as num?)?.toInt() ?? 0,
      time: _parseDateTime(map['time'], fallback: DateTime.now()),
      accuracyMeters: (map['accuracyMeters'] as num?)?.toDouble(),
      altitudeMeters: (map['altitudeMeters'] as num?)?.toDouble(),
      cumulativeMeters: (map['cumulativeMeters'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

class RunSplit {
  final int km;
  final double distanceMeters;
  final int durationSeconds;
  final double paceSecPerKm;
  final bool isPartial;
  final double startMeters;
  final double endMeters;
  final double endLat;
  final double endLng;

  const RunSplit({
    required this.km,
    required this.distanceMeters,
    required this.durationSeconds,
    required this.paceSecPerKm,
    required this.isPartial,
    required this.startMeters,
    required this.endMeters,
    required this.endLat,
    required this.endLng,
  });

  Map<String, dynamic> toMap() {
    return {
      'km': km,
      'distanceMeters': distanceMeters,
      'durationSeconds': durationSeconds,
      'paceSecPerKm': paceSecPerKm,
      'isPartial': isPartial,
      'startMeters': startMeters,
      'endMeters': endMeters,
      'endLat': endLat,
      'endLng': endLng,
    };
  }

  factory RunSplit.fromMap(Map<String, dynamic> map) {
    return RunSplit(
      km: (map['km'] as num?)?.toInt() ?? 1,
      distanceMeters: (map['distanceMeters'] as num?)?.toDouble() ?? 0.0,
      durationSeconds: (map['durationSeconds'] as num?)?.toInt() ?? 0,
      paceSecPerKm: (map['paceSecPerKm'] as num?)?.toDouble() ?? 0.0,
      isPartial: (map['isPartial'] as bool?) ?? false,
      startMeters: (map['startMeters'] as num?)?.toDouble() ?? 0.0,
      endMeters: (map['endMeters'] as num?)?.toDouble() ?? 0.0,
      endLat: (map['endLat'] as num?)?.toDouble() ?? 0.0,
      endLng: (map['endLng'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

class CompletedRun {
  final String id;
  final DateTime startedAt;
  final int durationSeconds;
  final double distanceMeters;
  final double avgPaceSecPerKm;
  final double elevationGainMeters;
  final List<RoutePoint> route;
  final List<RunSplit> splits;

  const CompletedRun({
    required this.id,
    required this.startedAt,
    required this.durationSeconds,
    required this.distanceMeters,
    required this.avgPaceSecPerKm,
    this.elevationGainMeters = 0.0,
    required this.route,
    required this.splits,
  });

  RunSplit? get fastestSplit {
    final full = splits.where((s) => !s.isPartial).toList();
    if (full.length < 2) return null;
    RunSplit best = full.first;
    for (final split in full.skip(1)) {
      if (split.paceSecPerKm < best.paceSecPerKm) {
        best = split;
      }
    }
    return best;
  }

  RunSplit? get slowestSplit {
    final full = splits.where((s) => !s.isPartial).toList();
    if (full.length < 2) return null;
    RunSplit worst = full.first;
    for (final split in full.skip(1)) {
      if (split.paceSecPerKm > worst.paceSecPerKm) {
        worst = split;
      }
    }
    return worst;
  }

  CompletedRun copyWith({
    String? id,
    DateTime? startedAt,
    int? durationSeconds,
    double? distanceMeters,
    double? avgPaceSecPerKm,
    double? elevationGainMeters,
    List<RoutePoint>? route,
    List<RunSplit>? splits,
  }) {
    return CompletedRun(
      id: id ?? this.id,
      startedAt: startedAt ?? this.startedAt,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      distanceMeters: distanceMeters ?? this.distanceMeters,
      avgPaceSecPerKm: avgPaceSecPerKm ?? this.avgPaceSecPerKm,
      elevationGainMeters: elevationGainMeters ?? this.elevationGainMeters,
      route: route ?? this.route,
      splits: splits ?? this.splits,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'startedAt': Timestamp.fromDate(startedAt),
      'durationSeconds': durationSeconds,
      'distanceMeters': distanceMeters,
      'avgPaceSecPerKm': avgPaceSecPerKm,
      'elevationGainMeters': elevationGainMeters,
      'route': route.map((p) => p.toMap()).toList(),
      'splits': splits.map((s) => s.toMap()).toList(),
    };
  }

  factory CompletedRun.fromMap(String id, Map<String, dynamic> map) {
    final trimmedId = id.trim();
    if (trimmedId.isEmpty) {
      throw const FormatException('CompletedRun id cannot be empty.');
    }

    final rawRoute = (map['route'] as List<dynamic>?) ?? const [];
    final route = rawRoute
        .whereType<Map>()
        .map((p) => RoutePoint.fromMap(Map<String, dynamic>.from(p)))
        .toList();

    final rawSplits = (map['splits'] as List<dynamic>?) ?? const [];
    final splits = rawSplits
        .whereType<Map>()
        .map((s) => RunSplit.fromMap(Map<String, dynamic>.from(s)))
        .toList();

    return CompletedRun(
      id: trimmedId,
      startedAt: _parseDateTime(map['startedAt'], fallback: DateTime.now()),
      durationSeconds: (map['durationSeconds'] as num?)?.toInt() ?? 0,
      distanceMeters: (map['distanceMeters'] as num?)?.toDouble() ?? 0.0,
      avgPaceSecPerKm: (map['avgPaceSecPerKm'] as num?)?.toDouble() ?? 0.0,
      elevationGainMeters:
          (map['elevationGainMeters'] as num?)?.toDouble() ?? 0.0,
      route: route,
      splits: splits,
    );
  }
}

enum RunInsightKind { pacing, fade, consistency, achievement }

class RunInsight {
  final RunInsightKind kind;
  final String title;
  final String message;

  const RunInsight({
    required this.kind,
    required this.title,
    required this.message,
  });
}

DateTime _parseDateTime(Object? raw, {required DateTime fallback}) {
  if (raw is Timestamp) return raw.toDate();
  if (raw is DateTime) return raw;
  if (raw is String) return DateTime.tryParse(raw) ?? fallback;
  return fallback;
}
