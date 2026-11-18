import 'dart:convert';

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
    this.streakCount = 1,
  });

  final int gameNumber;
  final String text;
  final bool star;
  final String? winner;
  final String? loser;
  final int streakCount;

  String localizedText(AppLocalizations l10n) {
    if (winner != null && loser != null) {
      if (star) {
        return streakCount == 2
            ? l10n.queueMatchLogConsecutive(winner!, loser!)
            : l10n.queueV2MatchLogNConsecutive(winner!, loser!, streakCount);
      }
      return l10n.queueMatchLog(winner!, loser!);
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
    this.rules = MatchRules.pelada15,
    this.groupName,
    this.playerNames = const {},
    this.activeMatch,
  });

  final PeladaSessionEntry session;
  final QueueState queueState;
  final int gameNumber;
  final List<QueueTeam> teams;
  final Map<String, QueueTeam> teamMap;
  final List<QueueLogEntry> history;
  final MatchRules rules;
  final String? groupName;
  final Map<String, String> playerNames;
  final MatchEntry? activeMatch;

  QueueTeam getTeam(String id) {
    return teamMap[id] ??
        QueueTeam(
          id: id,
          name: id,
          letter: id.isNotEmpty ? id[0].toUpperCase() : '',
          colorSelector: (c) => c.text,
        );
  }
}

final _activeSessionProvider = StreamProvider<PeladaSessionEntry?>(
  (ref) => ref.watch(peladaSessionRepositoryProvider).watchActiveSession(),
);

final _allMatchesProvider = StreamProvider<List<MatchEntry>>(
  (ref) => ref.watch(matchRepositoryProvider).watchAllMatches(),
);

MatchRules _decodeMatchRules(String raw, {required MatchRules fallback}) {
  if (raw.trim().isEmpty) return fallback;
  try {
    final decoded = jsonDecode(raw);
    if (decoded is Map<String, dynamic> && decoded.isNotEmpty) {
      return MatchRules.fromJson(decoded);
    }
    if (decoded is Map && decoded.isNotEmpty) {
      return MatchRules.fromJson(decoded.cast<String, dynamic>());
    }
  } catch (_) {}
  return fallback;
}

/// Provider que observa a sessão ativa e suas partidas para projetar a fila em tempo real.
final queueProvider = FutureProvider<QueueFeatureState?>((ref) async {
  final session = await ref.watch(_activeSessionProvider.future);
  if (session == null) return null;
  final matches = await ref.watch(_allMatchesProvider.future);
  final players = await ref.watch(playerRepositoryProvider).getAllPlayers();
  final turmas = await ref.watch(turmaRepositoryProvider).getAllTurmas();
  return _buildQueueFeatureState(
    session: session,
    allMatches: matches,
    eventRepo: ref.watch(matchEventRepositoryProvider),
    groupName: turmas.isNotEmpty ? turmas.first.nome : null,
    playerNames: {
      for (final p in players) p.id: p.apelido.isNotEmpty ? p.apelido : p.nome,
    },
  );
});

