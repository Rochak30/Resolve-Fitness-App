import 'package:cloud_firestore/cloud_firestore.dart';

enum RepExerciseType {
  pullUp,
  pushUp;

  String get title {
    switch (this) {
      case RepExerciseType.pullUp:
        return 'Pull-Up';
      case RepExerciseType.pushUp:
        return 'Push-Up';
    }
  }

  String get trackerTitle => '$title Tracker';

  String get sessionTitle => '$title Session';

  String get pluralLabel {
    switch (this) {
      case RepExerciseType.pullUp:
        return 'Pull-Ups';
      case RepExerciseType.pushUp:
        return 'Push-Ups';
    }
  }

  String get muscleFocus {
    switch (this) {
      case RepExerciseType.pullUp:
        return 'Back, lats & grip';
      case RepExerciseType.pushUp:
        return 'Chest, shoulders & triceps';
    }
  }

  String get formCue {
    switch (this) {
      case RepExerciseType.pullUp:
        return 'Start from a full hang, pull your chest toward the bar, '
            'then lower under control until your arms are straight.';
      case RepExerciseType.pushUp:
        return 'Keep your body in one straight line from head to heels, '
            'lower your chest to the floor, then press back up tall.';
    }
  }

  static RepExerciseType? fromKey(String? value) {
    if (value == null) return null;
    for (final type in RepExerciseType.values) {
      if (type.name == value) return type;
    }
    return null;
  }
}

class RepSet {
  final int reps;

  const RepSet({required this.reps});

  Map<String, dynamic> toMap() {
    return {'reps': reps};
  }

  factory RepSet.fromMap(Map<String, dynamic> map) {
    final reps = (map['reps'] as num?)?.toInt() ?? 0;
    if (reps <= 0) {
      throw const FormatException('RepSet reps must be positive.');
    }
    return RepSet(reps: reps);
  }

  @override
  bool operator ==(Object other) => other is RepSet && other.reps == reps;

  @override
  int get hashCode => reps.hashCode;

  @override
  String toString() => 'RepSet($reps)';
}

class RepSession {
  static const int maxRepsPerSet = 1000;
  static const int maxSetsPerSession = 100;

  final String id;
  final RepExerciseType type;
  final List<RepSet> sets;
  final int durationSeconds;
  final DateTime completedAt;

  const RepSession({
    required this.id,
    required this.type,
    required this.sets,
    required this.durationSeconds,
    required this.completedAt,
  });

  int get totalReps => sets.fold<int>(0, (total, item) => total + item.reps);

  int get bestSet =>
      sets.fold<int>(0, (best, item) => item.reps > best ? item.reps : best);

  int get setCount => sets.length;

  double get averageRepsPerSet =>
      sets.isEmpty ? 0 : totalReps / sets.length;

  RepSession copyWith({
    String? id,
    RepExerciseType? type,
    List<RepSet>? sets,
    int? durationSeconds,
    DateTime? completedAt,
  }) {
    return RepSession(
      id: id ?? this.id,
      type: type ?? this.type,
      sets: sets ?? this.sets,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      completedAt: completedAt ?? this.completedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'type': type.name,
      'sets': sets.map((item) => item.toMap()).toList(),
      'totalReps': totalReps,
      'durationSeconds': durationSeconds,
      'completedAt': Timestamp.fromDate(completedAt),
    };
  }

  Map<String, dynamic> toJson() {
    return {
      'type': type.name,
      'sets': sets.map((item) => item.toMap()).toList(),
      'totalReps': totalReps,
      'durationSeconds': durationSeconds,
      'completedAt': completedAt.toUtc().toIso8601String(),
    };
  }

  factory RepSession.fromMap(String id, Map<String, dynamic> map) {
    final trimmedId = id.trim();
    if (trimmedId.isEmpty) {
      throw const FormatException('RepSession id cannot be empty.');
    }

    final type = RepExerciseType.fromKey(map['type'] as String?);
    if (type == null) {
      throw FormatException(
        'Invalid RepExerciseType "${map['type']}" in RepSession.',
      );
    }

    final rawSets = map['sets'];
    if (rawSets is! List) {
      throw const FormatException('RepSession sets must be a list.');
    }
    final sets = <RepSet>[];
    for (final item in rawSets) {
      if (item is! Map) {
        throw const FormatException('RepSession set must be a map.');
      }
      sets.add(RepSet.fromMap(Map<String, dynamic>.from(item)));
    }
    if (sets.isEmpty) {
      throw const FormatException('RepSession must contain at least one set.');
    }

    final rawDate = map['completedAt'];
    final DateTime completedAt;
    if (rawDate is Timestamp) {
      completedAt = rawDate.toDate();
    } else if (rawDate is DateTime) {
      completedAt = rawDate;
    } else if (rawDate is String) {
      final parsed = DateTime.tryParse(rawDate);
      if (parsed == null) {
        throw FormatException(
          'Invalid RepSession completedAt "$rawDate".',
        );
      }
      completedAt = parsed;
    } else if (rawDate is int) {
      completedAt = DateTime.fromMillisecondsSinceEpoch(rawDate);
    } else {
      throw const FormatException(
        'RepSession completedAt must be a timestamp.',
      );
    }

    final rawDuration = (map['durationSeconds'] as num?)?.toInt() ?? 0;

    return RepSession(
      id: trimmedId,
      type: type,
      sets: List<RepSet>.unmodifiable(sets),
      durationSeconds: rawDuration < 0 ? 0 : rawDuration,
      completedAt: completedAt,
    );
  }
}

