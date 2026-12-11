import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:resolve/core/app_text_styles.dart';
import 'package:resolve/model/workout_program.dart';
import 'package:resolve/view/profile/profile_colors.dart';

/// Summary card for today's workout with an animated progress ring and ready checkmark.
class DailyHeroCard extends StatelessWidget {
  final WorkoutPlanDay plan;
  final int totalExercises;
  final int estimatedMinutes;
  final int completedCount;

  const DailyHeroCard({
    super.key,
    required this.plan,
    required this.totalExercises,
    required this.estimatedMinutes,
    this.completedCount = 0,
  });

  double get _targetProgress {
    if (completedCount > 0 && totalExercises > 0) {
      return (completedCount / totalExercises).clamp(0.0, 1.0);
    }
    return (estimatedMinutes / 60).clamp(0.35, 1.0);
  }

  String get _ringValueLabel {
    if (completedCount > 0 && totalExercises > 0) {
      return '$completedCount/$totalExercises';
    }
    return '${estimatedMinutes}m';
  }

  String get _ringCaption {
    if (completedCount > 0 && totalExercises > 0) {
      return 'DONE';
    }
    return 'PLAN';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: ProfileColors.border),
        boxShadow: [
          BoxShadow(
            color: ProfileColors.dark.withAlpha(16),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: ProfileColors.accent.withAlpha(55),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            plan.level.toUpperCase(),
                            style: AppTextStyles.labelSm.copyWith(
                              color: ProfileColors.dark,
                              letterSpacing: 0.7,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        const Icon(
                          Icons.schedule_rounded,
                          size: 15,
                          color: ProfileColors.mid,
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            '$estimatedMinutes min',
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.labelMd.copyWith(
                              color: ProfileColors.mid,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      plan.title,
                      style: AppTextStyles.headlineLg.copyWith(
                        fontSize: 22,
                        color: ProfileColors.dark,
                      ),
                    ),
                    if (plan.description.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        plan.description,
                        style: AppTextStyles.bodyMd.copyWith(
                          color: ProfileColors.mid,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 14),
              _DailyAnimatedProgressRing(
                progress: _targetProgress,
                valueLabel: _ringValueLabel,
                caption: _ringCaption,
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: ProfileColors.background,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: ProfileColors.border),
            ),
            child: Row(
              children: [
                const _DailyAnimatedCheckBadge(),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    '$totalExercises ${totalExercises == 1 ? 'exercise' : 'exercises'} planned for today',
                    style: AppTextStyles.labelMd.copyWith(
                      color: ProfileColors.dark,
                    ),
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

class _DailyAnimatedProgressRing extends StatelessWidget {
  final double progress;
  final String valueLabel;
  final String caption;

  const _DailyAnimatedProgressRing({
    required this.progress,
    required this.valueLabel,
    required this.caption,
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: progress),
      duration: const Duration(milliseconds: 700),
      curve: Curves.easeOutCubic,
      builder: (context, animatedProgress, _) {
        return SizedBox(
          width: 68,
          height: 68,
          child: CustomPaint(
            painter: _DailyRingPainter(
              progress: animatedProgress,
              trackColor: ProfileColors.border,
              progressColor: ProfileColors.accent,
            ),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    valueLabel,
                    style: AppTextStyles.labelMd.copyWith(
                      color: ProfileColors.dark,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0,
                    ),
                  ),
                  Text(
                    caption,
                    style: AppTextStyles.labelSm.copyWith(
                      fontSize: 9,
                      color: ProfileColors.mid,
                      letterSpacing: 0.6,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _DailyRingPainter extends CustomPainter {
  final double progress;
  final Color trackColor;
  final Color progressColor;

  const _DailyRingPainter({
    required this.progress,
    required this.trackColor,
    required this.progressColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const strokeWidth = 6.0;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) - strokeWidth) / 2;

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    final progressPaint = Paint()
      ..color = progressColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, trackPaint);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * progress.clamp(0.0, 1.0),
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _DailyRingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.trackColor != trackColor ||
        oldDelegate.progressColor != progressColor;
  }
}

class _DailyAnimatedCheckBadge extends StatelessWidget {
  const _DailyAnimatedCheckBadge();

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: const Duration(milliseconds: 520),
      curve: Curves.easeOutBack,
      builder: (context, t, _) {
        final strokeProgress = ((t - 0.25) / 0.75).clamp(0.0, 1.0);
        return Transform.scale(
          scale: t.clamp(0.6, 1.05),
          child: Container(
            width: 22,
            height: 22,
            decoration: const BoxDecoration(
              color: ProfileColors.accent,
              shape: BoxShape.circle,
            ),
            child: CustomPaint(
              painter: _DailyCheckmarkPainter(
                progress: strokeProgress,
                color: ProfileColors.dark,
              ),
            ),
          ),
        );
      },
    );
  }
}

class _DailyCheckmarkPainter extends CustomPainter {
  final double progress;
  final Color color;

  const _DailyCheckmarkPainter({
    required this.progress,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0) return;

    final p1 = Offset(size.width * 0.27, size.height * 0.52);
    final p2 = Offset(size.width * 0.44, size.height * 0.69);
    final p3 = Offset(size.width * 0.75, size.height * 0.34);

    final path = Path()..moveTo(p1.dx, p1.dy);
    if (progress < 0.45) {
      final t = progress / 0.45;
      path.lineTo(
        p1.dx + (p2.dx - p1.dx) * t,
        p1.dy + (p2.dy - p1.dy) * t,
      );
    } else {
      final t = (progress - 0.45) / 0.55;
      path.lineTo(p2.dx, p2.dy);
      path.lineTo(
        p2.dx + (p3.dx - p2.dx) * t,
        p2.dy + (p3.dy - p2.dy) * t,
      );
    }

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _DailyCheckmarkPainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.color != color;
  }
}
