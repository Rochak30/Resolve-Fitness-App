// Owner: Aayusha

import 'package:resolve/model/calorie_data.dart';

class CaloriesBurnedRepository {
  static const int dailyGoal = 500;
  static const int todayKcal = 312;
  static const int activeMinutes = 48;
  static const int workoutsDone = 1;

  static const List<DailyCalories> weekly = [
    DailyCalories(day: 'Mon', kcal: 280),
    DailyCalories(day: 'Tue', kcal: 340),
    DailyCalories(day: 'Wed', kcal: 420),
    DailyCalories(day: 'Thu', kcal: 260),
    DailyCalories(day: 'Fri', kcal: 310),
    DailyCalories(day: 'Sat', kcal: 360),
    DailyCalories(day: 'Sun', kcal: 312),
  ];

  static const List<ActivityCalories> breakdown = [
    ActivityCalories(name: 'Weight Training', kcal: 160),
    ActivityCalories(name: 'Calisthenics', kcal: 60),
    ActivityCalories(name: 'Functional / HIIT', kcal: 62),
    ActivityCalories(name: 'Running', kcal: 30),
  ];
}