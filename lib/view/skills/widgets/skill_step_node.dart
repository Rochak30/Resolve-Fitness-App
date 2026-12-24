import 'package:flutter/material.dart';
import 'package:resolve/core/app_text_styles.dart';
import 'package:resolve/model/skill_progression.dart';
import 'package:resolve/view/profile/profile_colors.dart';
import 'package:resolve/view/skills/widgets/skill_step_panel.dart';

class SkillStepNode extends StatefulWidget {
  final SkillStep step;
  final bool isCompleted;
  final bool isUnlocked;
  final bool isCurrent;
  final bool isExpanded;
  final bool isLastStep;
  final bool isMostRecentCompleted;
  final VoidCallback? onTap;
  final VoidCallback onMarkComplete;
  final VoidCallback onUndoLastStep;

  const SkillStepNode({
    super.key,
    required this.step,
    required this.isCompleted,
    required this.isUnlocked,
    required this.isCurrent,
    required this.isExpanded,
    required this.isLastStep,
    required this.isMostRecentCompleted,
    required this.onTap,
    required this.onMarkComplete,
    required this.onUndoLastStep,
  });

  @override
  State<SkillStepNode> createState() => _SkillStepNodeState();
}

class _SkillStepNodeState extends State<SkillStepNode>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncPulseAnimation();
  }

  @override
  void didUpdateWidget(covariant SkillStepNode oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isCurrent != widget.isCurrent ||
        oldWidget.isCompleted != widget.isCompleted) {
      _syncPulseAnimation();
    }
  }

  void _syncPulseAnimation() {
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    final shouldPulse = widget.isCurrent && !widget.isCompleted && !reduceMotion;
    if (shouldPulse) {
      if (!_pulseController.isAnimating) {
        _pulseController.repeat(reverse: true);
      }
    } else {
      _pulseController.stop();
      _pulseController.value = 0.0;
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    final step = widget.step;
    final canTap = widget.isUnlocked || widget.isCompleted;

    return Stack(
      children: [
        if (!widget.isLastStep)
          Positioned(
            left: 20.5,
            top: 50,
            bottom: 4,
            width: 3,
            child: _ConnectorLine(
              filled: widget.isCompleted,
              reduceMotion: reduceMotion,
            ),
          ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 44,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(height: 12),
                  _buildNodeCircle(reduceMotion),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Padding(
                padding: EdgeInsets.only(bottom: widget.isLastStep ? 0 : 14),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: canTap ? widget.onTap : null,
                  borderRadius: BorderRadius.circular(16),
                  child: AnimatedContainer(
                    duration: reduceMotion
                        ? Duration.zero
                        : const Duration(milliseconds: 220),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: canTap
                          ? Colors.white
                          : ProfileColors.background.withValues(alpha: 0.7),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: widget.isCurrent && !widget.isCompleted
                            ? ProfileColors.accent
                            : widget.isCompleted
                                ? ProfileColors.dark.withValues(alpha: 0.35)
                                : ProfileColors.border,
                        width: widget.isCurrent && !widget.isCompleted ? 1.6 : 1,
                      ),
                      boxShadow: canTap
                          ? [
                              BoxShadow(
                                color: ProfileColors.dark.withValues(
                                  alpha: widget.isCurrent ? 0.08 : 0.04,
                                ),
                                blurRadius: 10,
                                offset: const Offset(0, 3),
                              ),
                            ]
                          : null,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'STEP ${step.order}',
                                    style: AppTextStyles.labelSm.copyWith(
                                      color: widget.isCompleted ||
                                              widget.isUnlocked
                                          ? ProfileColors.mid
                                          : ProfileColors.mid
                                              .withValues(alpha: 0.6),
                                      fontSize: 10,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    step.title,
                                    style: AppTextStyles.labelLg.copyWith(
                                      color: canTap
                                          ? ProfileColors.dark
                                          : ProfileColors.mid
                                              .withValues(alpha: 0.7),
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: ProfileColors.background,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: ProfileColors.border),
                              ),
                              child: Text(
                                step.requirementLabel,
                                style: AppTextStyles.labelSm.copyWith(
                                  color: canTap
                                      ? ProfileColors.dark
                                      : ProfileColors.mid.withValues(alpha: 0.6),
                                  fontSize: 10,
                                ),
                              ),
                            ),
                            if (canTap) ...[
                              const SizedBox(width: 6),
                              AnimatedRotation(
                                turns: widget.isExpanded ? 0.5 : 0.0,
                                duration: reduceMotion
                                    ? Duration.zero
                                    : const Duration(milliseconds: 220),
                                child: const Icon(
                                  Icons.keyboard_arrow_down_rounded,
                                  color: ProfileColors.mid,
                                  size: 20,
                                ),
                              ),
                            ],
                          ],
                        ),
                        AnimatedSize(
                          duration: reduceMotion
                              ? Duration.zero
                              : const Duration(milliseconds: 260),
                          curve: Curves.easeInOut,
                          alignment: Alignment.topCenter,
                          child: (canTap && widget.isExpanded)
                              ? Padding(
                                  padding: const EdgeInsets.only(top: 12),
                                  child: SkillStepPanel(
                                    step: step,
                                    isCompleted: widget.isCompleted,
                                    isMostRecentCompleted:
                                        widget.isMostRecentCompleted,
                                    onMarkComplete: widget.onMarkComplete,
                                    onUndoLastStep: widget.onUndoLastStep,
                                  ),
                                )
                              : const SizedBox.shrink(),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    ],
  );
}

  Widget _buildNodeCircle(bool reduceMotion) {
    final Widget icon;
    if (widget.isCompleted) {
      icon = const Icon(
        Icons.check_rounded,
        key: ValueKey('completed'),
        size: 18,
        color: Colors.white,
      );
    } else if (widget.isUnlocked) {
      icon = const Icon(
        Icons.play_arrow_rounded,
        key: ValueKey('unlocked'),
        size: 20,
        color: ProfileColors.dark,
      );
    } else {
      icon = Icon(
        Icons.lock_outline_rounded,
        key: const ValueKey('locked'),
        size: 16,
        color: ProfileColors.mid.withValues(alpha: 0.6),
      );
    }

    final circle = AnimatedContainer(
      duration:
          reduceMotion ? Duration.zero : const Duration(milliseconds: 240),
      width: 34,
      height: 34,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: widget.isCompleted
            ? ProfileColors.dark
            : widget.isUnlocked
                ? ProfileColors.accent
                : ProfileColors.border.withValues(alpha: 0.65),
        border: Border.all(
          color: widget.isCompleted
              ? ProfileColors.dark
              : widget.isUnlocked
                  ? ProfileColors.dark
                  : ProfileColors.border,
          width: widget.isUnlocked && !widget.isCompleted ? 2 : 1.5,
        ),
      ),
      child: Center(
        child: AnimatedSwitcher(
          duration:
              reduceMotion ? Duration.zero : const Duration(milliseconds: 350),
          transitionBuilder: (child, animation) {
            if (reduceMotion) return child;
            final isCheck = child.key == const ValueKey('completed');
            return ScaleTransition(
              scale: CurvedAnimation(
                parent: animation,
                curve: isCheck ? Curves.elasticOut : Curves.easeOutBack,
              ),
              child: FadeTransition(opacity: animation, child: child),
            );
          },
          child: icon,
        ),
      ),
    );

    if (!widget.isCurrent || widget.isCompleted || reduceMotion) {
      return circle;
    }

    return AnimatedBuilder(
      animation: _pulseController,
      builder: (context, child) {
        final glow = 2.0 + (_pulseController.value * 8.0);
        final alpha = 0.25 + (_pulseController.value * 0.35);
        return Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: ProfileColors.accent.withValues(alpha: alpha),
                blurRadius: glow,
                spreadRadius: _pulseController.value * 2.5,
              ),
            ],
          ),
          child: child,
        );
      },
      child: circle,
    );
  }
}

class _ConnectorLine extends StatelessWidget {
  final bool filled;
  final bool reduceMotion;

  const _ConnectorLine({
    required this.filled,
    required this.reduceMotion,
  });

  @override
  Widget build(BuildContext context) {
    final target = filled ? 1.0 : 0.0;
    return Stack(
      fit: StackFit.expand,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            color: ProfileColors.border,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0.0, end: target),
          duration: reduceMotion
              ? Duration.zero
              : const Duration(milliseconds: 380),
          curve: Curves.easeOutCubic,
          builder: (context, value, _) {
            final factor = reduceMotion ? target : value;
            return Align(
              alignment: Alignment.topCenter,
              child: FractionallySizedBox(
                heightFactor: factor.clamp(0.0, 1.0),
                widthFactor: 1.0,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: ProfileColors.dark,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
