import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../core/match/match.dart';
import '../../l10n/l10n.dart';
import '../../ui/widgets.dart';
import 'match_admin_controller.dart';
import 'match_admin_state.dart';

/// Tela pública de administração e gerenciamento de partida.
///
/// Reproduz o protótipo `docs/design/v2/Partida-v2.dc.html`:
/// - Placar ao vivo do set atual
/// - Pausar e retomar partida
/// - Substituição de jogadores em quadra e banco
/// - Ajuste manual de placar (+/-)
/// - Encerramento com 3 opções (Finalizar, Salvar, Anular)
/// - Histórico do set com reversão, remoção e correção de ralis
class MatchAdminScreen extends ConsumerWidget {
  const MatchAdminScreen({
    super.key,
    this.onBack,
    this.onEndMatch,
    this.onQueue,
    this.onNextGame,
  });

  /// Callback opcional disparado ao clicar no botão de voltar.
  final VoidCallback? onBack;

  /// Callback opcional disparado ao selecionar uma opção de encerramento.
  final ValueChanged<String>? onEndMatch;

  /// Callback opcional ao escolher ir para a Fila após encerramento.
  final VoidCallback? onQueue;

  /// Callback opcional ao escolher ir para o Próximo Jogo após encerramento.
  final VoidCallback? onNextGame;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(matchAdminProvider);
    final controller = ref.read(matchAdminProvider.notifier);
    final c = context.colors;
    final l10n = context.l10n;

