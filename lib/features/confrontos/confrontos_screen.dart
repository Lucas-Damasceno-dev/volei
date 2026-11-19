import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../l10n/l10n.dart';
import '../../ui/widgets.dart';
import '../stats/stats_provider.dart';
import 'confrontos_provider.dart';
import 'confrontos_state.dart';
import 'fixtures.dart';

/// Tela pública de confrontos diretos e química de jogadores.
///
/// Reproduz fielmente o protótipo `docs/design/v2/Confrontos-v2.dc.html`:
/// - Aba Times: card de destaque (Laranja x Azul), barras proporcionais de vitórias,
///   métricas de sets, pontos/set e sequências, e lista de todos os confrontos.
/// - Aba Com e contra: seletor de jogadores, card de curiosidade e barras de
///   vitórias com melhores parceiros e rivais mais duros.
class ConfrontosScreen extends ConsumerWidget {
  const ConfrontosScreen({super.key, this.onBack});

  /// Callback opcional de retorno na navegação.
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final matchesAsync = ref.watch(allMatchesStreamProvider);
    if (matchesAsync.isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final endedMatches = ref.watch(endedMatchesProvider);
    if (endedMatches.isEmpty) {
      return Scaffold(
        body: UnderConstruction(
          kicker: context.l10n.confrontosKicker,
          title: context.l10n.confrontosEmptyTitle,
          message: context.l10n.confrontosEmptyMessage,
          illustration: 'assets/illustrations/empty_stats.svg',
          links: [(context.l10n.confrontosEmptyAction, AppRoutes.game)],
        ),
      );
    }

    final state = ref.watch(confrontosProvider);
    final notifier = ref.read(confrontosProvider.notifier);

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Header(onBack: onBack),
            const SizedBox(height: 10),
            Semantics(
              label: context.l10n.confrontosTabGroupLabel,
              child: VSegmented<ConfrontosTab>(
                options: [
                  (ConfrontosTab.teams, context.l10n.confrontosTabTeams),
                  (ConfrontosTab.players, context.l10n.confrontosTabPlayers),
                ],
                value: state.selectedTab,
                onChanged: notifier.selectTab,
              ),
            ),
            const SizedBox(height: 10),
            if (state.selectedTab == ConfrontosTab.teams)
              _TeamsView(state: state)
            else
              _PlayersView(state: state, onSelectPlayer: notifier.selectPlayer),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({this.onBack});

  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return Row(
      children: [
        Semantics(
          label: context.l10n.confrontosBack,
          button: true,
          child: InkWell(
            onTap:
                onBack ??
                () {
                  if (Navigator.canPop(context)) {
                    Navigator.pop(context);
                  }
                },
            borderRadius: BorderRadius.circular(22),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
              child: Icon(
                Icons.arrow_back_ios_new_rounded,
                size: 20,
                color: c.text,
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
                context.l10n.confrontosKicker,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.4,
                  color: c.muted,
                ),
              ),
              Text(
                context.l10n.confrontosTitle,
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
      ],
    );
  }
}

class _TeamsView extends StatelessWidget {
  const _TeamsView({required this.state});

  final ConfrontosState state;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final featured = state.featuredMatchup;
    if (featured == null || state.matchups.isEmpty) {
      return Container(
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: c.line, width: c.borderWidth),
        ),
        padding: const EdgeInsets.all(16),
        child: Text(
          context.l10n.confrontosTeamsEmpty,
          style: TextStyle(fontSize: 13, color: c.muted),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Card de destaque (Laranja x Azul)
        Container(
          decoration: BoxDecoration(
            color: c.surface,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: c.line, width: c.borderWidth),
          ),
          padding: const EdgeInsets.all(14),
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
                          featured.teamAName,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.2,
                            color: c.teamA,
                          ),
                        ),
                        Text(
                          '${featured.winsA}',
                          style: TextStyle(
                            fontFamily: displayFont,
                            fontSize: 64,
                            fontWeight: FontWeight.w800,
                            height: 0.9,
                            color: c.text,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    context.l10n.confrontosVictoriesInGames(
                      featured.totalGames,
                    ),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.0,
                      color: c.muted,
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          featured.teamBName,
                          textAlign: TextAlign.right,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.2,
                            color: c.teamB,
                          ),
                        ),
                        Text(
                          '${featured.winsB}',
                          textAlign: TextAlign.right,
                          style: TextStyle(
                            fontFamily: displayFont,
                            fontSize: 64,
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
              const SizedBox(height: 12),
              _ProportionalBar(
                winsA: featured.winsA,
                winsB: featured.winsB,
                colorA: c.teamA,
                colorB: c.teamB,
                height: 10,
                radius: 5,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _MetricBox(
                      value: featured.setsScore,
                      label: context.l10n.confrontosStatSets,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: _MetricBox(
                      value: featured.pointsPerSet,
                      label: context.l10n.confrontosStatPointsPerSet,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: _MetricBox(
                      value: '${featured.longestStreak}',
                      label: context.l10n.confrontosStatLongestStreak,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    Text(
                      context.l10n.confrontosLabelRecent,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.0,
                        color: c.muted,
                      ),
                    ),
                    const SizedBox(width: 8),
                    for (final result in featured.recentSets) ...[
                      _RecentBadge(result: result),
                      const SizedBox(width: 6),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Text(
          context.l10n.confrontosAllMatchupsHeader,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.4,
            color: c.muted,
          ),
        ),
        const SizedBox(height: 10),
        for (int i = 0; i < state.matchups.length; i++) ...[
          if (i > 0) const SizedBox(height: 8),
          _MatchupRow(matchup: state.matchups[i]),
        ],
      ],
    );
  }
}

class _MetricBox extends StatelessWidget {
  const _MetricBox({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return Container(
      decoration: BoxDecoration(
        color: c.surface2,
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
      alignment: Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            value,
            style: TextStyle(
              fontFamily: displayFont,
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: c.text,
              height: 1.1,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: c.muted,
            ),
          ),
        ],
      ),
    );
  }
}

class _RecentBadge extends StatelessWidget {
  const _RecentBadge({required this.result});

  final RecentSetResult result;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final teamColor = result.winner == MatchWinner.teamA ? c.teamA : c.teamB;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      decoration: BoxDecoration(
        color: teamColor.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: teamColor.withValues(alpha: 0.35),
          width: c.borderWidth,
        ),
      ),
      child: Text(
        result.score,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w800,
          color: teamColor,
        ),
      ),
    );
  }
}

