import 'package:flutter/material.dart';
import 'package:resolve/core/app_text_styles.dart';
import 'package:resolve/view/profile/profile_colors.dart';

/// UI model for one day tile in the weekly microcycle strip.
class MicrocycleDayItem {
  final String dayCode;
  final String focusLabel;
  final bool isRest;

  const MicrocycleDayItem({
    required this.dayCode,
    required this.focusLabel,
    this.isRest = false,
  });
}

/// UI model for a single planned exercise card in the workout routine.
class PlannedExerciseItem {
  final int order;
  final String name;
  final String tag;
  final int sets;
  final int reps;
  final int restSeconds;
  final IconData icon;

  const PlannedExerciseItem({
    required this.order,
    required this.name,
    required this.tag,
    required this.sets,
    required this.reps,
    required this.restSeconds,
    required this.icon,
  });
}

const Color _tealText = Color(0xFF2E8B7D);
const Color _mintFill = Color(0xFFE0F2F0);
const Color _mintTagText = Color(0xFF2B7A70);
const Color _cardBorder = Color(0xFFDDE3E8);

List<BoxShadow> get _cardShadow => [
      BoxShadow(
        color: ProfileColors.dark.withAlpha(12),
        blurRadius: 12,
        offset: const Offset(0, 3),
      ),
    ];

/// Hero summary card showing date, split title, description, and 4 key stats.
class SelectionSummaryCard extends StatelessWidget {
  final String dateLabel;
  final String title;
  final String description;
  final int exerciseCount;
  final int totalSets;
  final String estimatedTime;
  final String levelCode;

