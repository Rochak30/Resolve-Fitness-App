import 'package:flutter/material.dart';
import 'package:resolve/core/app_text_styles.dart';
import 'package:resolve/model/skill_progression.dart';
import 'package:resolve/view/profile/profile_colors.dart';
import 'package:resolve/view/workout/widgets/demo_player.dart';

class SkillStepPanel extends StatefulWidget {
  final SkillStep step;
  final bool isCompleted;
  final bool isMostRecentCompleted;
  final VoidCallback onMarkComplete;
  final VoidCallback onUndoLastStep;

  const SkillStepPanel({
    super.key,
    required this.step,
    required this.isCompleted,
    required this.isMostRecentCompleted,
    required this.onMarkComplete,
    required this.onUndoLastStep,
  });

  @override
  State<SkillStepPanel> createState() => _SkillStepPanelState();
}

class _SkillStepPanelState extends State<SkillStepPanel>
    with SingleTickerProviderStateMixin {
  late final AnimationController _cuesController;

  @override
  void initState() {
    super.initState();
    _cuesController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 520),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (MediaQuery.of(context).disableAnimations) {
        _cuesController.value = 1.0;
      } else {
        _cuesController.forward(from: 0);
      }
    });
  }

  @override
  void dispose() {
    _cuesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    final step = widget.step;
    final cues = step.formCues;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Divider(height: 1, color: ProfileColors.border),
        const SizedBox(height: 12),
        Text(
          step.description,
          style: AppTextStyles.bodyMd.copyWith(color: ProfileColors.mid),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _StepChip(
              icon: Icons.flag_outlined,
              label: step.requirementLabel,
              highlighted: true,
            ),
            _StepChip(
              icon: Icons.repeat_rounded,
              label: '${step.sets} ${step.sets == 1 ? 'set' : 'sets'}',
              highlighted: false,
            ),
          ],
        ),
        const SizedBox(height: 14),
        Text(
          'DEMONSTRATION',
          style: AppTextStyles.labelSm.copyWith(color: ProfileColors.mid),
        ),
        const SizedBox(height: 8),
        DemoPlayer(
          startImage: step.startImage,
          endImage: step.endImage,
        ),
        if (cues.isNotEmpty) ...[
          const SizedBox(height: 12),
          Text(
            'FORM CUES',
            style: AppTextStyles.labelSm.copyWith(color: ProfileColors.mid),
          ),
          const SizedBox(height: 8),
          for (int i = 0; i < cues.length; i++) ...[
            if (i > 0) const SizedBox(height: 6),
            _buildCueRow(cues[i], i, cues.length, reduceMotion),
          ],
        ],
        if (step.safetyTip.isNotEmpty) ...[
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: ProfileColors.background,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: ProfileColors.border),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.health_and_safety_outlined,
                  size: 18,
                  color: ProfileColors.dark,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Safety tip',
                        style: AppTextStyles.labelMd.copyWith(
                          color: ProfileColors.dark,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        step.safetyTip,
                        style: AppTextStyles.bodySm.copyWith(
                          color: ProfileColors.mid,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 14),
        if (!widget.isCompleted)
          SizedBox(
            width: double.infinity,
            height: 46,
            child: ElevatedButton.icon(
              onPressed: widget.onMarkComplete,
              style: ElevatedButton.styleFrom(
                backgroundColor: ProfileColors.dark,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              icon: const Icon(
                Icons.check_circle_outline_rounded,
                size: 18,
                color: ProfileColors.accent,
              ),
              label: Text(
                'Mark step complete',
                style: AppTextStyles.labelLg.copyWith(color: Colors.white),
              ),
            ),
          )
        else
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: ProfileColors.accent.withValues(alpha: 0.22),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.check_circle_rounded,
                        size: 18,
                        color: ProfileColors.dark,
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          'Step completed',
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
              ),
              if (widget.isMostRecentCompleted) ...[
                const SizedBox(width: 10),
                OutlinedButton.icon(
                  onPressed: widget.onUndoLastStep,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: ProfileColors.mid,
                    side: const BorderSide(color: ProfileColors.border),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: const Icon(Icons.undo_rounded, size: 16),
                  label: Text(
                    'Undo last step',
                    style: AppTextStyles.labelMd.copyWith(
                      color: ProfileColors.mid,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ],
          ),
      ],
    );
  }

  Widget _buildCueRow(
    String cue,
    int index,
    int total,
    bool reduceMotion,
  ) {
    final row = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          margin: const EdgeInsets.only(top: 6),
          width: 6,
          height: 6,
          decoration: const BoxDecoration(
            color: ProfileColors.accent,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            cue,
            style: AppTextStyles.bodySm.copyWith(color: ProfileColors.dark),
          ),
        ),
      ],
    );

    if (reduceMotion) return row;

    final stepSpan = total <= 1 ? 1.0 : 1.0 / total;
    final start = (index * stepSpan * 0.65).clamp(0.0, 0.7);
    final end = (start + 0.4).clamp(0.0, 1.0);
    final animation = CurvedAnimation(
      parent: _cuesController,
      curve: Interval(start, end, curve: Curves.easeOut),
    );

    return FadeTransition(
      opacity: animation,
      child: row,
    );
  }
}

class _StepChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool highlighted;

  const _StepChip({
    required this.icon,
    required this.label,
    required this.highlighted,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: highlighted
            ? ProfileColors.dark
            : ProfileColors.background,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: highlighted ? ProfileColors.dark : ProfileColors.border,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 14,
            color: highlighted ? ProfileColors.accent : ProfileColors.mid,
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: AppTextStyles.labelMd.copyWith(
              color: highlighted ? Colors.white : ProfileColors.dark,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
