import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../core/match/match.dart';
import '../../l10n/l10n.dart';
import '../../ui/widgets.dart';
import 'draw_controller.dart';
import 'draw_state.dart';
import 'fixtures.dart';

/// Tela pública de sorteio e escolha de times.
///
/// Reproduz o protótipo `docs/design/v2/Escolha-v2.dc.html`:
/// - Modo Sorteio ao vivo (determinístico via PRNG e seed legível)
/// - Modo Capitães escolhem (ordem em cobra, timer de 20s, escolha automática)
/// - Barra de equilíbrio dinâmico e suporte aos temas Night e Sol.
class DrawScreen extends ConsumerWidget {
  const DrawScreen({super.key, this.onBack, this.onConfirm});

  final VoidCallback? onBack;
  final VoidCallback? onConfirm;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final playersAsync = ref.watch(drawPlayersProvider);

    return playersAsync.when(
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, st) => Scaffold(body: Center(child: Text('Erro: $e'))),
      data: (players) {
        if (players.length < 4) {
          return Scaffold(
            body: SafeArea(
              child: UnderConstruction(
                kicker: context.l10n.drawTitle,
                title: context.l10n.drawEmptyTitle,
                message: context.l10n.drawEmptyMessage,
                illustration: 'assets/illustrations/team_draw.svg',
                links: [
                  (context.l10n.drawEmptyCreateLink, AppRoutes.turmaSetup),
                ],
              ),
            ),
          );
        }

        final state = ref.watch(drawControllerProvider);
        final notifier = ref.read(drawControllerProvider.notifier);

        return Scaffold(
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _Header(
                    onBack:
                        onBack ??
                        () {
                          if (Navigator.canPop(context)) {
                            Navigator.pop(context);
                          }
                        },
                    onRestart: notifier.restart,
                  ),
                  const SizedBox(height: 10),
                  VSegmented<DrawMode>(
                    options: [
                      (DrawMode.liveDraw, context.l10n.drawModeLiveDraw),
                      (DrawMode.captains, context.l10n.drawModeCaptains),
                    ],
                    value: state.mode,
                    onChanged: notifier.switchMode,
                  ),
                  const SizedBox(height: 10),
                  if (state.mode == DrawMode.liveDraw)
                    _LiveDrawCard(state: state, notifier: notifier)
                  else
                    _CaptainsSection(state: state, notifier: notifier),
                  const SizedBox(height: 10),
                  _TeamsGrid(state: state),
                  const SizedBox(height: 10),
                  _BalanceBar(state: state),
                  if (state.mode == DrawMode.captains && !state.isDone) ...[
                    const SizedBox(height: 12),
                    _AvailablePlayersPool(
                      players: state.availablePlayers,
                      onPick: notifier.pickPlayer,
                    ),
                  ],
                  if (state.isDone) ...[
                    const SizedBox(height: 16),
                    _ConfirmButton(onConfirm: onConfirm),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.onBack, required this.onRestart});

  final VoidCallback onBack;
  final VoidCallback onRestart;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Row(
      children: [
        Semantics(
          label: context.l10n.drawBack,
          button: true,
          child: InkWell(
            onTap: onBack,
            borderRadius: BorderRadius.circular(22),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
              child: Icon(
                Icons.arrow_back_ios_new_rounded,
                size: 20,
                color: colors.text,
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.l10n.drawAppSubtitle,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.4,
                  color: colors.muted,
                ),
              ),
              Text(
                context.l10n.drawTitle,
                style: TextStyle(
                  fontFamily: displayFont,
                  fontWeight: FontWeight.w800,
                  fontSize: 28,
                  height: 1.05,
                  color: colors.text,
                ),
              ),
            ],
          ),
        ),
        Semantics(
          button: true,
          label: context.l10n.drawRestart,
          child: InkWell(
            onTap: onRestart,
            borderRadius: BorderRadius.circular(12),
            child: Container(
              height: 44,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: colors.line,
                  width: colors.borderWidth,
                ),
              ),
              child: Text(
                context.l10n.drawRestart,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: colors.text,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _LiveDrawCard extends StatelessWidget {
  const _LiveDrawCard({required this.state, required this.notifier});

  final DrawState state;
  final DrawNotifier notifier;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colors.line, width: colors.borderWidth),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.l10n.drawCodeTitle,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.2,
                      color: colors.muted,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    state.seedFormatted,
                    style: TextStyle(
                      fontFamily: displayFont,
                      fontSize: 30,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 2,
                      height: 1.0,
                      color: colors.text,
                    ),
                  ),
                ],
              ),
              Semantics(
                button: true,
                label: context.l10n.drawNewCode,
                child: InkWell(
                  onTap: notifier.newSeed,
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    height: 44,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: colors.surface2,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: colors.line,
                        width: colors.borderWidth,
                      ),
                    ),
                    child: Text(
                      context.l10n.drawNewCode,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: colors.text,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            context.l10n.drawExplanation,
            style: TextStyle(fontSize: 12, color: colors.muted, height: 1.4),
          ),
          const SizedBox(height: 10),
          Semantics(
            button: true,
            label: state.localizedDrawButtonLabel(context.l10n),
            child: InkWell(
              onTap: state.isDrawing ? null : notifier.startLiveDraw,
              borderRadius: BorderRadius.circular(14),
              child: Container(
                height: 52,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: colors.teamA,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  state.localizedDrawButtonLabel(context.l10n),
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.3,
                    color: colors.onTeam,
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

class _CaptainsSection extends StatelessWidget {
  const _CaptainsSection({required this.state, required this.notifier});

  final DrawState state;
  final DrawNotifier notifier;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDone = state.isDone;

    final captainsLabel = state.settersAsCaptains
        ? context.l10n.drawCaptainsSetters
        : context.l10n.drawCaptainsManual;

    final currentTeam = state.currentDraftTeam;
    final activeColor = currentTeam == 'A' ? colors.teamA : colors.teamB;
    final teamName = currentTeam == 'A'
        ? context.l10n.drawTeamAName
        : context.l10n.drawTeamBName;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Semantics(
                button: true,
                selected: state.settersAsCaptains,
                child: InkWell(
                  onTap: notifier.toggleSettersCaptains,
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    height: 44,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: state.settersAsCaptains
                          ? colors.teamA.withValues(alpha: 0.14)
                          : colors.surface2,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: state.settersAsCaptains
                            ? colors.teamA
                            : colors.line,
                        width: colors.borderWidth,
                      ),
                    ),
                    child: Text(
                      captainsLabel,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: state.settersAsCaptains
                            ? colors.teamA
                            : colors.text,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 6),
            Container(
              height: 44,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: colors.surface2,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                context.l10n.drawSnakeOrderBadge,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: colors.text,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: isDone ? colors.success : activeColor,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    isDone
                        ? context.l10n.drawTeamsComplete
                        : context.l10n.drawTurnOf(
                            (state.currentCaptainName ?? '').toUpperCase(),
                            teamName,
                          ),
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: colors.onTeam,
                    ),
                  ),
                  Text(
                    isDone
                        ? '✓'
                        : '0:${state.draftSecondsLeft.toString().padLeft(2, '0')}',
                    style: TextStyle(
                      fontFamily: displayFont,
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      height: 1.0,
                      color: colors.onTeam,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Container(
                height: 6,
                decoration: BoxDecoration(
                  color: colors.onTeam.withValues(alpha: 0.25),
                  borderRadius: BorderRadius.circular(3),
                ),
                child: FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: isDone
                      ? 1.0
                      : (state.draftSecondsLeft / 20.0).clamp(0.0, 1.0),
                  child: Container(
                    decoration: BoxDecoration(
                      color: colors.onTeam,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                isDone
                    ? context.l10n.drawCheckBalanceAndConfirm
                    : context.l10n.drawNextOrder(state.nextOrderLetters),
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: colors.onTeam.withValues(alpha: 0.85),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _TeamsGrid extends StatelessWidget {
  const _TeamsGrid({required this.state});

  final DrawState state;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    final isTeamATurn =
        state.mode == DrawMode.captains && state.currentDraftTeam == 'A';
    final isTeamBTurn =
        state.mode == DrawMode.captains && state.currentDraftTeam == 'B';

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: _TeamBox(
            teamName: context.l10n.drawTeamA,
            teamColor: colors.teamA,
            isActive: isTeamATurn,
            players: state.teamAPlayers,
            totalStrength: state.strengthAFormatted,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _TeamBox(
            teamName: context.l10n.drawTeamB,
            teamColor: colors.teamB,
            isActive: isTeamBTurn,
            players: state.teamBPlayers,
            totalStrength: state.strengthBFormatted,
          ),
        ),
      ],
    );
  }
}

class _TeamBox extends StatelessWidget {
  const _TeamBox({
    required this.teamName,
    required this.teamColor,
    required this.isActive,
    required this.players,
    required this.totalStrength,
  });

  final String teamName;
  final Color teamColor;
  final bool isActive;
  final List<DrawPlayerInfo> players;
  final String totalStrength;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      constraints: const BoxConstraints(minHeight: 214),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isActive ? teamColor : colors.line,
          width: colors.borderWidth,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                teamName,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.2,
                  color: teamColor,
                ),
              ),
              Text(
                '${players.length}/6 · $totalStrength',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: colors.muted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          for (final player in players)
            _PlayerRow(player: player, teamColor: teamColor),
        ],
      ),
    );
  }
}

class _PlayerRow extends StatelessWidget {
  const _PlayerRow({required this.player, required this.teamColor});