  const SelectionSummaryCard({
    super.key,
    required this.dateLabel,
    required this.title,
    required this.description,
    required this.exerciseCount,
    required this.totalSets,
    required this.estimatedTime,
    required this.levelCode,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _cardBorder),
        boxShadow: _cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            dateLabel.toUpperCase(),
            style: AppTextStyles.labelSm.copyWith(
              fontSize: 11,
              letterSpacing: 0.8,
              color: _tealText,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            title.toUpperCase(),
            style: AppTextStyles.headlineLg.copyWith(
              fontSize: 24,
              height: 1.15,
              letterSpacing: -0.4,
              color: ProfileColors.dark,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            description,
            style: AppTextStyles.bodyMd.copyWith(
              fontSize: 13.5,
              height: 1.4,
              color: ProfileColors.mid,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
            decoration: BoxDecoration(
              color: const Color(0xFFF5F7F9),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFE7ECF0)),
            ),
            child: IntrinsicHeight(
              child: Row(
                children: [
                  _SummaryStatColumn(
                    value: '$exerciseCount',
                    label: 'EXERCISES',
                    highlightValue: true,
                  ),
                  const _StatDivider(),
                  _SummaryStatColumn(
                    value: '$totalSets',
                    label: 'SETS TOTAL',
                  ),
                  const _StatDivider(),
                  _SummaryStatColumn(
                    value: estimatedTime,
                    label: 'EST. TIME',
                  ),
                  const _StatDivider(),
                  _SummaryStatColumn(
                    value: levelCode,
                    label: 'LEVEL',
                    highlightValue: true,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryStatColumn extends StatelessWidget {
  final String value;
  final String label;
  final bool highlightValue;

  const _SummaryStatColumn({
    required this.value,
    required this.label,
    this.highlightValue = false,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: AppTextStyles.headlineSm.copyWith(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: highlightValue ? _tealText : ProfileColors.dark,
              ),
            ),
          ),
          const SizedBox(height: 3),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              style: AppTextStyles.labelSm.copyWith(
                fontSize: 9.5,
                letterSpacing: 0.5,
                color: ProfileColors.mid,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatDivider extends StatelessWidget {
  const _StatDivider();

  @override
  Widget build(BuildContext context) {
    return const VerticalDivider(
      width: 1,
      thickness: 1,
      indent: 4,
      endIndent: 4,
      color: Color(0xFFE1E7EC),
    );
  }
}

/// Seven-day microcycle selector strip with active training indicator.
class WeeklyMicrocycleStrip extends StatelessWidget {
  final List<MicrocycleDayItem> days;
  final int selectedIndex;
  final String progressLabel;
  final ValueChanged<int> onSelectDay;

  const WeeklyMicrocycleStrip({
    super.key,
    required this.days,
    required this.selectedIndex,
    required this.progressLabel,
    required this.onSelectDay,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'WEEKLY MICROCYCLE',
                style: AppTextStyles.labelSm.copyWith(
                  fontSize: 11.5,
                  letterSpacing: 0.8,
                  fontWeight: FontWeight.w800,
                  color: ProfileColors.mid,
                ),
              ),
            ),
            Text(
              progressLabel,
              style: AppTextStyles.labelMd.copyWith(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: _tealText,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            for (int i = 0; i < days.length; i++) ...[
              if (i > 0) const SizedBox(width: 5),
              Expanded(
                child: _MicrocycleDayTile(
                  item: days[i],
                  isSelected: i == selectedIndex,
                  onTap: () => onSelectDay(i),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

class _MicrocycleDayTile extends StatelessWidget {
  final MicrocycleDayItem item;
  final bool isSelected;
  final VoidCallback onTap;

  const _MicrocycleDayTile({
    required this.item,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final Color background;
    final Color borderColor;
    final Color codeColor;
    final Color labelColor;
    final Color dotColor;

    if (isSelected) {
      background = ProfileColors.accent;
      borderColor = ProfileColors.accent;
      codeColor = ProfileColors.dark;
      labelColor = ProfileColors.dark;
      dotColor = ProfileColors.dark;
    } else if (item.isRest) {
      background = const Color(0xFFE4E8EC);
      borderColor = const Color(0xFFD9DFE4);
      codeColor = const Color(0xFF8C9BA3);
      labelColor = const Color(0xFF7B8C95);
      dotColor = Colors.transparent;
    } else {
      background = Colors.white;
      borderColor = _cardBorder;
      codeColor = const Color(0xFF78909C);
      labelColor = ProfileColors.dark;
      dotColor = const Color(0xFFB0BEC5);
    }

    return Material(
      color: background,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 3),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: borderColor),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  item.dayCode,
                  style: AppTextStyles.labelSm.copyWith(
                    fontSize: 9.5,
                    letterSpacing: 0.4,
                    color: codeColor,
                  ),
                ),
              ),
              const SizedBox(height: 3),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  item.focusLabel,
                  style: AppTextStyles.labelMd.copyWith(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0,
                    color: labelColor,
                  ),
                ),
              ),
              const SizedBox(height: 5),
              Container(
                width: 4,
                height: 4,
                decoration: BoxDecoration(
                  color: dotColor,
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Section header with Edit pill and Add Move / Reorder / Swap All action bar.
class WorkoutActionsHeader extends StatelessWidget {
  final String subtitle;
  final VoidCallback onEditTap;
  final VoidCallback onAddMoveTap;
  final VoidCallback onReorderTap;
  final VoidCallback onSwapAllTap;

  const WorkoutActionsHeader({
    super.key,
    required this.subtitle,
    required this.onEditTap,
    required this.onAddMoveTap,
    required this.onReorderTap,
    required this.onSwapAllTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "TODAY'S WORKOUT",
                    style: AppTextStyles.headlineSm.copyWith(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.2,
                      color: ProfileColors.dark,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: AppTextStyles.bodySm.copyWith(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w500,
                      color: ProfileColors.mid,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Material(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              child: InkWell(
                onTap: onEditTap,
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: _cardBorder),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.tune_rounded,
                        size: 14,
                        color: _tealText,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        'EDIT',
                        style: AppTextStyles.labelSm.copyWith(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.4,
                          color: ProfileColors.dark,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _RoutineActionButton(
                icon: Icons.add_circle_outline_rounded,
                label: 'Add Move',
                onTap: onAddMoveTap,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _RoutineActionButton(
                icon: Icons.swap_vert_rounded,
                label: 'Reorder',
                onTap: onReorderTap,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _RoutineActionButton(
                icon: Icons.swap_horiz_rounded,
                label: 'Swap All',
                onTap: onSwapAllTap,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _RoutineActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _RoutineActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          height: 40,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: _cardBorder),
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 15, color: ProfileColors.mid),
                const SizedBox(width: 5),
                Text(
                  label,
                  style: AppTextStyles.labelMd.copyWith(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0,
                    color: ProfileColors.dark,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Exercise card matching the planned workout row with #N thumbnail and badge.
class PlannedExerciseCard extends StatelessWidget {
  final PlannedExerciseItem item;
  final VoidCallback onTap;

  const PlannedExerciseCard({
    super.key,
    required this.item,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: _cardBorder),
            boxShadow: _cardShadow,
          ),
          child: Row(
            children: [
              _ExerciseThumbnail(
                order: item.order,
                icon: item.icon,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            item.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.labelLg.copyWith(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.1,
                              color: ProfileColors.dark,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: _mintFill,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            item.tag.toUpperCase(),
                            style: AppTextStyles.labelSm.copyWith(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.4,
                              color: _mintTagText,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '${item.sets} sets x ${item.reps} reps',
                            style: AppTextStyles.bodySm.copyWith(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: ProfileColors.dark,
                            ),
                          ),
                          const Text(
                            '  •  ',
                            style: TextStyle(
                              fontSize: 12,
                              color: Color(0xFF90A4AE),
                            ),
                          ),
                          const Icon(
                            Icons.access_time_rounded,
                            size: 13.5,
                            color: Color(0xFF78909C),
                          ),
                          const SizedBox(width: 3),
                          Text(
                            '${item.restSeconds}s Rest',
                            style: AppTextStyles.bodySm.copyWith(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: ProfileColors.mid,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              const Icon(
                Icons.chevron_right_rounded,
                size: 22,
                color: Color(0xFF78909C),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ExerciseThumbnail extends StatelessWidget {
  final int order;
  final IconData icon;

  const _ExerciseThumbnail({
    required this.order,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 64,
      height: 64,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF131A1E),
            Color(0xFF28363E),
          ],
        ),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                gradient: RadialGradient(
                  center: const Alignment(-0.2, -0.3),
                  radius: 0.9,
                  colors: [
                    ProfileColors.accent.withAlpha(42),
                    Colors.transparent,
                  ],
                ),
              ),
              child: Center(
                child: Icon(
                  icon,
                  size: 26,
                  color: const Color(0xFFB9CDD4),
                ),
              ),
            ),
          ),
          Positioned(
            right: 4,
            bottom: 4,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: const Color(0xE00C1215),
                borderRadius: BorderRadius.circular(5),
              ),
              child: Text(
                '#$order',
                style: AppTextStyles.labelSm.copyWith(
                  fontSize: 9.5,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.2,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Altitude hydration/recovery advisory banner below the exercise list.
class RecoveryTipCard extends StatelessWidget {
  final String title;
  final String body;

  const RecoveryTipCard({
    super.key,
    required this.title,
    required this.body,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _cardBorder),
        boxShadow: _cardShadow,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: const BoxDecoration(
              color: _mintFill,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.terrain_rounded,
              size: 20,
              color: _mintTagText,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title.toUpperCase(),
                  style: AppTextStyles.labelSm.copyWith(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.6,
                    color: ProfileColors.dark,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  body,
                  style: AppTextStyles.bodySm.copyWith(
                    fontSize: 12.5,
                    height: 1.45,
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

/// Bottom summary container with snapshot metrics and Start Workout CTA.
class RoutineSnapshotBar extends StatelessWidget {
  final String snapshotSummary;
  final VoidCallback onStartWorkout;

  const RoutineSnapshotBar({
    super.key,
    required this.snapshotSummary,
    required this.onStartWorkout,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _cardBorder),
        boxShadow: _cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                'CURRENT ROUTINE\nSNAPSHOT',
                style: AppTextStyles.labelSm.copyWith(
                  fontSize: 10.5,
                  height: 1.25,
                  letterSpacing: 0.5,
                  color: ProfileColors.mid,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  snapshotSummary.toUpperCase(),
                  textAlign: TextAlign.right,
                  style: AppTextStyles.labelSm.copyWith(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.4,
                    color: _tealText,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 50,
            child: ElevatedButton.icon(
              onPressed: onStartWorkout,
              icon: const Icon(
                Icons.play_circle_outline_rounded,
                size: 22,
                color: ProfileColors.dark,
              ),
              label: Text(
                'START WORKOUT',
                style: AppTextStyles.labelLg.copyWith(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.5,
                  color: ProfileColors.dark,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: ProfileColors.accent,
                foregroundColor: ProfileColors.dark,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
