import 'package:flutter/material.dart';
import 'package:resolve/core/app_text_styles.dart';
import 'package:resolve/core/run_calculator.dart';
import 'package:resolve/model/completed_run.dart';
import 'package:resolve/view/profile/profile_colors.dart';
import 'package:resolve/view/run/widgets/run_colors.dart';
import 'package:resolve/view/run/widgets/run_formatters.dart';

class RunSplitTable extends StatefulWidget {
  final CompletedRun run;
  final int? selectedKm;
  final ValueChanged<int> onSelectKm;

  const RunSplitTable({
    super.key,
    required this.run,
    required this.selectedKm,
    required this.onSelectKm,
  });

  @override
  State<RunSplitTable> createState() => _RunSplitTableState();
}

class _RunSplitTableState extends State<RunSplitTable>
    with SingleTickerProviderStateMixin {
  late final AnimationController _staggerController;

  @override
  void initState() {
    super.initState();
    _staggerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 520),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (MediaQuery.of(context).disableAnimations) {
        _staggerController.value = 1.0;
      } else {
        _staggerController.forward(from: 0);
      }
    });
  }

  @override
  void dispose() {
    _staggerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    final splits = widget.run.splits;
    final fastest = widget.run.fastestSplit;
    final slowest = widget.run.slowestSplit;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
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
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(
              children: [
                Expanded(
                  flex: 3,
                  child: Text(
                    'KM',
                    style: AppTextStyles.labelSm.copyWith(
                      color: ProfileColors.mid,
                    ),
                  ),
                ),
                Expanded(
                  flex: 3,
                  child: Text(
                    'PACE',
                    style: AppTextStyles.labelSm.copyWith(
                      color: ProfileColors.mid,
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    'TIME',
                    style: AppTextStyles.labelSm.copyWith(
                      color: ProfileColors.mid,
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    'DIFF',
                    textAlign: TextAlign.right,
                    style: AppTextStyles.labelSm.copyWith(
                      color: ProfileColors.mid,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (splits.isEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 6, 14, 16),
              child: Text(
                'No split data recorded for this run.',
                style: AppTextStyles.bodySm.copyWith(color: ProfileColors.mid),
              ),
            )
          else
            for (int i = 0; i < splits.length; i++)
              _buildRow(
                split: splits[i],
                index: i,
                total: splits.length,
                isFastest:
                    !splits[i].isPartial && fastest?.km == splits[i].km,
                isSlowest:
                    !splits[i].isPartial && slowest?.km == splits[i].km,
                isSelected: widget.selectedKm == splits[i].km,
                reduceMotion: reduceMotion,
              ),
        ],
      ),
    );
  }

  Widget _buildRow({
    required RunSplit split,
    required int index,
    required int total,
    required bool isFastest,
    required bool isSlowest,
    required bool isSelected,
    required bool reduceMotion,
  }) {
    final paceText = RunCalculator.formatPace(split.paceSecPerKm);
    final timeText = RunFormatters.formatClock(split.durationSeconds);
    final diffText = RunFormatters.formatPaceDiff(
      split.paceSecPerKm,
      widget.run.avgPaceSecPerKm,
    );

    final Color? highlightBg = isSelected
        ? ProfileColors.background
        : isFastest
            ? ProfileColors.accent.withValues(alpha: 0.16)
            : isSlowest
                ? RunColors.slowOrange.withValues(alpha: 0.12)
                : null;

    final kmLabel = split.isPartial
        ? '${(split.distanceMeters / 1000.0).toStringAsFixed(2)} km'
        : 'Km ${split.km}';

    final row = Semantics(
      button: true,
      selected: isSelected,
      label:
          '$kmLabel, pace $paceText per kilometre, time $timeText, $diffText versus average'
          '${isFastest ? ', fastest split' : ''}'
          '${isSlowest ? ', slowest split' : ''}',
      child: InkWell(
        onTap: () => widget.onSelectKm(split.km),
        child: AnimatedContainer(
          duration: reduceMotion
              ? Duration.zero
              : const Duration(milliseconds: 200),
          decoration: BoxDecoration(
            color: highlightBg,
            border: Border(
              top: const BorderSide(color: ProfileColors.border),
              left: isSelected
                  ? const BorderSide(color: ProfileColors.dark, width: 3.5)
                  : BorderSide.none,
            ),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          child: Row(
            children: [
              Expanded(
                flex: 3,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      kmLabel,
                      style: AppTextStyles.labelMd.copyWith(
                        color: ProfileColors.dark,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (isFastest || isSlowest) ...[
                      const SizedBox(height: 3),
                      _SplitBadge(
                        label: isFastest ? 'Fastest' : 'Slowest',
                        color: isFastest
                            ? ProfileColors.accent
                            : RunColors.slowOrange,
                        darkText: isFastest,
                        reduceMotion: reduceMotion,
                      ),
                    ],
                  ],
                ),
              ),
              Expanded(
                flex: 3,
                child: Text(
                  '$paceText /km',
                  style: AppTextStyles.bodyMd.copyWith(
                    color: ProfileColors.dark,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Expanded(
                flex: 2,
                child: Text(
                  timeText,
                  style: AppTextStyles.bodySm.copyWith(
                    color: ProfileColors.mid,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Expanded(
                flex: 2,
                child: Text(
                  diffText,
                  textAlign: TextAlign.right,
                  style: AppTextStyles.labelMd.copyWith(
                    color: isFastest
                        ? ProfileColors.dark
                        : isSlowest
                            ? RunColors.slowOrange
                            : ProfileColors.mid,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );

    if (reduceMotion) return row;

    final span = total <= 1 ? 1.0 : 1.0 / total;
    final start = (index * span * 0.65).clamp(0.0, 0.7);
    final end = (start + 0.4).clamp(0.0, 1.0);
    final anim = CurvedAnimation(
      parent: _staggerController,
      curve: Interval(start, end, curve: Curves.easeOutCubic),
    );

    return FadeTransition(
      opacity: anim,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.08),
          end: Offset.zero,
        ).animate(anim),
        child: row,
      ),
    );
  }
}

class _SplitBadge extends StatefulWidget {
  final String label;
  final Color color;
  final bool darkText;
  final bool reduceMotion;

  const _SplitBadge({
    required this.label,
    required this.color,
    required this.darkText,
    required this.reduceMotion,
  });

  @override
  State<_SplitBadge> createState() => _SplitBadgeState();
}

class _SplitBadgeState extends State<_SplitBadge>
    with SingleTickerProviderStateMixin {
  late final AnimationController _popController;

  @override
  void initState() {
    super.initState();
    _popController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    if (widget.reduceMotion) {
      _popController.value = 1.0;
    } else {
      _popController.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _popController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final badge = Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: widget.color,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        widget.label,
        style: AppTextStyles.labelSm.copyWith(
          color: widget.darkText ? ProfileColors.dark : Colors.white,
          fontSize: 9.5,
        ),
      ),
    );

    if (widget.reduceMotion) return badge;

    return ScaleTransition(
      scale: TweenSequence<double>([
        TweenSequenceItem(
          tween: Tween(begin: 0.75, end: 1.08)
              .chain(CurveTween(curve: Curves.easeOut)),
          weight: 55,
        ),
        TweenSequenceItem(
          tween: Tween(begin: 1.08, end: 1.0)
              .chain(CurveTween(curve: Curves.easeInOut)),
          weight: 45,
        ),
      ]).animate(_popController),
      child: badge,
    );
  }
}
