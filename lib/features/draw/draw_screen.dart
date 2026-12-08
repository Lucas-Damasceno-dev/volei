import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../core/match/match.dart';
import '../../core/share/share_text.dart';
import '../../data/repositories/pelada_session_repository.dart';
import '../../l10n/l10n.dart';
import '../../ui/share.dart';
import '../../ui/widgets.dart';
import '../home/home_provider.dart';
import '../settings/settings_controller.dart';
import '../turma/turma_provider.dart';
import 'draw_controller.dart';
import 'draw_state.dart';
import 'fixtures.dart';
import 'team_names.dart';

/// Tela pública de sorteio e escolha de times.
///
/// Reproduz o protótipo `docs/design/v2/Escolha-v2.dc.html`:
/// - Modo Sorteio ao vivo (determinístico via PRNG e seed legível)
/// - Modo Capitães escolhem (ordem em cobra, timer de 20s, escolha automática)
/// - Barra de equilíbrio dinâmico e suporte aos temas Night e Sol.
/// "QUI 19 NOV · 12 PRESENTES · 6x6" — data da ocorrência atual da turma (se houver).
String _subtitle(BuildContext context, DateTime? date, int count, int perSide) {
  final rest = context.l10n.drawAppSubtitle(count, perSide);
  if (date == null) return rest;
  final locale = Localizations.localeOf(context).toString();
  final day = DateFormat(
    'EEE dd MMM',
    locale,
  ).format(date).replaceAll('.', '').replaceAll(',', '').toUpperCase();
  return '$day · $rest';
}

class DrawScreen extends ConsumerWidget {
  const DrawScreen({super.key, this.onBack, this.onConfirm, this.onQueueTap});

  final VoidCallback? onBack;
  final VoidCallback? onConfirm;
  final VoidCallback? onQueueTap;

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
            backgroundColor: context.colors.bg,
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

        final currentTeams = _currentTeams(state, context);
        final hasTeams =
            currentTeams.isNotEmpty &&
            currentTeams.any((t) => t.players.isNotEmpty);

        final activeSession = ref
            .watch(homeActiveSessionProvider)
            .asData
            ?.value;
        var queueTeamCount = state.teamCount;
        if (activeSession != null) {
          try {
            final t = PeladaSessionRepository.decodeTeams(activeSession.teams);
            if (t.isNotEmpty) queueTeamCount = t.length;
          } catch (_) {}
        }

        final hegemony = ref.watch(homeHegemonyProvider);
        final turma = ref.watch(turmaProvider).value;
        final kicker = turma?.turma.nome;

        return Scaffold(
          backgroundColor: context.colors.bg,
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _Header(
                    subtitle: _subtitle(
                      context,
                      turma?.occurrenceDate,
                      players.length,
                      state.playersPerSide,
                    ),
                    kicker: kicker,
                    queueTeamCount: queueTeamCount,
                    onBack:
                        onBack ??
                        () {
                          if (Navigator.canPop(context)) {
                            Navigator.pop(context);
                          }
                        },
                    onRestart: notifier.restart,
                    onQueueTap: onQueueTap,
                    onShare: hasTeams
                        ? () {
                            final text = teamsText(teams: currentTeams);
                            ref.read(textSharerProvider).share(text);
                          }
                        : null,
                  ),
                  const SizedBox(height: 10),
                  _FormatSelector(state: state, notifier: notifier),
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
                  _EquilibriumAndCoverageCard(state: state),
                  if (hegemony != null &&
                      hegemony.streak >= 3 &&
                      !state.hegemonyApplied &&
                      state.antiHegemonySuggestion != null) ...[
                    const SizedBox(height: 10),
                    _AntiHegemonyCard(
                      streak: hegemony.streak,
                      suggestion: state.antiHegemonySuggestion!,
                      onApply: notifier.applyHegemonySwap,
                    ),
                  ],
                  const SizedBox(height: 10),
                  _HintText(state: state),
                  const SizedBox(height: 10),
                  _TeamsGrid(state: state, notifier: notifier),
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

  List<({String name, List<String> players})> _currentTeams(
    DrawState state,
    BuildContext context,
  ) {
    if (state.mode == DrawMode.liveDraw) {
      return [
        for (var i = 0; i < state.liveDrawResult.teams.length; i++)
          (
            name: teamColorName(context.l10n, i),
            players: [
              for (final id in state.liveDrawResult.teams[i])
                state.playerById(id)?.name ?? id,
            ],
          ),
      ];
    } else {
      return [
        (
          name: teamColorName(context.l10n, 0),
          players: [
            for (final id in state.draftTeamAPlayerIds)
              state.playerById(id)?.name ?? id,
          ],
        ),
        (
          name: teamColorName(context.l10n, 1),
          players: [
            for (final id in state.draftTeamBPlayerIds)
              state.playerById(id)?.name ?? id,
          ],
        ),
      ];
    }
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.subtitle,
    required this.onBack,
    required this.onRestart,
    this.onShare,
    this.onQueueTap,
    this.queueTeamCount = 2,
    this.kicker,
  });

