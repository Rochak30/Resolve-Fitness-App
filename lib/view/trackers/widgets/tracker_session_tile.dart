import 'package:flutter/material.dart';
import 'package:resolve/core/app_text_styles.dart';
import 'package:resolve/model/rep_tracker.dart';
import 'package:resolve/view/profile/profile_colors.dart';
import 'package:resolve/view/trackers/tracker_formatters.dart';
import 'package:resolve/view/trackers/tracker_theme.dart';
import 'package:resolve/view/trackers/widgets/tracker_common.dart';

class RepSessionTile extends StatelessWidget {
  final RepSession session;
  final bool showType;
  final DateTime? now;
  final VoidCallback? onTap;

  const RepSessionTile({
    super.key,
    required this.session,
    this.showType = false,
    this.now,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final palette = trackerPalette(session.type);
    final meta = showType
        ? '${session.type.title} • '
            '${formatSessionTimestamp(session.completedAt, now: now)}'
        : '${formatSessionTimestamp(session.completedAt, now: now)} • '
            '${formatDurationLabel(session.durationSeconds)}';

    return TrackerSurface(
      onTap: onTap,
      radius: 16,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: palette.soft,
              shape: BoxShape.circle,
            ),
            child: RepGlyph(
              type: session.type,
              color: palette.primary,
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          '${session.totalReps} reps',
                          maxLines: 1,
                          style: AppTextStyles.headlineSm.copyWith(
                            color: ProfileColors.dark,
                            fontSize: 18,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '${session.setCount} '
                      '${session.setCount == 1 ? 'set' : 'sets'}',
                      maxLines: 1,
                      style: AppTextStyles.bodySm.copyWith(
                        color: palette.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  meta,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.bodySm.copyWith(
                    color: ProfileColors.mid,
                    fontSize: 11.5,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  session.sets.map((item) => item.reps).join(' • '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.bodySm.copyWith(
                    color: ProfileColors.mid,
                    fontSize: 11.5,
                  ),
                ),
              ],
            ),
          ),
          if (onTap != null) ...[
            const SizedBox(width: 6),
            Icon(
              Icons.chevron_right_rounded,
              color: ProfileColors.mid.withValues(alpha: 0.7),
              size: 22,
            ),
          ],
        ],
      ),
    );
  }
}