    if (state.matchId == null) {
      return Scaffold(
        backgroundColor: c.bg,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildHeader(context, state),
                Expanded(
                  child: UnderConstruction(
                    kicker: l10n.matchAdminKicker,
                    title: l10n.matchAdminEmptyTitle,
                    message: l10n.matchAdminEmptyMessage,
                    illustration: 'assets/illustrations/empty_court.svg',
                    links: [
                      (l10n.matchAdminEmptyGoToScout, '/jogo/scout'),
                      (l10n.matchAdminEmptyBackToGame, '/jogo'),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: c.bg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildHeader(context, state),
              const SizedBox(height: 10),
              _buildScoreBoard(context, state),
              const SizedBox(height: 10),
              _buildActionRow(context, state, controller),
              if (state.panel == MatchAdminPanel.adjustment) ...[
                const SizedBox(height: 10),
                _buildAdjustmentPanel(context, controller),
              ] else if (state.panel == MatchAdminPanel.substitution) ...[
                const SizedBox(height: 10),
                _buildSubstitutionPanel(context, state, controller),
              ] else if (state.panel == MatchAdminPanel.end) ...[
                const SizedBox(height: 10),
                _buildEndPanel(context, controller),
              ],
              const SizedBox(height: 10),
              Expanded(child: _buildHistorySection(context, state, controller)),
            ],
          ),
        ),
      ),
    );
  }

  /// Cabeçalho da tela com botão voltar, títulos e badge de status.
  Widget _buildHeader(BuildContext context, MatchAdminState state) {
    final c = context.colors;
    final l10n = context.l10n;

    final (
      badgeText,
      badgeBg,
      badgeBorder,
      badgeTextColor,
    ) = switch (state.endedStatus) {
      final status? => (
        switch (status) {
          'finalizada' => l10n.matchAdminStatusEnded,
          'salva' => l10n.matchAdminStatusSaved,
          'anulada' => l10n.matchAdminStatusVoid,
          _ => status,
        },
        c.surface2,
        c.line,
        c.text,
      ),
      null when state.paused => (
        l10n.matchAdminStatusPaused,
        c.warning.withValues(alpha: 0.16),
        c.warning.withValues(alpha: 0.35),
        c.warning,
      ),
      _ => (
        l10n.matchAdminStatusLive,
        c.success.withValues(alpha: 0.14),
        c.success.withValues(alpha: 0.35),
        c.success,
      ),
    };

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Semantics(
          label: l10n.matchAdminBackLabel,
          button: true,
          child: SizedBox(
            width: 44,
            height: 44,
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(22),
                onTap: () {
                  if (onBack != null) {
                    onBack!();
                  } else if (Navigator.of(context).canPop()) {
                    Navigator.of(context).pop();
                  }
                },
                child: Center(
                  child: Icon(
                    Icons.chevron_left_rounded,
                    size: 28,
                    color: c.text,
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 4),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                l10n.matchAdminKicker,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.4,
                  color: c.muted,
                ),
              ),
              Text(
                l10n.matchAdminTitle,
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
            color: badgeBg,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: badgeBorder, width: c.borderWidth),
          ),
          child: Text(
            badgeText,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: badgeTextColor,
            ),
          ),
        ),
      ],
    );
  }

  /// Cartão de placar com pontuação dos dois times e nota de ajustes.
  Widget _buildScoreBoard(BuildContext context, MatchAdminState state) {
    final c = context.colors;
    final l10n = context.l10n;
    final adjText = state.adjustmentCount > 0
        ? l10n.matchAdminAdjustmentsCount(state.adjustmentCount)
        : l10n.matchAdminNoAdjustments;

    return Container(
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: c.line, width: c.borderWidth),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  state.teamHome.isNotEmpty
                      ? state.teamHome
                      : l10n.matchAdminTeamHome,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.2,
                    color: c.teamA,
                  ),
                ),
                Text(
                  '${state.scoreHome}',
                  style: TextStyle(
                    fontFamily: displayFont,
                    fontSize: 52,
                    fontWeight: FontWeight.w800,
                    height: 0.95,
                    color: c.text,
                  ),
                ),
              ],
            ),
          ),
          Text(
            adjText,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: c.muted,
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  state.teamAway.isNotEmpty
                      ? state.teamAway
                      : l10n.matchAdminTeamAway,
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.2,
                    color: c.teamB,
                  ),
                ),
                Text(
                  '${state.scoreAway}',
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    fontFamily: displayFont,
                    fontSize: 52,
                    fontWeight: FontWeight.w800,
                    height: 0.95,
                    color: c.text,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Barra com as 4 ações de topo: Pausar/Retomar, Substituir, Ajustar e Encerrar.
  Widget _buildActionRow(
    BuildContext context,
    MatchAdminState state,
    MatchAdminNotifier controller,
  ) {
    final l10n = context.l10n;
    return Row(
      children: [
        Expanded(
          child: _buildActionButton(
            context,
            icon: state.paused ? Icons.play_arrow_rounded : Icons.pause_rounded,
            label: state.paused ? l10n.matchAdminResume : l10n.matchAdminPause,
            isSelected: state.paused,
            isDanger: false,
            onTap: () => controller.togglePause(l10n),
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: _buildActionButton(
            context,
            icon: Icons.sync_alt_rounded,
            label: l10n.matchAdminSubstitute,
            isSelected: state.panel == MatchAdminPanel.substitution,
            isDanger: false,
            onTap: () => controller.togglePanel(MatchAdminPanel.substitution),
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: _buildActionButton(
            context,
            icon: Icons.exposure_rounded,
            label: l10n.matchAdminAdjust,
            isSelected: state.panel == MatchAdminPanel.adjustment,
            isDanger: false,
            onTap: () => controller.togglePanel(MatchAdminPanel.adjustment),
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: _buildActionButton(
            context,
            icon: Icons.flag_rounded,
            label: l10n.matchAdminEnd,
            isSelected: state.panel == MatchAdminPanel.end,
            isDanger: true,
            onTap: () => controller.togglePanel(MatchAdminPanel.end),
          ),
        ),
      ],
    );
  }

  /// Botão padrão em formato de ladrilho (tile) da barra de ações.
  Widget _buildActionButton(
    BuildContext context, {
    required IconData icon,
    required String label,
    required bool isSelected,
    required bool isDanger,
    required VoidCallback onTap,
  }) {
    final c = context.colors;

    final Color bgColor;
    final Color borderColor;
    final Color contentColor;

    if (isSelected) {
      if (isDanger) {
        bgColor = c.danger.withValues(alpha: 0.15);
        borderColor = c.danger;
        contentColor = c.danger;
      } else {
        bgColor = c.surface2;
        borderColor = c.text;
        contentColor = c.text;
      }
    } else {
      bgColor = c.surface;
      borderColor = c.line;
      contentColor = c.text;
    }

    return Material(
      color: bgColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: borderColor, width: c.borderWidth),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          height: 72,
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 22, color: contentColor),
              const SizedBox(height: 4),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: contentColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Painel de ajuste manual do placar.
  Widget _buildAdjustmentPanel(
    BuildContext context,
    MatchAdminNotifier controller,
  ) {
    final c = context.colors;
    final l10n = context.l10n;

    return Container(
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: c.line, width: c.borderWidth),
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          RichText(
            text: TextSpan(
              style: TextStyle(fontSize: 12, color: c.muted),
              children: [
                TextSpan(text: l10n.matchAdminAdjustExplanation),
                TextSpan(
                  text: l10n.matchAdminAdjustExplanationHighlight,
                  style: TextStyle(fontWeight: FontWeight.w700, color: c.text),
                ),
                const TextSpan(text: '.'),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: c.teamA, width: c.borderWidth),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildAdjustStepperButton(
                        context,
                        label: '−',
                        semanticsLabel: l10n.matchAdminAdjustMinusHome,
                        onTap: () =>
                            controller.adjustScore(Side.home, -1, l10n),
                      ),
                      Text(
                        l10n.matchAdminTeamHomeShort,
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          color: c.teamA,
                        ),
                      ),
                      _buildAdjustStepperButton(
                        context,
                        label: '+',
                        semanticsLabel: l10n.matchAdminAdjustPlusHome,
                        onTap: () => controller.adjustScore(Side.home, 1, l10n),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: c.teamB, width: c.borderWidth),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildAdjustStepperButton(
                        context,
                        label: '−',
                        semanticsLabel: l10n.matchAdminAdjustMinusAway,
                        onTap: () =>
                            controller.adjustScore(Side.away, -1, l10n),
                      ),
                      Text(
                        l10n.matchAdminTeamAwayShort,
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          color: c.teamB,
                        ),
                      ),
                      _buildAdjustStepperButton(
                        context,
                        label: '+',
                        semanticsLabel: l10n.matchAdminAdjustPlusAway,
                        onTap: () => controller.adjustScore(Side.away, 1, l10n),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Botão quadrado de + ou - com alvo de toque de 48 px.
  Widget _buildAdjustStepperButton(
    BuildContext context, {
    required String label,
    required String semanticsLabel,
    required VoidCallback onTap,
  }) {
    final c = context.colors;

    return Semantics(
      button: true,
      label: semanticsLabel,
      excludeSemantics: true,
      child: Material(
        color: c.surface2,
        borderRadius: BorderRadius.circular(10),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            width: 48,
            height: 48,
            child: Center(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                  color: c.text,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Painel de substituição de jogadores.
  Widget _buildSubstitutionPanel(
    BuildContext context,
    MatchAdminState state,
    MatchAdminNotifier controller,
  ) {
    final c = context.colors;
    final l10n = context.l10n;

    return Container(
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: c.line, width: c.borderWidth),
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.matchAdminSubOutTitle,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.2,
              color: c.muted,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              for (var i = 0; i < state.onCourt.length; i++) ...[
                if (i > 0) const SizedBox(width: 4),
                Expanded(
                  child: _buildPlayerButton(
                    context,
                    name: state.onCourt[i],
                    isSelected: state.selectedSubOut == i,
                    onTap: () => controller.selectSubOut(i),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 8),
          Text(
            l10n.matchAdminSubInTitle,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.2,
              color: c.muted,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              for (var i = 0; i < state.bench.length; i++) ...[
                _buildPlayerButton(
                  context,
                  name: state.bench[i],
                  isSelected: state.selectedSubIn == i,
                  minWidth: 64,
                  onTap: () => controller.selectSubIn(i),
                ),
                const SizedBox(width: 4),
              ],
              Expanded(
                child: Material(
                  color: c.teamA,
                  borderRadius: BorderRadius.circular(12),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => controller.confirmSub(l10n),
                    child: Container(
                      height: 48,
                      alignment: Alignment.center,
                      child: Text(
                        l10n.matchAdminConfirmSub,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: c.onTeam,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            l10n.matchAdminSubsRemaining(state.subsRemaining),
            style: TextStyle(fontSize: 11, color: c.muted),
          ),
        ],
      ),
    );
  }

  /// Botão de seleção de jogador para substituição.
  Widget _buildPlayerButton(
    BuildContext context, {
    required String name,
    required bool isSelected,
    required VoidCallback onTap,
    double? minWidth,
  }) {
    final c = context.colors;

    final bgColor = isSelected ? c.text : c.surface2;
    final textColor = isSelected ? c.bg : c.text;
    final borderColor = isSelected ? c.text : c.line;

    return Semantics(
      button: true,
      selected: isSelected,
      child: Material(
        color: bgColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: BorderSide(color: borderColor, width: c.borderWidth),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            height: 48,
            constraints: minWidth != null
                ? BoxConstraints(minWidth: minWidth)
                : null,
            padding: const EdgeInsets.symmetric(horizontal: 4),
            alignment: Alignment.center,
            child: Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: textColor,
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Painel de encerramento de partida com 3 opções.
  Widget _buildEndPanel(BuildContext context, MatchAdminNotifier controller) {
    final c = context.colors;
    final l10n = context.l10n;

    return Container(
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: c.line, width: c.borderWidth),
      ),
      padding: const EdgeInsets.all(10),
      child: Column(
        children: [
          _buildEndOptionTile(
            context,
            title: l10n.matchAdminEndOption1Title,
            desc: l10n.matchAdminEndOption1Desc,
            titleColor: c.success,
            onTap: () async {
              await controller.endMatch('finalizada');
              if (onEndMatch != null) {
                onEndMatch!(l10n.matchAdminStatusEnded);
              }
              if (context.mounted) {
                await _showEndConfirmationDialog(context);
              }
            },
          ),
          const SizedBox(height: 6),
          _buildEndOptionTile(
            context,
            title: l10n.matchAdminEndOption2Title,
            desc: l10n.matchAdminEndOption2Desc,
            titleColor: c.warning,
            onTap: () {
              controller.endMatch('salva');
              if (onEndMatch != null) {
                onEndMatch!(l10n.matchAdminStatusSaved);
              } else {
                context.go(AppRoutes.game);
              }
            },
          ),
          const SizedBox(height: 6),
          _buildEndOptionTile(
            context,
            title: l10n.matchAdminEndOption3Title,
            desc: l10n.matchAdminEndOption3Desc,
            titleColor: c.danger,
            onTap: () {
              controller.endMatch('anulada');
              if (onEndMatch != null) {
                onEndMatch!(l10n.matchAdminStatusVoid);
              } else {
                context.go(AppRoutes.game);
              }
            },
          ),
        ],
      ),
    );
  }

  /// Exibe diálogo de confirmação amigável após finalizar partida com placar atual.
  Future<void> _showEndConfirmationDialog(BuildContext context) {
    final c = context.colors;
    return showDialog<void>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        backgroundColor: c.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: c.line, width: c.borderWidth),
        ),
        title: Text(
          'Partida finalizada!',
          style: TextStyle(
            fontFamily: displayFont,
            fontWeight: FontWeight.w800,
            color: c.text,
          ),
        ),
        content: Text(
          'Placar e estatísticas salvos com sucesso. Para onde deseja ir agora?',
          style: TextStyle(fontSize: 13, color: c.muted),
        ),
        actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        actions: [
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 48,
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: c.line, width: c.borderWidth),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      foregroundColor: c.text,
                    ),
                    onPressed: () {
                      Navigator.of(dialogCtx).pop();
                      if (onQueue != null) {
                        onQueue!();
                      } else if (GoRouter.maybeOf(context) != null) {
                        context.go('/turma/fila');
                      } else if (Navigator.canPop(context)) {
                        Navigator.pop(context);
                      }
                    },
                    child: const FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        'Ir para a Fila',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: SizedBox(
                  height: 48,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: c.teamA,
                      foregroundColor: c.onTeam,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () {
                      Navigator.of(dialogCtx).pop();
                      if (onNextGame != null) {
                        onNextGame!();
                      } else if (GoRouter.maybeOf(context) != null) {
                        context.go(AppRoutes.game);
                      } else if (Navigator.canPop(context)) {
                        Navigator.pop(context);
                      }
                    },
                    child: const FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        'Próximo Jogo',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Botão de opção dentro do painel de encerramento.
  Widget _buildEndOptionTile(
    BuildContext context, {
    required String title,
    required String desc,
    required Color titleColor,
    required VoidCallback onTap,
  }) {
    final c = context.colors;

    return Material(
      color: c.surface2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: c.line, width: c.borderWidth),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 56),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          alignment: Alignment.centerLeft,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: titleColor,
                ),
              ),
              const SizedBox(height: 2),
              Text(desc, style: TextStyle(fontSize: 12, color: c.muted)),
            ],
          ),
        ),
      ),
    );
  }

  /// Seção do histórico do set com lista de eventos e correções.
  Widget _buildHistorySection(
    BuildContext context,
    MatchAdminState state,
    MatchAdminNotifier controller,
  ) {
    final c = context.colors;
    final l10n = context.l10n;
    final reversedItems = state.items.reversed.toList();

    return Container(
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: c.line, width: c.borderWidth),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  l10n.matchAdminHistoryTitle,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.2,
                    color: c.muted,
                  ),
                ),
              ),
              Semantics(
                button: true,
                label: l10n.matchAdminUndo,
                child: SizedBox(
                  height: 44,
                  child: TextButton(
                    onPressed: controller.undo,
                    style: TextButton.styleFrom(
                      foregroundColor: c.teamA,
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      minimumSize: const Size(44, 44),
                    ),
                    child: Text(
                      l10n.matchAdminUndo,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: c.teamA,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Expanded(
            child: ScrollConfiguration(
              behavior: ScrollConfiguration.of(context)
                  .copyWith(scrollbars: false),
              child: ListView.builder(
                itemCount: reversedItems.length,
                itemBuilder: (context, index) {
                  final item = reversedItems[index];
                  final isOpen = state.openItemId == item.id;
                  return _buildHistoryRow(
                    context,
                    item,
                    isOpen,
                    controller,
                    state,
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Linha individual do histórico com suporte a expansão e ações de correção.
  Widget _buildHistoryRow(
    BuildContext context,
    MatchHistoryItem item,
    bool isOpen,
    MatchAdminNotifier controller,
    MatchAdminState state,
  ) {
    final c = context.colors;
    final l10n = context.l10n;

    final tagColor = switch (item.kind) {
      MatchHistoryItemKind.point when item.side == Side.home => c.teamA,
      MatchHistoryItemKind.point when item.side == Side.away => c.teamB,
      MatchHistoryItemKind.adjustment => c.warning,
      _ => c.muted,
    };

    final isPoint = item.kind == MatchHistoryItemKind.point;
    final otherTeam = item.side == Side.home ? state.teamAway : state.teamHome;

    return Column(
      children: [
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: isPoint ? () => controller.toggleItemOpen(item.id) : null,
            child: Container(
              constraints: const BoxConstraints(minHeight: 44),
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(
                    color: c.line.withValues(alpha: 0.5),
                    width: c.borderWidth,
                  ),
                ),
              ),
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  Container(
                    width: 8,
                    height: 24,
                    decoration: BoxDecoration(
                      color: tagColor,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      item.text,
                      style: TextStyle(fontSize: 13, color: c.text),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    item.score,
                    style: TextStyle(
                      fontFamily: displayFont,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: c.muted,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (isOpen && isPoint)
          Padding(
            padding: const EdgeInsets.only(left: 18, bottom: 8, top: 4),
            child: Row(
              children: [
                Expanded(
                  child: Material(
                    color: c.surface2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                      side: BorderSide(color: c.line, width: c.borderWidth),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () => controller.flipRally(item.id),
                      child: Container(
                        height: 44,
                        alignment: Alignment.center,
                        child: Text(
                          l10n.matchAdminPointWas(otherTeam),
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: c.text,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Material(
                    color: c.danger.withValues(alpha: 0.15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                      side: BorderSide(color: c.danger, width: c.borderWidth),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () => controller.removeRally(item.id),
                      child: Container(
                        height: 44,
                        alignment: Alignment.center,
                        child: Text(
                          l10n.matchAdminRemoveRally,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: c.danger,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
