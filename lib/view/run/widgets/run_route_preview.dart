import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:resolve/core/app_text_styles.dart';
import 'package:resolve/model/completed_run.dart';
import 'package:resolve/view/profile/profile_colors.dart';

/// Reusable normalized route sketch painter used for both live run tracking
/// and run history thumbnails.
class RunRoutePreview extends StatelessWidget {
  final List<RoutePoint> points;
  final double height;
  final double strokeWidth;
  final bool showEndpoints;
  final bool compact;

  const RunRoutePreview({
    super.key,
    required this.points,
    this.height = 170,
    this.strokeWidth = 3.5,
    this.showEndpoints = true,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: height,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(compact ? 12 : 18),
        border: Border.all(color: ProfileColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: points.length < 2
          ? Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.route_outlined,
                      size: compact ? 22 : 30,
                      color: ProfileColors.mid.withValues(alpha: 0.7),
                    ),
                    if (!compact) ...[
                      const SizedBox(height: 8),
                      Text(
                        points.isEmpty
                            ? 'Route will appear once GPS locks'
                            : 'Keep moving to draw your route',
                        textAlign: TextAlign.center,
                        style: AppTextStyles.bodySm.copyWith(
                          color: ProfileColors.mid,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            )
          : Padding(
              padding: EdgeInsets.all(compact ? 10 : 18),
              child: CustomPaint(
                painter: _RunRoutePainter(
                  points: points,
                  strokeWidth: strokeWidth,
                  showEndpoints: showEndpoints,
                ),
              ),
            ),
    );
  }
}

class _RunRoutePainter extends CustomPainter {
  final List<RoutePoint> points;
  final double strokeWidth;
  final bool showEndpoints;

  const _RunRoutePainter({
    required this.points,
    required this.strokeWidth,
    required this.showEndpoints,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (points.length < 2 || size.width <= 0 || size.height <= 0) return;

    double minLat = points.first.lat;
    double maxLat = points.first.lat;
    double minLng = points.first.lng;
    double maxLng = points.first.lng;

    for (final p in points.skip(1)) {
      if (p.lat < minLat) minLat = p.lat;
      if (p.lat > maxLat) maxLat = p.lat;
      if (p.lng < minLng) minLng = p.lng;
      if (p.lng > maxLng) maxLng = p.lng;
    }

    final midLatRad = ((minLat + maxLat) / 2.0) * math.pi / 180.0;
    final cosLat = math.cos(midLatRad).abs().clamp(0.1, 1.0);

    final rawWidth = (maxLng - minLng) * cosLat;
    final rawHeight = maxLat - minLat;

    final span = math.max(rawWidth, rawHeight);
    final double scaleX;
    final double scaleY;
    if (span <= 1e-9) {
      scaleX = 0.0;
      scaleY = 0.0;
    } else {
      final double uniformScale = math.min(
        rawWidth > 1e-9 ? size.width / rawWidth : double.infinity,
        rawHeight > 1e-9 ? size.height / rawHeight : double.infinity,
      );
      scaleX = uniformScale;
      scaleY = uniformScale;
    }

    final drawnWidth = rawWidth * scaleX;
    final drawnHeight = rawHeight * scaleY;
    final offsetX = (size.width - drawnWidth) / 2.0;
    final offsetY = (size.height - drawnHeight) / 2.0;

    Offset project(RoutePoint p) {
      if (span <= 1e-9) {
        return Offset(size.width / 2.0, size.height / 2.0);
      }
      final x = offsetX + ((p.lng - minLng) * cosLat) * scaleX;
      // Higher latitude points north (toward top of canvas).
      final y = offsetY + (maxLat - p.lat) * scaleY;
      return Offset(x, y);
    }

    final path = Path();
    final firstOffset = project(points.first);
    path.moveTo(firstOffset.dx, firstOffset.dy);
    for (final point in points.skip(1)) {
      final pt = project(point);
      path.lineTo(pt.dx, pt.dy);
    }

    final routePaint = Paint()
      ..color = ProfileColors.dark
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(path, routePaint);

    if (showEndpoints) {
      final startPaint = Paint()..color = ProfileColors.accent;
      final endPaint = Paint()..color = ProfileColors.dark;
      final borderPaint = Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2;

      final lastOffset = project(points.last);
      canvas.drawCircle(firstOffset, 5.5, startPaint);
      canvas.drawCircle(firstOffset, 5.5, borderPaint);
      canvas.drawCircle(lastOffset, 5.5, endPaint);
      canvas.drawCircle(lastOffset, 5.5, borderPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _RunRoutePainter oldDelegate) {
    return oldDelegate.points != points ||
        oldDelegate.strokeWidth != strokeWidth ||
        oldDelegate.showEndpoints != showEndpoints;
  }
}
