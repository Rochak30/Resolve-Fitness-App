// Owner: Aayusha

import 'package:flutter/material.dart';
import 'package:resolve/repository/calories_burned_repository.dart';
import 'package:resolve/view/calories/calories_theme.dart';
import 'package:resolve/view/calories/widgets/breakdown_tile.dart';
import 'package:resolve/view/calories/widgets/weekly_bar_chart.dart';

class CaloriesBurnedScreen extends StatelessWidget {
  const CaloriesBurnedScreen({super.key});

  Widget _ring(double progress, int percent) {
    return SizedBox(
      height: 210,
      width: 210,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            height: 210,
            width: 210,
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: progress),
              duration: const Duration(milliseconds: 900),
              builder: (context, value, _) => CircularProgressIndicator(
                value: value,
                strokeWidth: 16,
                strokeCap: StrokeCap.round,
                backgroundColor: CaloriesTheme.soft,
                valueColor: const AlwaysStoppedAnimation<Color>(
                  CaloriesTheme.primary,
                ),
              ),
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.local_fire_department,
                size: 34,
                color: CaloriesTheme.primary,
              ),
              Text(
                '${CaloriesBurnedRepository.todayKcal}',
                style: const TextStyle(
                  fontSize: 48,
                  fontWeight: FontWeight.bold,
                  color: CaloriesTheme.text,
                ),
              ),
              const Text(
                'kcal',
                style: TextStyle(fontSize: 16, color: CaloriesTheme.muted),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _statCard(IconData icon, String value, String label) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: CaloriesTheme.border),
        ),
        child: Column(
          children: [
            Icon(icon, color: CaloriesTheme.primary),
            const SizedBox(height: 6),
            Text(
              value,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: CaloriesTheme.text,
              ),
            ),
            Text(
              label,
              style: const TextStyle(fontSize: 12, color: CaloriesTheme.muted),
            ),
          ],
        ),
      ),
    );
  }

  Widget _title(String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 22, bottom: 12),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: CaloriesTheme.text,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const goal = CaloriesBurnedRepository.dailyGoal;
    const today = CaloriesBurnedRepository.todayKcal;
    final progress = (today / goal).clamp(0.0, 1.0);
    final percent = (progress * 100).round();
    final total = CaloriesBurnedRepository.breakdown
        .fold<int>(0, (sum, a) => sum + a.kcal);
    final weekTotal = CaloriesBurnedRepository.weekly
        .fold<int>(0, (sum, d) => sum + d.kcal);

    return Scaffold(
      backgroundColor: CaloriesTheme.background,
      appBar: AppBar(
        backgroundColor: CaloriesTheme.background,
        elevation: 0,
        iconTheme: const IconThemeData(color: CaloriesTheme.text),
        centerTitle: true,
        title: const Text(
          'Calories Burned',
          style: TextStyle(
            color: CaloriesTheme.text,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          const SizedBox(height: 8),
          Center(child: _ring(progress, percent)),
          const SizedBox(height: 12),
          Center(
            child: Text(
              '$percent% of your daily goal',
              style: const TextStyle(color: CaloriesTheme.muted),
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: CaloriesTheme.soft,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Row(
              children: [
                Icon(Icons.flag_outlined, color: CaloriesTheme.primary),
                SizedBox(width: 10),
                Text(
                  'Goal: $goal kcal',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: CaloriesTheme.text,
                  ),
                ),
                Spacer(),
                Text(
                  'Keep going!',
                  style: TextStyle(color: CaloriesTheme.primary),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _statCard(
                Icons.timer_outlined,
                '${CaloriesBurnedRepository.activeMinutes} min',
                'Active time',
              ),
              const SizedBox(width: 12),
              _statCard(
                Icons.fitness_center,
                '${CaloriesBurnedRepository.workoutsDone}',
                'Workouts today',
              ),
            ],
          ),
          _title('By training type'),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: CaloriesTheme.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                WeeklyBarChart(
                  data: CaloriesBurnedRepository.weekly,
                  highlightIndex: CaloriesBurnedRepository.weekly.length - 1,
                ),
                const SizedBox(height: 12),
                Text(
                  'Total this week: $weekTotal kcal',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: CaloriesTheme.text,
                  ),
                ),
              ],
            ),
          ),
          _title('Breakdown'),
          ...CaloriesBurnedRepository.breakdown
              .map((a) => BreakdownTile(activity: a, total: total)),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}