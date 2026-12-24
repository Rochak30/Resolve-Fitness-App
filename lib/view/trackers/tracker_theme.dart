import 'package:flutter/material.dart';
import 'package:resolve/model/rep_tracker.dart';

class TrackerPalette {
  final Color primary;
  final Color accent;
  final Color soft;
  final Color onDark;
  final Color deep;
  final Color border;

  const TrackerPalette({
    required this.primary,
    required this.accent,
    required this.soft,
    required this.onDark,
    required this.deep,
    required this.border,
  });
}

const TrackerPalette pullUpPalette = TrackerPalette(
  primary: Color(0xFF1F7A70),
  accent: Color(0xFF2A9D8F),
  soft: Color(0xFFDCF2EE),
  onDark: Color(0xFF8FE0D2),
  deep: Color(0xFF12332F),
  border: Color(0xFFBFE3DC),
);

const TrackerPalette pushUpPalette = TrackerPalette(
  primary: Color(0xFFC25A22),
  accent: Color(0xFFE27A3F),
  soft: Color(0xFFFCE8DA),
  onDark: Color(0xFFFFC194),
  deep: Color(0xFF3A2116),
  border: Color(0xFFF3D2BD),
);

TrackerPalette trackerPalette(RepExerciseType type) =>
    type == RepExerciseType.pullUp ? pullUpPalette : pushUpPalette;

class RepGlyph extends StatelessWidget {
  final RepExerciseType type;
  final double size;
  final Color color;
  final double strokeWidth;

  const RepGlyph({
    super.key,
    required this.type,
    required this.color,
    this.size = 24,
    this.strokeWidth = 1.9,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _RepGlyphPainter(
          type: type,
          color: color,
          strokeWidth: strokeWidth,
        ),
      ),
    );
  }
}

class _RepGlyphPainter extends CustomPainter {
  final RepExerciseType type;
  final Color color;
  final double strokeWidth;

  _RepGlyphPainter({
    required this.type,
    required this.color,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final unit = size.shortestSide / 24.0;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth * unit
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    Offset at(double x, double y) => Offset(x * unit, y * unit);

    if (type == RepExerciseType.pullUp) {
      canvas.drawLine(at(2.5, 4), at(21.5, 4), paint);
      canvas.drawLine(at(8.6, 4), at(9.2, 9.8), paint);
      canvas.drawLine(at(15.4, 4), at(14.8, 9.8), paint);
      canvas.drawCircle(at(12, 7.9), 2.1 * unit, paint);
      canvas.drawLine(at(12, 10.2), at(12, 16.4), paint);
      canvas.drawLine(at(12, 16.4), at(10.4, 21), paint);
      canvas.drawLine(at(12, 16.4), at(13.6, 21), paint);
    } else {
      canvas.drawLine(at(2.5, 20.2), at(21.5, 20.2), paint);
      canvas.drawCircle(at(19.0, 11.9), 1.9 * unit, paint);
      canvas.drawLine(at(17.2, 13.1), at(6.2, 19.3), paint);
      canvas.drawLine(at(6.2, 19.3), at(5.1, 20.2), paint);
      canvas.drawLine(at(17.2, 13.1), at(15.6, 20.2), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _RepGlyphPainter oldDelegate) {
    return oldDelegate.type != type ||
        oldDelegate.color != color ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}
