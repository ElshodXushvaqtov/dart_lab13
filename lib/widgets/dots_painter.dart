import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

class DotsPainter extends CustomPainter {
  DotsPainter(this.progress, this.color) : super(repaint: progress);

  final Animation<double> progress;
  final Color color;

  static const minRadius = 3.0;
  static const maxRadius = 11.0;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final spacing = size.width / 3;
    for (var i = 0; i < 3; i++) {
      final s = math.sin((progress.value + i / 3) * 2 * math.pi);
      final radius = minRadius + (s + 1) / 2 * (maxRadius - minRadius);
      canvas.drawCircle(Offset(spacing * (i + 0.5), size.height / 2), radius, paint);
    }
  }

  @override
  bool shouldRepaint(DotsPainter oldDelegate) => oldDelegate.color != color;
}
