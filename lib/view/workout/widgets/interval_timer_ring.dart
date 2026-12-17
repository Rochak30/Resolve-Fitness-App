// Owner: Prasis

import 'package:flutter/material.dart';
import 'package:resolve/core/app_colors.dart';

// Circular countdown for the interval timer: time, phase and round number.
class IntervalTimerRing extends StatelessWidget {
  final int secondsLeft;
  final double progress; // 0 = fresh phase, 1 = phase finished.
  final String phaseLabel;
  final String roundLabel;
  final bool isRest;
  final bool isFinished;
  final double size;

  const IntervalTimerRing({
    super.key,
    required this.secondsLeft,
    required this.progress,
    required this.phaseLabel,
    required this.roundLabel,
    required this.isRest,
    required this.isFinished,
    this.size = 220,
  });

  // Turns 125 seconds into "02:05".
  String get _time {
    final String minutes = (secondsLeft ~/ 60).toString().padLeft(2, '0');
    final String seconds = (secondsLeft % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    final Color accent = isRest && !isFinished
        ? AppColors.slate
        : AppColors.green;
    final Color badgeFill = isRest && !isFinished
        ? const Color(0xFFE3E9EC)
        : AppColors.mint;

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox.expand(
            child: CircularProgressIndicator(
              value: progress.clamp(0.0, 1.0),
              strokeWidth: 12,
              strokeCap: StrokeCap.round,
              backgroundColor: Colors.white,
              valueColor: AlwaysStoppedAnimation<Color>(accent),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: badgeFill,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    phaseLabel,
                    style: TextStyle(
                      color: accent,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.8,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    _time,
                    style: const TextStyle(
                      color: AppColors.textDark,
                      fontSize: 46,
                      fontWeight: FontWeight.w800,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
                const SizedBox(height: 2),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    roundLabel,
                    style: const TextStyle(
                      color: AppColors.grey,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.6,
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
