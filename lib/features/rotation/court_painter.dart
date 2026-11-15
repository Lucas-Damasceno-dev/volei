import 'package:flutter/material.dart';

import '../../app/theme.dart';

/// Pintura da quadra de vôlei com zona livre, linhas, rede e numeração de zonas.
class CourtPainter extends CustomPainter {
  const CourtPainter({required this.colors});

  final VoleiColors colors;

  @override
  void paint(Canvas canvas, Size size) {
    // 1. Zona livre (fundo com cantos arredondados)
    final freeZonePaint = Paint()..color = colors.freeZone;
    final rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      const Radius.circular(22),
    );
    canvas.drawRRect(rrect, freeZonePaint);

    // 2. Interior da meia-quadra (14, 14, 330, 330)
    const courtRect = Rect.fromLTWH(14, 14, 330, 330);
    final courtPaint = Paint()..color = colors.court;
    canvas.drawRect(courtRect, courtPaint);

    // 3. Linhas da quadra: lateral esquerda, lateral direita e fundo (brancas, 3 px)
    final linePaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;

    canvas.drawLine(const Offset(14, 14), const Offset(14, 344), linePaint);
    canvas.drawLine(const Offset(344, 14), const Offset(344, 344), linePaint);
    canvas.drawLine(const Offset(14, 344), const Offset(344, 344), linePaint);

    // 4. Linha de 3 m (ataque): y = 124, de x = 14 até 344
    canvas.drawLine(const Offset(14, 124), const Offset(344, 124), linePaint);

    // 5. Rede no topo: y = 8 a 16 px, largura total
    final netBorderPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    canvas.drawLine(const Offset(0, 8), Offset(size.width, 8), netBorderPaint);
    canvas.drawLine(
      const Offset(0, 16),
      Offset(size.width, 16),
      netBorderPaint,
    );

    final netMeshPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.8)
      ..strokeWidth = 2;
    for (double x = 0; x < size.width; x += 6) {
      canvas.drawLine(Offset(x, 9), Offset(x, 15), netMeshPaint);
    }

    // 6. Números das zonas na fonte Barlow Condensed (FIVB: 4, 3, 2 na rede; 5, 6, 1 no fundo)
    const zonePositions = {
      4: Offset(69, 69),
      3: Offset(179, 69),
      2: Offset(289, 69),
      5: Offset(69, 234),
      6: Offset(179, 234),
      1: Offset(289, 234),
    };

    final textStyle = TextStyle(
      fontFamily: displayFont,
      fontSize: 40,
      fontWeight: FontWeight.w800,
      color: Colors.white.withValues(alpha: 0.15),
    );

    for (final entry in zonePositions.entries) {
      final tp = TextPainter(
        text: TextSpan(text: '${entry.key}', style: textStyle),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(
        canvas,
        Offset(entry.value.dx - tp.width / 2, entry.value.dy - tp.height / 2),
      );
    }
  }

  @override
  bool shouldRepaint(covariant CourtPainter oldDelegate) =>
      oldDelegate.colors != colors;
}
