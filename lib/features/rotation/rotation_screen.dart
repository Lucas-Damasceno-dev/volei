import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import '../../core/rotation/rotation.dart';
import '../../l10n/l10n.dart';
import '../../ui/widgets.dart';
import 'court_painter.dart';
import 'models.dart';
import 'rotation_provider.dart';
import 'trails_painter.dart';

/// Tela pública de visualização e controle de Rotação (6x6 + Líbero).
class RotationScreen extends ConsumerWidget {
  const RotationScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(rotationProvider);
    final notifier = ref.read(rotationProvider.notifier);
    final c = context.colors;

    return SafeArea(
      child: ScrollConfiguration(
        behavior: const VoleiScrollBehavior(),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _Header(state: state),
              const SizedBox(height: 10),
              _Controls(
                system: state.system,
                phase: state.phase,
                onSystemChanged: notifier.setSystem,
                onPhaseChanged: notifier.setPhase,
              ),
              const SizedBox(height: 10),
              Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: SizedBox(
                    width: 358,
                    height: 358,
                    child: _Court(state: state),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              _RotationSelector(
                rotation: state.rotation,
                sideOutPercentages: state.sideOutPercentages,
                onSelect: notifier.setRotation,
              ),
              const SizedBox(height: 10),
              _InsightCard(state: state, colors: c),
            ],
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.state});

  final RotationState state;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;

    return Row(
      children: [
        SizedBox(
          width: 44,
          height: 44,
          child: IconButton(
            padding: EdgeInsets.zero,
            icon: const Icon(Icons.arrow_back, size: 24),
            tooltip: l10n.rotationVoltar,
            onPressed: () => Navigator.of(context).maybePop(),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              SectionLabel(l10n.rotationHeaderKicker),
              const SizedBox(height: 1),
              Text(
                l10n.rotationTitle(state.rotation),
                style: TextStyle(
                  fontFamily: displayFont,
                  fontWeight: FontWeight.w800,
                  fontSize: 28,
                  height: 1.05,
                  color: c.text,
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
          decoration: BoxDecoration(
            color: state.isLegal
                ? c.success.withValues(alpha: 0.14)
                : c.danger.withValues(alpha: 0.16),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            state.isLegal
                ? l10n.rotationSemSobreposicao
                : l10n.rotationSobreposicao,
            style: TextStyle(
              fontFamily: bodyFont,
              fontWeight: FontWeight.w800,
              fontSize: 11,
              color: state.isLegal ? c.success : c.danger,
            ),
          ),
        ),
      ],
    );
  }
}

class _Controls extends StatelessWidget {
  const _Controls({
    required this.system,
    required this.phase,
    required this.onSystemChanged,
    required this.onPhaseChanged,
  });

  final RotationSystem system;
  final Phase phase;
  final ValueChanged<RotationSystem> onSystemChanged;
  final ValueChanged<Phase> onPhaseChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Row(
      children: [
        SizedBox(
          width: 154,
          child: Semantics(
            label: l10n.rotationSistema,
            child: VSegmented<RotationSystem>(
              options: const [
                (RotationSystem.v5_1, '5-1'),
                (RotationSystem.v6_2, '6-2'),
                (RotationSystem.v4_2, '4-2'),
              ],
              value: system,
              onChanged: onSystemChanged,
            ),
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Semantics(
            label: l10n.rotationFase,
            child: VSegmented<Phase>(
              options: [
                (Phase.serve, l10n.rotationFaseSaque),
                (Phase.receive, l10n.rotationFaseRecepcao),
              ],
              value: phase,
              onChanged: onPhaseChanged,
            ),
          ),
        ),
      ],
    );
  }
}

class _Court extends StatelessWidget {
  const _Court({required this.state});

  final RotationState state;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;

    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: l10n.rotationQuadra,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: Stack(
          children: [
            CustomPaint(
              size: const Size(358, 358),
              painter: CourtPainter(colors: c),
            ),
            AnimatedOpacity(
              duration: const Duration(milliseconds: 400),
              opacity: state.phase == Phase.receive ? 1.0 : 0.0,
              child: CustomPaint(
                size: const Size(358, 358),
                painter: TrailsPainter(trails: state.trails, visible: true),
              ),
            ),
            for (final p in state.players)
              AnimatedPositioned(
                key: ValueKey('player_${p.id}'),
                duration: const Duration(milliseconds: 600),
                curve: const Cubic(0.4, 0.0, 0.2, 1.0),
                left: p.position.x - 40,
                top: p.position.y - 21,
                width: 80,
                child: _PlayerMarker(player: p),
              ),
          ],
        ),
      ),
    );
  }
}

class _PlayerMarker extends StatelessWidget {
  const _PlayerMarker({required this.player});

  final PlayerOnCourt player;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;
    final roleColor = _getRoleColor(c, player.role);
    final onDotColor = roleColor.computeLuminance() > 0.35
        ? const Color(0xFF0B0D10)
        : Colors.white;

