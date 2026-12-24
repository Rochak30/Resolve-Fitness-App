import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:resolve/core/app_routes.dart';
import 'package:resolve/core/app_text_styles.dart';
import 'package:resolve/model/skill_progression.dart';
import 'package:resolve/view/profile/profile_colors.dart';
import 'package:resolve/view/skills/widgets/skill_progress_ring.dart';
import 'package:resolve/view/skills/widgets/skill_state_view.dart';
import 'package:resolve/view/skills/widgets/skill_step_node.dart';
import 'package:resolve/view/skills/widgets/skill_visuals.dart';
import 'package:resolve/viewmodel/skill_progression_viewmodel.dart';

class SkillDetailScreen extends StatefulWidget {
  final String skillId;

  const SkillDetailScreen({
    super.key,
    required this.skillId,
  });

  @override
  State<SkillDetailScreen> createState() => _SkillDetailScreenState();
}

class _SkillDetailScreenState extends State<SkillDetailScreen> {
  int? _expandedStepOrder;
  bool _initializedExpansion = false;

  SkillProgression? _findSkill(List<SkillProgression> skills) {
    for (final skill in skills) {
      if (skill.id == widget.skillId) return skill;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.of(context).disableAnimations;

    return Scaffold(
      backgroundColor: ProfileColors.background,
      appBar: AppBar(
        backgroundColor: ProfileColors.dark,
        foregroundColor: Colors.white,
        elevation: 0,
        title: Text(
          'Skill Path',
          style: AppTextStyles.headlineSm.copyWith(color: Colors.white),
        ),
      ),
      body: SafeArea(
        child: Consumer<SkillProgressionViewModel>(
          builder: (context, vm, _) {
            if (vm.notSignedIn) {
              return SkillStateView.notSignedIn(
                onLogin: () => Navigator.of(context).pushNamed(AppRoutes.login),
              );
            }

            final skill = _findSkill(vm.skills);
            if (skill == null) {
              return SkillStateView.empty();
            }

            final steps = List<SkillStep>.from(skill.steps)
              ..sort((a, b) => a.order.compareTo(b.order));

            if (!_initializedExpansion) {
              _initializedExpansion = true;
              _expandedStepOrder = vm.currentStepOrder(skill.id);
            }

            final progress = vm.progressFor(skill.id);
            final mostRecentCompletedOrder = progress.completedSteps.isNotEmpty
                ? progress.completedSteps.last
                : null;
            final currentOrder = vm.currentStepOrder(skill.id);
            final mastered = vm.isMastered(skill.id);

            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
              children: [
                _SkillDetailHeader(
                  skill: skill,
                  completedSteps: vm.completedCount(skill.id),
                  totalSteps: steps.length,
                ),
                const SizedBox(height: 14),
                AnimatedSwitcher(
                  duration: reduceMotion
                      ? Duration.zero
                      : const Duration(milliseconds: 350),
                  transitionBuilder: (child, animation) {
                    if (reduceMotion) return child;
                    return FadeTransition(
                      opacity: animation,
                      child: ScaleTransition(
                        scale: CurvedAnimation(
                          parent: animation,
                          curve: Curves.easeOutBack,
                        ),
                        child: child,
                      ),
                    );
                  },
                  child: mastered
                      ? const _MasteredBanner(key: ValueKey('mastered_banner'))
                      : const SizedBox.shrink(key: ValueKey('not_mastered')),
                ),
                if (vm.errorMessage != null) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: ProfileColors.border),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.error_outline_rounded,
                          size: 18,
                          color: ProfileColors.dark,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            vm.errorMessage!,
                            style: AppTextStyles.bodySm.copyWith(
                              color: ProfileColors.dark,
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: vm.clearError,
                          icon: const Icon(
                            Icons.close_rounded,
                            size: 18,
                            color: ProfileColors.mid,
                          ),
                          visualDensity: VisualDensity.compact,
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Progression Ladder',
                        style: AppTextStyles.headlineSm.copyWith(
                          color: ProfileColors.dark,
                        ),
                      ),
                    ),
                    Text(
                      '${vm.completedCount(skill.id)} of ${steps.length} complete',
                      style: AppTextStyles.labelMd.copyWith(
                        color: ProfileColors.mid,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                for (int i = 0; i < steps.length; i++)
                  SkillStepNode(
                    step: steps[i],
                    isCompleted: vm.isStepCompleted(skill.id, steps[i].order),
                    isUnlocked: vm.isStepUnlocked(skill.id, steps[i].order),
                    isCurrent: !mastered && steps[i].order == currentOrder,
                    isExpanded: _expandedStepOrder == steps[i].order,
                    isLastStep: i == steps.length - 1,
                    isMostRecentCompleted:
                        mostRecentCompletedOrder == steps[i].order,
                    onTap: () {
                      setState(() {
                        _expandedStepOrder =
                            _expandedStepOrder == steps[i].order
                                ? null
                                : steps[i].order;
                      });
                    },
                    onMarkComplete: () async {
                      final completedOrder = steps[i].order;
                      await vm.completeStep(skill.id, completedOrder);
                      if (!mounted) return;
                      if (vm.isStepCompleted(skill.id, completedOrder)) {
                        final hasNext = i + 1 < steps.length;
                        setState(() {
                          _expandedStepOrder =
                              hasNext ? steps[i + 1].order : completedOrder;
                        });
                      }
                    },
                    onUndoLastStep: () async {
                      await vm.undoLastStep(skill.id);
                      if (!mounted) return;
                      setState(() {
                        _expandedStepOrder = vm.currentStepOrder(skill.id);
                      });
                    },
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _SkillDetailHeader extends StatelessWidget {
  final SkillProgression skill;
  final int completedSteps;
  final int totalSteps;

  const _SkillDetailHeader({
    required this.skill,
    required this.completedSteps,
    required this.totalSteps,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            ProfileColors.dark,
            ProfileColors.mid,
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: ProfileColors.dark.withValues(alpha: 0.14),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Hero(
            tag: SkillVisuals.heroTag(skill.id),
            child: Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: ProfileColors.accent.withValues(alpha: 0.24),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                SkillVisuals.iconForKey(skill.iconKey, skill.category),
                color: Colors.white,
                size: 26,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  skill.name,
                  style: AppTextStyles.headlineLg.copyWith(
                    color: Colors.white,
                    fontSize: 22,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  skill.description,
                  style: AppTextStyles.bodySm.copyWith(
                    color: Colors.white.withValues(alpha: 0.82),
                  ),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          SkillProgressRing(
            completedSteps: completedSteps,
            totalSteps: totalSteps,
            size: 62,
            strokeWidth: 5.5,
            darkBackground: true,
          ),
        ],
      ),
    );
  }
}

class _MasteredBanner extends StatelessWidget {
  const _MasteredBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: ProfileColors.accent.withValues(alpha: 0.26),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: ProfileColors.dark, width: 1.4),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: const BoxDecoration(
              color: ProfileColors.dark,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.emoji_events_rounded,
              size: 20,
              color: ProfileColors.accent,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Skill mastered',
                  style: AppTextStyles.labelLg.copyWith(
                    color: ProfileColors.dark,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'You completed every milestone in this progression!',
                  style: AppTextStyles.bodySm.copyWith(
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
