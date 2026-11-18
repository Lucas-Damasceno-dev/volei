import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme.dart';
import '../../core/match/match.dart';
import '../../data/data.dart';
import '../../l10n/l10n.dart';
import '../../ui/widgets.dart';
import '../pelada/pelada_controller.dart';

/// Provider que observa a partida atualmente em andamento ou ativa no banco SQLite Drift.
final gameHubActiveMatchProvider = StreamProvider<MatchEntry?>((ref) {
  return ref.watch(matchRepositoryProvider).watchAllMatches().map((matches) {
    for (final m in matches) {
      final s = m.status.toLowerCase();
      if (s == 'em_andamento' ||
          s == 'ativa' ||
          s == 'active' ||
          s == 'pausada') {
        return m;
      }
    }
    return null;
  });
});

/// Provider que observa a sessão ativa da pelada.
final gameHubActiveSessionProvider = StreamProvider<PeladaSessionEntry?>((ref) {
  return ref.watch(peladaSessionRepositoryProvider).watchActiveSession();
});

MatchRules _parseHubMatchRules(String raw) {
  if (raw.trim().isEmpty) return const MatchRules();
  try {
    final decoded = jsonDecode(raw);
    if (decoded is Map<String, dynamic> && decoded.isNotEmpty) {
      return MatchRules.fromJson(decoded);
    }
    if (decoded is Map && decoded.isNotEmpty) {
      return MatchRules.fromJson(decoded.cast<String, dynamic>());
    }
  } catch (_) {}
  return const MatchRules();
}

/// Provider que observa os eventos da partida ativa e projeta o placar.
final gameHubMatchScoreProvider = StreamProvider.family<MatchScore, String>((
  ref,
  matchId,
) {
  final activeMatch = ref.watch(gameHubActiveMatchProvider).value;
  final rules = (activeMatch != null && activeMatch.id == matchId)
      ? _parseHubMatchRules(activeMatch.regras)
      : const MatchRules();
  return ref
      .watch(matchEventRepositoryProvider)
      .watchEvents(matchId)
      .map((events) => projectMatch(events, rules: rules));
});

/// Hub principal da aba Jogo ('/jogo') do shell.
///
/// Apresenta atalhos para scout/placar, gerenciamento da partida, fila e rotação,
/// espelhando o visual estruturado de [HomeScreen].
class GameHubScreen extends ConsumerWidget {
  const GameHubScreen({
    super.key,
    this.onScout,
    this.onManageMatch,
    this.onQueue,
    this.onRotation,
  });

  final VoidCallback? onScout;
  final VoidCallback? onManageMatch;
  final VoidCallback? onQueue;
  final VoidCallback? onRotation;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final l10n = context.l10n;
    final theme = Theme.of(context);

    final activeMatchAsync = ref.watch(gameHubActiveMatchProvider);
    final activeSessionAsync = ref.watch(gameHubActiveSessionProvider);

    final activeMatch = activeMatchAsync.value;
    final activeSession = activeSessionAsync.value;

