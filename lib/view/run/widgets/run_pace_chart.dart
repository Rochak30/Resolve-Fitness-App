import 'package:flutter/material.dart';
import 'package:resolve/core/app_text_styles.dart';
import 'package:resolve/core/run_calculator.dart';
import 'package:resolve/model/completed_run.dart';
import 'package:resolve/view/profile/profile_colors.dart';
import 'package:resolve/view/run/widgets/run_colors.dart';

class RunPaceChart extends StatefulWidget {
  final CompletedRun run;
  final int? selectedKm;
  final ValueChanged<int> onSelectKm;

  const RunPaceChart({
    super.key,
    required this.run,
    required this.selectedKm,
    required this.onSelectKm,
  });

  @override
  State<RunPaceChart> createState() => _RunPaceChartState();
}

class _RunPaceChartState extends State<RunPaceChart>
    with SingleTickerProviderStateMixin {
  late final AnimationController _barsController;

  @override
  void initState() {
    super.initState();
    _barsController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (MediaQuery.of(context).disableAnimations) {
        _barsController.value = 1.0;
      } else {
        _barsController.forward(from: 0);
      }
    });
  }

  @override
  void dispose() {
    _barsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    final splits = widget.run.splits;
    if (splits.isEmpty) return const SizedBox.shrink();

    final fastest = widget.run.fastestSplit;
    final slowest = widget.run.slowestSplit;

    double maxPace = widget.run.avgPaceSecPerKm;
    for (final s in splits) {
      if (s.paceSecPerKm > maxPace) maxPace = s.paceSecPerKm;
    }
    if (maxPace <= 0) maxPace = 360.0;

    final avgFraction = widget.run.avgPaceSecPerKm > 0
        ? (widget.run.avgPaceSecPerKm / maxPace).clamp(0.0, 1.0)
        : 0.0;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Pace per kilometre',
                  style: AppTextStyles.labelLg.copyWith(
                    color: ProfileColors.dark,
                  ),
                ),
              ),
              Text(
                'Avg ${RunCalculator.formatPace(widget.run.avgPaceSecPerKm)} /km',
                style: AppTextStyles.bodySm.copyWith(color: ProfileColors.mid),
              ),
            ],
          ),
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (context, constraints) {
              const labelWidth = 54.0;
              const paceWidth = 46.0;
              const gap = 8.0;
              final barAreaWidth = (constraints.maxWidth -
                      labelWidth -
                      paceWidth -
                      gap * 2)
                  .clamp(60.0, double.infinity);
              final avgLineLeft = labelWidth + gap + (barAreaWidth * avgFraction);

              return Stack(
                children: [
                  if (avgFraction > 0)
                    Positioned(
                      left: avgLineLeft,
                      top: 0,
                      bottom: 0,
                      child: CustomPaint(
                        size: const Size(1.5, double.infinity),
                        painter: const _DashedLinePainter(),
                      ),
                    ),
                  Column(
                    children: [
                      for (int i = 0; i < splits.length; i++) ...[
                        if (i > 0) const SizedBox(height: 10),
                        _buildBarRow(
                          split: splits[i],
                          index: i,
                          total: splits.length,
                          maxPace: maxPace,
                          fastestKm: fastest?.km,
                          slowestKm: slowest?.km,
                          labelWidth: labelWidth,
                          paceWidth: paceWidth,
                          gap: gap,
                          reduceMotion: reduceMotion,
                        ),
                      ],
                    ],
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildBarRow({
    required RunSplit split,
    required int index,
    required int total,
    required double maxPace,
    required int? fastestKm,
    required int? slowestKm,
    required double labelWidth,
    required double paceWidth,
    required double gap,
    required bool reduceMotion,
  }) {
    final isFastest = !split.isPartial && fastestKm == split.km;
    final isSlowest = !split.isPartial && slowestKm == split.km;
    final isSelected = widget.selectedKm == split.km;

    final Color barColor = isFastest
        ? ProfileColors.accent
        : isSlowest
            ? RunColors.slowOrange
            : ProfileColors.mid;

    final targetFraction = (split.paceSecPerKm / maxPace).clamp(0.12, 1.0);
    final kmLabel = split.isPartial
        ? '${(split.distanceMeters / 1000.0).toStringAsFixed(1)} km'
        : 'Km ${split.km}';
    final paceLabel = RunCalculator.formatPace(split.paceSecPerKm);

    final start = total <= 1 ? 0.0 : (index * (0.6 / total)).clamp(0.0, 0.7);
    final end = (start + 0.4).clamp(0.0, 1.0);

    return Semantics(
      button: true,
      selected: isSelected,
      label:
          '$kmLabel pace bar: $paceLabel per kilometre'
          '${isFastest ? ', fastest' : ''}'
          '${isSlowest ? ', slowest' : ''}',
      child: InkWell(
        onTap: () => widget.onSelectKm(split.km),
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Row(
            children: [
              SizedBox(
                width: labelWidth,
                child: Text(
                  kmLabel,
                  style: AppTextStyles.labelMd.copyWith(
                    color: isSelected ? ProfileColors.dark : ProfileColors.mid,
                    fontSize: 12,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              SizedBox(width: gap),
              Expanded(
                child: AnimatedBuilder(
                  animation: _barsController,
                  builder: (context, _) {
                    final progress = reduceMotion
                        ? 1.0
                        : CurvedAnimation(
                            parent: _barsController,
                            curve: Interval(
                              start,
                              end,
                              curve: Curves.easeOutCubic,
                            ),
                          ).value;
                    final widthFactor = targetFraction * progress;

                    return Container(
                      height: 18,
                      alignment: Alignment.centerLeft,
                      decoration: BoxDecoration(
                        color: ProfileColors.background,
                        borderRadius: BorderRadius.circular(9),
                      ),
                      child: FractionallySizedBox(
                        widthFactor: widthFactor.clamp(0.0, 1.0),
                        child: AnimatedContainer(
                          duration: reduceMotion
                              ? Duration.zero
                              : const Duration(milliseconds: 180),
                          decoration: BoxDecoration(
                            color: barColor,
                            borderRadius: BorderRadius.circular(9),
                            border: isSelected
                                ? Border.all(
                                    color: ProfileColors.dark,
                                    width: 2,
                                  )
                                : null,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              SizedBox(width: gap),
              SizedBox(
                width: paceWidth,
                child: Text(
                  paceLabel,
                  textAlign: TextAlign.right,
                  style: AppTextStyles.labelMd.copyWith(
                    color: ProfileColors.dark,
                    fontSize: 12,
                  ),
                  maxLines: 1,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DashedLinePainter extends CustomPainter {
  const _DashedLinePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = ProfileColors.dark.withValues(alpha: 0.45)
      ..strokeWidth = 1.5;

    const dashHeight = 4.0;
    const dashSpace = 4.0;
    double y = 0;
    while (y < size.height) {
      final endY = (y + dashHeight).clamp(0.0, size.height);
      canvas.drawLine(Offset(0, y), Offset(0, endY), paint);
      y += dashHeight + dashSpace;
    }
  }

  @override
  bool shouldRepaint(covariant _DashedLinePainter oldDelegate) => false;
}
