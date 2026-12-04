// Owner: Rochak

import 'package:resolve/model/dashboard_summary.dart';
import 'package:resolve/model/meal.dart';
import 'package:resolve/model/workout.dart';
import 'package:resolve/repository/dashboard_repository.dart';

// Sprint 1 has no backend, so this returns sample data.
// A later sprint can read the real data here without changing the screen.
class DashboardRepositoryImpl implements DashboardRepository {
  @override
  Future<DashboardSummary> getTodaySummary() async {
    return const DashboardSummary(
      userName: 'Resolve User',
      isCheckedIn: false,
      caloriesPerDay: [85, 120, 105, 125, 100, 150, 70],
      todayIndex: 5,
      workout: Workout(
        title: 'Chest workout',
        details: '5–8 min · Strength training',
        level: 'Intermediate',
        imagePath: 'assets/images/chest_workout.png',
      ),
      caloriesEaten: 1840,
      calorieGoal: 2400,
      proteinGrams: 95,
      carbsGrams: 180,
      meals: [
        Meal(name: 'Breakfast', foods: 'Oats, Berries & Whey', calories: 420),
        Meal(
          name: 'Lunch',
          foods: 'Grilled Chicken & Brown Rice',
          calories: 680,
        ),
      ],
    );
  }
}
