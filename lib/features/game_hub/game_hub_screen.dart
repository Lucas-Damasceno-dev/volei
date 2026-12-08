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
      if (MatchStatus.isActive(m.status)) {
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
            // Cabeçalho Kinetic da aba Jogo
            Row(
              children: [
                Container(
                  width: 3,
                  height: 22,
                  decoration: BoxDecoration(
                    color: c.teamA,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    l10n.gameHubKicker,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: kineticDisplay(c, 28, italic: true),
                  ),
                ),
              ],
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
            _buildShortcutCard(
              context: context,
              theme: theme,
              label: l10n.gameHubManageMatch,
              icon: Icons.tune_rounded,
              accent: c.teamA,
              onTap: () {
                if (onManageMatch != null) {
                  onManageMatch!();
                } else {
                  context.go('/jogo/partida');
                }
              },
            ),

            // Fila
            _buildShortcutCard(
              context: context,
              theme: theme,
              label: l10n.gameHubQueue,
              icon: Icons.format_list_numbered_rounded,
              accent: c.teamB,
              onTap: () {
                if (onQueue != null) {
                  onQueue!();
                } else {
                  context.go('/turma/fila');
                }
              },
            ),

            // Rotação
            _buildShortcutCard(
              context: context,
              theme: theme,
              label: l10n.gameHubRotation,
              icon: Icons.rotate_right_rounded,
              accent: c.success,
              onTap: () {
                if (onRotation != null) {
                  onRotation!();
                } else {
                  context.go('/jogo/rotacao');
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildShortcutCard({
    required BuildContext context,
    required ThemeData theme,
    required String label,
    required IconData icon,
    required Color accent,
    required VoidCallback onTap,
  }) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: VCard(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        onTap: onTap,
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: accent.withValues(alpha: c.isDark ? 0.14 : 0.10),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: accent.withValues(alpha: c.isDark ? 0.30 : 0.45),
                  width: c.borderWidth,
                ),
              ),
              alignment: Alignment.center,
              child: Icon(icon, size: 20, color: accent),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleMedium,
              ),
            ),
            const SizedBox(width: 8),
            Icon(Icons.chevron_right_rounded, size: 20, color: c.muted),
          ],
        ),
      ),
    );
  }

  Widget _buildHeroCard({
    required BuildContext context,
    required VoidCallback onTap,
    required Widget child,
  }) {
    final c = context.colors;
    return Container(
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: c.isDark ? c.teamA.withValues(alpha: 0.30) : c.line,
          width: c.borderWidth,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22 - c.borderWidth),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onTap,
            child: Stack(
              children: [
                const Positioned.fill(child: CourtLinesBackdrop()),
                Padding(padding: const EdgeInsets.all(18), child: child),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeroCta({
    required VoleiColors c,
    required String label,
    required VoidCallback onTap,
  }) {
    return Container(
      height: 46,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        boxShadow: c.isDark
            ? [
                BoxShadow(
                  color: c.teamA.withValues(alpha: 0.25),
                  blurRadius: 16,
                  offset: const Offset(0, 4),
                ),
              ]
            : null,
      ),
      child: Material(
        color: c.teamA,
        borderRadius: BorderRadius.circular(14),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Center(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: c.onTeam,
                ),
              ),
            ),
          ),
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

    return _buildHeroCard(
      context: context,
      onTap: onStartNext,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 3,
                height: 16,
                decoration: BoxDecoration(
                  color: c.teamA,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.gameHubNextMatch(teamA, teamB),
                  style: kineticDisplay(c, 22, italic: true),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _buildHeroCta(c: c, label: l10n.gameHubNextStart, onTap: onStartNext),
        ],
      ),
    );
  }

  Widget _buildNoMatchCard(BuildContext context, AppLocalizations l10n) {
    final c = context.colors;

    void openScout() {
      if (onScout != null) {
        onScout!();
      } else {
        context.go('/jogo/scout');
      }
    }

    return _buildHeroCard(
      context: context,
      onTap: openScout,
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: c.teamA.withValues(alpha: c.isDark ? 0.16 : 0.10),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: c.teamA.withValues(alpha: c.isDark ? 0.35 : 0.50),
                width: c.borderWidth,
              ),
            ),
            alignment: Alignment.center,
            child: Icon(Icons.sports_volleyball, size: 24, color: c.teamA),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 24,
                  height: 3,
                  decoration: BoxDecoration(
                    color: c.teamA,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  l10n.gameHubMarkScore,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: kineticDisplay(c, 26, italic: true),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: c.teamA,
              borderRadius: BorderRadius.circular(14),
              boxShadow: c.isDark
                  ? [
                      BoxShadow(
                        color: c.teamA.withValues(alpha: 0.25),
                        blurRadius: 14,
                        offset: const Offset(0, 4),
                      ),
                    ]
                  : null,
            ),
            alignment: Alignment.center,
            child: Icon(Icons.play_arrow_rounded, size: 24, color: c.onTeam),
          ),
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

    void openScout() {
      if (onScout != null) {
        onScout!();
      } else {
        context.go('/jogo/scout');
      }
    }

    return _buildHeroCard(
      context: context,
      onTap: openScout,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 3,
                height: 14,
                decoration: BoxDecoration(
                  color: c.teamA,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(
                  color: c.teamA,
                  shape: BoxShape.circle,
                  boxShadow: c.isDark
                      ? [
                          BoxShadow(
                            color: c.teamA.withValues(alpha: 0.55),
                            blurRadius: 8,
                          ),
                        ]
                      : null,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  l10n.gameHubActiveMatch.toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.2,
                    color: c.teamA,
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
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: c.teamA,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: c.isDark ? c.bg.withValues(alpha: 0.55) : c.surface2,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: c.line, width: c.borderWidth),
                ),
                child: Text(
                  '$homeScore - $awayScore',
                  style: kineticDisplay(
                    c,
                    32,
                    glowColor: c.teamA,
                    italic: false,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  teamB,
                  textAlign: TextAlign.start,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: c.teamB,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _buildHeroCta(c: c, label: l10n.gameHubContinue, onTap: openScout),
        ],
      ),
    );
  }
}
