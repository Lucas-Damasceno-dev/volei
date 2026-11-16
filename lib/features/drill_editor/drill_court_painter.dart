import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../app/theme.dart';
import 'drill_editor_state.dart';
import 'drill_model.dart';

/// Pintor customizado que renderiza a quadra de vôlei, linhas, malha e trajetórias táticas.
class DrillCourtPainter extends CustomPainter {
  const DrillCourtPainter({
    required this.colors,
    required this.state,
    this.opponentSideText = 'LADO ADVERSÁRIO',
    this.freeZoneStationsText = 'ZONA LIVRE · ESTAÇÕES',
  });

  final VoleiColors colors;
  final DrillEditorState state;
  final String opponentSideText;
  final String freeZoneStationsText;

  @override
  void paint(Canvas canvas, Size size) {
    // Recorte com cantos arredondados de 22 px conforme o protótipo
    final rect = Offset.zero & size;
    final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(22));
    canvas.clipRRect(rrect);

    // 1. Fundo da zona livre
    final freeZonePaint = Paint()..color = colors.freeZone;
    canvas.drawRect(rect, freeZonePaint);

    // 2. Lado adversário (y: 0..58, x: 29..329)
    final oppCourtPaint = Paint()..color = const Color(0xFFB4602F);
    canvas.drawRect(const Rect.fromLTWH(29, 0, 300, 58), oppCourtPaint);

    // Texto LADO ADVERSÁRIO
    _drawText(
      canvas: canvas,
      text: opponentSideText,
      offset: const Offset(179, 10),
      fontSize: 9,
      fontWeight: FontWeight.w800,
      letterSpacing: 1.6,
      color: Colors.white.withValues(alpha: 0.7),
      alignCenter: true,
    );

    // 3. Nosso lado da quadra (y: 64..364, x: 29..329, 300 × 300 px)
    final courtPaint = Paint()..color = colors.court;
    const courtRect = Rect.fromLTWH(29, 64, 300, 300);
    canvas.drawRect(courtRect, courtPaint);

    // Linhas brancas de demarcação (esquerda, direita e fundo)
    final linePaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 3.0
      ..style = PaintingStyle.stroke;

    final boundaryPath = Path()
      ..moveTo(29, 64)
      ..lineTo(29, 364)
      ..lineTo(329, 364)
      ..lineTo(329, 64);
    canvas.drawPath(boundaryPath, linePaint);

    // Linha de ataque (3 metros da rede = 100 px da rede em y = 164)
    canvas.drawLine(const Offset(29, 164), const Offset(329, 164), linePaint);

    // 4. Rede de vôlei (y: 57..65, x: 8..350, largura: 342, altura: 8)
    final netBorderPaint = Paint()
      ..color = colors.text
      ..strokeWidth = 2.0;

    canvas.drawLine(const Offset(8, 57), const Offset(350, 57), netBorderPaint);
    canvas.drawLine(const Offset(8, 65), const Offset(350, 65), netBorderPaint);

    // Malha listrada da rede
    final netMeshPaint = Paint()
      ..color = colors.bg
      ..strokeWidth = 2.0;
    for (double nx = 10; nx < 350; nx += 4) {
      canvas.drawLine(Offset(nx, 58), Offset(nx, 64), netMeshPaint);
    }

    // Antenas nas extremidades da rede (x: 26 e x: 328, y: 46..74)
    _drawAntenna(canvas, 26, 46);
    _drawAntenna(canvas, 328, 46);

    // 5. Números das posições de rotação na quadra (4, 3, 2, 5, 6, 1)
    const posColor = Color(0x29FFFFFF); // branco com opacidade ~0.16
    // Zona de ataque: 4, 3, 2
    _drawText(
      canvas: canvas,
      text: '4',
      offset: const Offset(79, 114),
      fontFamily: displayFont,
      fontSize: 34,
      fontWeight: FontWeight.w800,
      color: posColor,
      alignCenter: true,
    );
    _drawText(
      canvas: canvas,
      text: '3',
      offset: const Offset(179, 114),
      fontFamily: displayFont,
      fontSize: 34,
      fontWeight: FontWeight.w800,
      color: posColor,
      alignCenter: true,
    );
    _drawText(
      canvas: canvas,
      text: '2',
      offset: const Offset(279, 114),
      fontFamily: displayFont,
      fontSize: 34,
      fontWeight: FontWeight.w800,
      color: posColor,
      alignCenter: true,
    );

    // Zona de defesa: 5, 6, 1
    _drawText(
      canvas: canvas,
      text: '5',
      offset: const Offset(79, 264),
      fontFamily: displayFont,
      fontSize: 34,
      fontWeight: FontWeight.w800,
      color: posColor,
      alignCenter: true,
    );
    _drawText(
      canvas: canvas,
      text: '6',
      offset: const Offset(179, 264),
      fontFamily: displayFont,
      fontSize: 34,
      fontWeight: FontWeight.w800,
      color: posColor,
      alignCenter: true,
    );
    _drawText(
      canvas: canvas,
      text: '1',
      offset: const Offset(279, 264),
      fontFamily: displayFont,
      fontSize: 34,
      fontWeight: FontWeight.w800,
      color: posColor,
      alignCenter: true,
    );

    // 6. Rótulo da zona livre inferior
    _drawText(
      canvas: canvas,
      text: freeZoneStationsText,
      offset: const Offset(179, 415),
      fontSize: 9,
      fontWeight: FontWeight.w800,
      letterSpacing: 1.6,
      color: Colors.white.withValues(alpha: 0.6),
      alignCenter: true,
    );

