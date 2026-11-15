import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'models.dart';

/// Pintura das trilhas tracejadas de transição da posição de saque para recepção.
class TrailsPainter extends CustomPainter {
  const TrailsPainter({required this.trails, required this.visible});

  final List<Trail> trails;
  final bool visible;

  @override
  void paint(Canvas canvas, Size size) {
    if (!visible || trails.isEmpty) return;

    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.55)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    for (final trail in trails) {
      final p1 = Offset(trail.start.x, trail.start.y);
      final p2 = Offset(trail.end.x, trail.end.y);
      _drawDashedLine(canvas, p1, p2, paint);
    }
  }

  void _drawDashedLine(Canvas canvas, Offset p1, Offset p2, Paint paint) {
    final distance = (p2 - p1).distance;
    if (distance < 2) return;
    const dashWidth = 6.0;
    const dashSpace = 4.0;
    var current = 0.0;
    while (current < distance) {
      final startT = current / distance;
      final endT = math.min((current + dashWidth) / distance, 1.0);
      final start = Offset.lerp(p1, p2, startT)!;
      final end = Offset.lerp(p1, p2, endT)!;
      canvas.drawLine(start, end, paint);
      current += dashWidth + dashSpace;
    }
  }

  @override
  bool shouldRepaint(covariant TrailsPainter oldDelegate) =>
      oldDelegate.visible != visible || oldDelegate.trails != trails;
}
