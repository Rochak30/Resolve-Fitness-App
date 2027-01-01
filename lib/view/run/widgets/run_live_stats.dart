import 'package:flutter/material.dart';
import 'package:resolve/core/app_text_styles.dart';
import 'package:resolve/core/run_calculator.dart';
import 'package:resolve/core/app_colors.dart';

class RunLiveStats extends StatelessWidget {
  final int movingSeconds;
  final double distanceMeters;
  final double currentPaceSecPerKm;
  final double avgPaceSecPerKm;
  final double currentSpeedKmh;
  final double estimatedCaloriesKcal;
  final double elevationGainMeters;
  final double? lastSplitPaceSecPerKm;
  final int? lastSplitKm;
  final double progressToNextKm;
  final double distanceToNextKmMeters;

  const RunLiveStats({
    super.key,
    required this.movingSeconds,
    required this.distanceMeters,
    required this.currentPaceSecPerKm,
    required this.avgPaceSecPerKm,
    this.currentSpeedKmh = 0,
    this.estimatedCaloriesKcal = 0,
    this.elevationGainMeters = 0,
    this.lastSplitPaceSecPerKm,
    this.lastSplitKm,
    this.progressToNextKm = 0,
    this.distanceToNextKmMeters = 1000,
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
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: AppColors.dark.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            'MOVING TIME',
            style: AppTextStyles.labelSm.copyWith(color: AppColors.slate),
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              _formatClock(movingSeconds),
              style: AppTextStyles.headlineLg.copyWith(
                color: AppColors.dark,
                fontSize: 44,
                height: 1.1,
              ),
            ),
          ),
          const SizedBox(height: 18),
          const Divider(height: 1, color: AppColors.border),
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
              Container(width: 1, height: 40, color: AppColors.border),
              Expanded(
                child: _StatColumn(
                  label: 'CURRENT PACE',
                  value: currentPace,
                  unit: '/km',
                ),
              ),
              Container(width: 1, height: 40, color: AppColors.border),
              Expanded(
                child: _StatColumn(
                  label: 'AVG PACE',
                  value: avgPace,
                  unit: '/km',
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(height: 1, color: AppColors.border),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _StatColumn(
                  label: 'SPEED',
                  value: currentSpeedKmh.toStringAsFixed(1),
                  unit: 'km/h',
                ),
              ),
              Container(width: 1, height: 40, color: AppColors.border),
              Expanded(
                child: _StatColumn(
                  label: 'CALORIES',
                  value: estimatedCaloriesKcal.round().toString(),
                  unit: 'kcal',
                ),
              ),
              Container(width: 1, height: 40, color: AppColors.border),
              Expanded(
                child: _StatColumn(
                  label: 'ELEVATION',
                  value: elevationGainMeters.round().toString(),
                  unit: 'm gain',
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: Text(
                  lastSplitKm != null && lastSplitPaceSecPerKm != null
                      ? 'Km $lastSplitKm done · '
                            '${RunCalculator.formatPace(lastSplitPaceSecPerKm!)}/km'
                      : 'Next km in ${distanceToNextKmMeters.round()} m',
                  style: AppTextStyles.labelMd.copyWith(color: AppColors.dark),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${distanceToNextKmMeters.round()} m to go',
                style: AppTextStyles.bodySm.copyWith(color: AppColors.slate),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progressToNextKm.clamp(0.0, 1.0),
              minHeight: 6,
              backgroundColor: AppColors.border,
              valueColor: const AlwaysStoppedAnimation<Color>(AppColors.green),
            ),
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
              color: AppColors.slate,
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
                color: AppColors.dark,
                fontSize: 22,
              ),
            ),
          ),
          Text(
            unit,
            style: AppTextStyles.bodySm.copyWith(color: AppColors.slate),
            maxLines: 1,
          ),
        ],
      ),
    );
  }
}
