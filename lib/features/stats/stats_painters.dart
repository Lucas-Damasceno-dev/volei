import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../app/theme.dart';
import '../../core/rating/rating.dart';

/// Sequência canônica dos fundamentos no radar (sentido horário a partir do topo).
const radarSkillOrder = <Skill>[
  Skill.serve,
  Skill.reception,
  Skill.set,
  Skill.attack,
  Skill.block,
  Skill.dig,
];

/// Desenha o gráfico de radar comparativo (scout × manual) dos 6 fundamentos.
class RadarChartPainter extends CustomPainter {
  const RadarChartPainter({
    required this.colors,
    required this.manualRatings,
    required this.scoutRatings,
  });

  final VoleiColors colors;
  final Map<Skill, double> manualRatings;
  final Map<Skill, double> scoutRatings;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = math.min(size.width / 180.0, size.height / 174.0);
    final cx = size.width / 2.0;
    final cy = 90.0 * scale;
    final rMax = 66.0 * scale;

    // Grades concêntricas de referência (5.0, 3.33, 1.67)
    final gridPaint = Paint()
      ..color = colors.line
      ..strokeWidth = colors.borderWidth
      ..style = PaintingStyle.stroke;

    final grid1 = _buildPolygon(
      const [5.0, 5.0, 5.0, 5.0, 5.0, 5.0],
      cx,
      cy,
      rMax,
    );
    final grid2 = _buildPolygon(
      const [3.33, 3.33, 3.33, 3.33, 3.33, 3.33],
      cx,
      cy,
      rMax,
    );
    final grid3 = _buildPolygon(
      const [1.67, 1.67, 1.67, 1.67, 1.67, 1.67],
      cx,
      cy,
      rMax,
    );

    canvas.drawPath(grid1, gridPaint);
    canvas.drawPath(grid2, gridPaint);
    canvas.drawPath(grid3, gridPaint);

    // Polígono de notas manuais (linha tracejada cinza + preenchimento sutil)
    final manualVals = [
      for (final s in radarSkillOrder) manualRatings[s] ?? 3.5,
    ];
    final manualPath = _buildPolygon(manualVals, cx, cy, rMax);

    final manualFillPaint = Paint()
      ..color = colors.muted.withValues(alpha: 0.12)
      ..style = PaintingStyle.fill;
    canvas.drawPath(manualPath, manualFillPaint);

    final manualStrokePaint = Paint()
      ..color = colors.muted
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;
    _drawDashedPath(
      canvas,
      manualPath,
      manualStrokePaint,
      dashLength: 4,
      dashSpace: 3,
    );

    // Polígono de notas do scout (linha sólida laranja/timeA + preenchimento vibrante)
    final scoutVals = [for (final s in radarSkillOrder) scoutRatings[s] ?? 3.5];
    final scoutPath = _buildPolygon(scoutVals, cx, cy, rMax);

    final scoutFillPaint = Paint()
      ..color = colors.teamA.withValues(alpha: 0.28)
      ..style = PaintingStyle.fill;
    canvas.drawPath(scoutPath, scoutFillPaint);

    final scoutStrokePaint = Paint()
      ..color = colors.teamA
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;
    canvas.drawPath(scoutPath, scoutStrokePaint);
  }

  Path _buildPolygon(List<double> values, double cx, double cy, double rMax) {
    final path = Path();
    for (int i = 0; i < 6; i++) {
      final ang = (-90.0 + i * 60.0) * math.pi / 180.0;
      final r = rMax * (values[i] / 5.0).clamp(0.0, 1.0);
      final x = cx + r * math.cos(ang);
      final y = cy + r * math.sin(ang);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
    return path;
  }

  static void _drawDashedPath(
    Canvas canvas,
    Path path,
    Paint paint, {
    required double dashLength,
    required double dashSpace,
  }) {
    for (final metric in path.computeMetrics()) {
      double distance = 0.0;
      while (distance < metric.length) {
        final end = math.min(distance + dashLength, metric.length);
        final extract = metric.extractPath(distance, end);
        canvas.drawPath(extract, paint);
        distance += dashLength + dashSpace;
      }
    }
  }

  @override
  bool shouldRepaint(covariant RadarChartPainter oldDelegate) =>
      oldDelegate.colors != colors ||
      oldDelegate.manualRatings != manualRatings ||
      oldDelegate.scoutRatings != scoutRatings;
}

