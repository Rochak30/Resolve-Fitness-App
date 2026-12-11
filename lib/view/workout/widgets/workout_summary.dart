// Owner: Rochak

import 'package:flutter/material.dart';
import 'package:resolve/core/app_colors.dart';

// Shown after the last exercise: time, sets and total weight lifted.
class WorkoutSummary extends StatelessWidget {
  final int seconds;
  final int sets;
  final double volume;
  final VoidCallback onDone;
  final String doneLabel;

  const WorkoutSummary({
    super.key,
    required this.seconds,
    required this.sets,
    required this.volume,
    required this.onDone,
    this.doneLabel = 'Back to dashboard',
  });

  // One line of the summary, such as "Sets logged   18".
  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          // Expanded lets a long label wrap instead of overflowing.
          Expanded(
            child: Text(label, style: const TextStyle(color: AppColors.grey)),
          ),
          const SizedBox(width: 12),
          Text(
            value,
            style: const TextStyle(
              color: AppColors.textDark,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Rounded up, so a short workout does not show as 0 minutes.
    final int minutes = (seconds / 60).ceil();

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const Icon(Icons.emoji_events, size: 72, color: AppColors.green),
            const SizedBox(height: 12),
            const Text(
              'Workout complete',
              style: TextStyle(
                color: AppColors.textDark,
                fontSize: 22,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                children: [
                  _row('Time', '$minutes min'),
                  _row('Sets logged', '$sets'),
                  _row(
                    volume > 0 ? 'Total weight lifted' : 'Training mode',
                    volume > 0 ? '${volume.round()} kg' : 'Bodyweight',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: onDone,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.green,
                  foregroundColor: Colors.white,
                  elevation: 0,
                ),
                child: Text(doneLabel),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
