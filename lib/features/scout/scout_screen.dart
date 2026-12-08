import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme.dart';
import '../../app/theme_mode.dart';
import '../../core/match/match.dart';
import '../../l10n/l10n.dart';
import '../../ui/keep_screen_on.dart';
import '../../ui/widgets.dart';
import 'fixtures.dart';
import 'scout_provider.dart';
import 'scout_state.dart';

/// Tela pública de acompanhamento de ralis e registro de Scout do vôlei.
///
/// Reproduz fielmente o protótipo `docs/design/v2/Scout-v2.dc.html`:
/// - Placar com sets, rotação atual, saque e momento visual dos últimos 10 pontos.
/// - Modos Rápido e Rali completo.
/// - Encadeamento de toques (Jogador → Qualidade), sugestão automática de fundamento.
/// - Desfechos de rali: Ponto nosso, Erro deles, Erro nosso (com seletor de tipo), Ponto deles.
/// - Log dos últimos ralis com suporte a Desfazer através de `UndoLast`.
/// - Alternância de tema Noturno e Sol de alto contraste via `themePrefProvider`.
class ScoutScreen extends ConsumerWidget {
  const ScoutScreen({
    super.key,
    this.onExit,
    this.onRotation,
    this.onManage,
    this.onFinishMatch,
  });

  /// Callback ao tocar no botão de sair (X).
  final VoidCallback? onExit;

  /// Callback ao tocar no rótulo de rotação atual (ex.: R3 ›).
  final VoidCallback? onRotation;

  /// Callback ao tocar em GERENCIAR.
  final VoidCallback? onManage;

  /// Callback ao tocar em FINALIZAR PARTIDA no card de encerramento.
  final VoidCallback? onFinishMatch;