class _MatchupRow extends StatelessWidget {
  const _MatchupRow({required this.matchup});

  final TeamMatchup matchup;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final colorA = matchup.teamAColor(c);
    final colorB = matchup.teamBColor(c);

    return Container(
      constraints: const BoxConstraints(minHeight: 52),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: c.line, width: c.borderWidth),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(shape: BoxShape.circle, color: colorA),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 64,
            child: Text(
              matchup.teamAName,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: c.text,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _ProportionalBar(
              winsA: matchup.winsA,
              winsB: matchup.winsB,
              colorA: colorA,
              colorB: colorB,
              height: 6,
              radius: 3,
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 64,
            child: Text(
              matchup.teamBName,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: c.text,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(shape: BoxShape.circle, color: colorB),
          ),
          const SizedBox(width: 10),
          SizedBox(
            width: 40,
            child: Text(
              matchup.scoreText,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontFamily: displayFont,
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: c.text,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PlayersView extends StatelessWidget {
  const _PlayersView({required this.state, required this.onSelectPlayer});

  final ConfrontosState state;
  final ValueChanged<String> onSelectPlayer;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final profile = state.currentProfile;
    if (profile == null) {
      return Container(
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: c.line, width: c.borderWidth),
        ),
        padding: const EdgeInsets.all(16),
        child: Text(
          context.l10n.confrontosPlayersEmpty,
          style: TextStyle(fontSize: 13, color: c.muted),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Seletor horizontal de jogadores (alvos >= 44 px)
        Semantics(
          label: context.l10n.confrontosPlayerGroupLabel,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final name in state.profiles.keys) ...[
                  _PlayerPill(
                    name: name,
                    isSelected: name == state.selectedPlayer,
                    onTap: () => onSelectPlayer(name),
                  ),
                  const SizedBox(width: 6),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        // Card de Curiosidade
        Container(
          decoration: BoxDecoration(
            color: c.warning.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: c.warning.withValues(alpha: 0.35),
              width: c.borderWidth,
            ),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.l10n.confrontosCuriosity,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.2,
                  color: c.warning,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                profile.curiosityFact,
                style: TextStyle(fontSize: 14, height: 1.35, color: c.text),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        // Melhores parceiros
        Text(
          context.l10n.confrontosBestPartnersHeader,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.4,
            color: c.success,
          ),
        ),
        const SizedBox(height: 8),
        if (profile.partners.isEmpty)
          Text(
            context.l10n.confrontosNoPartnersYet,
            style: TextStyle(fontSize: 13, color: c.muted),
          )
        else
          for (int i = 0; i < profile.partners.length; i++) ...[
            if (i > 0) const SizedBox(height: 6),
            _HeadToHeadRow(item: profile.partners[i], barColor: c.success),
          ],
        const SizedBox(height: 14),
        // Rivais mais duros
        Text(
          context.l10n.confrontosToughestRivalsHeader,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.4,
            color: c.danger,
          ),
        ),
        const SizedBox(height: 8),
        if (profile.rivals.isEmpty)
          Text(
            context.l10n.confrontosNoRivalsYet,
            style: TextStyle(fontSize: 13, color: c.muted),
          )
        else
          for (int i = 0; i < profile.rivals.length; i++) ...[
            if (i > 0) const SizedBox(height: 6),
            _HeadToHeadRow(item: profile.rivals[i], barColor: c.danger),
          ],
        const SizedBox(height: 12),
        // Rodapé explicativo
        Text(
          context.l10n.confrontosChemistryFootnote,
          style: TextStyle(fontSize: 11, height: 1.35, color: c.muted),
        ),
      ],
    );
  }
}

class _PlayerPill extends StatelessWidget {
  const _PlayerPill({
    required this.name,
    required this.isSelected,
    required this.onTap,
  });

  final String name;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return Semantics(
      button: true,
      selected: isSelected,
      label: name,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          constraints: const BoxConstraints(minHeight: 44, minWidth: 44),
          padding: const EdgeInsets.symmetric(horizontal: 14),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isSelected ? c.text : c.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isSelected ? c.text : c.line,
              width: c.borderWidth,
            ),
          ),
          child: Text(
            name,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: isSelected ? c.bg : c.text,
            ),
          ),
        ),
      ),
    );
  }
}

