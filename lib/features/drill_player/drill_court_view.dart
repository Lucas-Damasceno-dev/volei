import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../app/theme.dart';
import '../../l10n/l10n.dart';
import '../drill_editor/drill_model.dart';
import 'drill_player_state.dart';

/// Dimensões padrão da quadra tática no design v2.
const double courtCanvasWidth = 358.0;
const double courtCanvasHeight = 430.0;

/// Visualizador interativo e animado da quadra de vôlei com trajetórias e atletas.
class DrillCourtView extends StatelessWidget {
  const DrillCourtView({super.key, required this.state});

  final DrillPlayerState state;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;

    return Semantics(
      label: l10n.drillPlayerCourtAnimationSemantics,
      container: true,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: Container(
          width: courtCanvasWidth,
          height: courtCanvasHeight,
          decoration: BoxDecoration(
            color: colors.freeZone,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: colors.line, width: colors.borderWidth),
          ),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              // 1. Linhas e marcações da quadra esportiva
              Positioned.fill(
                child: CustomPaint(
                  painter: _CourtBackgroundPainter(colors: colors),
                ),
              ),

              // 2. Trajetórias ativas do passo corrente
              Positioned.fill(
                child: CustomPaint(
                  painter: _ActivePathsPainter(colors: colors, state: state),
                ),
              ),

              // 3. Itens e atletas animados com transição posicional suave
              for (final item in state.drill.items)
                _buildDrillItem(item, colors),

              // 4. Legenda do passo atual (card flutuante inferior)
              Positioned(
                left: 12,
                right: 12,
                bottom: 10,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: colors.bg.withValues(alpha: 0.85),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: colors.line.withValues(alpha: 0.5),
                      width: colors.borderWidth,
                    ),
                  ),
                  child: Row(
                    children: [
                      Text(
                        '${state.stepDisplayNumber}/${state.totalMovementSteps}',
                        style: TextStyle(
                          fontFamily: displayFont,
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          color: colors.teamA,
                          height: 1.0,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text.rich(
                          TextSpan(
                            children: [
                              TextSpan(
                                text: state.currentStepName,
                                style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 12,
                                  color: colors.text,
                                ),
                              ),
                              if (state.currentStepNote.isNotEmpty)
                                TextSpan(
                                  text: ' — ${state.currentStepNote}',
                                  style: TextStyle(
                                    fontWeight: FontWeight.normal,
                                    fontSize: 12,
                                    color: colors.text.withValues(alpha: 0.9),
                                  ),
                                ),
                            ],
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDrillItem(DrillItem item, VoleiColors colors) {
    final p = state.posAt(item.id, state.currentStep);
    final size = _itemSize(item.type);

    return AnimatedPositioned(
      key: ValueKey('player_item_${item.id}'),
      duration: const Duration(milliseconds: 900),
      curve: Curves.easeInOutCubic,
      left: p.x - size.width / 2.0,
      top: p.y - size.height / 2.0,
      child: SizedBox(
        width: size.width,
        height: size.height,
        child: _renderItemWidget(item, colors, size),
      ),
    );
  }

  Size _itemSize(String type) {
    switch (type) {
      case 'cone':
        return const Size(18, 16);
      case 'hurdle':
        return const Size(30, 13);
      case 'ladder':
        return const Size(60, 16);
      case 'hoop':
        return const Size(30, 30);
      case 'ball':
        return const Size(16, 16);
      case 'cart':
        return const Size(28, 20);
      case 'pa':
      case 'pb':
      case 'coach':
      default:
        return const Size(30, 30);
    }
  }

  Widget _renderItemWidget(DrillItem item, VoleiColors colors, Size size) {
    switch (item.type) {
      case 'cone':
        return CustomPaint(
          size: size,
          painter: _ConePainter(color: colors.teamA),
        );

      case 'hurdle':
        return Container(
          decoration: BoxDecoration(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(3)),
            border: Border(
              top: BorderSide(color: colors.warning, width: 3),
              left: BorderSide(color: colors.warning, width: 3),
              right: BorderSide(color: colors.warning, width: 3),
            ),
          ),
        );

      case 'ladder':
        return CustomPaint(
          size: size,
          painter: _LadderPainter(color: colors.warning),
        );

      case 'hoop':
        return Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: colors.success.withValues(alpha: 0.18),
            border: Border.all(color: colors.success, width: 3),
          ),
        );

      case 'ball':
        return Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const SweepGradient(
              stops: [0.0, 0.33, 0.33, 0.66, 0.66, 1.0],
              colors: [
                Color(0xFFFFD43B),
                Color(0xFFFFD43B),
                Color(0xFFF3F2EF),
                Color(0xFFF3F2EF),
                Color(0xFF2F6BFF),
                Color(0xFF2F6BFF),
              ],
            ),
            border: Border.all(
              color: Colors.black.withValues(alpha: 0.55),
              width: 1.5,
            ),
            boxShadow: const [
              BoxShadow(
                color: Colors.black45,
                blurRadius: 4,
                offset: Offset(0, 2),
              ),
            ],
          ),
        );

      case 'cart':
        return Container(
          decoration: BoxDecoration(
            color: colors.surface2,
            borderRadius: BorderRadius.circular(5),
            border: Border.all(color: colors.muted, width: 2),
          ),
          alignment: Alignment.center,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Container(
                width: 5,
                height: 5,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: colors.warning,
                ),
              ),
              Container(
                width: 5,
                height: 5,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: colors.text,
                ),
              ),
            ],
          ),
        );

      case 'pa':
        return Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: colors.teamA,
            border: Border.all(color: colors.bg, width: 2),
            boxShadow: const [
              BoxShadow(
                color: Colors.black38,
                blurRadius: 4,
                offset: Offset(0, 2),
              ),
            ],
          ),
          alignment: Alignment.center,
          child: Text(
            item.txt ?? 'A',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: colors.onTeam,
              height: 1.0,
            ),
          ),
        );

      case 'pb':
        return Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: colors.teamB,
            border: Border.all(color: colors.bg, width: 2),
            boxShadow: const [
              BoxShadow(
                color: Colors.black38,
                blurRadius: 4,
                offset: Offset(0, 2),
              ),
            ],
          ),
          alignment: Alignment.center,
          child: Text(
            item.txt ?? 'B',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: colors.onTeam,
              height: 1.0,
            ),
          ),
        );

      case 'coach':
        return Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: colors.text,
            border: Border.all(color: colors.bg, width: 2),
            boxShadow: const [
              BoxShadow(
                color: Colors.black38,
                blurRadius: 4,
                offset: Offset(0, 2),
              ),
            ],
          ),
          alignment: Alignment.center,
          child: Text(
            item.txt ?? 'T',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: colors.bg,
              height: 1.0,
            ),
          ),
        );

      default:
        return const SizedBox.shrink();
    }
  }
}

