import 'package:flutter/material.dart';
import 'package:resolve/core/app_text_styles.dart';
import 'package:resolve/core/run_calculator.dart';
import 'package:resolve/view/profile/profile_colors.dart';

class RunLiveStats extends StatelessWidget {
  final int movingSeconds;
  final double distanceMeters;
  final double currentPaceSecPerKm;
  final double avgPaceSecPerKm;

  const RunLiveStats({
    super.key,
    required this.movingSeconds,
    required this.distanceMeters,
    required this.currentPaceSecPerKm,
    required this.avgPaceSecPerKm,
  });

  String _formatClock(int totalSeconds) {
    final hours = totalSeconds ~/ 3600;
    final minutes = (totalSeconds % 3600) ~/ 60;
    final seconds = totalSeconds % 60;
    final mm = minutes.toString().padLeft(2, '0');
    final ss = seconds.toString().padLeft(2, '0');
    if (hours > 0) return '$hours:$mm:$ss';
    return '$mm:$ss';
  }

  @override
  Widget build(BuildContext context) {
    final distanceKm = (distanceMeters / 1000.0).toStringAsFixed(2);
    final currentPace = RunCalculator.formatPace(currentPaceSecPerKm);
    final avgPace = RunCalculator.formatPace(avgPaceSecPerKm);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: ProfileColors.border),
        boxShadow: [
          BoxShadow(
            color: ProfileColors.dark.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            'MOVING TIME',
            style: AppTextStyles.labelSm.copyWith(color: ProfileColors.mid),
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              _formatClock(movingSeconds),
              style: AppTextStyles.headlineLg.copyWith(
                color: ProfileColors.dark,
                fontSize: 44,
                height: 1.1,
              ),
            ),
          ),
          const SizedBox(height: 18),
          const Divider(height: 1, color: ProfileColors.border),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _StatColumn(
                  label: 'DISTANCE',
                  value: distanceKm,
                  unit: 'km',
                ),
              ),
              Container(width: 1, height: 40, color: ProfileColors.border),
              Expanded(
                child: _StatColumn(
                  label: 'CURRENT PACE',
                  value: currentPace,
                  unit: '/km',
                ),
              ),
              Container(width: 1, height: 40, color: ProfileColors.border),
              Expanded(
                child: _StatColumn(
                  label: 'AVG PACE',
                  value: avgPace,
                  unit: '/km',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatColumn extends StatelessWidget {
  final String label;
  final String value;
  final String unit;

  const _StatColumn({
    required this.label,
    required this.value,
    required this.unit,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Column(
        children: [
          Text(
            label,
            style: AppTextStyles.labelSm.copyWith(
              color: ProfileColors.mid,
              fontSize: 10,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: AppTextStyles.headlineLg.copyWith(
                color: ProfileColors.dark,
                fontSize: 22,
              ),
            ),
          ),
          Text(
            unit,
            style: AppTextStyles.bodySm.copyWith(color: ProfileColors.mid),
            maxLines: 1,
          ),
        ],
      ),
    );
  }
}