    return Semantics(
      label: l10n.rotationPlayerZoneSemantics(
        player.name,
        player.role,
        player.zone,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: roleColor,
              border: Border.all(color: c.bg, width: 3),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.45),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            alignment: Alignment.center,
            child: Text(
              player.role,
              style: TextStyle(
                fontFamily: bodyFont,
                fontWeight: FontWeight.w800,
                fontSize: 14,
                color: onDotColor,
              ),
            ),
          ),
          const SizedBox(height: 3),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
            decoration: BoxDecoration(
              color: c.text.withValues(alpha: 0.92),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              player.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: bodyFont,
                fontWeight: FontWeight.w700,
                fontSize: 11,
                color: c.bg,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _getRoleColor(VoleiColors c, String role) {
    return switch (role) {
      'P' => c.text,
      'O' => c.teamA,
      'C' => c.teamB,
      'Pt' => c.warning,
      'L' => c.success,
      _ => c.text,
    };
  }
}

class _RotationSelector extends StatelessWidget {
  const _RotationSelector({
    required this.rotation,
    required this.sideOutPercentages,
    required this.onSelect,
  });

  final int rotation;
  final List<int> sideOutPercentages;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;

    return Semantics(
      label: l10n.rotationRotacoes,
      child: Row(
        children: [
          for (var i = 0; i < sideOutPercentages.length; i++) ...[
            if (i > 0) const SizedBox(width: 5),
            Expanded(
              child: _RotationButton(
                n: i + 1,
                pct: sideOutPercentages[i],
                isSelected: (i + 1) == rotation,
                colors: c,
                onTap: () => onSelect(i + 1),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _RotationButton extends StatelessWidget {
  const _RotationButton({
    required this.n,
    required this.pct,
    required this.isSelected,
    required this.colors,
    required this.onTap,
  });

  final int n;
  final int pct;
  final bool isSelected;
  final VoleiColors colors;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isWeak = pct < 50;
    final l10n = context.l10n;

    final Color bgColor;
    final Color borderColor;
    final Color textColor;

    if (isSelected) {
      bgColor = colors.text;
      borderColor = colors.text;
      textColor = colors.bg;
    } else if (isWeak) {
      bgColor = Color.alphaBlend(
        colors.danger.withValues(alpha: 0.12),
        colors.surface,
      );
      borderColor = Color.alphaBlend(
        colors.danger.withValues(alpha: 0.4),
        colors.line,
      );
      textColor = colors.text;
    } else {
      bgColor = colors.surface;
      borderColor = colors.line;
      textColor = colors.text;
    }

    final barTrackColor = isSelected
        ? colors.bg.withValues(alpha: 0.25)
        : colors.line;
    final barFillColor = isWeak ? colors.danger : colors.success;

    return Semantics(
      button: true,
      selected: isSelected,
      label: l10n.rotationRotAria(n, pct),
      excludeSemantics: true,
      child: Material(
        color: bgColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: borderColor, width: colors.borderWidth),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            height: 66,
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'R$n',
                  style: TextStyle(
                    fontFamily: displayFont,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    height: 1.0,
                    color: textColor,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '$pct%',
                  style: TextStyle(
                    fontFamily: bodyFont,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: textColor,
                  ),
                ),
                const SizedBox(height: 4),
                Container(
                  width: double.infinity,
                  height: 4,
                  decoration: BoxDecoration(
                    color: barTrackColor,
                    borderRadius: BorderRadius.circular(2),
                  ),
                  alignment: Alignment.centerLeft,
                  child: FractionallySizedBox(
                    widthFactor: (pct / 100).clamp(0.0, 1.0),
                    child: Container(
                      decoration: BoxDecoration(
                        color: barFillColor,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _InsightCard extends StatelessWidget {
  const _InsightCard({required this.state, required this.colors});

  final RotationState state;
  final VoleiColors colors;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isWeak = state.isWeak;

    return VCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      color: isWeak
          ? Color.alphaBlend(
              colors.danger.withValues(alpha: 0.12),
              colors.surface,
            )
          : colors.surface,
      borderColor: isWeak
          ? Color.alphaBlend(colors.danger.withValues(alpha: 0.45), colors.line)
          : colors.line,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            isWeak
                ? l10n.rotationInsightWeakTitle(
                    state.rotation,
                    state.currentSideOut,
                  )
                : l10n.rotationInsightNormalTitle(
                    state.rotation,
                    state.currentSideOut,
                  ),
            style: TextStyle(
              fontFamily: bodyFont,
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.2,
              color: isWeak ? colors.danger : colors.success,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            isWeak
                ? l10n.rotationInsightWeakText
                : l10n.rotationInsightNormalText,
            style: TextStyle(
              fontFamily: bodyFont,
              fontSize: 13,
              color: colors.text.withValues(alpha: 0.88),
            ),
          ),
        ],
      ),
    );
  }
}
