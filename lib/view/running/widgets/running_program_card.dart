import 'package:flutter/material.dart';
import 'package:resolve/core/app_colors.dart';
import 'package:resolve/core/app_text_styles.dart';
import 'package:resolve/model/running_program.dart';
import 'package:resolve/model/user_profile.dart';

class RunningProgramCard extends StatelessWidget {
  final RunningProgram program;
  final bool isActive;
  final int completedCount;
  final int totalSessions;
  final VoidCallback onTap;

  const RunningProgramCard({
    super.key,
    required this.program,
    required this.isActive,
    required this.completedCount,
    required this.totalSessions,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final ratio = totalSessions == 0 ? 0.0 : completedCount / totalSessions;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isActive ? AppColors.green : AppColors.border,
          width: isActive ? 1.6 : 1,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ---------- Title + level ----------
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        program.title,
                        softWrap: true,
                        style: AppTextStyles.headlineSm.copyWith(
                          color: AppColors.textDark,
                          fontSize: 17,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    _LevelBadge(level: program.level),
                  ],
                ),
                if (program.subtitle.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    program.subtitle,
                    softWrap: true,
                    style: AppTextStyles.bodyMd.copyWith(
                      color: AppColors.grey,
                    ),
                  ),
                ],
                const SizedBox(height: 12),

                // ---------- Facts ----------
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _MetaChip(
                      icon: Icons.calendar_today_outlined,
                      label: '${program.weeks} weeks',
                    ),
                    _MetaChip(
                      icon: Icons.repeat_rounded,
                      label: '${program.daysPerWeek} days/week',
                    ),
                    if (program.distanceLabel.isNotEmpty)
                      _MetaChip(
                        icon: Icons.flag_outlined,
                        label: program.distanceLabel,
                      ),
                  ],
                ),

                // ---------- Progress ----------
                if (isActive) ...[
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Active · $completedCount of $totalSessions sessions',
                          softWrap: true,
                          style: AppTextStyles.labelMd.copyWith(
                            color: AppColors.green,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: ratio,
                      minHeight: 6,
                      backgroundColor: AppColors.border,
                      color: AppColors.green,
                    ),
                  ),
                ] else if (completedCount > 0) ...[
                  const SizedBox(height: 12),
                  Text(
                    '$completedCount of $totalSessions sessions saved · paused',
                    softWrap: true,
                    style: AppTextStyles.bodySm.copyWith(
                      color: AppColors.grey,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LevelBadge extends StatelessWidget {
  final FitnessLevel level;

  const _LevelBadge({required this.level});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.mint,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        level.label.toUpperCase(),
        style: AppTextStyles.labelSm.copyWith(color: AppColors.green),
      ),
    );
  }
}

class _MetaChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _MetaChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.fieldFill,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppColors.slate),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              label,
              softWrap: true,
              style: AppTextStyles.bodySm.copyWith(
                color: AppColors.slate,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
