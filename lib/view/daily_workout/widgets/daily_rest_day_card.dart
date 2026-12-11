import 'package:flutter/material.dart';
import 'package:resolve/core/app_text_styles.dart';
import 'package:resolve/view/profile/profile_colors.dart';

/// Recovery card displayed when today is a scheduled rest day.
class DailyRestDayCard extends StatelessWidget {
  final String? description;

  const DailyRestDayCard({super.key, this.description});

  @override
  Widget build(BuildContext context) {
    final subtitle = (description != null && description!.trim().isNotEmpty)
        ? description!.trim()
        : 'Take time to let your muscles rebuild and come back stronger.';

    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: ProfileColors.border),
        boxShadow: [
          BoxShadow(
            color: ProfileColors.dark.withAlpha(14),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: 68,
            height: 68,
            decoration: BoxDecoration(
              color: ProfileColors.accent.withAlpha(55),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.self_improvement_rounded,
              size: 36,
              color: ProfileColors.dark,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Rest day',
            style: AppTextStyles.headlineLg.copyWith(
              fontSize: 22,
              color: ProfileColors.dark,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyMd.copyWith(color: ProfileColors.mid),
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: ProfileColors.background,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: ProfileColors.border),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.water_drop_outlined,
                  size: 20,
                  color: ProfileColors.dark,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Hydration & Recovery Tip',
                        style: AppTextStyles.labelMd.copyWith(
                          color: ProfileColors.dark,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Aim for 2.5–3L of water today, get 7–9 hours of sleep, and try 10 minutes of gentle walking or light stretching.',
                        style: AppTextStyles.bodySm.copyWith(
                          color: ProfileColors.mid,
                        ),
                      ),
                    ],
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