  final String subtitle;
  final VoidCallback onBack;
  final VoidCallback onRestart;
  final VoidCallback? onShare;
  final VoidCallback? onQueueTap;
  final int queueTeamCount;
  final String? kicker;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Semantics(
              label: context.l10n.drawBack,
              button: true,
              child: InkWell(
                onTap: onBack,
                borderRadius: BorderRadius.circular(22),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    minWidth: 44,
                    minHeight: 44,
                  ),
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
                    kicker?.toUpperCase() ?? subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.4,
                      color: colors.isDark ? colors.teamA : colors.muted,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    context.l10n.drawTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: kineticDisplay(colors, 28, italic: true),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: Semantics(
                button: true,
                label: 'Fila · $queueTeamCount times',
                child: InkWell(
                  key: const Key('btn_queue_shortcut'),
                  onTap:
                      onQueueTap ??
                      () {
                        GoRouter.maybeOf(context)?.push('/turma/fila');
                      },
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    height: 44,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: colors.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: colors.line,
                        width: colors.borderWidth,
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Flexible(
                          child: Text(
                            'Fila · $queueTeamCount times',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: colors.text,
                            ),
                          ),
                        ),
                        const SizedBox(width: 4),
                        Icon(
                          Icons.chevron_right_rounded,
                          size: 16,
                          color: colors.text,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Semantics(
              label: context.l10n.shareTeams,
              button: true,
              enabled: onShare != null,
              child: Tooltip(
                message: context.l10n.shareTeams,
                child: SizedBox(
                  width: 44,
                  height: 44,
                  child: Material(
                    color: colors.surface,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: BorderSide(
                        color: onShare != null
                            ? colors.line
                            : colors.line.withValues(alpha: 0.5),
                        width: colors.borderWidth,
                      ),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: onShare,
                      child: Icon(
                        Icons.share,
                        size: 20,
                        color: onShare != null
                            ? colors.text
                            : colors.muted.withValues(alpha: 0.4),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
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
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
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
            children: [
              Expanded(
                child: Column(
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
                    const SizedBox(height: 4),
                    Text(
                      state.seedFormatted,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: kineticDisplay(
                        colors,
                        30,
                        italic: false,
                      ).copyWith(letterSpacing: 2),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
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
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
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
                padding: const EdgeInsets.symmetric(horizontal: 12),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: colors.teamA,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: colors.isDark && !state.isDrawing
                      ? [
                          BoxShadow(
                            color: colors.teamA.withValues(alpha: 0.28),
                            blurRadius: 16,
                            offset: const Offset(0, 4),
                          ),
                        ]
                      : null,
                ),
                child: Text(
                  state.localizedDrawButtonLabel(context.l10n),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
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

class _FormatSelector extends StatelessWidget {
  const _FormatSelector({required this.state, required this.notifier});

  final DrawState state;
  final DrawNotifier notifier;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    const modes = ['6v6', '4v4', '2v2', 'Livre'];
    final isFree = state.formatMode == 'Livre';

    return Row(
      children: [
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: colors.line, width: colors.borderWidth),
            ),
            child: Row(
              children: [
                for (final mode in modes) ...[
                  Expanded(
                    child: Semantics(
                      button: true,
                      selected: state.formatMode == mode,
                      label: mode == '6v6'
                          ? '6'
                          : mode == '4v4'
                          ? '4'
                          : mode == '2v2'
                          ? '2'
                          : 'Livre',
                      child: InkWell(
                        key: Key(
                          mode == '6v6'
                              ? 'chip_players_6'
                              : mode == '4v4'
                              ? 'chip_players_4'
                              : mode == '2v2'
                              ? 'chip_players_2'
                              : 'chip_players_free',
                        ),
                        onTap: () => notifier.setFormat(mode),
                        borderRadius: BorderRadius.circular(9),
                        child: Container(
                          height: 44,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: state.formatMode == mode
                                ? colors.text
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(9),
                          ),
                          child: Text(
                            mode,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: state.formatMode == mode
                                  ? colors.bg
                                  : colors.muted,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        if (isFree) ...[
          const SizedBox(width: 6),
          Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: colors.line, width: colors.borderWidth),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Semantics(
                  button: true,
                  label: context.l10n.drawLessPlayers,
                  child: InkWell(
                    key: const Key('btn_dec_players'),
                    onTap: notifier.decrementFreePlayers,
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      width: 44,
                      height: 44,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: colors.surface2,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '−',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: colors.text,
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(
                  width: 38,
                  child: Text(
                    '${state.playersPerSide}v${state.playersPerSide}',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: displayFont,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: colors.text,
                    ),
                  ),
                ),
                Semantics(
                  button: true,
                  label: context.l10n.drawMorePlayers,
                  child: InkWell(
                    key: const Key('btn_inc_players'),
                    onTap: notifier.incrementFreePlayers,
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      width: 44,
                      height: 44,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: colors.surface2,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '+',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: colors.text,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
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
                border: Border.all(
                  color: colors.line,
                  width: colors.borderWidth,
                ),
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
            boxShadow: colors.isDark
                ? [
                    BoxShadow(
                      color: (isDone ? colors.success : activeColor).withValues(
                        alpha: 0.22,
                      ),
                      blurRadius: 14,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : null,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      isDone
                          ? context.l10n.drawTeamsComplete
                          : context.l10n.drawTurnOf(
                              (state.currentCaptainName ?? '').toUpperCase(),
                              teamName,
                            ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: colors.onTeam,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    isDone
                        ? '✓'
                        : '0:${state.draftSecondsLeft.toString().padLeft(2, '0')}',
                    style: kineticDisplay(
                      colors,
                      26,
                      color: colors.onTeam,
                      italic: false,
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

class _EquilibriumAndCoverageCard extends StatelessWidget {
  const _EquilibriumAndCoverageCard({required this.state});

  final DrawState state;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: colors.line, width: colors.borderWidth),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'TIME A',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.2,
                        color: colors.teamA,
                      ),
                    ),
                    Text(
                      '${state.probA}%',
                      style: kineticDisplay(colors, 34, italic: false),
                    ),
                  ],
                ),
              ),
              Column(
                children: [
                  Text(
                    'CHANCE\nDE VITÓRIA',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.2,
                      color: colors.muted,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    context.l10n.drawPredictedBalance,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: colors.muted,
                    ),
                  ),
                ],
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'TIME B',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.2,
                        color: colors.teamB,
                      ),
                    ),
                    Text(
                      '${state.probB}%',
                      style: kineticDisplay(colors, 34, italic: false),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: SizedBox(
              height: 12,
              child: Stack(
                children: [
                  Row(
                    children: [
                      Expanded(
                        flex: state.probA,
                        child: Container(color: colors.teamA),
                      ),
                      const SizedBox(width: 3),
                      Expanded(
                        flex: state.probB,
                        child: Container(color: colors.teamB),
                      ),
                    ],
                  ),
                  Align(
                    alignment: Alignment.center,
                    child: Container(
                      width: 2,
                      height: 16,
                      color: colors.text.withValues(alpha: 0.7),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Força ${state.strengthAFormatted} · Elo ${state.avgEloA}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: colors.muted,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Força ${state.strengthBFormatted} · Elo ${state.avgEloB}',
                  textAlign: TextAlign.end,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: colors.muted,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: _buildCoverageBadge(
                  state.hasSetterA,
                  state.coverageTextA,
                  colors,
                ),
              ),
              const SizedBox(width: 6),
              Flexible(
                child: _buildCoverageBadge(
                  state.hasSetterB,
                  state.coverageTextB,
                  colors,
                ),
              ),
            ],
          ),
          if (state.mode == DrawMode.liveDraw && state.teamCount > 2) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: colors.surface2,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                context.l10n.drawNSpread(state.completeTeamsSpreadFormatted),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: colors.muted,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildCoverageBadge(bool hasSetter, String text, VoleiColors colors) {
    final bg = hasSetter
        ? colors.success.withValues(alpha: 0.14)
        : colors.danger.withValues(alpha: 0.14);
    final fg = hasSetter ? colors.success : colors.danger;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: fg),
      ),
    );
  }
}

class _AntiHegemonyCard extends StatelessWidget {
  const _AntiHegemonyCard({
    required this.streak,
    required this.suggestion,
    required this.onApply,
  });

  final int streak;
  final ({DrawPlayerInfo a, DrawPlayerInfo b, int probAAfter}) suggestion;
  final VoidCallback onApply;

  String _positionLabel(PlayerPosition pos) {
    switch (pos) {
      case PlayerPosition.setter:
        return 'levantadores';
      case PlayerPosition.opposite:
        return 'opostos';
      case PlayerPosition.middle:
        return 'centrais';
      case PlayerPosition.outside:
        return 'ponteiros';
      case PlayerPosition.libero:
        return 'líberos';
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final samePos = suggestion.a.position == suggestion.b.position;
    final posSuffix = samePos
        ? ' (${_positionLabel(suggestion.a.position)})'
        : '';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: colors.isDark
            ? Color.alphaBlend(
                colors.warning.withValues(alpha: 0.12),
                colors.surface,
              )
            : colors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: colors.isDark
              ? colors.warning.withValues(alpha: 0.42)
              : colors.warning,
          width: colors.borderWidth,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'ANTI-HEGEMONIA · $streak VITÓRIAS SEGUIDAS',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.2,
                    color: colors.warning,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  'Trocar ${suggestion.a.name} ↔ ${suggestion.b.name}$posSuffix → ${suggestion.probAAfter}%',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: colors.text,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Semantics(
            button: true,
            label: context.l10n.drawApply,
            child: InkWell(
              key: const Key('btn_apply_hegemony'),
              onTap: onApply,
              borderRadius: BorderRadius.circular(12),
              child: Container(
                height: 44,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: colors.warning,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'Aplicar',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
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

class _HintText extends StatelessWidget {
  const _HintText({required this.state});

  final DrawState state;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final hasSelection =
        state.selectedPlayerAId != null || state.selectedPlayerBId != null;
    final text = hasSelection
        ? 'Agora toque em um jogador do outro time para trocar'
        : 'Toque em um jogador de cada time para trocar manualmente';

    return Text(
      text,
      style: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        color: colors.muted,
      ),
    );
  }
}

class _TeamsGrid extends StatelessWidget {
  const _TeamsGrid({required this.state, required this.notifier});

  final DrawState state;
  final DrawNotifier notifier;

  Color _teamColor(int index, VoleiColors colors) {
    final palette = [
      colors.teamA,
      colors.teamB,
      colors.success,
      colors.purple,
      colors.warning,
      colors.danger,
    ];
    return palette[index % palette.length];
  }

  String _teamName(int index, BuildContext context) {
    return teamColorName(context.l10n, index).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final teamCount = state.teamCount;

    final isTeamATurn =
        state.mode == DrawMode.captains && state.currentDraftTeam == 'A';
    final isTeamBTurn =
        state.mode == DrawMode.captains && state.currentDraftTeam == 'B';

    final rows = <Widget>[];
    for (var i = 0; i < teamCount; i += 2) {
      final team1Index = i;
      final team2Index = i + 1;

      final isTeam1Active =
          state.mode == DrawMode.captains &&
          (team1Index == 0 ? isTeamATurn : isTeamBTurn);
      final isTeam2Active =
          state.mode == DrawMode.captains &&
          (team2Index == 0 ? isTeamATurn : isTeamBTurn);

      final box1 = _TeamBox(
        teamName: _teamName(team1Index, context),
        teamColor: _teamColor(team1Index, colors),
        isActive: isTeam1Active,
        players: state.teamPlayers(team1Index),
        totalStrength: state.teamStrengthFormatted(team1Index),
        isIncomplete: state.isTeamIncomplete(team1Index),
        targetSize: state.playersPerSide,
        selectedPlayerId: team1Index == 0
            ? state.selectedPlayerAId
            : (team1Index == 1 ? state.selectedPlayerBId : null),
        onPlayerTap: team1Index == 0
            ? (id) => notifier.selectPlayerForSwap('A', id)
            : (team1Index == 1
                  ? (id) => notifier.selectPlayerForSwap('B', id)
                  : null),
      );

      Widget box2;
      if (team2Index < teamCount) {
        box2 = _TeamBox(
          teamName: _teamName(team2Index, context),
          teamColor: _teamColor(team2Index, colors),
          isActive: isTeam2Active,
          players: state.teamPlayers(team2Index),
          totalStrength: state.teamStrengthFormatted(team2Index),
          isIncomplete: state.isTeamIncomplete(team2Index),
          targetSize: state.playersPerSide,
          selectedPlayerId: team2Index == 0
              ? state.selectedPlayerAId
              : (team2Index == 1 ? state.selectedPlayerBId : null),
          onPlayerTap: team2Index == 0
              ? (id) => notifier.selectPlayerForSwap('A', id)
              : (team2Index == 1
                    ? (id) => notifier.selectPlayerForSwap('B', id)
                    : null),
        );
      } else {
        box2 = const SizedBox.shrink();
      }

      if (rows.isNotEmpty) {
        rows.add(const SizedBox(height: 8));
      }

      rows.add(
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: box1),
            const SizedBox(width: 8),
            Expanded(child: box2),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: rows,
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
    this.isIncomplete = false,
    this.targetSize = 6,
    this.selectedPlayerId,
    this.onPlayerTap,
  });

  final String teamName;
  final Color teamColor;
  final bool isActive;
  final List<DrawPlayerInfo> players;
  final String totalStrength;
  final bool isIncomplete;
  final int targetSize;
  final String? selectedPlayerId;
  final ValueChanged<String>? onPlayerTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final avgElo = players.isEmpty
        ? 0
        : (players.fold<int>(0, (acc, p) => acc + p.playerElo) / players.length)
              .round();

    return Container(
      constraints: const BoxConstraints(minHeight: 214),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: colors.isDark
            ? Color.alphaBlend(
                teamColor.withValues(alpha: 0.08),
                colors.surface,
              )
            : colors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isActive
              ? teamColor
              : (colors.isDark
                    ? teamColor.withValues(alpha: 0.30)
                    : colors.line),
          width: colors.borderWidth,
        ),
        boxShadow: isActive && colors.isDark
            ? [
                BoxShadow(
                  color: teamColor.withValues(alpha: 0.22),
                  blurRadius: 14,
                  offset: const Offset(0, 4),
                ),
              ]
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            height: 3,
            decoration: BoxDecoration(
              color: teamColor,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: teamColor,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  teamName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: kineticDisplay(
                    colors,
                    18,
                    color: teamColor,
                    italic: true,
                  ),
                ),
              ),
              if (isIncomplete) ...[
                const SizedBox(width: 4),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 5,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: colors.warning.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(
                      color: colors.warning.withValues(alpha: 0.4),
                      width: colors.borderWidth,
                    ),
                  ),
                  child: Text(
                    context.l10n.drawNIncomplete,
                    style: TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                      color: colors.warning,
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: Text(
                  '${players.length}/$targetSize · $totalStrength',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: colors.muted,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
              const SizedBox(width: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                decoration: BoxDecoration(
                  color: colors.surface2,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                    color: colors.line,
                    width: colors.borderWidth,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'ELO ',
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.6,
                        color: colors.muted,
                      ),
                    ),
                    Text(
                      players.isEmpty ? '—' : '$avgElo',
                      style: kineticDisplay(
                        colors,
                        14,
                        color: colors.text,
                        italic: false,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          for (final player in players)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: _PlayerRow(
                player: player,
                teamColor: teamColor,
                isSelected: player.id == selectedPlayerId,
                onTap: onPlayerTap != null
                    ? () => onPlayerTap!(player.id)
                    : null,
              ),
            ),
        ],
      ),
    );
  }
}

class _PlayerRow extends StatelessWidget {
  const _PlayerRow({
    required this.player,
    required this.teamColor,
    this.isSelected = false,
    this.onTap,
  });

  final DrawPlayerInfo player;
  final Color teamColor;
  final bool isSelected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Semantics(
      button: true,
      selected: isSelected,
      label: '${player.name}, ${player.position.label}',
      child: InkWell(
        key: Key('player_card_${player.id}'),
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          constraints: const BoxConstraints(minHeight: 46),
          padding: const EdgeInsets.fromLTRB(8, 4, 10, 4),
          decoration: BoxDecoration(
            color: isSelected
                ? Color.alphaBlend(
                    teamColor.withValues(alpha: colors.isDark ? 0.16 : 0.10),
                    colors.surface2,
                  )
                : colors.surface2,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected ? teamColor : colors.line,
              width: isSelected
                  ? math.max(1.5, colors.borderWidth)
                  : colors.borderWidth,
            ),
            boxShadow: isSelected && colors.isDark
                ? [
                    BoxShadow(
                      color: teamColor.withValues(alpha: 0.22),
                      blurRadius: 10,
                    ),
                  ]
                : null,
          ),
          child: Row(
            children: [
              Container(
                width: 4,
                height: 30,
                decoration: BoxDecoration(
                  color: teamColor,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      player.name,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: colors.text,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      '${player.position.label} · ${player.playerElo}',
                      style: TextStyle(fontSize: 11, color: colors.muted),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              Text(
                player.ratingFormatted,
                style: kineticDisplay(colors, 18, italic: false),
              ),
            ],
          ),
        ),
      ),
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
          padding: const EdgeInsets.symmetric(horizontal: 14),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: colors.teamA,
            borderRadius: BorderRadius.circular(14),
            boxShadow: colors.isDark
                ? [
                    BoxShadow(
                      color: colors.teamA.withValues(alpha: 0.28),
                      blurRadius: 16,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : null,
          ),
          child: Text(
            context.l10n.drawConfirmTeams,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: colors.onTeam,
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _handleConfirm(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final defaultPts = ref.read(settingsProvider).pointsPerSet;
    final defaultPreset = MatchRules(
      id: 'pelada_default',
      setsToWin: 1,
      pointsPerSet: defaultPts,
      tieBreakPoints: math.min(15, defaultPts),
      minLead: 2,
      playersPerSide: 6,
      libero: true,
      rotation: true,
    );
    final chosenPreset = await showModalBottomSheet<MatchRules>(
      context: context,
      builder: (sheetContext) {
        return SafeArea(
          child: ListView(
            shrinkWrap: true,
            children: [
              ListTile(
                key: const Key('preset_turma_default'),
                title: Text(l10n.settingsDefaultTurmaRules),
                subtitle: Text(l10n.matchPresetSummary(1, defaultPts)),
                onTap: () => Navigator.of(sheetContext).pop(defaultPreset),
              ),
              ...MatchRules.presets.map((preset) {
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
              }),
            ],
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