  final DrawPlayerInfo player;
  final Color teamColor;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return SizedBox(
      height: 30,
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: teamColor, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              player.name,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: colors.text,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Text(
            player.position.shortCode,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w800,
              color: colors.muted,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            player.ratingFormatted,
            style: TextStyle(
              fontFamily: displayFont,
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: colors.text,
            ),
          ),
        ],
      ),
    );
  }
}

class _BalanceBar extends StatelessWidget {
  const _BalanceBar({required this.state});

  final DrawState state;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Column(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: SizedBox(
            height: 8,
            child: Row(
              children: [
                Expanded(
                  flex: state.balanceA,
                  child: Container(color: colors.teamA),
                ),
                const SizedBox(width: 2),
                Expanded(
                  flex: state.balanceB,
                  child: Container(color: colors.teamB),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 4),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '${state.balanceA}%',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: colors.muted,
              ),
            ),
            Text(
              context.l10n.drawPredictedBalance,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: colors.muted,
              ),
            ),
            Text(
              '${state.balanceB}%',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: colors.muted,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _AvailablePlayersPool extends StatelessWidget {
  const _AvailablePlayersPool({required this.players, required this.onPick});

  final List<DrawPlayerInfo> players;
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.l10n.drawAvailableTitle(players.length),
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.4,
            color: colors.muted,
          ),
        ),
        const SizedBox(height: 6),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: players.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            mainAxisSpacing: 6,
            crossAxisSpacing: 6,
            mainAxisExtent: 52,
          ),
          itemBuilder: (context, index) {
            final player = players[index];
            return Semantics(
              button: true,
              label: '${player.name}, ${player.position.label}',
              child: InkWell(
                onTap: () => onPick(player.id),
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  height: 52,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  decoration: BoxDecoration(
                    color: colors.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: colors.line,
                      width: colors.borderWidth,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        player.name,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: colors.text,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 1),
                      Text(
                        '${player.position.label} · ${player.ratingFormatted}',
                        style: TextStyle(fontSize: 11, color: colors.muted),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}

class _ConfirmButton extends ConsumerWidget {
  const _ConfirmButton({this.onConfirm});

  final VoidCallback? onConfirm;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;

    return Semantics(
      button: true,
      label: context.l10n.drawConfirmTeams,
      child: InkWell(
        onTap: () => _handleConfirm(context, ref),
        borderRadius: BorderRadius.circular(14),
        child: Container(
          height: 52,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: colors.text,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Text(
            context.l10n.drawConfirmTeams,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: colors.bg,
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _handleConfirm(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final chosenPreset = await showModalBottomSheet<MatchRules>(
      context: context,
      builder: (sheetContext) {
        return SafeArea(
          child: ListView(
            shrinkWrap: true,
            children: MatchRules.presets.map((preset) {
              final title = _presetTitle(preset, l10n);
              final subtitle = l10n.matchPresetSummary(
                preset.setsToWin,
                preset.pointsPerSet,
              );
              return ListTile(
                key: Key('preset_${preset.id}'),
                title: Text(title),
                subtitle: Text(subtitle),
                onTap: () => Navigator.of(sheetContext).pop(preset),
              );
            }).toList(),
          ),
        );
      },
    );

    if (chosenPreset == null || !context.mounted) return;

    final success = await ref
        .read(drawControllerProvider.notifier)
        .startMatch(chosenPreset, l10n);

    if (!context.mounted) return;

    if (success) {
      if (onConfirm != null) {
        onConfirm!();
      } else {
        GoRouter.maybeOf(context)?.go('/jogo/scout');
      }
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.drawStartActiveMatchError)));
    }
  }

  String _presetTitle(MatchRules preset, AppLocalizations l10n) {
    switch (preset.id) {
      case 'official6x6':
        return l10n.matchPresetOfficial6x6;
      case 'pelada25':
        return l10n.matchPresetPelada25;
      case 'pelada21':
        return l10n.matchPresetPelada21;
      case 'pelada15':
        return l10n.matchPresetPelada15;
      case 'quarteto4x4':
        return l10n.matchPresetQuarteto4x4;
      case 'dupla2x2':
        return l10n.matchPresetDupla2x2;
      default:
        return preset.id ?? '';
    }
  }
}