/// Desenha o gráfico de linha e área de evolução da eficiência de ataque.
class AttackEfficiencyPainter extends CustomPainter {
  const AttackEfficiencyPainter({required this.colors, required this.points});

  final VoleiColors colors;
  final List<Offset> points;

  static const double baseWidth = 334.0;
  static const double baseHeight = 70.0;

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty) return;

    final sx = size.width / baseWidth;
    final sy = size.height / baseHeight;

    // Linha central tracejada de referência (y = 35)
    final refY = 35.0 * sy;
    final refPath = Path()
      ..moveTo(0, refY)
      ..lineTo(size.width, refY);

    final refPaint = Paint()
      ..color = colors.line
      ..strokeWidth = colors.borderWidth
      ..style = PaintingStyle.stroke;

    _drawDashedHorizontal(
      canvas,
      refPath,
      refPaint,
      dashLength: 3,
      dashSpace: 4,
    );

    // Caminho da área sob a curva (preenchimento laranja translúcido)
    final areaPath = Path();
    areaPath.moveTo(points.first.dx * sx, size.height);
    for (int i = 0; i < points.length; i++) {
      areaPath.lineTo(points[i].dx * sx, points[i].dy * sy);
    }
    areaPath.lineTo(points.last.dx * sx, size.height);
    areaPath.close();

    final areaPaint = Paint()
      ..color = colors.teamA.withValues(alpha: 0.14)
      ..style = PaintingStyle.fill;
    canvas.drawPath(areaPath, areaPaint);

    // Caminho da linha de evolução
    final linePath = Path();
    linePath.moveTo(points.first.dx * sx, points.first.dy * sy);
    for (int i = 1; i < points.length; i++) {
      linePath.lineTo(points[i].dx * sx, points[i].dy * sy);
    }

    final linePaint = Paint()
      ..color = colors.teamA
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
    canvas.drawPath(linePath, linePaint);

    // Ponto final de destaque no último jogo
    final lastPoint = Offset(points.last.dx * sx, points.last.dy * sy);

    final dotFillPaint = Paint()
      ..color = colors.teamA
      ..style = PaintingStyle.fill;
    canvas.drawCircle(lastPoint, 5.0, dotFillPaint);

    final dotStrokePaint = Paint()
      ..color = colors.bg
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;
    canvas.drawCircle(lastPoint, 5.0, dotStrokePaint);
  }

  static void _drawDashedHorizontal(
    Canvas canvas,
    Path path,
    Paint paint, {
    required double dashLength,
    required double dashSpace,
  }) {
    for (final metric in path.computeMetrics()) {
      double distance = 0.0;
      while (distance < metric.length) {
        final end = math.min(distance + dashLength, metric.length);
        final extract = metric.extractPath(distance, end);
        canvas.drawPath(extract, paint);
        distance += dashLength + dashSpace;
      }
    }
  }

  @override
  bool shouldRepaint(covariant AttackEfficiencyPainter oldDelegate) =>
      oldDelegate.colors != colors || oldDelegate.points != points;
}

/// Desenha a faixa listrada da rede da quadra (repeating linear gradient).
class NetStripPainter extends CustomPainter {
  const NetStripPainter({required this.colors});

  final VoleiColors colors;

  @override
  void paint(Canvas canvas, Size size) {
    final rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      const Radius.circular(2),
    );
    canvas.clipRRect(rrect);

    // Fundo escuro da faixa
    final bgPaint = Paint()..color = colors.bg;
    canvas.drawPaint(bgPaint);

    // Listras de 2px a cada 5px
    final stripePaint = Paint()..color = colors.text;
    for (double x = 0; x < size.width; x += 5.0) {
      canvas.drawRect(Rect.fromLTWH(x, 0, 2.0, size.height), stripePaint);
    }
  }

  @override
  bool shouldRepaint(covariant NetStripPainter oldDelegate) =>
      oldDelegate.colors != colors;
}

/// Desenha linha tracejada simples para legendas.
class DashedLinePainter extends CustomPainter {
  const DashedLinePainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = size.height
      ..style = PaintingStyle.stroke;

    final y = size.height / 2.0;
    double x = 0;
    const dash = 3.0;
    const space = 2.0;
    while (x < size.width) {
      final end = math.min(x + dash, size.width);
      canvas.drawLine(Offset(x, y), Offset(end, y), paint);
      x += dash + space;
    }
  }

  @override
  bool shouldRepaint(covariant DashedLinePainter oldDelegate) =>
      oldDelegate.color != color;
}
