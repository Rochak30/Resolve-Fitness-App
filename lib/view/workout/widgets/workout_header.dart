// Owner: Rochak

import 'package:flutter/material.dart';
import 'package:resolve/core/app_colors.dart';

// Top of the workout screen: close, workout name, timer, guide and END.
class WorkoutHeader extends StatelessWidget {
  final String title;
  final int seconds;
  final VoidCallback onClose;
  final VoidCallback onGuide;
  final VoidCallback onEnd;

  const WorkoutHeader({
    super.key,
    required this.title,
    required this.seconds,
    required this.onClose,
    required this.onGuide,
    required this.onEnd,
  });

  // Turns 1659 seconds into "27:39".
  String get _time {
    final String minutes = (seconds ~/ 60).toString().padLeft(2, '0');
    final String rest = (seconds % 60).toString().padLeft(2, '0');
    return '$minutes:$rest';
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconButton.filled(
          onPressed: onClose,
          tooltip: 'Close workout',
          icon: const Icon(Icons.keyboard_arrow_down),
          style: IconButton.styleFrom(
            backgroundColor: Colors.white,
            foregroundColor: AppColors.textDark,
          ),
        ),
        const SizedBox(width: 8),

        // ---------- Name and timer ----------
        Expanded(
          child: Column(
            children: [
              // Shrinks the title on narrow phones instead of cutting it off.
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text.rich(
                  TextSpan(
                    children: [
                      const TextSpan(
                        text: 'RESOLVE',
                        style: TextStyle(color: AppColors.green),
                      ),
                      TextSpan(text: ' · ${title.toUpperCase()}'),
                    ],
                  ),
                  style: const TextStyle(
                    color: AppColors.textDark,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(height: 2),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.circle, size: 7, color: AppColors.green),
                  const SizedBox(width: 5),
                  const Icon(Icons.schedule, size: 14, color: AppColors.grey),
                  const SizedBox(width: 3),
                  Text(
                    _time,
                    style: const TextStyle(
                      color: AppColors.grey,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),

        // ---------- Guide and END ----------
        IconButton.filled(
          onPressed: onGuide,
          tooltip: 'How to do this exercise',
          icon: const Icon(Icons.lightbulb_outline),
          style: IconButton.styleFrom(
            backgroundColor: Colors.white,
            foregroundColor: AppColors.green,
          ),
        ),
        const SizedBox(width: 4),
        TextButton(
          onPressed: onEnd,
          style: TextButton.styleFrom(
            backgroundColor: const Color(0xFFFCE4E8),
            foregroundColor: const Color(0xFFB3243F),
            minimumSize: const Size(56, 40),
            padding: const EdgeInsets.symmetric(horizontal: 12),
          ),
          child: const Text(
            'END',
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
          ),
        ),
      ],
    );
  }
}
