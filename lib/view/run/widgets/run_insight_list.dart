import 'package:flutter/material.dart';
import 'package:resolve/core/app_text_styles.dart';
import 'package:resolve/model/completed_run.dart';
import 'package:resolve/view/profile/profile_colors.dart';
import 'package:resolve/view/run/widgets/run_colors.dart';

class RunInsightList extends StatelessWidget {
  final List<RunInsight> insights;

  const RunInsightList({
    super.key,
    required this.insights,
  });

  @override
  Widget build(BuildContext context) {
    if (insights.isEmpty) {
      return const SizedBox.shrink();
    }

    final reduceMotion = MediaQuery.of(context).disableAnimations;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (int i = 0; i < insights.length; i++) ...[
          if (i > 0) const SizedBox(height: 10),
          _InsightCard(
            insight: insights[i],
            reduceMotion: reduceMotion,
          ),
        ],
      ],
    );
  }
}

class _InsightCard extends StatelessWidget {
  final RunInsight insight;
  final bool reduceMotion;

  const _InsightCard({
    required this.insight,
    required this.reduceMotion,
  });

  @override
  Widget build(BuildContext context) {
    final IconData icon;
    final Color badgeBg;
    final Color iconColor;

    switch (insight.kind) {
      case RunInsightKind.achievement:
        icon = Icons.emoji_events_rounded;
        badgeBg = ProfileColors.dark;
        iconColor = ProfileColors.accent;
      case RunInsightKind.consistency:
        icon = Icons.equalizer_rounded;
        badgeBg = ProfileColors.accent.withValues(alpha: 0.28);
        iconColor = ProfileColors.dark;
      case RunInsightKind.fade:
        icon = Icons.trending_down_rounded;
        badgeBg = RunColors.slowOrange.withValues(alpha: 0.16);
        iconColor = RunColors.slowOrange;
      case RunInsightKind.pacing:
        icon = Icons.speed_rounded;
        badgeBg = ProfileColors.accent.withValues(alpha: 0.28);
        iconColor = ProfileColors.dark;
    }

    final badge = Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: badgeBg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, size: 20, color: iconColor),
    );

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: insight.kind == RunInsightKind.achievement
              ? ProfileColors.accent
              : ProfileColors.border,
          width: insight.kind == RunInsightKind.achievement ? 1.4 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: ProfileColors.dark.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (insight.kind == RunInsightKind.achievement && !reduceMotion)
            TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0.6, end: 1.0),
              duration: const Duration(milliseconds: 420),
              curve: Curves.elasticOut,
              builder: (context, scale, child) =>
                  Transform.scale(scale: scale, child: child),
              child: badge,
            )
          else
            badge,
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  insight.title,
                  style: AppTextStyles.labelLg.copyWith(
                    color: ProfileColors.dark,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  insight.message,
                  style: AppTextStyles.bodySm.copyWith(
                    color: ProfileColors.mid,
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
