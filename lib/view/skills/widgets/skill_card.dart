import 'package:flutter/material.dart';
import 'package:resolve/core/app_text_styles.dart';
import 'package:resolve/model/skill_progression.dart';
import 'package:resolve/view/profile/profile_colors.dart';
import 'package:resolve/view/skills/widgets/skill_progress_ring.dart';
import 'package:resolve/view/skills/widgets/skill_visuals.dart';

class SkillCard extends StatefulWidget {
  final SkillProgression skill;
  final int completedSteps;
  final int currentStepOrder;
  final bool isMastered;
  final VoidCallback onTap;

  const SkillCard({
    super.key,
    required this.skill,
    required this.completedSteps,
    required this.currentStepOrder,
    required this.isMastered,
    required this.onTap,
  });

  @override
  State<SkillCard> createState() => _SkillCardState();
}

class _SkillCardState extends State<SkillCard> {
  bool _isPressed = false;

  void _setPressed(bool value) {
    if (_isPressed == value) return;
    setState(() => _isPressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    final skill = widget.skill;
    final totalSteps = skill.steps.length;

    return AnimatedScale(
      scale: (!reduceMotion && _isPressed) ? 0.98 : 1.0,
      duration:
          reduceMotion ? Duration.zero : const Duration(milliseconds: 120),
      curve: Curves.easeOutCubic,
      child: GestureDetector(
        onTapDown: (_) => _setPressed(true),
        onTapUp: (_) => _setPressed(false),
        onTapCancel: () => _setPressed(false),
        onTap: widget.onTap,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: widget.isMastered
                  ? ProfileColors.accent
                  : ProfileColors.border,
              width: widget.isMastered ? 1.5 : 1,
            ),
            boxShadow: [
              BoxShadow(
                color: ProfileColors.dark.withValues(alpha: 0.06),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Hero(
                tag: SkillVisuals.heroTag(skill.id),
                child: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: ProfileColors.accent.withValues(alpha: 0.24),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    SkillVisuals.iconForKey(skill.iconKey, skill.category),
                    color: ProfileColors.dark,
                    size: 24,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            skill.name,
                            style: AppTextStyles.headlineSm.copyWith(
                              color: ProfileColors.dark,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (widget.isMastered) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: ProfileColors.dark,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.verified_rounded,
                                  size: 12,
                                  color: ProfileColors.accent,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  'Mastered',
                                  style: AppTextStyles.labelSm.copyWith(
                                    color: Colors.white,
                                    fontSize: 10,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      skill.description,
                      style: AppTextStyles.bodySm.copyWith(
                        color: ProfileColors.mid,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            'Step ${widget.currentStepOrder} of $totalSteps',
                            style: AppTextStyles.labelMd.copyWith(
                              color: ProfileColors.dark,
                              fontSize: 12,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: ProfileColors.background,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: ProfileColors.border),
                          ),
                          child: Text(
                            SkillVisuals.categoryLabel(skill.category),
                            style: AppTextStyles.labelSm.copyWith(
                              color: ProfileColors.mid,
                              fontSize: 10,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              SkillProgressRing(
                completedSteps: widget.completedSteps,
                totalSteps: totalSteps,
                size: 56,
                strokeWidth: 5,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