  Future<void> _handleFinishMatch(BuildContext context, WidgetRef ref) async {
    await ref.read(scoutProvider.notifier).finishMatch();
    if (onFinishMatch != null) {
      onFinishMatch!();
    } else if (context.mounted) {
      if (GoRouter.maybeOf(context) != null) {
        context.go('/turma/fila');
      } else if (Navigator.canPop(context)) {
        Navigator.pop(context);
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(scoutProvider);
    final notifier = ref.read(scoutProvider.notifier);
    final c = context.colors;
    final l10n = context.l10n;
    final themePref = ref.watch(themePrefProvider);
    final isSun =
        themePref == ThemePref.sun ||
        Theme.of(context).brightness == Brightness.light;

    return KeepScreenOn(
      child: SafeArea(
        child: ScrollConfiguration(
          behavior: const VoleiScrollBehavior(),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _ScoreHeader(
                  state: state,
                  isSun: isSun,
                  onExit:
                      onExit ??
                      () {
                        if (Navigator.canPop(context)) {
                          Navigator.pop(context);
                        }
                      },
                  onRotation: onRotation,
                  onManage: onManage,
                  onToggleSun: () =>
                      ref.read(themePrefProvider.notifier).toggleSun(),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (state.isMatchOver) ...[
                        _MatchOverCard(
                          state: state,
                          isSun: isSun,
                          onFinish: () => _handleFinishMatch(context, ref),
                        ),
                        const SizedBox(height: 8),
                      ],
                      _ModeSelector(
                        mode: state.mode,
                        onModeChanged: notifier.setMode,
                      ),
                      const SizedBox(height: 6),
                      if (state.isFullMode) ...[
                        _RallyChain(
                          serveA: state.serveA,
                          touches: state.rallyTouches,
                          nextLabel: state.nextSkillLabel,
                          isSun: isSun,
                        ),
                        const SizedBox(height: 6),
                        _SkillsGrid(
                          selectedSkill: state.selectedSkill,
                          onSkillSelected: notifier.selectSkill,
                        ),
                        const SizedBox(height: 6),
                        _PlayersGrid(
                          roster: state.roster,
                          selectedIndex: state.selectedPlayerIndex,
                          onPlayerSelected: notifier.selectPlayer,
                          ariaLabel: l10n.scoutPlayerGroupAria,
                        ),
                        const SizedBox(height: 6),
                        _QualitiesGrid(
                          onQualityPicked: (q) => notifier.recordTouch(q, l10n),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          l10n.scoutHelperNote,
                          style: TextStyle(fontSize: 11, color: c.muted),
                        ),
                      ] else ...[
                        _PlayersGrid(
                          roster: state.roster,
                          selectedIndex: state.selectedPlayerIndex,
                          onPlayerSelected: notifier.selectPlayer,
                          ariaLabel: l10n.scoutPlayerGroupQuickAria,
                        ),
                      ],
                      const SizedBox(height: 6),
                      _ActionButtons(
                        onOurPoint: () => notifier.recordOurPoint(l10n),
                        onOppError: () => notifier.recordOppError(l10n),
                        onOurError: notifier.toggleErrorMenu,
                        onOppPoint: () => notifier.recordOppPoint(l10n),
                      ),
                      if (state.errorMenuOpen) ...[
                        const SizedBox(height: 6),
                        _ErrorTypeSelector(
                          onTypePicked: (type) =>
                              notifier.recordOurError(type, l10n),
                        ),
                      ],
                      const SizedBox(height: 6),
                      _RecentRalliesLog(
                        log: state.rallyLog,
                        onUndo: notifier.undo,
                      ),
                    ],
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

/// Cabeçalho com placar completo, rotação, botão de sol, gerenciar e indicador de momento.
class _ScoreHeader extends StatelessWidget {
  const _ScoreHeader({
    required this.state,
    required this.isSun,
    required this.onExit,
    required this.onRotation,
    required this.onManage,
    required this.onToggleSun,
  });

  final ScoutState state;
  final bool isSun;
  final VoidCallback onExit;
  final VoidCallback? onRotation;
  final VoidCallback? onManage;
  final VoidCallback onToggleSun;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;
    final teamAName = state.teamAName.isNotEmpty
        ? state.teamAName
        : l10n.scoutTeamA;
    final teamBName = state.teamBName.isNotEmpty
        ? state.teamBName
        : l10n.scoutTeamB;

    return Container(
      decoration: BoxDecoration(
        color: c.bg,
        border: Border(
          bottom: BorderSide(color: c.line, width: c.borderWidth),
        ),
      ),
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Semantics(
                label: l10n.scoutExitGameAria,
                button: true,
                child: SizedBox(
                  width: 44,
                  height: 44,
                  child: IconButton(
                    padding: EdgeInsets.zero,
                    onPressed: onExit,
                    icon: Icon(Icons.close, size: 22, color: c.text),
                  ),
                ),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Semantics(
                  label: l10n.scoutRotationAria(state.rotationHome),
                  button: true,
                  child: InkWell(
                    onTap: onRotation,
                    child: Container(
                      constraints: const BoxConstraints(minHeight: 44),
                      alignment: Alignment.centerLeft,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'SET ${state.currentSetNumber} · SETS ${state.setsHome}–${state.setsAway} · ',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1.2,
                                color: c.muted,
                              ),
                            ),
                            Text(
                              'R${state.rotationHome} ›',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1.2,
                                color: c.teamA,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 4),
              Semantics(
                label: l10n.scoutSunAria,
                selected: isSun,
                button: true,
                child: InkWell(
                  onTap: onToggleSun,
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    height: 44,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(
                      color: c.surface2,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isSun ? c.teamA : c.line,
                        width: c.borderWidth,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.wb_sunny_outlined,
                          size: 18,
                          color: isSun ? c.teamA : c.text,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          l10n.scoutSunButton,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: c.text,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Semantics(
                label: l10n.scoutManageAria,
                button: true,
                child: InkWell(
                  onTap: onManage,
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    height: 44,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(
                      color: c.surface2,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: c.line, width: c.borderWidth),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.menu, size: 18, color: c.text),
                        const SizedBox(width: 6),
                        Text(
                          l10n.scoutManageButton,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: c.text,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          SplitMatchupCard(
            showCourtLines: true,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            left: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    _TeamDot(color: c.teamA, isDark: c.isDark),
                    const SizedBox(width: 5),
                    Expanded(
                      child: Text(
                        teamAName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.0,
                          color: c.teamA,
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 5,
                        vertical: 1,
                      ),
                      decoration: BoxDecoration(
                        color: c.teamA.withValues(
                          alpha: c.isDark ? 0.16 : 0.12,
                        ),
                        borderRadius: BorderRadius.circular(5),
                        border: Border.all(
                          color: c.teamA.withValues(
                            alpha: c.isDark ? 0.4 : 0.75,
                          ),
                          width: 1,
                        ),
                      ),
                      child: Text(
                        'R${state.rotationHome}',
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w800,
                          color: c.teamA,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  '${state.homeScore}',
                  key: const Key('home-score'),
                  style: kineticDisplay(
                    c,
                    56,
                    color: c.teamA,
                    glowColor: c.teamA,
                    italic: true,
                  ),
                ),
                const SizedBox(height: 4),
                if (state.serveA)
                  _ServingPill(label: l10n.scoutServingBadge, color: c.teamA)
                else
                  const SizedBox(height: 18),
              ],
            ),
            right: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Text(
                        teamBName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.right,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.0,
                          color: c.teamB,
                        ),
                      ),
                    ),
                    const SizedBox(width: 5),
                    _TeamDot(color: c.teamB, isDark: c.isDark),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  '${state.awayScore}',
                  key: const Key('away-score'),
                  style: kineticDisplay(
                    c,
                    56,
                    color: c.teamB,
                    glowColor: c.teamB,
                    italic: true,
                  ),
                ),
                const SizedBox(height: 4),
                if (state.serveB)
                  _ServingPill(label: l10n.scoutServingBadge, color: c.teamB)
                else
                  const SizedBox(height: 18),
              ],
            ),
            footer: Semantics(
              label: l10n.scoutMomentumAria,
              child: SizedBox(
                height: 12,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: state.momentum.isEmpty
                      ? [
                          for (var i = 0; i < 6; i++) ...[
                            if (i > 0) const SizedBox(width: 6),
                            Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(color: c.line, width: 1),
                              ),
                            ),
                          ],
                        ]
                      : [
                          for (var i = 0; i < state.momentum.length; i++) ...[
                            if (i > 0) const SizedBox(width: 6),
                            _MomentumDot(
                              isHome: state.momentum[i] == 'A',
                              isLatest: i == state.momentum.length - 1,
                            ),
                          ],
                        ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TeamDot extends StatelessWidget {
  const _TeamDot({required this.color, required this.isDark});

  final Color color;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 7,
      height: 7,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        boxShadow: isDark
            ? [BoxShadow(color: color.withValues(alpha: 0.55), blurRadius: 6)]
            : null,
      ),
    );
  }
}

class _ServingPill extends StatelessWidget {
  const _ServingPill({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      height: 18,
      padding: const EdgeInsets.symmetric(horizontal: 6),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color.withValues(alpha: c.isDark ? 0.18 : 0.14),
        borderRadius: BorderRadius.circular(9),
        border: Border.all(
          color: color.withValues(alpha: c.isDark ? 0.45 : 0.8),
          width: 1,
        ),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 9,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.6,
          height: 1.0,
          color: color,
        ),
      ),
    );
  }
}

class _MomentumDot extends StatelessWidget {
  const _MomentumDot({required this.isHome, required this.isLatest});

  final bool isHome;
  final bool isLatest;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final color = isHome ? c.teamA : c.teamB;
    return Container(
      width: isLatest ? 10 : 8,
      height: isLatest ? 10 : 8,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        boxShadow: c.isDark && isLatest
            ? [BoxShadow(color: color.withValues(alpha: 0.5), blurRadius: 8)]
            : null,
      ),
    );
  }
}

/// Seletor de modo Rápido / Rali completo.
class _ModeSelector extends StatelessWidget {
  const _ModeSelector({required this.mode, required this.onModeChanged});

  final ScoutMode mode;
  final ValueChanged<ScoutMode> onModeChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;

    return Semantics(
      label: l10n.scoutModeGroupAria,
      child: Container(
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: c.line, width: c.borderWidth),
        ),
        child: Row(
          children: [
            for (final m in ScoutMode.values)
              Expanded(
                child: Semantics(
                  selected: m == mode,
                  button: true,
                  child: InkWell(
                    onTap: () => onModeChanged(m),
                    borderRadius: BorderRadius.circular(10),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      height: 44,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: m == mode ? c.teamA : Colors.transparent,
                        borderRadius: BorderRadius.circular(10),
                        boxShadow: m == mode && c.isDark
                            ? [
                                BoxShadow(
                                  color: c.teamA.withValues(alpha: 0.28),
                                  blurRadius: 12,
                                ),
                              ]
                            : null,
                      ),
                      child: Text(
                        m.label(l10n),
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: m == mode ? c.onTeam : c.muted,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Linha de sequência de toques do rali atual.
class _RallyChain extends StatelessWidget {
  const _RallyChain({
    required this.serveA,
    required this.touches,
    required this.nextLabel,
    required this.isSun,
  });

  final bool serveA;
  final List<ScoutTouch> touches;
  final String nextLabel;
  final bool isSun;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;

    final serveText = serveA ? l10n.scoutOurServe : l10n.scoutOppServe;
    final isOppServe = !serveA;

    return Semantics(
      label: l10n.scoutRallySectionAria,
      child: Container(
        constraints: const BoxConstraints(minHeight: 42),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: c.line, width: c.borderWidth),
        ),
        child: Wrap(
          spacing: 4,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              l10n.scoutRallyBadge,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w800,
                letterSpacing: 1,
                color: c.muted,
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
              decoration: BoxDecoration(
                color: isOppServe
                    ? (isSun
                          ? const Color(0xFFDCE6FB)
                          : c.teamB.withValues(alpha: 0.16))
                    : c.surface2,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: c.line, width: c.borderWidth),
              ),
              child: Text(
                serveText,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: isOppServe ? c.teamB : c.text,
                ),
              ),
            ),
            for (final t in touches)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
                decoration: BoxDecoration(
                  color: c.surface2,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: c.line, width: c.borderWidth),
                ),
                child: Text(
                  t.short,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: c.text,
                  ),
                ),
              ),
            Text(
              '→ $nextLabel?',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: c.teamA,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Seletor de fundamentos sugeridos automaticamente.
class _SkillsGrid extends StatelessWidget {
  const _SkillsGrid({
    required this.selectedSkill,
    required this.onSkillSelected,
  });

  final ScoutSkill selectedSkill;
  final ValueChanged<ScoutSkill> onSkillSelected;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;

    return Semantics(
      label: l10n.scoutFundsGroupAria,
      child: Row(
        children: [
          for (var i = 0; i < ScoutSkill.values.length; i++) ...[
            if (i > 0) const SizedBox(width: 4),
            Expanded(
              child: _ChipButton(
                height: 44,
                isSelected: ScoutSkill.values[i] == selectedSkill,
                onTap: () => onSkillSelected(ScoutSkill.values[i]),
                child: Text(
                  ScoutSkill.values[i].shortCode,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: ScoutSkill.values[i] == selectedSkill
                        ? (c.isDark ? c.teamA : c.bg)
                        : c.text,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Grid de 6 jogadores da rotação.
class _PlayersGrid extends StatelessWidget {
  const _PlayersGrid({
    required this.roster,
    required this.selectedIndex,
    required this.onPlayerSelected,
    required this.ariaLabel,
  });

  final List<ScoutPlayer> roster;
  final int selectedIndex;
  final ValueChanged<int> onPlayerSelected;
  final String ariaLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return Semantics(
      label: ariaLabel,
      child: Row(
        children: [
          for (var i = 0; i < roster.length; i++) ...[
            if (i > 0) const SizedBox(width: 4),
            Expanded(
              child: _ChipButton(
                height: 54,
                isSelected: i == selectedIndex,
                onTap: () => onPlayerSelected(i),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      roster[i].number,
                      style: kineticDisplay(
                        c,
                        22,
                        color: i == selectedIndex
                            ? (c.isDark ? c.teamA : c.bg)
                            : c.text,
                        italic: false,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      roster[i].displayName(context.l10n),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: i == selectedIndex
                            ? (c.isDark ? c.teamA : c.bg)
                            : c.text,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Botão tipo chip padronizado com suporte aos temas Night e Sol.
class _ChipButton extends StatelessWidget {
  const _ChipButton({
    required this.height,
    required this.isSelected,
    required this.onTap,
    required this.child,
  });

  final double height;
  final bool isSelected;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final bgColor = isSelected
        ? (c.isDark ? c.teamA.withValues(alpha: 0.16) : c.text)
        : c.surface;
    final borderColor = isSelected ? (c.isDark ? c.teamA : c.text) : c.line;

    return Material(
      color: bgColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: borderColor, width: c.borderWidth),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          height: height,
          alignment: Alignment.center,
          child: child,
        ),
      ),
    );
  }
}

/// Grid de qualidades de toque (5 níveis de avaliação).
class _QualitiesGrid extends StatelessWidget {
  const _QualitiesGrid({required this.onQualityPicked});

  final ValueChanged<ScoutQuality> onQualityPicked;

  Color _colorForQuality(ScoutQuality q, VoleiColors c) {
    switch (q) {
      case ScoutQuality.point:
        return c.success;
      case ScoutQuality.good:
        return Color.lerp(c.success, c.warning, 0.35) ?? c.success;
      case ScoutQuality.regular:
        return c.warning;
      case ScoutQuality.bad:
        return c.teamA;
      case ScoutQuality.error:
        return c.danger;
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;

    return Semantics(
      label: l10n.scoutQualGroupAria,
      child: Row(
        children: [
          for (var i = 0; i < ScoutQuality.values.length; i++) ...[
            if (i > 0) const SizedBox(width: 4),
            Expanded(
              child: _QualityButton(
                quality: ScoutQuality.values[i],
                color: _colorForQuality(ScoutQuality.values[i], c),
                onTap: () => onQualityPicked(ScoutQuality.values[i]),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _QualityButton extends StatelessWidget {
  const _QualityButton({
    required this.quality,
    required this.color,
    required this.onTap,
  });

  final ScoutQuality quality;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;
    return Semantics(
      label: quality.ariaLabel(l10n),
      button: true,
      child: Material(
        color: color.withValues(alpha: c.isDark ? 0.08 : 0.05),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(
            color: color.withValues(alpha: c.isDark ? 0.55 : 1.0),
            width: c.isDark ? 1.5 : c.borderWidth,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            height: 56,
            alignment: Alignment.center,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  quality.symbol,
                  style: kineticDisplay(c, 24, color: color, italic: false),
                ),
                const SizedBox(height: 2),
                Text(
                  quality.localizedLabel(l10n),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: color,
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

/// Botões principais de encerramento de rali em grid 2×2.
class _ActionButtons extends StatelessWidget {
  const _ActionButtons({
    required this.onOurPoint,
    required this.onOppError,
    required this.onOurError,
    required this.onOppPoint,
  });

  final VoidCallback onOurPoint;
  final VoidCallback onOppError;
  final VoidCallback onOurError;
  final VoidCallback onOppPoint;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _ActionTile(
                label: l10n.scoutOurPoint,
                icon: Icons.add_rounded,
                backgroundColor: c.teamA,
                textColor: c.onTeam,
                badgeColor: c.onTeam.withValues(alpha: 0.18),
                badgeIconColor: c.onTeam,
                glowColor: c.teamA,
                onTap: onOurPoint,
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: _ActionTile(
                label: l10n.scoutOppError,
                icon: Icons.north_east_rounded,
                backgroundColor: c.surface,
                borderColor: c.isDark
                    ? c.teamA.withValues(alpha: 0.45)
                    : c.teamA,
                textColor: c.text,
                badgeColor: c.teamA.withValues(alpha: c.isDark ? 0.16 : 0.12),
                badgeIconColor: c.teamA,
                onTap: onOppError,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Expanded(
              child: _ActionTile(
                label: l10n.scoutOppPoint,
                icon: Icons.shield_outlined,
                backgroundColor: c.teamB,
                textColor: c.onTeam,
                badgeColor: c.onTeam.withValues(alpha: 0.18),
                badgeIconColor: c.onTeam,
                glowColor: c.teamB,
                onTap: onOppPoint,
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: _ActionTile(
                label: l10n.scoutOurError,
                icon: Icons.close_rounded,
                backgroundColor: c.surface,
                borderColor: c.isDark
                    ? c.danger.withValues(alpha: 0.45)
                    : c.danger,
                textColor: c.text,
                badgeColor: c.danger.withValues(alpha: c.isDark ? 0.16 : 0.12),
                badgeIconColor: c.danger,
                onTap: onOurError,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({
    required this.label,
    required this.icon,
    required this.backgroundColor,
    required this.textColor,
    required this.badgeColor,
    required this.badgeIconColor,
    required this.onTap,
    this.borderColor,
    this.glowColor,
  });

  final String label;
  final IconData icon;
  final Color backgroundColor;
  final Color textColor;
  final Color badgeColor;
  final Color badgeIconColor;
  final Color? borderColor;
  final Color? glowColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        boxShadow: c.isDark && glowColor != null
            ? [
                BoxShadow(
                  color: glowColor!.withValues(alpha: 0.28),
                  blurRadius: 14,
                  offset: const Offset(0, 4),
                ),
              ]
            : null,
      ),
      child: Material(
        color: backgroundColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: borderColor != null
              ? BorderSide(color: borderColor!, width: c.borderWidth)
              : BorderSide.none,
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            height: 58,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    label,
                    maxLines: 2,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      height: 1.15,
                      color: textColor,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: badgeColor,
                    borderRadius: BorderRadius.circular(9),
                  ),
                  alignment: Alignment.center,
                  child: Icon(icon, size: 17, color: badgeIconColor),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Menu expansível com os tipos de erro da nossa equipe.
class _ErrorTypeSelector extends StatelessWidget {
  const _ErrorTypeSelector({required this.onTypePicked});

  final ValueChanged<String> onTypePicked;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;
    final errorTypes = [
      l10n.scoutErrorNet,
      l10n.scoutErrorInvasion,
      l10n.scoutErrorServeOut,
      l10n.scoutErrorAttackOut,
      l10n.scoutErrorDoubleTouch,
      l10n.scoutErrorLift,
      l10n.scoutErrorRotation,
    ];

    return Semantics(
      label: l10n.scoutErrorTypesGroupAria,
      child: Wrap(
        spacing: 4,
        runSpacing: 4,
        children: [
          for (final type in errorTypes)
            Material(
              color: c.surface2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
                side: BorderSide(
                  color: c.isDark ? c.danger.withValues(alpha: 0.35) : c.line,
                  width: c.borderWidth,
                ),
              ),
              child: InkWell(
                onTap: () => onTypePicked(type),
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  height: 44,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  alignment: Alignment.center,
                  child: Text(
                    type,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: c.text,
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

/// Seção dos últimos ralis (log) com botão de Desfazer.
class _RecentRalliesLog extends StatelessWidget {
  const _RecentRalliesLog({required this.log, required this.onUndo});

  final List<ScoutRallyLogEntry> log;
  final VoidCallback onUndo;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;

    return Semantics(
      label: l10n.scoutRecentRalliesAria,
      child: Container(
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: c.line, width: c.borderWidth),
        ),
        padding: const EdgeInsets.fromLTRB(10, 6, 10, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  l10n.scoutRecentRalliesTitle,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.2,
                    color: c.muted,
                  ),
                ),
                InkWell(
                  onTap: onUndo,
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 44),
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    alignment: Alignment.center,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.undo_rounded, size: 16, color: c.teamA),
                        const SizedBox(width: 4),
                        Text(
                          l10n.scoutUndo,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: c.teamA,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 2),
            for (final entry in log)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Row(
                  children: [
                    Container(
                      width: 6,
                      height: 20,
                      decoration: BoxDecoration(
                        color: entry.winner == 'A' ? c.teamA : c.teamB,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        entry.text,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 12, color: c.text),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      entry.score,
                      style: kineticDisplay(
                        c,
                        16,
                        color: c.muted,
                        italic: false,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Card destacado de fim de jogo exibido quando a partida é encerrada (isMatchOver).
class _MatchOverCard extends StatelessWidget {
  const _MatchOverCard({
    required this.state,
    required this.isSun,
    required this.onFinish,
  });

  final ScoutState state;
  final bool isSun;
  final VoidCallback onFinish;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final isHomeWinner = state.matchScore.winner == Side.home;
    final winnerColor = isHomeWinner ? c.teamA : c.teamB;

    final winnerName =
        (isHomeWinner
                ? (state.teamAName.isNotEmpty
                      ? state.teamAName
                      : 'TIME LARANJA')
                : (state.teamBName.isNotEmpty ? state.teamBName : 'TIME AZUL'))
            .toUpperCase();
    final scoreStr = state.matchOverScoreText;
    final mvp = state.mvp;
    final mvpText = mvp != null
        ? 'MVP · ${mvp.playerName.isNotEmpty ? mvp.playerName : mvp.playerId} (${mvp.points} pts)'
        : 'MVP · —';

    return Container(
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: winnerColor, width: isSun ? 3 : 2),
        boxShadow: [
          if (!isSun)
            BoxShadow(
              color: winnerColor.withValues(alpha: 0.18),
              blurRadius: 16,
              spreadRadius: 2,
            ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(Icons.emoji_events_rounded, size: 22, color: winnerColor),
              const SizedBox(width: 8),
              Text(
                'FIM DE JOGO',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.4,
                  color: winnerColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '$winnerName VENCEU! $scoreStr',
            style: kineticDisplay(
              c,
              22,
              glowColor: winnerColor,
              italic: true,
            ).copyWith(height: 1.15),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: c.surface2,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: c.line, width: c.borderWidth),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.workspace_premium_rounded,
                  size: 18,
                  color: c.warning,
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    mvpText,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: c.text,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 48,
            child: FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: c.success,
                foregroundColor: c.onTeam,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: onFinish,
              child: const FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  'FINALIZAR PARTIDA E IR PARA FILA',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.5,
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