Future<QueueFeatureState> _buildQueueFeatureState({
  required PeladaSessionEntry session,
  required List<MatchEntry> allMatches,
  required MatchEventRepository eventRepo,
  String? groupName,
  Map<String, String> playerNames = const {},
}) async {
  final decodedTeams = PeladaSessionRepository.decodeTeams(session.teams);
  final queueState = PeladaSessionRepository.decodeQueue(session.queue);
  final sessionRules = _decodeMatchRules(
    session.regras,
    fallback: MatchRules.pelada15,
  );

  final teams = <QueueTeam>[];
  for (var i = 0; i < decodedTeams.length; i++) {
    final t = decodedTeams[i];
    final letter = i < 26
        ? String.fromCharCode(65 + i)
        : (t.id.isNotEmpty ? t.id[0].toUpperCase() : '');
    teams.add(
      QueueTeam(
        id: t.id,
        name: t.name.isNotEmpty ? t.name : t.id,
        letter: letter,
        colorSelector: teamColorSelector(i),
        playerIds: t.playerIds,
      ),
    );
  }

  final teamMap = {for (final t in teams) t.id: t};

  // Identifica partida ativa (em andamento ou pausada)
  MatchEntry? activeMatch;
  for (final m in allMatches) {
    if (MatchStatus.isActive(m.status)) {
      activeMatch = m;
      break;
    }
  }

  // Identifica partidas encerradas da sessão (priorizando sessionId quando presente)
  final sessionMatches = <MatchEntry>[];
  for (final m in allMatches) {
    if (!MatchStatus.isFinishedWithResult(m.status)) continue;

    if (m.sessionId != null) {
      if (m.sessionId != session.id) continue;
    } else {
      final matchTeams = MatchTeams.tryParse(m.times);
      if (matchTeams.homeTeamId == null || matchTeams.homeTeamId!.isEmpty) {
        continue;
      }
      if (!teamMap.containsKey(matchTeams.homeTeamId)) {
        continue;
      }
    }

    sessionMatches.add(m);
  }

  // Ordena cronologicamente com desempate determinístico por id (createdAt no SQLite tem precisão de 1s).
  final chronological = List<MatchEntry>.of(sessionMatches)
    ..sort((a, b) {
      final ca = a.createdAt;
      final cb = b.createdAt;
      if (ca != null && cb != null) {
        final cmp = ca.compareTo(cb);
        if (cmp != 0) return cmp;
      }
      final ia = int.tryParse(a.id);
      final ib = int.tryParse(b.id);
      if (ia != null && ib != null) {
        return ia.compareTo(ib);
      }
      return a.id.compareTo(b.id);
    });

  final entries = <QueueLogEntry>[];
  final streaks = <String, int>{};

  for (var i = 0; i < chronological.length; i++) {
    final match = chronological[i];
    final matchTeams = MatchTeams.tryParse(match.times);
    final homeId = matchTeams.homeTeamId ?? '';
    final awayId = matchTeams.awayTeamId ?? '';
    final homeTeam = teamMap[homeId];
    final awayTeam = teamMap[awayId];

    final homeName = homeTeam?.name ?? matchTeams.homeName;
    final awayName = awayTeam?.name ?? matchTeams.awayName;

    final matchRules = _decodeMatchRules(match.regras, fallback: sessionRules);
    final events = await eventRepo.getEvents(match.id);
    Side winnerSide = Side.home;

    if (events.isNotEmpty) {
      final score = projectMatch(events, rules: matchRules);
      if (score.winner != null) {
        winnerSide = score.winner!;
      } else if (score.setsHome != score.setsAway) {
        winnerSide = score.setsHome > score.setsAway ? Side.home : Side.away;
      } else if (score.home != score.away) {
        winnerSide = score.home > score.away ? Side.home : Side.away;
      }
    }

    final winnerId = winnerSide == Side.home ? homeId : awayId;
    final loserId = winnerSide == Side.home ? awayId : homeId;
    final winnerName = winnerSide == Side.home ? homeName : awayName;
    final loserName = winnerSide == Side.home ? awayName : homeName;

    final nextStreak = (streaks[winnerId] ?? 0) + 1;
    streaks[loserId] = 0;

    final winsToRest = queueState.winsToRest;
    final canRest = winsToRest > 0 && teams.length >= 4;
    final bool star = winsToRest > 0 && nextStreak == winsToRest;

    if (canRest && nextStreak >= winsToRest) {
      streaks[winnerId] = 0;
    } else {
      streaks[winnerId] = nextStreak;
    }

    entries.add(
      QueueLogEntry(
        gameNumber: i + 1,
        text: '$winnerName × $loserName',
        star: star,
        winner: winnerName,
        loser: loserName,
        streakCount: nextStreak,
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
    rules: sessionRules,
    groupName: groupName,
    playerNames: playerNames,
    activeMatch: activeMatch,
  );
}