class _HeadToHeadRow extends StatelessWidget {
  const _HeadToHeadRow({required this.item, required this.barColor});

  final PlayerHeadToHeadItem item;
  final Color barColor;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 36),
      child: Row(
        children: [
          SizedBox(
            width: 72,
            child: Text(
              item.name,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: c.text,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Container(
              height: 8,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: c.line,
                borderRadius: BorderRadius.circular(4),
              ),
              child: FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: (item.winPercentage / 100.0).clamp(0.0, 1.0),
                child: Container(color: barColor),
              ),
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 44,
            child: Text(
              context.l10n.confrontosPercentage(item.winPercentage),
              textAlign: TextAlign.right,
              style: TextStyle(
                fontFamily: displayFont,
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: c.text,
              ),
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 46,
            child: Text(
              context.l10n.confrontosGamesCount(item.gamesCount),
              textAlign: TextAlign.right,
              style: TextStyle(fontSize: 11, color: c.muted),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProportionalBar extends StatelessWidget {
  const _ProportionalBar({
    required this.winsA,
    required this.winsB,
    required this.colorA,
    required this.colorB,
    required this.height,
    required this.radius,
  });

  final int winsA;
  final int winsB;
  final Color colorA;
  final Color colorB;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final total = winsA + winsB;
    return Container(
      height: height,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(radius)),
      child: total == 0
          ? Container(color: Colors.transparent)
          : winsA == 0
          ? Container(color: colorB)
          : winsB == 0
          ? Container(color: colorA)
          : Row(
              children: [
                Expanded(
                  flex: winsA,
                  child: Container(color: colorA),
                ),
                const SizedBox(width: 2),
                Expanded(
                  flex: winsB,
                  child: Container(color: colorB),
                ),
              ],
            ),
    );
  }
}