/// Pintor das marcações da quadra oficial e da rede.
class _CourtBackgroundPainter extends CustomPainter {
  const _CourtBackgroundPainter({required this.colors});

  final VoleiColors colors;

  @override
  void paint(Canvas canvas, Size size) {
    // 1. Quadra adversária (topo)
    final oppCourtPaint = Paint()..color = const Color(0xFFB4602F);
    canvas.drawRect(const Rect.fromLTWH(29, 0, 300, 58), oppCourtPaint);

    // 2. Nosso lado da quadra (300 × 300 px)
    final courtPaint = Paint()..color = colors.court;
    canvas.drawRect(const Rect.fromLTWH(29, 64, 300, 300), courtPaint);

    // 3. Linhas de limite da quadra (3px brancas)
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

    // 4. Linha de ataque (3 metros da rede = 100 px da rede em y = 164)
    canvas.drawLine(const Offset(29, 164), const Offset(329, 164), linePaint);

    // 5. Rede de vôlei (y: 57..65, x: 8..350, largura 342, altura 8)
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

    // Antenas da rede nas laterais da quadra (x: 26 e x: 328, y: 46..74)
    _drawAntenna(canvas, 26, 46);
    _drawAntenna(canvas, 328, 46);
  }

  void _drawAntenna(Canvas canvas, double x, double top) {
    const width = 3.0;
    const height = 28.0;
    const stripe = 5.6;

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

  @override
  bool shouldRepaint(covariant _CourtBackgroundPainter oldDelegate) =>
      oldDelegate.colors != colors;
}

/// Pintor das trajetórias ativas de movimento no passo corrente.
class _ActivePathsPainter extends CustomPainter {
  const _ActivePathsPainter({required this.colors, required this.state});

