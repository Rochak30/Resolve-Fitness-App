// Owner: Aayusha

import 'package:flutter/material.dart';
import 'package:resolve/model/calorie_data.dart';
import 'package:resolve/view/calories/calories_theme.dart';

class WeeklyBarChart extends StatelessWidget {
  final List<DailyCalories> data;
  final int highlightIndex;

  const WeeklyBarChart({
    super.key,
    required this.data,
    required this.highlightIndex,
  });

  @override
  Widget build(BuildContext context) {
    final maxKcal = data.fold<int>(1, (m, d) => d.kcal > m ? d.kcal : m);

    return SizedBox(
      height: 150,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: List.generate(data.length, (i) {
          final d = data[i];
          final isHighlight = i == highlightIndex;
          return Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  '${d.kcal}',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: isHighlight ? FontWeight.bold : FontWeight.w500,
                    color: isHighlight
                        ? CaloriesTheme.primary
                        : CaloriesTheme.muted,
                  ),
                ),
                const SizedBox(height: 4),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 400),
                  width: 18,
                  height: 96 * d.kcal / maxKcal,
                  decoration: BoxDecoration(
                    color: isHighlight
                        ? CaloriesTheme.primary
                        : CaloriesTheme.soft,
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  d.day,
                  style: const TextStyle(
                    fontSize: 11,
                    color: CaloriesTheme.muted,
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}