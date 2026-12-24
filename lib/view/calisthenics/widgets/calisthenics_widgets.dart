import 'package:flutter/material.dart';
import 'package:resolve/core/app_colors.dart';
import 'package:resolve/core/app_text_styles.dart';
import 'package:resolve/model/calisthenics_program.dart';
import 'package:resolve/model/progressive_overload.dart';
import 'package:resolve/model/user_profile.dart';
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

/// Hero summary card for the calisthenics catalog.
class CalisthenicsHeroCard extends StatelessWidget {
  final int programCount;
  final int startedCount;

  const CalisthenicsHeroCard({
    super.key,
    required this.programCount,
    required this.startedCount,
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
                    'BODYWEIGHT • PROGRESSIVE OVERLOAD',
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
                      'CALISTHENICS',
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
                    'Multi-week bodyweight programs. Log every set and let volume drive your next level.',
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
                          value: '$programCount',
                          label: 'PROGRAMS',
                          highlight: true,
                        ),
                        _HeroStatCell(
                          value: '$startedCount',
                          label: 'STARTED',
                        ),
                        const _HeroStatCell(
                          value: '6–10',
                          label: 'WEEKS',
                        ),
                        const _HeroStatCell(
                          value: 'BW',
                          label: 'LOAD',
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

/// Horizontally scrollable focus pills: Push, Pull, Legs, Core, Full Body.
class CalisthenicsFocusChips extends StatelessWidget {
  final CalisthenicsFocus? selectedFocus;
  final ValueChanged<CalisthenicsFocus> onToggleFocus;

  const CalisthenicsFocusChips({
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
          for (int i = 0; i < CalisthenicsFocus.values.length; i++) ...[
            if (i > 0) const SizedBox(width: 8),
            _FilterChip(
              label: CalisthenicsFocus.values[i].label,
              isSelected: selectedFocus == CalisthenicsFocus.values[i],
              onTap: () => onToggleFocus(CalisthenicsFocus.values[i]),
            ),
          ],
        ],
      ),
    );
  }
}

/// Level pills: All levels, Beginner, Intermediate, Advanced.
class CalisthenicsLevelChips extends StatelessWidget {
  final FitnessLevel? selectedLevel;
  final ValueChanged<FitnessLevel?> onSelected;