    return Scaffold(
      backgroundColor: c.bg,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
          children: [
            // Cabeçalho da aba Jogo
            Text(
              l10n.gameHubKicker,
              style: theme.textTheme.headlineMedium?.copyWith(
                fontFamily: displayFont,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.0,
                color: c.text,
              ),
            ),
            const SizedBox(height: 16),

            // Card principal de partida / scout
            if (activeMatch != null)
              _buildActiveMatchCard(context, ref, l10n, activeMatch)
            else if (activeSession != null)
              _buildNextMatchCard(context, ref, l10n, activeSession)
            else if (activeMatchAsync.isLoading || activeSessionAsync.isLoading)
              const SizedBox.shrink()
            else
              _buildNoMatchCard(context, l10n),

            const SizedBox(height: 28),

            // Seção de Ações Rápidas
            SectionLabel(l10n.gameHubQuickLinksTitle),
            const SizedBox(height: 10),

            // Gerenciar partida
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: VCard(
                onTap: () {
                  if (onManageMatch != null) {
                    onManageMatch!();
                  } else {
                    context.go('/jogo/partida');
                  }
                },
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.gameHubManageMatch,
                        style: theme.textTheme.titleMedium,
                      ),
                    ),
                    const Icon(Icons.chevron_right),
                  ],
                ),
              ),
            ),

            // Fila
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: VCard(
                onTap: () {
                  if (onQueue != null) {
                    onQueue!();
                  } else {
                    context.go('/turma/fila');
                  }
                },
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.gameHubQueue,
                        style: theme.textTheme.titleMedium,
                      ),
                    ),
                    const Icon(Icons.chevron_right),
                  ],
                ),
              ),
            ),

            // Rotação
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: VCard(
                onTap: () {
                  if (onRotation != null) {
                    onRotation!();
                  } else {
                    context.go('/jogo/rotacao');
                  }
                },
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.gameHubRotation,
                        style: theme.textTheme.titleMedium,
                      ),
                    ),
                    const Icon(Icons.chevron_right),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNextMatchCard(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
    PeladaSessionEntry session,
  ) {
    final c = context.colors;
    final theme = Theme.of(context);

    final teams = PeladaSessionRepository.decodeTeams(session.teams);
    final queue = PeladaSessionRepository.decodeQueue(session.queue);
    final teamMap = {for (final t in teams) t.id: t.name};

    final teamA = queue.playing.isNotEmpty
        ? (teamMap[queue.playing[0]] ?? queue.playing[0])
        : '';
    final teamB = queue.playing.length > 1
        ? (teamMap[queue.playing[1]] ?? queue.playing[1])
        : '';

    Future<void> onStartNext() async {
      final matchId = await ref.read(peladaControllerProvider).startNextMatch();
      if (onScout != null) {
        onScout!();
      } else if (context.mounted && matchId != null) {
        GoRouter.maybeOf(context)?.go('/jogo/scout');
      }
    }

    return VCard(
      padding: const EdgeInsets.all(18),
      onTap: onStartNext,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  l10n.gameHubNextMatch(teamA, teamB),
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontFamily: displayFont,
                    fontWeight: FontWeight.w800,
                    color: c.text,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Material(
                color: c.teamA,
                borderRadius: BorderRadius.circular(8),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: onStartNext,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    child: Text(
                      l10n.gameHubNextStart,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: c.onTeam,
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

  Widget _buildNoMatchCard(BuildContext context, AppLocalizations l10n) {
    final c = context.colors;
    final theme = Theme.of(context);

    return VCard(
      padding: const EdgeInsets.all(18),
      onTap: () {
        if (onScout != null) {
          onScout!();
        } else {
          context.go('/jogo/scout');
        }
      },
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: c.teamA.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: c.teamA, width: c.borderWidth),
            ),
            alignment: Alignment.center,
            child: Icon(Icons.sports_volleyball, size: 24, color: c.teamA),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              l10n.gameHubMarkScore,
              style: theme.textTheme.titleLarge?.copyWith(
                fontFamily: displayFont,
                fontWeight: FontWeight.w800,
                color: c.text,
              ),
            ),
          ),
          const Icon(Icons.chevron_right),
        ],
      ),
    );
  }

  Widget _buildActiveMatchCard(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
    MatchEntry match,
  ) {
    final c = context.colors;

    final scoreAsync = ref.watch(gameHubMatchScoreProvider(match.id));
    final score = scoreAsync.value;
    final lastSet =
        (score != null && score.winner != null && score.sets.isNotEmpty)
        ? score.sets.last
        : null;
    final homeScore = lastSet?.home ?? score?.home ?? 0;
    final awayScore = lastSet?.away ?? score?.away ?? 0;

    String teamA = 'LARANJA';
    String teamB = 'AZUL';
    try {
      if (match.times.isNotEmpty) {
        final Map<String, dynamic> parsed =
            jsonDecode(match.times) as Map<String, dynamic>;
        if (parsed['home'] is String && (parsed['home'] as String).isNotEmpty) {
          teamA = parsed['home'] as String;
        }
        if (parsed['away'] is String && (parsed['away'] as String).isNotEmpty) {
          teamB = parsed['away'] as String;
        }
      }
    } catch (_) {}

    return VCard(
      padding: const EdgeInsets.all(18),
      onTap: () {
        if (onScout != null) {
          onScout!();
        } else {
          context.go('/jogo/scout');
        }
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                l10n.gameHubActiveMatch.toUpperCase(),
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.2,
                  color: c.teamA,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: c.teamA,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  l10n.gameHubContinue,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: c.onTeam,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Text(
                  teamA,
                  textAlign: TextAlign.end,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: c.teamA,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                '$homeScore - $awayScore',
                style: TextStyle(
                  fontFamily: displayFont,
                  fontSize: 32,
                  fontWeight: FontWeight.w800,
                  color: c.text,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  teamB,
                  textAlign: TextAlign.start,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: c.teamB,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