    // 7. Grade de ímã (snap: grade de 0,5 m = 50/3 px)
    if (state.snap) {
      final snapGridPaint = Paint()
        ..color = Colors.white.withValues(alpha: 0.10)
        ..strokeWidth = 1.0;
      const g = 50.0 / 3.0;

      for (double gx = 29; gx <= 329.1; gx += g) {
        canvas.drawLine(Offset(gx, 64), Offset(gx, 364), snapGridPaint);
      }
      for (double gy = 64; gy <= 364.1; gy += g) {
        canvas.drawLine(Offset(29, gy), Offset(329, gy), snapGridPaint);
      }
    }

    // 8. Trajetórias (linhas retas de corrida, arcos de bola, badges de passo)
    _drawPaths(canvas);
  }

  void _drawAntenna(Canvas canvas, double x, double top) {
    const height = 28.0;
    const width = 4.0;
    const stripe = 5.0;

    var curY = top;
    var isRed = true;
    while (curY < top + height) {
      final segHeight = math.min(stripe, top + height - curY);
      final p = Paint()
        ..color = isRed ? colors.danger : Colors.white
        ..style = PaintingStyle.fill;
      canvas.drawRect(Rect.fromLTWH(x, curY, width, segHeight), p);
      curY += segHeight;
      isRed = !isRed;
    }
  }

  void _drawPaths(Canvas canvas) {
    final d = state.drill;
    final cur = state.currentStep;

    // Badges a serem desenhados por cima das trajetórias
    final badgesToDraw = <(int step, Offset mid)>[];

    for (var s = 1; s < d.steps.length; s++) {
      final step = d.steps[s];
      for (final q in step.moves) {
        final it = _findItem(q.itemId);
        if (it == null) continue;

        final a = state.posAt(q.itemId, s - 1);
        final b = q.to;
        final op = s == cur ? 1.0 : (s < cur ? 0.4 : 0.18);

        if (q.kind == 'ball') {
          // Bola em arco: curva de Bézier quadrática com raio variável simulando ápice 3D
          final cx = (a.x + b.x) / 2.0 - (b.y - a.y) * 0.22;
          final cy = (a.y + b.y) / 2.0 + (b.x - a.x) * 0.22;

          for (var i = 1; i < 12; i++) {
            final t = i / 12.0;
            final u = 1.0 - t;
            final px = u * u * a.x + 2 * u * t * cx + t * t * b.x;
            final py = u * u * a.y + 2 * u * t * cy + t * t * b.y;
            final r = 1.5 + 2.5 * math.sin(math.pi * t);

            final arcPaint = Paint()
              ..color = Colors.white.withValues(alpha: op)
              ..style = PaintingStyle.fill;
            canvas.drawCircle(Offset(px, py), r, arcPaint);
          }

          // Ponto final: anel vazado branco
          final endPaint = Paint()
            ..color = Colors.white.withValues(alpha: op)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.0;
          canvas.drawCircle(Offset(b.x, b.y), 4.0, endPaint);
        } else {
          // Corrida reta sólida
          Color runColor = colors.teamA;
          if (it.type == 'pb') {
            runColor = colors.teamB;
          } else if (it.type == 'coach') {
            runColor = colors.text;
          }

          final runPaint = Paint()
            ..color = runColor.withValues(alpha: op)
            ..strokeWidth = 3.0
            ..strokeCap = StrokeCap.round;

          canvas.drawLine(Offset(a.x, a.y), Offset(b.x, b.y), runPaint);

          // Ponto final: círculo preenchido
          final endPaint = Paint()
            ..color = runColor.withValues(alpha: op)
            ..style = PaintingStyle.fill;
          canvas.drawCircle(Offset(b.x, b.y), 4.0, endPaint);
        }

        if (s == cur) {
          final mid = Offset((a.x + b.x) / 2.0, (a.y + b.y) / 2.0);
          badgesToDraw.add((s, mid));
        }
      }
    }

    // Desenha badges de passos ativos no ponto médio
    for (final (stepNumber, mid) in badgesToDraw) {
      final badgeBgPaint = Paint()..color = colors.bg;
      canvas.drawCircle(mid, 9.0, badgeBgPaint);

      if (colors.borderWidth > 1) {
        final badgeBorderPaint = Paint()
          ..color = colors.line
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.0;
        canvas.drawCircle(mid, 9.0, badgeBorderPaint);
      }

      _drawText(
        canvas: canvas,
        text: '$stepNumber',
        offset: mid,
        fontSize: 10,
        fontWeight: FontWeight.w800,
        color: colors.text,
        alignCenter: true,
      );
    }
  }

  DrillItem? _findItem(String id) {
    for (final it in state.drill.items) {
      if (it.id == id) return it;
    }
    return null;
  }

  void _drawText({
    required Canvas canvas,
    required String text,
    required Offset offset,
    String? fontFamily,
    required double fontSize,
    required FontWeight fontWeight,
    double letterSpacing = 0.0,
    required Color color,
    bool alignCenter = false,
  }) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontFamily: fontFamily,
          fontSize: fontSize,
          fontWeight: fontWeight,
          letterSpacing: letterSpacing,
          color: color,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    final drawOffset = alignCenter
        ? Offset(offset.dx - tp.width / 2.0, offset.dy - tp.height / 2.0)
        : offset;

    tp.paint(canvas, drawOffset);
  }

  @override
  bool shouldRepaint(covariant DrillCourtPainter oldDelegate) {
    return oldDelegate.colors != colors ||
        oldDelegate.state != state ||
        oldDelegate.state.currentStep != state.currentStep ||
        oldDelegate.state.snap != state.snap ||
        oldDelegate.state.drill != state.drill;
  }
}
