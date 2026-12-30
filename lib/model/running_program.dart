import 'package:resolve/model/user_profile.dart';

/// Kind of session scheduled for a running program day.
enum RunningSessionType {
  run,
  intervals,
  walkRun,
  tempo,
  longRun,
  crossTrain,
  strength,
  rest;

  String get label {
    switch (this) {
      case RunningSessionType.run:
        return 'Easy run';
      case RunningSessionType.intervals:
        return 'Intervals';
      case RunningSessionType.walkRun:
        return 'Run/walk';
      case RunningSessionType.tempo:
        return 'Tempo';
      case RunningSessionType.longRun:
        return 'Long run';
      case RunningSessionType.crossTrain:
        return 'Cross-train';
      case RunningSessionType.strength:
        return 'Strength';
      case RunningSessionType.rest:
        return 'Rest';
    }
  }

  static RunningSessionType fromString(String? value) {
    final normalized = value?.trim().toLowerCase();
    for (final type in RunningSessionType.values) {
      if (type.name.toLowerCase() == normalized) return type;
    }
    throw FormatException('Unknown running session type: $value');
  }
}

/// One scheduled day in a running program week.
class RunningDay {
  final int dayOfWeek; // 1 = Monday ... 7 = Sunday
  final RunningSessionType type;
  final String title;
  final String details;
  final int? durationMinutes;
  final double? distanceKm;

  const RunningDay({
    required this.dayOfWeek,
    required this.type,
    required this.title,
    this.details = '',
    this.durationMinutes,
    this.distanceKm,
  });

  bool get isRestDay => type == RunningSessionType.rest;

  String get dayLabel {
    const names = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    if (dayOfWeek < 1 || dayOfWeek > 7) return '';
    return names[dayOfWeek - 1];
  }

  /// Short target such as "5 km · 32 min", or an empty string for rest days.
  String get targetLabel {
    final parts = <String>[];
    final km = distanceKm;
    if (km != null && km > 0) {
      final value = km == km.roundToDouble()
          ? km.toStringAsFixed(0)
          : km.toStringAsFixed(1);
      parts.add('$value km');
    }
    final minutes = durationMinutes;
    if (minutes != null && minutes > 0) {
      parts.add('$minutes min');
    }
    return parts.join(' · ');
  }

  Map<String, dynamic> toMap() {
    return {
      'dayOfWeek': dayOfWeek,
      'type': type.name,
      'title': title,
      'details': details,
      if (distanceKm != null) 'distanceKm': distanceKm,
      if (durationMinutes != null) 'durationMinutes': durationMinutes,
    };
  }

  factory RunningDay.fromMap(Map<String, dynamic> map) {
    final day = _parseInt(map['dayOfWeek']);
    if (day == null || day < 1 || day > 7) {
      throw const FormatException('RunningDay dayOfWeek must be 1 to 7.');
    }
    final title = (map['title'] as String?)?.trim();
    if (title == null || title.isEmpty) {
      throw const FormatException('RunningDay title must be non-empty.');
    }
    final rawDistance = _parseDouble(map['distanceKm']);
    final rawDuration = _parseInt(map['durationMinutes']);

    return RunningDay(
      dayOfWeek: day,
      type: RunningSessionType.fromString(map['type'] as String?),
      title: title,
      details: (map['details'] as String?)?.trim() ?? '',
      distanceKm: rawDistance != null && rawDistance > 0 ? rawDistance : null,
      durationMinutes: rawDuration != null && rawDuration > 0
          ? rawDuration
          : null,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is RunningDay &&
        other.dayOfWeek == dayOfWeek &&
        other.type == type &&
        other.title == title &&
        other.details == details &&
        other.durationMinutes == durationMinutes &&
        other.distanceKm == distanceKm;
  }

  @override
  int get hashCode => Object.hash(
    dayOfWeek,
    type,
    title,
    details,
    durationMinutes,
    distanceKm,
  );
}

/// One week of a running program with all seven days (rest days included).
class RunningWeek {
  final int weekNumber;
  final String focus;
  final List<RunningDay> days;

  const RunningWeek({
    required this.weekNumber,
    required this.focus,
    required this.days,
  });

  int get sessionCount => days.where((day) => !day.isRestDay).length;

  Map<String, dynamic> toMap() {
    return {
      'week': weekNumber,
      'focus': focus,
      'days': days.map((day) => day.toMap()).toList(),
    };
  }

  factory RunningWeek.fromMap(Map<String, dynamic> map) {
    final week = _parseInt(map['week']);
    if (week == null || week < 1) {
      throw const FormatException('RunningWeek week must be at least 1.');
    }
    final rawDays = map['days'];
    if (rawDays is! List) {
      throw const FormatException('RunningWeek days must be a list.');
    }
    final days = <RunningDay>[];
    for (final item in rawDays) {
      if (item is! Map) {
        throw const FormatException('RunningWeek day entries must be maps.');
      }
      days.add(RunningDay.fromMap(Map<String, dynamic>.from(item)));
    }
    days.sort((a, b) => a.dayOfWeek.compareTo(b.dayOfWeek));
    if (days.length != 7) {
      throw FormatException(
        'RunningWeek $week must have 7 days, found ${days.length}.',
      );
    }
    for (var i = 0; i < days.length; i++) {
      if (days[i].dayOfWeek != i + 1) {
        throw FormatException(
          'RunningWeek $week must contain each weekday 1 to 7 once.',
        );
      }
    }
    return RunningWeek(
      weekNumber: week,
      focus: (map['focus'] as String?)?.trim() ?? '',
      days: List.unmodifiable(days),
    );
  }
}

/// A running training plan with a week-by-week, day-by-day schedule.
class RunningProgram {
  final String id;
  final String title;
  final String subtitle;
  final String description;
  final FitnessLevel level;
  final int weeks;
  final int daysPerWeek;
  final String distanceLabel;
  final int sortOrder;
  final List<RunningWeek> schedule;

