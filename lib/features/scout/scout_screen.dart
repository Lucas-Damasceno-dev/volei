import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme.dart';
import '../../app/theme_mode.dart';
import '../../core/match/match.dart';
import '../../l10n/l10n.dart';
import '../../ui/keep_screen_on.dart';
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
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (state.isMatchOver) ...[
                        _MatchOverCard(
                          state: state,
                          isSun: isSun,
                          onFinish: () => _handleFinishMatch(context, ref),
                        ),
                        const SizedBox(height: 10),
                      ],
                      _ModeSelector(
                        mode: state.mode,
                        onModeChanged: notifier.setMode,
                      ),
                      const SizedBox(height: 8),
                      if (state.isFullMode) ...[
                        _RallyChain(
                          serveA: state.serveA,
                          touches: state.rallyTouches,
                          nextLabel: state.nextSkillLabel,
                          isSun: isSun,
                        ),
                        const SizedBox(height: 8),
                        _SkillsGrid(
                          selectedSkill: state.selectedSkill,
                          onSkillSelected: notifier.selectSkill,
                        ),
                        const SizedBox(height: 8),
                        _PlayersGrid(
                          roster: state.roster,
                          selectedIndex: state.selectedPlayerIndex,
                          onPlayerSelected: notifier.selectPlayer,
                          ariaLabel: l10n.scoutPlayerGroupAria,
                        ),
                        const SizedBox(height: 8),
                        _QualitiesGrid(
                          onQualityPicked: (q) => notifier.recordTouch(q, l10n),
                        ),
                        const SizedBox(height: 8),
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
                      const SizedBox(height: 8),
                      _ActionButtons(
                        onOurPoint: () => notifier.recordOurPoint(l10n),
                        onOppError: () => notifier.recordOppError(l10n),
                        onOurError: notifier.toggleErrorMenu,
                        onOppPoint: () => notifier.recordOppPoint(l10n),
                      ),
                      if (state.errorMenuOpen) ...[
                        const SizedBox(height: 8),
                        _ErrorTypeSelector(
                          onTypePicked: (type) =>
                              notifier.recordOurError(type, l10n),
                        ),
                      ],
                      const SizedBox(height: 8),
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

    return Container(
      decoration: BoxDecoration(
        color: c.surface,
        border: Border(
          bottom: BorderSide(color: c.line, width: c.borderWidth),
        ),
      ),
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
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
                      border: Border.all(color: c.line, width: c.borderWidth),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.wb_sunny_outlined, size: 18, color: c.text),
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
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Time A (Laranja)
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            state.teamAName.isNotEmpty
                                ? state.teamAName
                                : l10n.scoutTeamA,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.2,
                              color: c.teamA,
                            ),
                          ),
                          if (state.serveA) ...[
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 5,
                                vertical: 1,
                              ),
                              decoration: BoxDecoration(
                                color: c.teamA,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                l10n.scoutServingBadge,
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: c.onTeam,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    Text(
                      '${state.homeScore}',
                      key: const Key('home-score'),
                      style: TextStyle(
                        fontFamily: displayFont,
                        fontSize: 72,
                        fontWeight: FontWeight.w800,
                        height: 0.9,
                        color: c.text,
                      ),
                    ),
                  ],
                ),
              ),
              // Momento: histórico dos últimos 10 pontos
              Semantics(
                label: l10n.scoutMomentumAria,
                child: Container(
                  height: 40,
                  alignment: Alignment.bottomCenter,
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      for (var i = 0; i < state.momentum.length; i++) ...[
                        if (i > 0) const SizedBox(width: 3),
                        Container(
                          width: 7,
                          height: 14 + (i * 2.6),
                          decoration: BoxDecoration(
                            color: state.momentum[i] == 'A' ? c.teamA : c.teamB,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              // Time B (Azul)
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerRight,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (state.serveB) ...[
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 5,
                                vertical: 1,
                              ),
                              decoration: BoxDecoration(
                                color: c.teamB,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                l10n.scoutServingBadge,
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: c.onTeam,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                          ],
                          Text(
                            state.teamBName.isNotEmpty
                                ? state.teamBName
                                : l10n.scoutTeamB,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.2,
                              color: c.teamB,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      '${state.awayScore}',
                      key: const Key('away-score'),
                      style: TextStyle(
                        fontFamily: displayFont,
                        fontSize: 72,
                        fontWeight: FontWeight.w800,
                        height: 0.9,
                        color: c.text,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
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
          borderRadius: BorderRadius.circular(12),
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
                    borderRadius: BorderRadius.circular(9),
                    child: Container(
                      height: 44,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: m == mode ? c.text : Colors.transparent,
                        borderRadius: BorderRadius.circular(9),
                      ),
                      child: Text(
                        m.label(l10n),
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: m == mode ? c.bg : c.muted,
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
        constraints: const BoxConstraints(minHeight: 48),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        decoration: BoxDecoration(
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
                border: Border.all(color: c.line, width: 1),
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
                  border: Border.all(color: c.line, width: 1),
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
                height: 48,
                isSelected: ScoutSkill.values[i] == selectedSkill,
                onTap: () => onSkillSelected(ScoutSkill.values[i]),
                child: Text(
                  ScoutSkill.values[i].shortCode,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: ScoutSkill.values[i] == selectedSkill
                        ? c.bg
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
                height: 60,
                isSelected: i == selectedIndex,
                onTap: () => onPlayerSelected(i),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      roster[i].number,
                      style: TextStyle(
                        fontFamily: displayFont,
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        height: 1.0,
                        color: i == selectedIndex ? c.bg : c.text,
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
                        color: i == selectedIndex ? c.bg : c.text,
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

    return Material(
      color: isSelected ? c.text : c.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: isSelected ? c.text : c.line,
          width: c.borderWidth,
        ),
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
    final l10n = context.l10n;
    return Semantics(
      label: quality.ariaLabel(l10n),
      button: true,
      child: Material(
        color: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: color, width: 2),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            height: 64,
            alignment: Alignment.center,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  quality.symbol,
                  style: TextStyle(
                    fontFamily: displayFont,
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    height: 1.0,
                    color: color,
                  ),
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

/// Botões principais de encerramento de rali.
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

    return Row(
      children: [
        // PONTO NOSSO
        Expanded(
          child: Material(
            color: c.success,
            borderRadius: BorderRadius.circular(14),
            child: InkWell(
              onTap: onOurPoint,
              borderRadius: BorderRadius.circular(14),
              child: Container(
                height: 60,
                alignment: Alignment.center,
                child: Text(
                  l10n.scoutOurPoint,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    height: 1.15,
                    color: c.onTeam,
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 5),
        // ERRO DELES
        Expanded(
          child: Material(
            color: Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: BorderSide(color: c.success, width: 2),
            ),
            child: InkWell(
              onTap: onOppError,
              borderRadius: BorderRadius.circular(14),
              child: Container(
                height: 60,
                alignment: Alignment.center,
                child: Text(
                  l10n.scoutOppError,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    height: 1.15,
                    color: c.text,
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 5),
        // ERRO NOSSO
        Expanded(
          child: Material(
            color: Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: BorderSide(color: c.teamB, width: 2),
            ),
            child: InkWell(
              onTap: onOurError,
              borderRadius: BorderRadius.circular(14),
              child: Container(
                height: 60,
                alignment: Alignment.center,
                child: Text(
                  l10n.scoutOurError,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    height: 1.15,
                    color: c.text,
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 5),
        // PONTO DELES
        Expanded(
          child: Material(
            color: c.teamB,
            borderRadius: BorderRadius.circular(14),
            child: InkWell(
              onTap: onOppPoint,
              borderRadius: BorderRadius.circular(14),
              child: Container(
                height: 60,
                alignment: Alignment.center,
                child: Text(
                  l10n.scoutOppPoint,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    height: 1.15,
                    color: c.onTeam,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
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
              color: c.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
                side: BorderSide(color: c.line, width: c.borderWidth),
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
                      style: TextStyle(
                        fontFamily: displayFont,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: c.muted,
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
            style: TextStyle(
              fontFamily: displayFont,
              fontSize: 22,
              fontWeight: FontWeight.w800,
              height: 1.15,
              color: c.text,
            ),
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
