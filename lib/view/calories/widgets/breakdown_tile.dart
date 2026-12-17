// Owner: Aayusha

import 'package:flutter/material.dart';
import 'package:resolve/model/calorie_data.dart';
import 'package:resolve/view/calories/calories_theme.dart';

class BreakdownTile extends StatelessWidget {
  final ActivityCalories activity;
  final int total;

  const BreakdownTile({
    super.key,
    required this.activity,
    required this.total,
  });

  IconData get _icon {
    switch (activity.name) {
      case 'Weight Training':
        return Icons.fitness_center;
      case 'Calisthenics':
        return Icons.accessibility_new;
      case 'Functional / HIIT':
        return Icons.bolt;
      case 'Running':
        return Icons.directions_run;
      default:
        return Icons.fitness_center;
    }
  }

  @override
  Widget build(BuildContext context) {
    final share = total == 0 ? 0.0 : activity.kcal / total;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: CaloriesTheme.border),
      ),
      child: Row(
        children: [
          Container(
            height: 44,
            width: 44,
            decoration: BoxDecoration(
              color: CaloriesTheme.soft,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(_icon, color: CaloriesTheme.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      activity.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: CaloriesTheme.text,
                      ),
                    ),
                    Text(
                      '${(share * 100).round()}%',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: CaloriesTheme.primary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  '${activity.kcal} kcal',
                  style: const TextStyle(
                    fontSize: 12,
                    color: CaloriesTheme.muted,
                  ),
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: share,
                    minHeight: 6,
                    backgroundColor: CaloriesTheme.soft,
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      CaloriesTheme.primary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}