class RepSessionOutcome {
  final RepSession session;
  final bool isNewBestSet;
  final bool isNewBestSession;
  final bool isGoalReached;
  final int todayReps;
  final int dailyGoal;

  const RepSessionOutcome({
    required this.session,
    required this.isNewBestSet,
    required this.isNewBestSession,
    required this.isGoalReached,
    required this.todayReps,
    required this.dailyGoal,
  });
}

class RepTrackerSettings {
  static const int minDailyGoal = 5;
  static const int maxDailyGoal = 1000;
  static const int minRestSeconds = 15;
  static const int maxRestSeconds = 300;
  static const int defaultPullUpGoal = 30;
  static const int defaultPushUpGoal = 100;
  static const int defaultRestSeconds = 60;

  final int pullUpDailyGoal;
  final int pushUpDailyGoal;
  final int restSeconds;
  final DateTime updatedAt;

  const RepTrackerSettings({
    required this.pullUpDailyGoal,
    required this.pushUpDailyGoal,
    required this.restSeconds,
    required this.updatedAt,
  });

  static final RepTrackerSettings defaults = RepTrackerSettings(
    pullUpDailyGoal: defaultPullUpGoal,
    pushUpDailyGoal: defaultPushUpGoal,
    restSeconds: defaultRestSeconds,
    updatedAt: DateTime.utc(2000),
  );

  int dailyGoalFor(RepExerciseType type) {
    switch (type) {
      case RepExerciseType.pullUp:
        return pullUpDailyGoal;
      case RepExerciseType.pushUp:
        return pushUpDailyGoal;
    }
  }

  RepTrackerSettings copyWith({
    int? pullUpDailyGoal,
    int? pushUpDailyGoal,
    int? restSeconds,
    DateTime? updatedAt,
  }) {
    return RepTrackerSettings(
      pullUpDailyGoal: pullUpDailyGoal ?? this.pullUpDailyGoal,
      pushUpDailyGoal: pushUpDailyGoal ?? this.pushUpDailyGoal,
      restSeconds: restSeconds ?? this.restSeconds,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'pullUpDailyGoal': pullUpDailyGoal,
      'pushUpDailyGoal': pushUpDailyGoal,
      'restSeconds': restSeconds,
      'updatedAt': updatedAt.toUtc().toIso8601String(),
    };
  }

  factory RepTrackerSettings.fromMap(Map<String, dynamic> map) {
    int parseGoal(dynamic value, int fallback) {
      if (value is num) {
        return value
            .toInt()
            .clamp(minDailyGoal, maxDailyGoal)
            .toInt();
      }
      return fallback;
    }

    int parseRest(dynamic value) {
      if (value is num) {
        return value
            .toInt()
            .clamp(minRestSeconds, maxRestSeconds)
            .toInt();
      }
      return defaultRestSeconds;
    }

    DateTime parseUpdatedAt(dynamic value) {
      if (value is Timestamp) return value.toDate();
      if (value is DateTime) return value;
      if (value is String) {
        final parsed = DateTime.tryParse(value);
        if (parsed != null) return parsed;
      }
      if (value is int) return DateTime.fromMillisecondsSinceEpoch(value);
      return defaults.updatedAt;
    }

    return RepTrackerSettings(
      pullUpDailyGoal: parseGoal(
        map['pullUpDailyGoal'],
        defaultPullUpGoal,
      ),
      pushUpDailyGoal: parseGoal(
        map['pushUpDailyGoal'],
        defaultPushUpGoal,
      ),
      restSeconds: parseRest(map['restSeconds']),
      updatedAt: parseUpdatedAt(map['updatedAt']),
    );
  }
}
