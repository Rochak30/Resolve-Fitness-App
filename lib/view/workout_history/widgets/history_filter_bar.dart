import 'package:flutter/material.dart';
import 'package:resolve/core/app_text_styles.dart';
import 'package:resolve/model/training_preferences.dart';
import 'package:resolve/view/profile/profile_colors.dart';
import 'package:resolve/view/workout_history/widgets/history_formatters.dart';

class HistoryFilterBar extends StatelessWidget {
  final TrainingType? selectedTrainingType;
  final DateTime? selectedDate;
  final bool hasFilters;
  final ValueChanged<TrainingType?> onSelectTrainingType;
  final VoidCallback onPickDate;
  final VoidCallback onClearFilters;

  const HistoryFilterBar({
    super.key,
    required this.selectedTrainingType,
    required this.selectedDate,
    required this.hasFilters,
    required this.onSelectTrainingType,
    required this.onPickDate,
    required this.onClearFilters,
  });

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    final animDuration =
        reduceMotion ? Duration.zero : const Duration(milliseconds: 220);

    final List<({TrainingType? type, String label})> chipOptions = [
      (type: null, label: 'All'),
      (
        type: TrainingType.weightTraining,
        label: HistoryFormatters.trainingTypeLabel(TrainingType.weightTraining),
      ),
      (
        type: TrainingType.calisthenics,
        label: HistoryFormatters.trainingTypeLabel(TrainingType.calisthenics),
      ),
      (
        type: TrainingType.running,
        label: HistoryFormatters.trainingTypeLabel(TrainingType.running),
      ),
      (
        type: TrainingType.functionalHiit,
        label: HistoryFormatters.trainingTypeLabel(TrainingType.functionalHiit),
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (int i = 0; i < chipOptions.length; i++) ...[
                if (i > 0) const SizedBox(width: 8),
                _HistoryTypeChip(
                  label: chipOptions[i].label,
                  selected: selectedTrainingType == chipOptions[i].type,
                  duration: animDuration,
                  reduceMotion: reduceMotion,
                  onTap: () => onSelectTrainingType(chipOptions[i].type),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Flexible(
              child: _HistoryDateFilterButton(
                selectedDate: selectedDate,
                duration: animDuration,
                reduceMotion: reduceMotion,
                onTap: onPickDate,
              ),
            ),
            const Spacer(),
            AnimatedSwitcher(
              duration: animDuration,
              transitionBuilder: (child, animation) {
                if (reduceMotion) return child;
                return FadeTransition(
                  opacity: animation,
                  child: ScaleTransition(scale: animation, child: child),
                );
              },
              child: hasFilters
                  ? TextButton.icon(
                      key: const ValueKey('clear_filters_btn'),
                      onPressed: onClearFilters,
                      style: TextButton.styleFrom(
                        foregroundColor: ProfileColors.mid,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                      ),
                      icon: const Icon(Icons.close_rounded, size: 16),
                      label: Text(
                        'Clear filters',
                        style: AppTextStyles.labelMd.copyWith(
                          color: ProfileColors.mid,
                        ),
                      ),
                    )
                  : const SizedBox.shrink(key: ValueKey('no_clear_btn')),
            ),
          ],
        ),
      ],
    );
  }
}

class _HistoryTypeChip extends StatelessWidget {
  final String label;
  final bool selected;
  final Duration duration;
  final bool reduceMotion;
  final VoidCallback onTap;

  const _HistoryTypeChip({
    required this.label,
    required this.selected,
    required this.duration,
    required this.reduceMotion,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: duration,
        curve: Curves.easeOutCubic,
        padding: EdgeInsets.symmetric(
          horizontal: selected ? 14 : 12,
          vertical: selected ? 9 : 8,
        ),
        decoration: BoxDecoration(
          color: selected ? ProfileColors.dark : Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: selected ? ProfileColors.accent : ProfileColors.border,
            width: selected ? 1.5 : 1,
          ),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: ProfileColors.dark.withValues(alpha: 0.10),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedSwitcher(
              duration: duration,
              transitionBuilder: (child, animation) {
                if (reduceMotion) return child;
                return ScaleTransition(scale: animation, child: child);
              },
              child: selected
                  ? const Padding(
                      key: ValueKey('chip_check'),
                      padding: EdgeInsets.only(right: 6),
                      child: Icon(
                        Icons.check_rounded,
                        size: 15,
                        color: ProfileColors.accent,
                      ),
                    )
                  : const SizedBox.shrink(key: ValueKey('chip_empty')),
            ),
            Text(
              label,
              style: AppTextStyles.labelMd.copyWith(
                color: selected ? Colors.white : ProfileColors.mid,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HistoryDateFilterButton extends StatelessWidget {
  final DateTime? selectedDate;
  final Duration duration;
  final bool reduceMotion;
  final VoidCallback onTap;

  const _HistoryDateFilterButton({
    required this.selectedDate,
    required this.duration,
    required this.reduceMotion,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final hasDate = selectedDate != null;
    final label = hasDate
        ? HistoryFormatters.formatShortDate(selectedDate!)
        : 'Filter by date';

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: duration,
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: hasDate
              ? ProfileColors.accent.withValues(alpha: 0.22)
              : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: hasDate ? ProfileColors.dark : ProfileColors.border,
            width: hasDate ? 1.4 : 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.calendar_today_outlined,
              size: 15,
              color: hasDate ? ProfileColors.dark : ProfileColors.mid,
            ),
            const SizedBox(width: 7),
            Flexible(
              child: Text(
                label,
                style: AppTextStyles.labelMd.copyWith(
                  color: hasDate ? ProfileColors.dark : ProfileColors.mid,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            AnimatedSwitcher(
              duration: duration,
              transitionBuilder: (child, animation) {
                if (reduceMotion) return child;
                return ScaleTransition(scale: animation, child: child);
              },
              child: hasDate
                  ? const Padding(
                      key: ValueKey('date_check'),
                      padding: EdgeInsets.only(left: 6),
                      child: Icon(
                        Icons.check_circle_rounded,
                        size: 15,
                        color: ProfileColors.dark,
                      ),
                    )
                  : const SizedBox.shrink(key: ValueKey('date_empty')),
            ),
          ],
        ),
      ),
    );
  }
}
