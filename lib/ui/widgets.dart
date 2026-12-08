import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../app/theme.dart';

/// Rótulo de seção: caixa alta, pequeno, espaçado (ex.: "PRÓXIMA PELADA").
class SectionLabel extends StatelessWidget {
  const SectionLabel(this.text, {super.key, this.color});
  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) => Text(
    text.toUpperCase(),
    style: Theme.of(context).textTheme.labelSmall
        ?.copyWith(color: color ?? context.colors.muted),
  );
}

/// Cartão padrão: superfície + borda fina, cantos 18. Tocável se [onTap].
class VCard extends StatelessWidget {
  const VCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(14),
    this.borderColor,
    this.color,
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final Color? borderColor;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(18),
      side: BorderSide(color: borderColor ?? c.line, width: c.borderWidth),
    );
    return Material(
      color: color ?? c.surface,
      shape: shape,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

/// Controle segmentado (pílulas) com alvo de toque de 44 px.
class VSegmented<T> extends StatelessWidget {
  const VSegmented({
    super.key,
    required this.options,
    required this.value,
    required this.onChanged,
  });

  final List<(T, String)> options;
  final T value;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: c.line, width: c.borderWidth),
      ),
      child: Row(
        children: [
          for (final (v, label) in options)
            Expanded(
              child: Semantics(
                selected: v == value,
                button: true,
                child: GestureDetector(
                  onTap: () => onChanged(v),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    height: 44,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: v == value ? c.text : Colors.transparent,
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: Text(
                      label,
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                        color: v == value ? c.bg : c.muted,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Tela provisória: ilustração + aviso. Substituída tela a tela na onda 4.
class UnderConstruction extends StatelessWidget {
  const UnderConstruction({
    super.key,
    required this.title,
    required this.message,
    this.illustration = 'assets/illustrations/empty_court.svg',
    this.kicker,
    this.links = const [],
  });

  /// Atalhos (rótulo, rota) para telas já prontas desta área.
  final List<(String, String)> links;
  final String title;
  final String message;
  final String illustration;
  final String? kicker;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
        children: [
          if (kicker != null) SectionLabel(kicker!),
          Text(title.toUpperCase(), style: t.displaySmall),
          const SizedBox(height: 24),
          AspectRatio(
            aspectRatio: 4 / 3,
            child: SvgPicture.asset(illustration),
          ),
          const SizedBox(height: 16),
          Text(
            message,
            style: t.bodyLarge?.copyWith(color: context.colors.muted),
          ),
          if (links.isNotEmpty) const SizedBox(height: 24),
          for (int i = 0; i < links.length; i++) ...[
            if (i > 0) const SizedBox(height: 10),
            VCard(
              onTap: () => context.go(links[i].$2),
              child: Row(
                children: [
                  Expanded(child: Text(links[i].$1, style: t.titleMedium)),
                  const Icon(Icons.chevron_right),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Textura geométrica sutil de quadra de vôlei para plano de fundo de cards.
class CourtLinesBackdrop extends StatelessWidget {
  const CourtLinesBackdrop({super.key, this.color, this.strokeWidth = 1.0});

  final Color? color;
  final double strokeWidth;

  @override
  Widget build(BuildContext context) {
    final Color resolvedColor;
    if (color != null) {
      resolvedColor = color!;
    } else {
      final c = context.colors;
      resolvedColor = c.isDark
          ? c.teamA.withValues(alpha: 0.08)
          : c.line.withValues(alpha: 0.08);
    }
    return IgnorePointer(
      child: CustomPaint(
        painter: _CourtLinesPainter(
          color: resolvedColor,
          strokeWidth: strokeWidth,
        ),
      ),
    );
  }
}

class _CourtLinesPainter extends CustomPainter {
  const _CourtLinesPainter({required this.color, required this.strokeWidth});

  final Color color;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final margin = size.shortestSide > 32 ? 8.0 : size.shortestSide * 0.2;
    final courtRect = Rect.fromLTWH(
      margin,
      margin,
      size.width - margin * 2,
      size.height - margin * 2,
    );
    if (courtRect.isEmpty) return;

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    // Retângulo externo da quadra com margem.
    canvas.drawRect(courtRect, paint);

    // Linhas de ataque a 1/3 e 2/3 do comprimento da quadra.
    final attackLeftX = courtRect.left + courtRect.width / 3;
    final attackRightX = courtRect.left + courtRect.width * 2 / 3;
    canvas.drawLine(
      Offset(attackLeftX, courtRect.top),
      Offset(attackLeftX, courtRect.bottom),
      paint,
    );
    canvas.drawLine(
      Offset(attackRightX, courtRect.top),
      Offset(attackRightX, courtRect.bottom),
      paint,
    );

    // Linha central tracejada da rede.
    final centerX = courtRect.center.dx;
    const dash = 4.0;
    const gap = 4.0;
    for (var y = courtRect.top; y < courtRect.bottom; y += dash + gap) {
      final endY = (y + dash).clamp(courtRect.top, courtRect.bottom);
      canvas.drawLine(Offset(centerX, y), Offset(centerX, endY), paint);
    }

    // Círculo central sutil limitado à zona entre as linhas de ataque.
    final radius = math.min(courtRect.width * 0.12, courtRect.height * 0.22);
    if (radius > 0) {
      canvas.drawCircle(courtRect.center, radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _CourtLinesPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.strokeWidth != strokeWidth;
}

/// Cartão de confronto dividido (Time A vs Time B) sobre linhas sutis de quadra.
class SplitMatchupCard extends StatelessWidget {
  const SplitMatchupCard({
    super.key,
    required this.left,
    required this.right,
    this.header,
    this.footer,
    this.dividerLabel = 'VS',
    this.showCourtLines = true,
    this.padding = const EdgeInsets.all(14),
    this.leftAccent,
    this.rightAccent,
  });

  final Widget left;
  final Widget right;
  final Widget? header;
  final Widget? footer;
  final String dividerLabel;
  final bool showCourtLines;
  final EdgeInsetsGeometry padding;
  final Color? leftAccent;
  final Color? rightAccent;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final lAccent = leftAccent ?? c.teamA;
    final rAccent = rightAccent ?? c.teamB;

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: c.line, width: c.borderWidth),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: padding,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (header != null) ...[header!, const SizedBox(height: 12)],
                Stack(
                  children: [
                    if (showCourtLines)
                      const Positioned.fill(child: CourtLinesBackdrop()),
                    IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(child: _sidePanel(c, lAccent, left)),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            child: Center(
                              child: Text(
                                dividerLabel.toUpperCase(),
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 1.2,
                                  color: c.muted,
                                ),
                              ),
                            ),
                          ),
                          Expanded(child: _sidePanel(c, rAccent, right)),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (footer != null) ...[
            Container(height: 1, color: c.line),
            Padding(padding: padding, child: footer!),
          ],
        ],
      ),
    );
  }

  Widget _sidePanel(VoleiColors c, Color accent, Widget child) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: accent.withValues(alpha: c.isDark ? 0.12 : 0.08),
      borderRadius: BorderRadius.circular(14),
      border: Border.all(
        color: accent.withValues(alpha: c.isDark ? 0.25 : 0.35),
        width: c.borderWidth,
      ),
    ),
    child: child,
  );
}