  const CalisthenicsLevelChips({
    super.key,
    required this.selectedLevel,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _FilterChip(
            label: 'All levels',
            isSelected: selectedLevel == null,
            onTap: () => onSelected(null),
          ),
          for (final level in FitnessLevel.values) ...[
            const SizedBox(width: 8),
            _FilterChip(
              label: level.label,
              isSelected: selectedLevel == level,
              onTap: () => onSelected(level),
            ),
          ],
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _FilterChip({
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

/// Section header with title, hint on the right, and subtitle below.
class CalisthenicsSectionHeader extends StatelessWidget {
  final String title;
  final String hint;
  final String subtitle;

  const CalisthenicsSectionHeader({
    super.key,
    required this.title,
    required this.hint,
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
              hint,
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

/// Individual program card with dark weeks badge, tags and meta line.
class CalisthenicsProgramCard extends StatelessWidget {
  final CalisthenicsProgram program;
  final bool isFavorite;
  final bool isStarted;
  final VoidCallback onTap;
  final VoidCallback onToggleFavorite;

  const CalisthenicsProgramCard({
    super.key,
    required this.program,
    required this.isFavorite,
    required this.isStarted,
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
              _WeeksBadge(weeks: program.weeks),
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
                            program.title,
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
                          label: program.focus.badgeLabel,
                          backgroundColor: _mintFill,
                          textColor: _mintTagText,
                        ),
                        _TagPill(
                          label: program.level.label.toUpperCase(),
                          backgroundColor: const Color(0xFFEDF1F4),
                          textColor: ProfileColors.mid,
                        ),
                        _TagPill(
                          label: program.goal.label.toUpperCase(),
                          backgroundColor: const Color(0xFFEDF1F4),
                          textColor: ProfileColors.mid,
                        ),
                        if (isStarted)
                          const _TagPill(
                            label: 'STARTED',
                            backgroundColor: Color(0xFFE3F4EC),
                            textColor: AppColors.green,
                          ),
                      ],
                    ),
                    const SizedBox(height: 7),
                    Text(
                      program.metaSummary,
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

class _WeeksBadge extends StatelessWidget {
  final int weeks;

  const _WeeksBadge({required this.weeks});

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
              '$weeks',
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
              'WEEKS',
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

/// Weekly volume dashboard: last-7-days totals, 4-week rep trend bars and
/// per-muscle rep distribution from logged sessions.
class VolumeSummaryCard extends StatelessWidget {
  final VolumeSummary summary;
  final List<int> lastFourWeeksReps;

  const VolumeSummaryCard({
    super.key,
    required this.summary,
    required this.lastFourWeeksReps,
  });

  @override
  Widget build(BuildContext context) {
    final maxReps = lastFourWeeksReps.fold<int>(0, (m, v) => v > m ? v : m);
    final muscles = summary.repsByMuscle.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final topMuscles = muscles.take(4).toList();
    final maxMuscle =
        topMuscles.isEmpty ? 1 : topMuscles.first.value;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _cardBorder),
        boxShadow: _cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: const BoxDecoration(
                  color: _mintFill,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.bar_chart_rounded,
                  size: 19,
                  color: _mintTagText,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'THIS WEEK’S VOLUME',
                  style: AppTextStyles.labelSm.copyWith(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.6,
                    color: ProfileColors.dark,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              _VolumeStat(
                value: '${summary.totalReps}',
                label: 'REPS',
                highlight: true,
              ),
              _VolumeStat(value: '${summary.totalSets}', label: 'SETS'),
              _VolumeStat(value: '${summary.sessions}', label: 'SESSIONS'),
              _VolumeStat(
                value: '${summary.totalHoldSeconds}s',
                label: 'HOLDS',
              ),
            ],
          ),
          if (summary.weightedVolumeKg > 0) ...[
            const SizedBox(height: 10),
            Text(
              'Weighted volume: ${summary.weightedVolumeKg.toStringAsFixed(0)} kg·reps',
              style: AppTextStyles.bodySm.copyWith(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: _tealText,
              ),
            ),
          ],
          const SizedBox(height: 16),
          Text(
            'WEEKLY REPS — LAST 4 WEEKS',
            style: AppTextStyles.labelSm.copyWith(
              fontSize: 10,
              letterSpacing: 0.6,
              color: ProfileColors.mid,
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 64,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (int i = 0; i < lastFourWeeksReps.length; i++) ...[
                  if (i > 0) const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            '${lastFourWeeksReps[i]}',
                            maxLines: 1,
                            style: AppTextStyles.labelMd.copyWith(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: i == lastFourWeeksReps.length - 1
                                  ? _tealText
                                  : ProfileColors.mid,
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
                          height: maxReps == 0
                              ? 4
                              : 6 + 34 * (lastFourWeeksReps[i] / maxReps),
                          decoration: BoxDecoration(
                            color: i == lastFourWeeksReps.length - 1
                                ? const Color(0xFF83C9C0)
                                : const Color(0xFFCFD8DC),
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (topMuscles.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text(
              'REPS BY MUSCLE',
              style: AppTextStyles.labelSm.copyWith(
                fontSize: 10,
                letterSpacing: 0.6,
                color: ProfileColors.mid,
              ),
            ),
            const SizedBox(height: 8),
            for (final entry in topMuscles) ...[
              Row(
                children: [
                  SizedBox(
                    width: 92,
                    child: Text(
                      entry.key,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.bodySm.copyWith(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: ProfileColors.dark,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: maxMuscle == 0 ? 0 : entry.value / maxMuscle,
                        minHeight: 8,
                        backgroundColor: const Color(0xFFE7ECF0),
                        valueColor: const AlwaysStoppedAnimation(_tealText),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${entry.value}',
                    style: AppTextStyles.bodySm.copyWith(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: ProfileColors.dark,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
            ],
          ] else ...[
            const SizedBox(height: 4),
            Text(
              'Log a session to start tracking volume by muscle.',
              style: AppTextStyles.bodySm.copyWith(
                fontSize: 12.5,
                color: ProfileColors.mid,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _VolumeStat extends StatelessWidget {
  final String value;
  final String label;
  final bool highlight;

  const _VolumeStat({
    required this.value,
    required this.label,
    this.highlight = false,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
        decoration: BoxDecoration(
          color: const Color(0xFFF5F7F9),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE7ECF0)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                value,
                maxLines: 1,
                style: AppTextStyles.headlineSm.copyWith(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: highlight ? _tealText : ProfileColors.dark,
                ),
              ),
            ),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                maxLines: 1,
                style: AppTextStyles.labelSm.copyWith(
                  fontSize: 9,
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

/// One progressive-overload recommendation for an exercise's next session.
class OverloadSuggestionCard extends StatelessWidget {
  final OverloadSuggestion suggestion;

  const OverloadSuggestionCard({super.key, required this.suggestion});

  IconData get _icon {
    switch (suggestion.action) {
      case OverloadAction.advanceLevel:
        return Icons.trending_up_rounded;
      case OverloadAction.addReps:
      case OverloadAction.addSet:
        return Icons.add_circle_outline_rounded;
      case OverloadAction.deload:
        return Icons.hotel_rounded;
      case OverloadAction.hold:
        return Icons.replay_rounded;
      case OverloadAction.start:
        return Icons.play_circle_outline_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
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
            child: Icon(_icon, size: 20, color: _mintTagText),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  suggestion.exerciseName,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.labelLg.copyWith(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: ProfileColors.dark,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  '${suggestion.action.label.toUpperCase()} • ${suggestion.targetLevelName.toUpperCase()}',
                  style: AppTextStyles.labelSm.copyWith(
                    fontSize: 10,
                    letterSpacing: 0.5,
                    color: _tealText,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Next: ${suggestion.targetLabel}',
                  style: AppTextStyles.bodySm.copyWith(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: ProfileColors.dark,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  suggestion.reason,
                  style: AppTextStyles.bodySm.copyWith(
                    fontSize: 12,
                    height: 1.4,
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

/// Empty state card when active filters return no programs.
class CalisthenicsEmptyState extends StatelessWidget {
  final String message;
  final VoidCallback onClearFilters;

  const CalisthenicsEmptyState({
    super.key,
    required this.message,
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
          const Icon(
            Icons.filter_list_off_rounded,
            size: 44,
            color: ProfileColors.mid,
          ),
          const SizedBox(height: 12),
          Text(
            'No matching programs',
            textAlign: TextAlign.center,
            style: AppTextStyles.headlineSm.copyWith(color: ProfileColors.dark),
          ),
          const SizedBox(height: 6),
          Text(
            message,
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
              'Clear filters',
              style: AppTextStyles.labelMd.copyWith(color: ProfileColors.dark),
            ),
          ),
        ],
      ),
    );
  }
}