  final VoleiColors colors;
  final DrillPlayerState state;

  @override
  void paint(Canvas canvas, Size size) {
    if (state.currentStep <= 0) return;

    for (final move in state.activeMoves) {
      final a = state.posAt(move.itemId, state.currentStep - 1);
      final b = move.to;

      if (move.kind == 'ball') {
        _drawDashedLine(
          canvas: canvas,
          p1: Offset(a.x, a.y),
          p2: Offset(b.x, b.y),
          dashLength: 5.0,
          dashGap: 4.0,
          color: Colors.white.withValues(alpha: 0.85),
          strokeWidth: 2.0,
        );

        // Pontinho final da bola
        final endPaint = Paint()
          ..color = Colors.white.withValues(alpha: 0.9)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0;
        canvas.drawCircle(Offset(b.x, b.y), 4.0, endPaint);
      } else {
        // Corrida reta sólida
        final runPaint = Paint()
          ..color = colors.teamA.withValues(alpha: 0.85)
          ..strokeWidth = 3.0
          ..strokeCap = StrokeCap.round;

        canvas.drawLine(Offset(a.x, a.y), Offset(b.x, b.y), runPaint);

        // Pontinho final da corrida
        final endPaint = Paint()
          ..color = colors.teamA.withValues(alpha: 0.9)
          ..style = PaintingStyle.fill;
        canvas.drawCircle(Offset(b.x, b.y), 4.0, endPaint);
      }
    }
  }

  void _drawDashedLine({
    required Canvas canvas,
    required Offset p1,
    required Offset p2,
    required double dashLength,
    required double dashGap,
    required Color color,
    required double strokeWidth,
  }) {
    final dx = p2.dx - p1.dx;
    final dy = p2.dy - p1.dy;
    final distance = math.sqrt(dx * dx + dy * dy);
    if (distance == 0) return;

    final ux = dx / distance;
    final uy = dy / distance;

    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    double currentDist = 0.0;
    while (currentDist < distance) {
      final start = Offset(p1.dx + ux * currentDist, p1.dy + uy * currentDist);
      final endDist = math.min(currentDist + dashLength, distance);
      final end = Offset(p1.dx + ux * endDist, p1.dy + uy * endDist);
      canvas.drawLine(start, end, paint);
      currentDist += dashLength + dashGap;
    }
  }

  @override
  bool shouldRepaint(covariant _ActivePathsPainter oldDelegate) =>
      oldDelegate.colors != colors ||
      oldDelegate.state.currentStep != state.currentStep ||
      oldDelegate.state.drill != state.drill;
}

class _ConePainter extends CustomPainter {
  const _ConePainter({required this.color});
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    final path = Path()
      ..moveTo(size.width / 2.0, 0)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _ConePainter oldDelegate) =>
      oldDelegate.color != color;
}

class _LadderPainter extends CustomPainter {
  const _LadderPainter({required this.color});
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final borderPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    canvas.drawRect(Offset.zero & size, borderPaint);

    // Degraus internos da escada de agilidade
    final rungPaint = Paint()
      ..color = color
      ..strokeWidth = 2.0;

    for (double x = 10; x < size.width; x += 10) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), rungPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _LadderPainter oldDelegate) =>
      oldDelegate.color != color;
}
