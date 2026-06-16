import 'package:flutter/material.dart';
import 'package:fynger/features/canvas_editor/models/canvas_element.dart';

/// Paints all freehand [strokes] onto the canvas. Each stroke is drawn as a
/// smooth, rounded polyline; a single-point stroke renders as a dot.
class PenPainter extends CustomPainter {
  const PenPainter({required this.strokes});

  final List<DrawnStroke> strokes;

  @override
  void paint(Canvas canvas, Size size) {
    for (final stroke in strokes) {
      if (stroke.points.isEmpty) continue;

      final paint = Paint()
        ..color = stroke.color
        ..strokeWidth = stroke.width
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke;

      if (stroke.points.length == 1) {
        final dot = Paint()
          ..color = stroke.color
          ..style = PaintingStyle.fill;
        canvas.drawCircle(stroke.points.first, stroke.width / 2, dot);
        continue;
      }

      final path = Path()
        ..moveTo(stroke.points.first.dx, stroke.points.first.dy);
      for (var i = 1; i < stroke.points.length; i++) {
        path.lineTo(stroke.points[i].dx, stroke.points[i].dy);
      }
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant PenPainter oldDelegate) =>
      oldDelegate.strokes != strokes;
}
