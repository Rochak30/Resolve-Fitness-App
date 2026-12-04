// Owner: Rochak

import 'package:resolve/model/meal.dart';
import 'package:resolve/model/workout.dart';

// Everything the dashboard shows for today.
class DashboardSummary {
  final String userName;

  // ---------- Weekly progress ----------
  final bool isCheckedIn;
  final List<int> caloriesPerDay; // Sunday first
  final int todayIndex;

  // ---------- Today's workout ----------
  final Workout workout;

  // ---------- Today's meals ----------
  final int caloriesEaten;
  final int calorieGoal;
  final int proteinGrams;
  final int carbsGrams;
  final List<Meal> meals;

  const DashboardSummary({
    required this.userName,
    required this.isCheckedIn,
    required this.caloriesPerDay,
    required this.todayIndex,
    required this.workout,
    required this.caloriesEaten,
    required this.calorieGoal,
    required this.proteinGrams,
    required this.carbsGrams,
    required this.meals,
  });
}
