import 'package:flutter/material.dart';
import 'package:resolve/core/app_colors.dart';
import 'package:resolve/core/app_text_styles.dart';
import 'package:resolve/model/home_workout.dart';
import 'package:resolve/view/profile/profile_colors.dart';

const Color _tealText = Color(0xFF2E8B7D);
const Color _mintFill = Color(0xFFE0F2F0);
const Color _mintTagText = Color(0xFF2B7A70);
const Color _cardBorder = Color(0xFFDDE3E8);
const Color _badgeDark = Color(0xFF1A262B);

List<BoxShadow> get _cardShadow => [
      BoxShadow(
        color: ProfileColors.dark.withAlpha(12),
        blurRadius: 12,
        offset: const Offset(0, 3),
      ),
    ];

/// Hero summary card matching the Stitch "TRAIN AT HOME" overview card.
class HomeWorkoutHeroCard extends StatelessWidget {
  final int sessionCount;
  final String durationRange;

  const HomeWorkoutHeroCard({
    super.key,
    required this.sessionCount,
    required this.durationRange,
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
              child: Container(color: const Color(0xFF7EC7BE)),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 18, 16, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'NO EQUIPMENT • ANYWHERE',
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
                      'TRAIN AT HOME',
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
                    'Bodyweight sessions for small flats, rooftops and load-shedding evenings.',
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
                          label: 'SESSIONS',
                          highlight: true,
                        ),
                        const _HeroStatCell(
                          value: '0',
                          label: 'EQUIPMENT',
                        ),
                        _HeroStatCell(
                          value: durationRange,
                          label: 'DURATION',
                        ),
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
                  color: highlight ? _tealText : ProfileColors.dark,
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

/// Three-way segmented filter bar: All | Short <=15m | Long 30m+.
class HomeWorkoutDurationBar extends StatelessWidget {
  final HomeWorkoutDurationFilter selected;
  final ValueChanged<HomeWorkoutDurationFilter> onSelected;

  const HomeWorkoutDurationBar({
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
          for (final filter in HomeWorkoutDurationFilter.values)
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

/// Horizontally scrollable body-focus pills: Full Body, Core, Upper, Legs, Cardio.
class HomeWorkoutFocusChips extends StatelessWidget {
  final HomeWorkoutFocus? selectedFocus;
  final ValueChanged<HomeWorkoutFocus> onToggleFocus;

  const HomeWorkoutFocusChips({
    super.key,
    required this.selectedFocus,
    required this.onToggleFocus,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (int i = 0; i < HomeWorkoutFocus.values.length; i++) ...[
            if (i > 0) const SizedBox(width: 8),
            _FocusChip(
              label: HomeWorkoutFocus.values[i].label,
              isSelected: selectedFocus == HomeWorkoutFocus.values[i],
              onTap: () => onToggleFocus(HomeWorkoutFocus.values[i]),
            ),
          ],
        ],
      ),
    );
  }
}

class _FocusChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _FocusChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isSelected ? const Color(0xFF83C9C0) : Colors.white,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected ? const Color(0xFF72B9B0) : _cardBorder,
            ),
          ),
          child: Text(
            label,
            style: AppTextStyles.labelMd.copyWith(
              fontSize: 12.5,
              letterSpacing: 0,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
              color: ProfileColors.dark,
            ),
          ),
        ),
      ),
    );
  }
}

/// Section header with title, duration range on the right, and subtitle below.
class HomeWorkoutSectionHeader extends StatelessWidget {
  final String title;
  final String durationHint;
  final String subtitle;

  const HomeWorkoutSectionHeader({
    super.key,
    required this.title,
    required this.durationHint,
    required this.subtitle,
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

/// Individual home workout card with dark duration badge, tags, and meta line.
class HomeWorkoutCard extends StatelessWidget {
  final HomeWorkout workout;
  final bool isFavorite;
  final bool isCompleted;
  final VoidCallback onTap;
  final VoidCallback onToggleFavorite;

  const HomeWorkoutCard({
    super.key,
    required this.workout,
    required this.isFavorite,
    required this.isCompleted,
    required this.onTap,
    required this.onToggleFavorite,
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
                                  ? AppColors.green
                                  : const Color(0xFF90A4AE),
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
                          label: workout.focus.badgeLabel,
                          backgroundColor: _mintFill,
                          textColor: _mintTagText,
                        ),
                        _TagPill(
                          label: workout.level.label.toUpperCase(),
                          backgroundColor: const Color(0xFFEDF1F4),
                          textColor: ProfileColors.mid,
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
                color: const Color(0xFF8FCBC4),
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

/// Empty state card when active filters or favorites return no sessions.
class HomeWorkoutEmptyState extends StatelessWidget {
  final bool favoritesOnly;
  final VoidCallback onClearFilters;

  const HomeWorkoutEmptyState({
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
            favoritesOnly ? 'No favorite sessions yet' : 'No matching workouts',
            textAlign: TextAlign.center,
            style: AppTextStyles.headlineSm.copyWith(color: ProfileColors.dark),
          ),
          const SizedBox(height: 6),
          Text(
            favoritesOnly
                ? 'Tap the heart on any home workout to save it for quick access.'
                : 'Try adjusting the duration tab or body focus filter.',
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyMd.copyWith(color: ProfileColors.mid),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: onClearFilters,
            style: ElevatedButton.styleFrom(
              backgroundColor: ProfileColors.accent,
              foregroundColor: ProfileColors.dark,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: Text(
              favoritesOnly ? 'Show all workouts' : 'Clear filters',
              style: AppTextStyles.labelMd.copyWith(color: ProfileColors.dark),
            ),
          ),
        ],
      ),
    );
  }
}
