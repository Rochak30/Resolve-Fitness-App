import 'package:flutter/material.dart';
import 'package:resolve/model/training_preferences.dart';

/// Pure visual helpers for Skill Progressions (no widget classes).
class SkillVisuals {
  SkillVisuals._();

  static IconData iconForKey(String iconKey, String category) {
    switch (iconKey) {
      case 'push_up':
        return Icons.fitness_center_rounded;
      case 'pull_up':
        return Icons.accessibility_new_rounded;
      case 'pistol_squat':
        return Icons.airline_seat_legroom_extra_rounded;
      case 'run_5k':
        return Icons.directions_run_rounded;
      default:
        return category == TrainingType.running.name
            ? Icons.directions_run_rounded
            : Icons.sports_gymnastics_rounded;
    }
  }

  static String categoryLabel(String category) {
    if (category == TrainingType.running.name) return 'Running';
    if (category == TrainingType.calisthenics.name) return 'Calisthenics';
    if (category.isEmpty) return 'Skill';
    return category[0].toUpperCase() + category.substring(1);
  }

  static String heroTag(String skillId) => 'skill-icon-$skillId';
}