  const RunningProgram({
    required this.id,
    required this.title,
    this.subtitle = '',
    this.description = '',
    required this.level,
    required this.weeks,
    required this.daysPerWeek,
    this.distanceLabel = '',
    this.sortOrder = 0,
    required this.schedule,
  });

  int get totalSessions =>
      schedule.fold(0, (sum, week) => sum + week.sessionCount);

  RunningWeek? weekByNumber(int weekNumber) {
    for (final week in schedule) {
      if (week.weekNumber == weekNumber) return week;
    }
    return null;
  }

  RunningDay? findDay(int weekNumber, int dayOfWeek) {
    final week = weekByNumber(weekNumber);
    if (week == null) return null;
    for (final day in week.days) {
      if (day.dayOfWeek == dayOfWeek) return day;
    }
    return null;
  }

  /// Looks up a day for a session key such as "w2d3".
  RunningDay? findDayByKey(String sessionKey) {
    final match = RegExp(r'^w(\d+)d(\d+)$').firstMatch(sessionKey.trim());
    if (match == null) return null;
    final week = int.tryParse(match.group(1)!);
    final day = int.tryParse(match.group(2)!);
    if (week == null || day == null) return null;
    return findDay(week, day);
  }

  static String sessionKey(int weekNumber, int dayOfWeek) =>
      'w${weekNumber}d$dayOfWeek';

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'subtitle': subtitle,
      'description': description,
      'level': level.name,
      'weeks': weeks,
      'daysPerWeek': daysPerWeek,
      'distanceLabel': distanceLabel,
      'sortOrder': sortOrder,
      'schedule': schedule.map((week) => week.toMap()).toList(),
    };
  }

  factory RunningProgram.fromMap(String id, Map<String, dynamic> map) {
    final trimmedId = id.trim();
    if (trimmedId.isEmpty) {
      throw const FormatException('RunningProgram id cannot be empty.');
    }
    final rawTitle = map['title'];
    if (rawTitle is! String || rawTitle.trim().isEmpty) {
      throw const FormatException('RunningProgram title must be non-empty.');
    }
    final rawSchedule = map['schedule'];
    if (rawSchedule is! List || rawSchedule.isEmpty) {
      throw const FormatException('RunningProgram schedule must be non-empty.');
    }
    final schedule = <RunningWeek>[];
    for (final item in rawSchedule) {
      if (item is! Map) {
        throw const FormatException('RunningProgram weeks must be maps.');
      }
      schedule.add(RunningWeek.fromMap(Map<String, dynamic>.from(item)));
    }
    schedule.sort((a, b) => a.weekNumber.compareTo(b.weekNumber));
    for (var i = 0; i < schedule.length; i++) {
      if (schedule[i].weekNumber != i + 1) {
        throw const FormatException(
          'RunningProgram weeks must be numbered 1 to weeks.',
        );
      }
    }

    final weeks = _parseInt(map['weeks']) ?? schedule.length;
    if (weeks != schedule.length) {
      throw FormatException(
        'RunningProgram weeks ($weeks) does not match schedule length '
        '(${schedule.length}).',
      );
    }
    final daysPerWeek = _parseInt(map['daysPerWeek']) ??
        (schedule.isNotEmpty ? schedule.first.sessionCount : 0);
    for (final week in schedule) {
      if (week.sessionCount != daysPerWeek) {
        throw FormatException(
          'Every week must have $daysPerWeek training days '
          '(week ${week.weekNumber} has ${week.sessionCount}).',
        );
      }
    }
    if (daysPerWeek < 1 || daysPerWeek > 7) {
      throw const FormatException('RunningProgram daysPerWeek must be 1 to 7.');
    }

    return RunningProgram(
      id: trimmedId,
      title: rawTitle.trim(),
      subtitle: (map['subtitle'] as String?)?.trim() ?? '',
      description: (map['description'] as String?)?.trim() ?? '',
      level: FitnessLevel.fromString(map['level'] as String?),
      weeks: weeks,
      daysPerWeek: daysPerWeek,
      distanceLabel: (map['distanceLabel'] as String?)?.trim() ?? '',
      sortOrder: _parseInt(map['sortOrder']) ?? 0,
      schedule: List.unmodifiable(schedule),
    );
  }
}

int? _parseInt(Object? value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value.trim());
  return null;
}

double? _parseDouble(Object? value) {
  if (value is double) return value;
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value.trim());
  return null;
}
