import 'package:flutter/material.dart';
import 'package:resolve/core/app_text_styles.dart';
import 'package:resolve/model/completed_workout.dart';
import 'package:resolve/view/profile/profile_colors.dart';
import 'package:resolve/view/workout_history/widgets/history_formatters.dart';

class HistoryExerciseTile extends StatefulWidget {
  final CompletedExercise completedExercise;
  final bool initiallyExpanded;

  const HistoryExerciseTile({
    super.key,
    required this.completedExercise,
    this.initiallyExpanded = false,
  });

  @override
  State<HistoryExerciseTile> createState() => _HistoryExerciseTileState();
}

class _HistoryExerciseTileState extends State<HistoryExerciseTile> {
  late bool _isExpanded;

  @override
  void initState() {
    super.initState();
    _isExpanded = widget.initiallyExpanded;
  }

  void _toggle() {
    setState(() => _isExpanded = !_isExpanded);
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    final exercise = widget.completedExercise.exercise;
    final sets = widget.completedExercise.sets;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: ProfileColors.border),
        boxShadow: [
          BoxShadow(
            color: ProfileColors.dark.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          InkWell(
            onTap: _toggle,
            borderRadius: BorderRadius.circular(16),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: ProfileColors.accent.withValues(alpha: 0.22),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.fitness_center_rounded,
                      size: 20,
                      color: ProfileColors.dark,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          exercise.name,
                          style: AppTextStyles.labelLg.copyWith(
                            color: ProfileColors.dark,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${exercise.muscle} • ${sets.length} '
                          '${sets.length == 1 ? 'set' : 'sets'} logged',
                          style: AppTextStyles.bodySm.copyWith(
                            color: ProfileColors.mid,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  AnimatedRotation(
                    turns: _isExpanded ? 0.5 : 0.0,
                    duration: reduceMotion
                        ? Duration.zero
                        : const Duration(milliseconds: 220),
                    curve: Curves.easeInOut,
                    child: const Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: ProfileColors.mid,
                      size: 24,
                    ),
                  ),
                ],
              ),
            ),
          ),
          AnimatedSize(
            duration: reduceMotion
                ? Duration.zero
                : const Duration(milliseconds: 240),
            curve: Curves.easeInOut,
            alignment: Alignment.topCenter,
            child: _isExpanded
                ? Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Divider(height: 1, color: ProfileColors.border),
                        const SizedBox(height: 12),
                        if (sets.isEmpty)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            child: Text(
                              'No sets logged for this exercise.',
                              style: AppTextStyles.bodySm.copyWith(
                                color: ProfileColors.mid,
                              ),
                            ),
                          )
                        else
                          _SetsTable(sets: sets),
                      ],
                    ),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}

class _SetsTable extends StatelessWidget {
  final List<CompletedSet> sets;

  const _SetsTable({required this.sets});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: ProfileColors.background.withValues(alpha: 0.65),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: ProfileColors.border),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: [
                Expanded(
                  flex: 2,
                  child: Text(
                    'SET',
                    style: AppTextStyles.labelSm.copyWith(
                      color: ProfileColors.mid,
                    ),
                  ),
                ),
                Expanded(
                  flex: 3,
                  child: Text(
                    'REPS',
                    style: AppTextStyles.labelSm.copyWith(
                      color: ProfileColors.mid,
                    ),
                  ),
                ),
                Expanded(
                  flex: 3,
                  child: Text(
                    'WEIGHT',
                    textAlign: TextAlign.right,
                    style: AppTextStyles.labelSm.copyWith(
                      color: ProfileColors.mid,
                    ),
                  ),
                ),
              ],
            ),
          ),
          for (int i = 0; i < sets.length; i++) ...[
            const Divider(height: 1, color: ProfileColors.border),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: Text(
                      'Set ${i + 1}',
                      style: AppTextStyles.labelMd.copyWith(
                        color: ProfileColors.dark,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Expanded(
                    flex: 3,
                    child: Text(
                      '${sets[i].reps} reps',
                      style: AppTextStyles.bodyMd.copyWith(
                        color: ProfileColors.dark,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Expanded(
                    flex: 3,
                    child: Text(
                      HistoryFormatters.formatWeight(sets[i].kg),
                      textAlign: TextAlign.right,
                      style: AppTextStyles.labelMd.copyWith(
                        color: ProfileColors.dark,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
