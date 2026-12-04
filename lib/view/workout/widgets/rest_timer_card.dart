// Owner: Rochak

import 'package:flutter/material.dart';
import 'package:resolve/core/app_colors.dart';

// Counts down the rest between two sets.
class RestTimerCard extends StatelessWidget {
  final int secondsLeft;
  final VoidCallback onAddTime;
  final VoidCallback onSkip;

  const RestTimerCard({
    super.key,
    required this.secondsLeft,
    required this.onAddTime,
    required this.onSkip,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.mint,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          const Icon(Icons.timer_outlined, color: AppColors.green),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'REST',
                  style: TextStyle(color: AppColors.green, fontSize: 11),
                ),
                Text(
                  '${secondsLeft}s',
                  style: const TextStyle(
                    color: AppColors.textDark,
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: onAddTime,
            style: TextButton.styleFrom(foregroundColor: AppColors.green),
            child: const Text('+15s'),
          ),
          const SizedBox(width: 4),
          ElevatedButton(
            onPressed: onSkip,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.green,
              foregroundColor: Colors.white,
              elevation: 0,
            ),
            child: const Text('Skip rest'),
          ),
        ],
      ),
    );
  }
}
