import 'package:flutter/material.dart';
import 'package:resolve/core/app_colors.dart';
import 'package:resolve/core/app_text_styles.dart';
import 'package:resolve/model/hiit_workout.dart';
import 'package:resolve/view/profile/profile_colors.dart';

const Color _cardBorder = Color(0xFFDDE3E8);
const Color _badgeDark = Color(0xFF1A262B);
const Color _hiitAccent = Color(0xFFE85D26);

List<BoxShadow> get _cardShadow => [
  BoxShadow(
    color: ProfileColors.dark.withAlpha(12),
    blurRadius: 12,
    offset: const Offset(0, 3),
  ),
];

Color hiitCategoryColor(HiitCategory category) {
  switch (category) {
    case HiitCategory.hiit:
      return _hiitAccent;
    case HiitCategory.functional:
      return const Color(0xFF2E8B7D);
    case HiitCategory.calisthenics:
      return const Color(0xFF3D63F8);
    case HiitCategory.crossfit:
      return const Color(0xFF7B2AC9);
  }
}

/// Hero summary card: "HIIT & FUNCTIONAL" overview stats.
class HiitWorkoutHeroCard extends StatelessWidget {
  final int sessionCount;
  final String durationRange;
  final int completedCount;

  const HiitWorkoutHeroCard({
    super.key,
    required this.sessionCount,
    required this.durationRange,
    required this.completedCount,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _cardBorder),
        boxShadow: _cardShadow,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(17),
        child: Stack(
          children: [
            Positioned(
              left: 0,
              top: 0,
              bottom: 0,
              width: 5,
              child: Container(color: _hiitAccent),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 18, 16, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'HIIT • FUNCTIONAL • CALISTHENICS • CROSSFIT',
                    style: AppTextStyles.labelSm.copyWith(
                      fontSize: 10.5,
                      letterSpacing: 0.9,
                      color: ProfileColors.mid,
                    ),
                  ),
                  const SizedBox(height: 6),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'HIIT & FUNCTIONAL',
                      maxLines: 1,
                      style: AppTextStyles.headlineLg.copyWith(
                        fontSize: 24,
                        height: 1.15,
                        letterSpacing: -0.4,
                        color: ProfileColors.dark,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Interval burners, athletic movement, bodyweight skill work and CrossFit-style WODs.',
                    style: AppTextStyles.bodyMd.copyWith(
                      fontSize: 13.5,
                      height: 1.4,
                      color: ProfileColors.mid,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      vertical: 12,
                      horizontal: 8,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF5F7F9),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFFE7ECF0)),
                    ),
                    child: Row(
                      children: [
                        _HeroStatCell(
                          value: '$sessionCount',
                          label: 'WORKOUTS',
                          highlight: true,
                        ),
                        _HeroStatCell(value: '$completedCount', label: 'DONE'),
                        _HeroStatCell(value: durationRange, label: 'DURATION'),
                        const _HeroStatCell(
                          value: 'ALL',
                          label: 'LEVELS',
                          highlight: true,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeroStatCell extends StatelessWidget {
  final String value;
  final String label;
  final bool highlight;

  const _HeroStatCell({
    required this.value,
    required this.label,
    this.highlight = false,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                value,
                maxLines: 1,
                style: AppTextStyles.headlineSm.copyWith(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: highlight ? _hiitAccent : ProfileColors.dark,
                ),
              ),
            ),
            const SizedBox(height: 3),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                maxLines: 1,
                style: AppTextStyles.labelSm.copyWith(
                  fontSize: 9.5,
                  letterSpacing: 0.4,
                  color: ProfileColors.mid,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Three-way segmented filter bar: All | Short ≤20m | Long 30m+.
class HiitDurationBar extends StatelessWidget {
  final HiitDurationFilter selected;
  final ValueChanged<HiitDurationFilter> onSelected;

  const HiitDurationBar({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFE1E6EB),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          for (final filter in HiitDurationFilter.values)
            Expanded(
              child: _DurationSegment(
                label: filter.label,
                isSelected: filter == selected,
                onTap: () => onSelected(filter),
              ),
            ),
        ],
      ),
    );
  }
}

class _DurationSegment extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _DurationSegment({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isSelected ? Colors.white : Colors.transparent,
      borderRadius: BorderRadius.circular(11),
      elevation: isSelected ? 1 : 0,
      shadowColor: ProfileColors.dark.withAlpha(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(11),
        child: Container(
          height: 38,
          padding: const EdgeInsets.symmetric(horizontal: 6),
          alignment: Alignment.center,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              maxLines: 1,
              style: AppTextStyles.labelMd.copyWith(
                fontSize: 12.5,
                letterSpacing: 0,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected ? ProfileColors.dark : ProfileColors.mid,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Horizontally scrollable style pills: HIIT, Functional, Calisthenics, CrossFit WOD.
class HiitCategoryChips extends StatelessWidget {
  final HiitCategory? selectedCategory;
  final ValueChanged<HiitCategory> onToggleCategory;

  const HiitCategoryChips({
    super.key,
    required this.selectedCategory,
    required this.onToggleCategory,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (int i = 0; i < HiitCategory.values.length; i++) ...[
            if (i > 0) const SizedBox(width: 8),
            _CategoryChip(
              label: HiitCategory.values[i].label,
              color: hiitCategoryColor(HiitCategory.values[i]),
              isSelected: selectedCategory == HiitCategory.values[i],
              onTap: () => onToggleCategory(HiitCategory.values[i]),
            ),
          ],
        ],
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  final String label;
  final Color color;
  final bool isSelected;
  final VoidCallback onTap;

  const _CategoryChip({
    required this.label,
    required this.color,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isSelected ? color : Colors.white,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: isSelected ? color : _cardBorder),
          ),
          child: Text(
            label,
            style: AppTextStyles.labelMd.copyWith(
              fontSize: 12.5,
              letterSpacing: 0,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
              color: isSelected ? Colors.white : ProfileColors.dark,
            ),
          ),
        ),
      ),
    );
  }
}

/// Section header with title, hint on the right, and subtitle below.
class HiitSectionHeader extends StatelessWidget {
  final String title;
  final String durationHint;
  final String subtitle;
  final Color? accentColor;

  const HiitSectionHeader({
    super.key,
    required this.title,
    required this.durationHint,
    required this.subtitle,
    this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            if (accentColor != null) ...[
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: accentColor,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
            ],
            Expanded(
              child: Text(
                title.toUpperCase(),
                style: AppTextStyles.headlineSm.copyWith(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.2,
                  color: ProfileColors.dark,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              durationHint,
              style: AppTextStyles.bodySm.copyWith(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: ProfileColors.mid,
              ),
            ),
          ],
        ),
        const SizedBox(height: 3),
        Text(
          subtitle,
          style: AppTextStyles.bodySm.copyWith(
            fontSize: 12.5,
            color: ProfileColors.mid,
          ),
        ),
      ],
    );
  }
}

/// Individual HIIT workout card with interval badge, style/level tags, meta line.
class HiitWorkoutCard extends StatelessWidget {
  final HiitWorkout workout;
  final bool isFavorite;
  final bool isCompleted;
  final VoidCallback onTap;
  final VoidCallback onToggleFavorite;
  final VoidCallback? onDeleteCustom;

  const HiitWorkoutCard({
    super.key,
    required this.workout,
    required this.isFavorite,
    required this.isCompleted,
    required this.onTap,
    required this.onToggleFavorite,
    this.onDeleteCustom,
  });

  @override
  Widget build(BuildContext context) {
    final accent = hiitCategoryColor(workout.category);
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
              _DurationBadge(minutes: workout.durationMinutes),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            workout.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.labelLg.copyWith(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.1,
                              color: ProfileColors.dark,
                            ),
                          ),
                        ),
                        const SizedBox(width: 4),
                        InkWell(
                          onTap: onToggleFavorite,
                          borderRadius: BorderRadius.circular(16),
                          child: Padding(
                            padding: const EdgeInsets.all(3),
                            child: Icon(
                              isFavorite
                                  ? Icons.favorite_rounded
                                  : Icons.favorite_border_rounded,
                              size: 18,
                              color: isFavorite
                                  ? _hiitAccent
                                  : const Color(0xFF90A4AE),
                            ),
                          ),
                        ),
                        if (onDeleteCustom != null)
                          InkWell(
                            onTap: onDeleteCustom,
                            borderRadius: BorderRadius.circular(16),
                            child: const Padding(
                              padding: EdgeInsets.all(3),
                              child: Icon(
                                Icons.delete_outline_rounded,
                                size: 18,
                                color: Color(0xFF90A4AE),
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        _TagPill(
                          label: workout.category.badgeLabel,
                          backgroundColor: accent.withAlpha(26),
                          textColor: accent,
                        ),
                        _TagPill(
                          label: workout.level.label.toUpperCase(),
                          backgroundColor: const Color(0xFFEDF1F4),
                          textColor: ProfileColors.mid,
                        ),
                        _TagPill(
                          label: workout.intervalLabel,
                          backgroundColor: const Color(0xFFEDF1F4),
                          textColor: ProfileColors.mid,
                        ),
                        if (workout.isCustom)
                          const _TagPill(
                            label: 'MY WOD',
                            backgroundColor: Color(0xFFECE7FB),
                            textColor: Color(0xFF7B2AC9),
                          ),
                        if (isCompleted)
                          const _TagPill(
                            label: 'DONE',
                            backgroundColor: Color(0xFFE3F4EC),
                            textColor: AppColors.green,
                          ),
                      ],
                    ),
                    const SizedBox(height: 7),
                    Text(
                      workout.metaSummary,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.bodySm.copyWith(
                        fontSize: 12.5,
                        color: ProfileColors.mid,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 4),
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

class _DurationBadge extends StatelessWidget {
  final int minutes;

  const _DurationBadge({required this.minutes});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 60,
      height: 60,
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: _badgeDark,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              '$minutes',
              maxLines: 1,
              style: AppTextStyles.headlineSm.copyWith(
                fontSize: 19,
                height: 1.05,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              'MIN',
              maxLines: 1,
              style: AppTextStyles.labelSm.copyWith(
                fontSize: 9.5,
                letterSpacing: 0.7,
                color: _hiitAccent,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TagPill extends StatelessWidget {
  final String label;
  final Color backgroundColor;
  final Color textColor;

  const _TagPill({
    required this.label,
    required this.backgroundColor,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: AppTextStyles.labelSm.copyWith(
          fontSize: 9.5,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.4,
          color: textColor,
        ),
      ),
    );
  }
}

/// Empty state card when active filters return no sessions.
class HiitEmptyState extends StatelessWidget {
  final bool favoritesOnly;
  final VoidCallback onClearFilters;

  const HiitEmptyState({
    super.key,
    required this.favoritesOnly,
    required this.onClearFilters,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _cardBorder),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            favoritesOnly
                ? Icons.favorite_border_rounded
                : Icons.filter_list_off_rounded,
            size: 44,
            color: ProfileColors.mid,
          ),
          const SizedBox(height: 12),
          Text(
            favoritesOnly ? 'No favorite workouts yet' : 'No matching workouts',
            textAlign: TextAlign.center,
            style: AppTextStyles.headlineSm.copyWith(color: ProfileColors.dark),
          ),
          const SizedBox(height: 6),
          Text(
            favoritesOnly
                ? 'Tap the heart on any HIIT workout to save it for quick access.'
                : 'Try adjusting the duration tab, style filter, or search.',
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyMd.copyWith(color: ProfileColors.mid),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: onClearFilters,
            style: ElevatedButton.styleFrom(
              backgroundColor: _hiitAccent,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: Text(
              favoritesOnly ? 'Show all workouts' : 'Clear filters',
              style: AppTextStyles.labelMd.copyWith(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}
