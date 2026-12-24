import 'package:cloud_firestore/cloud_firestore.dart';

/// How mastery of a [SkillStep] is measured.
enum SkillRequirementType {
  reps,
  holdSeconds,
  durationMinutes;

  static SkillRequirementType fromString(String? value) {
    if (value == null) return SkillRequirementType.reps;
    final normalized = value.trim();
    return SkillRequirementType.values.firstWhere(
      (e) => e.name == normalized,
      orElse: () => SkillRequirementType.reps,
    );
  }
}

/// A single milestone step within a [SkillProgression] ladder.
class SkillStep {
  final int order;
  final String title;
  final String description;
  final SkillRequirementType requirementType;
  final int requirementValue;
  final int sets;
  final List<String> formCues;
  final String safetyTip;
  final String startImage;
  final String endImage;

  const SkillStep({
    required this.order,
    required this.title,
    required this.description,
    required this.requirementType,
    required this.requirementValue,
    required this.sets,
    required this.formCues,
    required this.safetyTip,
    required this.startImage,
    required this.endImage,
  });

  String get requirementLabel {
    switch (requirementType) {
      case SkillRequirementType.reps:
        return '$requirementValue reps';
      case SkillRequirementType.holdSeconds:
        return '$requirementValue s hold';
      case SkillRequirementType.durationMinutes:
        return '$requirementValue min';
    }
  }

  Map<String, dynamic> toMap() {
    return {
      'order': order,
      'title': title,
      'description': description,
      'requirementType': requirementType.name,
      'requirementValue': requirementValue,
      'sets': sets,
      'formCues': formCues,
      'safetyTip': safetyTip,
      'startImage': startImage,
      'endImage': endImage,
    };
  }

  factory SkillStep.fromMap(Map<String, dynamic> map) {
    final rawTitle = map['title'];
    if (rawTitle is! String || rawTitle.trim().isEmpty) {
      throw const FormatException('SkillStep title must be non-empty.');
    }

    final rawCues = (map['formCues'] as List<dynamic>?) ?? const [];

    return SkillStep(
      order: (map['order'] as num?)?.toInt() ?? 1,
      title: rawTitle.trim(),
      description: (map['description'] as String?)?.trim() ?? '',
      requirementType: SkillRequirementType.fromString(
        map['requirementType'] as String?,
      ),
      requirementValue: (map['requirementValue'] as num?)?.toInt() ?? 1,
      sets: (map['sets'] as num?)?.toInt() ?? 1,
      formCues: rawCues.whereType<String>().map((e) => e.trim()).toList(),
      safetyTip: (map['safetyTip'] as String?)?.trim() ?? '',
      startImage: (map['startImage'] as String?)?.trim() ?? '',
      endImage: (map['endImage'] as String?)?.trim() ?? '',
    );
  }
}

/// A multi-step skill progression ladder (e.g. Push-Up, Pull-Up, Run 5K).
class SkillProgression {
  final String id;
  final String name;
  final String description;
  final String category;
  final String iconKey;
  final List<SkillStep> steps;

  const SkillProgression({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.iconKey,
    required this.steps,
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'description': description,
      'category': category,
      'iconKey': iconKey,
      'steps': steps.map((s) => s.toMap()).toList(),
    };
  }

  factory SkillProgression.fromMap(String id, Map<String, dynamic> map) {
    final trimmedId = id.trim();
    if (trimmedId.isEmpty) {
      throw const FormatException('SkillProgression id cannot be empty.');
    }

    final rawName = map['name'];
    if (rawName is! String || rawName.trim().isEmpty) {
      throw const FormatException('SkillProgression name must be non-empty.');
    }

    final rawSteps = (map['steps'] as List<dynamic>?) ?? const [];
    final steps = rawSteps
        .whereType<Map>()
        .map((s) => SkillStep.fromMap(Map<String, dynamic>.from(s)))
        .toList()
      ..sort((a, b) => a.order.compareTo(b.order));

    return SkillProgression(
      id: trimmedId,
      name: rawName.trim(),
      description: (map['description'] as String?)?.trim() ?? '',
      category: (map['category'] as String?)?.trim() ?? 'calisthenics',
      iconKey: (map['iconKey'] as String?)?.trim() ?? trimmedId,
      steps: steps,
    );
  }
}

/// Per-user completion state for a single [SkillProgression].
class SkillProgress {
  final String skillId;
  final List<int> completedSteps;
  final DateTime? updatedAt;

  const SkillProgress({
    required this.skillId,
    required this.completedSteps,
    this.updatedAt,
  });

  SkillProgress copyWith({
    String? skillId,
    List<int>? completedSteps,
    DateTime? updatedAt,
  }) {
    return SkillProgress(
      skillId: skillId ?? this.skillId,
      completedSteps: completedSteps ?? this.completedSteps,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'skillId': skillId,
      'completedSteps': completedSteps,
      if (updatedAt != null) 'updatedAt': Timestamp.fromDate(updatedAt!),
    };
  }

  factory SkillProgress.fromMap(String skillId, Map<String, dynamic> map) {
    final rawSteps = (map['completedSteps'] as List<dynamic>?) ?? const [];
    final completedSteps = rawSteps
        .whereType<num>()
        .map((n) => n.toInt())
        .toList();

    final rawUpdatedAt = map['updatedAt'];
    DateTime? parsedUpdatedAt;
    if (rawUpdatedAt is Timestamp) {
      parsedUpdatedAt = rawUpdatedAt.toDate();
    } else if (rawUpdatedAt is DateTime) {
      parsedUpdatedAt = rawUpdatedAt;
    } else if (rawUpdatedAt is String) {
      parsedUpdatedAt = DateTime.tryParse(rawUpdatedAt);
    }

    return SkillProgress(
      skillId: skillId.trim(),
      completedSteps: completedSteps,
      updatedAt: parsedUpdatedAt,
    );
  }
}
