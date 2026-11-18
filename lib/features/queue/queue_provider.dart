import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/match/match.dart';
import '../../core/match/teams.dart';
import '../../core/queue/queue.dart';
import '../../data/database/app_database.dart';
import '../../data/providers.dart';
import '../../data/repositories/match_event_repository.dart';
import '../../data/repositories/pelada_session_repository.dart';
import '../../l10n/l10n.dart';
import 'fixtures.dart';

/// Entrada de histórico de partida na fila.
@immutable
class QueueLogEntry {
  const QueueLogEntry({
    required this.gameNumber,
    required this.text,
    required this.star,
    this.winner,
    this.loser,
  });

  final int gameNumber;
  final String text;
  final bool star;
  final String? winner;
  final String? loser;

  String localizedText(AppLocalizations l10n) {
    if (winner != null && loser != null) {
      return star
          ? l10n.queueMatchLogConsecutive(winner!, loser!)
          : l10n.queueMatchLog(winner!, loser!);
    }
    return text;
  }
}

/// Estado da tela de fila derivado da sessão ativa e partidas da pelada.
@immutable
class QueueFeatureState {
  const QueueFeatureState({
    required this.session,
    required this.queueState,
    required this.gameNumber,
    required this.teams,
    required this.teamMap,
    required this.history,
    this.playerNames = const {},
    this.activeMatch,
  });

  final PeladaSessionEntry session;
  final QueueState queueState;
  final int gameNumber;
  final List<QueueTeam> teams;
  final Map<String, QueueTeam> teamMap;
  final List<QueueLogEntry> history;
  final Map<String, String> playerNames;
  final MatchEntry? activeMatch;

  QueueTeam getTeam(String id) {
    return teamMap[id] ??
        QueueTeam(id: id, name: id, colorSelector: (c) => c.text);
  }
}

final _activeSessionProvider = StreamProvider<PeladaSessionEntry?>(
  (ref) => ref.watch(peladaSessionRepositoryProvider).watchActiveSession(),
);

final _allMatchesProvider = StreamProvider<List<MatchEntry>>(
  (ref) => ref.watch(matchRepositoryProvider).watchAllMatches(),
);

/// Provider que observa a sessão ativa e suas partidas para projetar a fila em tempo real.
final queueProvider = FutureProvider<QueueFeatureState?>((ref) async {
  final session = await ref.watch(_activeSessionProvider.future);
  if (session == null) return null;
  final matches = await ref.watch(_allMatchesProvider.future);
  final players = await ref.watch(playerRepositoryProvider).getAllPlayers();
  return _buildQueueFeatureState(
    session: session,
    allMatches: matches,
    eventRepo: ref.watch(matchEventRepositoryProvider),
    playerNames: {
      for (final p in players) p.id: p.apelido.isNotEmpty ? p.apelido : p.nome,
    },
  );
});

Future<QueueFeatureState> _buildQueueFeatureState({
  required PeladaSessionEntry session,
  required List<MatchEntry> allMatches,
  required MatchEventRepository eventRepo,
  Map<String, String> playerNames = const {},
}) async {
  final decodedTeams = PeladaSessionRepository.decodeTeams(session.teams);
  final queueState = PeladaSessionRepository.decodeQueue(session.queue);

  final teams = <QueueTeam>[];
  for (var i = 0; i < decodedTeams.length; i++) {
    final t = decodedTeams[i];
    teams.add(
      QueueTeam(
        id: t.id,
        name: t.name.isNotEmpty ? t.name : t.id,
        colorSelector: teamColorSelector(i),
        playerIds: t.playerIds,
      ),
    );
  }

  final teamMap = {for (final t in teams) t.id: t};

  // Identifica partida ativa (em andamento ou pausada)
  MatchEntry? activeMatch;
  for (final m in allMatches) {
    final s = m.status.toLowerCase().trim();
    if (s == 'em_andamento' ||
        s == 'ativa' ||
        s == 'active' ||
        s == 'pausada') {
      activeMatch = m;
      break;
    }
  }

  // Identifica partidas encerradas da sessão
  final sessionMatches = <MatchEntry>[];
  for (final m in allMatches) {
    final s = m.status.toLowerCase().trim();
    if (s != 'finalizada') continue;

    final matchTeams = MatchTeams.tryParse(m.times);
    if (matchTeams.homeTeamId == null || matchTeams.homeTeamId!.isEmpty) {
      continue;
    }
    if (!teamMap.containsKey(matchTeams.homeTeamId)) {
      continue;
    }

    sessionMatches.add(m);
  }

  // allMatches vem em ordem decrescente de createdAt. Inverte para ordem cronológica.
  final chronological = sessionMatches.reversed.toList();
  final entries = <QueueLogEntry>[];
  String? previousWinner;

  for (var i = 0; i < chronological.length; i++) {
    final match = chronological[i];
    final matchTeams = MatchTeams.tryParse(match.times);
    final homeTeam = teamMap[matchTeams.homeTeamId];
    final awayTeam = teamMap[matchTeams.awayTeamId];

    final homeName = homeTeam?.name ?? matchTeams.homeName;
    final awayName = awayTeam?.name ?? matchTeams.awayName;

    final events = await eventRepo.getEvents(match.id);
    String winnerName = homeName;
    String loserName = awayName;

    if (events.isNotEmpty) {
      final score = projectMatch(events);
      if (score.winner == Side.away ||
          score.setsAway > score.setsHome ||
          (score.setsAway == score.setsHome && score.away > score.home)) {
        winnerName = awayName;
        loserName = homeName;
      }
    }

    final bool star = previousWinner != null && previousWinner == winnerName;
    previousWinner = winnerName;

    entries.add(
      QueueLogEntry(
        gameNumber: i + 1,
        text: '$winnerName × $loserName',
        star: star,
        winner: winnerName,
        loser: loserName,
      ),
    );
  }

  // Mais recentes primeiro, até 6
  final history = entries.reversed.take(6).toList();

  return QueueFeatureState(
    session: session,
    queueState: queueState,
    gameNumber: session.gameNumber,
    teams: teams,
    teamMap: teamMap,
    history: history,
    playerNames: playerNames,
    activeMatch: activeMatch,
  );
}
