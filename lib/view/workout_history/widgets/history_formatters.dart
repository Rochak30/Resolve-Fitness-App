import 'package:flutter/material.dart';
import 'package:resolve/model/training_preferences.dart';

/// Formatting and visual mapping helpers for Workout History screens/widgets.
class HistoryFormatters {
  HistoryFormatters._();

  static const List<String> _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  static String formatDuration(int totalSeconds) {
    if (totalSeconds <= 0) return '0m';
    final totalMinutes = totalSeconds ~/ 60;
    final hours = totalMinutes ~/ 60;
    final minutes = totalMinutes % 60;
    if (hours > 0 && minutes > 0) return '${hours}h ${minutes}m';
    if (hours > 0) return '${hours}h';
    if (totalMinutes > 0) return '${totalMinutes}m';
    return '${totalSeconds}s';
  }

  static String formatWeight(double kg) {
    if (kg == kg.roundToDouble()) {
      return '${kg.toInt()} kg';
    }
    return '${kg.toStringAsFixed(1)} kg';
  }

  static String formatShortDate(DateTime date) {
    return '${_months[date.month - 1]} ${date.day}, ${date.year}';
  }

  static String formatGroupDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(date.year, date.month, date.day);
    final diffDays = today.difference(target).inDays;
    if (diffDays == 0) return 'Today';
    if (diffDays == 1) return 'Yesterday';
    return formatShortDate(date);
  }

  static String formatTime(DateTime date) {
    final hour24 = date.hour;
    final period = hour24 >= 12 ? 'PM' : 'AM';
    final hour12 = hour24 % 12 == 0 ? 12 : hour24 % 12;
    final minute = date.minute.toString().padLeft(2, '0');
    return '$hour12:$minute $period';
  }

  static String trainingTypeLabel(TrainingType type) {
    switch (type) {
      case TrainingType.weightTraining:
        return 'Weight Training';
      case TrainingType.calisthenics:
        return 'Calisthenics';
      case TrainingType.running:
        return 'Running';
      case TrainingType.functionalHiit:
        return 'HIIT';
    }
  }

  static IconData trainingTypeIcon(TrainingType type) {
    switch (type) {
      case TrainingType.weightTraining:
        return Icons.fitness_center;
      case TrainingType.calisthenics:
        return Icons.accessibility_new;
      case TrainingType.running:
        return Icons.directions_run;
      case TrainingType.functionalHiit:
        return Icons.flash_on;
    }
  }

  static String heroTagForWorkout(String id, DateTime date) {
    final suffix = id.isNotEmpty ? id : date.microsecondsSinceEpoch.toString();
    return 'history-training-icon-$suffix';
  }
}
