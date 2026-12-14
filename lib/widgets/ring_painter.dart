import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

class RingPainter extends CustomPainter {
  RingPainter(this.sweep, {this.color = Colors.teal, this.trackColor = const Color(0xFFE0E0E0)});

  final double sweep;
  final Color color;
  final Color trackColor;

  static const strokeWidth = 12.0;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(strokeWidth / 2);
    final track = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    final arc = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawOval(rect, track);
    canvas.drawArc(rect, -math.pi / 2, sweep * 2 * math.pi, false, arc);
  }

  @override
  bool shouldRepaint(RingPainter oldDelegate) =>
      oldDelegate.sweep != sweep || oldDelegate.color != color || oldDelegate.trackColor != trackColor;
}
