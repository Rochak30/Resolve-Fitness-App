import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:resolve/core/app_text_styles.dart';
import 'package:resolve/model/rep_tracker.dart';
import 'package:resolve/model/rep_tracker_stats.dart';
import 'package:resolve/view/profile/profile_colors.dart';
import 'package:resolve/view/trackers/tracker_theme.dart';
import 'package:resolve/view/trackers/widgets/tracker_common.dart';
import 'package:resolve/viewmodel/rep_tracker_viewmodel.dart';

class RepTrackerEntryRow extends StatelessWidget {
  final VoidCallback onOpen;

  const RepTrackerEntryRow({super.key, required this.onOpen});

  @override
  Widget build(BuildContext context) {
    RepTrackerViewModel? vm;
    try {
      vm = context.watch<RepTrackerViewModel>();
    } on ProviderNotFoundException {
      vm = null;
    }
    final loadedVm = vm != null && vm.isLoaded ? vm : null;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var index = 0; index < RepExerciseType.values.length; index++) ...[
            if (index > 0) const SizedBox(width: 10),
            Expanded(
              child: _DashboardTrackerTile(
                type: RepExerciseType.values[index],
                stats: loadedVm?.statsFor(RepExerciseType.values[index]),
                goal: loadedVm?.dailyGoalFor(RepExerciseType.values[index]) ??
                    RepTrackerSettings.defaults
                        .dailyGoalFor(RepExerciseType.values[index]),
                onTap: onOpen,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _DashboardTrackerTile extends StatelessWidget {
  final RepExerciseType type;
  final RepTrackerStats? stats;
  final int goal;
  final VoidCallback onTap;

  const _DashboardTrackerTile({
    required this.type,
    required this.stats,
    required this.goal,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final palette = trackerPalette(type);
    final current = stats;
    final caption = current == null
        ? 'Daily goal $goal'
        : '${current.currentStreak}d streak • '
            'best ${current.personalBestSet}';

    return TrackerSurface(
      onTap: onTap,
      radius: 16,
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 30,
                height: 30,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: palette.soft,
                  shape: BoxShape.circle,
                ),
                child: RepGlyph(type: type, color: palette.primary, size: 18),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    type.title,
                    maxLines: 1,
                    style: AppTextStyles.headlineSm.copyWith(
                      color: ProfileColors.dark,
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              current == null
                  ? 'Tap to log reps'
                  : '${current.todayReps} / $goal reps',
              maxLines: 1,
              style: current == null
                  ? AppTextStyles.bodySm.copyWith(
                      color: ProfileColors.mid,
                      fontSize: 11.5,
                    )
                  : AppTextStyles.labelLg.copyWith(
                      color: palette.primary,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                    ),
            ),
          ),
          const SizedBox(height: 6),
          TrackerProgressBar(
            value: current == null ? 0 : current.goalProgress(goal),
            color: palette.primary,
            backgroundColor: palette.soft,
            height: 6,
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              caption,
              maxLines: 1,
              style: AppTextStyles.bodySm.copyWith(
                color: ProfileColors.mid,
                fontSize: 10.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
