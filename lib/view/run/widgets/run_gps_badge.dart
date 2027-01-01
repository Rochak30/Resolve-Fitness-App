import 'package:flutter/material.dart';
import 'package:resolve/core/app_text_styles.dart';
import 'package:resolve/core/app_colors.dart';
import 'package:resolve/viewmodel/run_tracker_viewmodel.dart';

class RunGpsBadge extends StatelessWidget {
  final GpsQuality quality;
  final double? accuracyMeters;

  const RunGpsBadge({super.key, required this.quality, this.accuracyMeters});

  @override
  Widget build(BuildContext context) {
    final String label;
    final IconData icon;
    final Color backgroundColor;
    final Color foregroundColor;
    final Color borderColor;

    switch (quality) {
      case GpsQuality.good:
        label = 'GPS Good';
        icon = Icons.gps_fixed_rounded;
        backgroundColor = AppColors.teal.withValues(alpha: 0.25);
        foregroundColor = AppColors.dark;
        borderColor = AppColors.dark;
      case GpsQuality.weak:
        label = 'GPS Weak';
        icon = Icons.gps_not_fixed_rounded;
        backgroundColor = AppColors.background;
        foregroundColor = AppColors.slate;
        borderColor = AppColors.slate;
      case GpsQuality.none:
        label = 'Searching GPS';
        icon = Icons.gps_off_rounded;
        backgroundColor = AppColors.background;
        foregroundColor = AppColors.slate;
        borderColor = AppColors.border;
    }

    return AnimatedContainer(
      duration: MediaQuery.of(context).disableAnimations
          ? Duration.zero
          : const Duration(milliseconds: 200),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: foregroundColor),
          const SizedBox(width: 6),
          Text(
            accuracyMeters != null && quality != GpsQuality.good
                ? '$label · ${accuracyMeters!.round()} m'
                : label,
            style: AppTextStyles.labelSm.copyWith(color: foregroundColor),
          ),
        ],
      ),
    );
  }
}
