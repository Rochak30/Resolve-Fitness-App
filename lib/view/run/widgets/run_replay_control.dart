import 'package:flutter/material.dart';
import 'package:resolve/core/app_text_styles.dart';
import 'package:resolve/core/run_calculator.dart';
import 'package:resolve/model/completed_run.dart';
import 'package:resolve/view/profile/profile_colors.dart';
import 'package:resolve/view/run/widgets/run_formatters.dart';

class RunReplayControl extends StatelessWidget {
  final bool isPlaying;
  final double progress;
  final int speed;
  final int elapsedSeconds;
  final RunSplit? currentSplit;
  final VoidCallback onTogglePlay;
  final VoidCallback onCycleSpeed;
  final ValueChanged<double> onSeek;

  const RunReplayControl({
    super.key,
    required this.isPlaying,
    required this.progress,
    required this.speed,
    required this.elapsedSeconds,
    required this.currentSplit,
    required this.onTogglePlay,
    required this.onCycleSpeed,
    required this.onSeek,
  });

  @override
  Widget build(BuildContext context) {
    final splitPace = currentSplit != null
        ? RunCalculator.formatPace(currentSplit!.paceSecPerKm)
        : '--:--';
    final splitLabel =
        currentSplit != null ? 'Km ${currentSplit!.km}' : 'Route';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: ProfileColors.border),
        boxShadow: [
          BoxShadow(
            color: ProfileColors.dark.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ElevatedButton.icon(
                onPressed: onTogglePlay,
                style: ElevatedButton.styleFrom(
                  backgroundColor: ProfileColors.dark,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                icon: Icon(
                  isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                  size: 18,
                  color: ProfileColors.accent,
                ),
                label: Text(
                  isPlaying ? 'Pause' : 'Replay',
                  style: AppTextStyles.labelMd.copyWith(color: Colors.white),
                ),
              ),
              const SizedBox(width: 10),
              OutlinedButton(
                onPressed: onCycleSpeed,
                style: OutlinedButton.styleFrom(
                  foregroundColor: ProfileColors.dark,
                  side: const BorderSide(color: ProfileColors.border),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  '${speed}x',
                  style: AppTextStyles.labelMd.copyWith(
                    color: ProfileColors.dark,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      RunFormatters.formatClock(elapsedSeconds),
                      style: AppTextStyles.labelLg.copyWith(
                        color: ProfileColors.dark,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      '$splitLabel • $splitPace /km',
                      style: AppTextStyles.bodySm.copyWith(
                        color: ProfileColors.mid,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: ProfileColors.dark,
              inactiveTrackColor: ProfileColors.border,
              thumbColor: ProfileColors.accent,
              overlayColor: ProfileColors.accent.withValues(alpha: 0.2),
              trackHeight: 4,
            ),
            child: Slider(
              value: progress.clamp(0.0, 1.0),
              onChanged: onSeek,
            ),
          ),
        ],
      ),
    );
  }
}
