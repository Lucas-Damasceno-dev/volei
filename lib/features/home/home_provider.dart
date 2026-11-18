import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/match/match.dart';
import '../../core/match/teams.dart';
import '../../core/mvp/mvp.dart';
import '../../data/data.dart';

/// Dados do alerta de hegemonia quando um time atinge sequência >= 3 na sessão ativa.
@immutable
class HomeHegemonyAlert {
  const HomeHegemonyAlert({required this.teamName, required this.streak});

  final String teamName;
  final int streak;
}

/// Resumo da última partida finalizada com placar projetado por sets.
@immutable
class HomeLastMatchSummary {
  const HomeLastMatchSummary({
    required this.match,
    required this.homeName,
    required this.awayName,
    required this.score,
    this.mvp,
  });

  final MatchEntry match;
  final String homeName;
  final String awayName;
  final MatchScore score;

  /// MVP eleito pelos toques de scout (null sem scout por jogador).
  final MvpResult? mvp;
}

/// Sessão de pelada ativa no banco.
final homeActiveSessionProvider = StreamProvider<PeladaSessionEntry?>((ref) {
  return ref.watch(peladaSessionRepositoryProvider).watchActiveSession();
});

/// Alerta de hegemonia derivado da sessão ativa (null se sem sessão ou streak < 3).
final homeHegemonyProvider = Provider<HomeHegemonyAlert?>((ref) {
  final session = ref.watch(homeActiveSessionProvider).asData?.value;
  if (session == null) return null;

  try {
    final queue = PeladaSessionRepository.decodeQueue(session.queue);
    final teams = PeladaSessionRepository.decodeTeams(session.teams);
    final teamNames = <String, String>{
      for (final t in teams)
        if (t.id.isNotEmpty && t.name.trim().isNotEmpty) t.id: t.name.trim(),
    };

    final candidateIds = <String>{
      ...teams.map((t) => t.id),
      ...queue.playing,
      ...queue.waiting,
      if (queue.resting != null) queue.resting!,
      ...queue.streak.keys,
    }..removeWhere((id) => id.isEmpty);

    String? bestTeamId;
    var bestStreak = 0;
    for (final id in candidateIds) {
      final s = queue.streakOf(id);
      if (s > bestStreak) {
        bestStreak = s;
        bestTeamId = id;
      }
    }

    if (bestTeamId == null || bestStreak < 3) return null;
    final resolvedName = teamNames[bestTeamId] ?? bestTeamId;
    return HomeHegemonyAlert(teamName: resolvedName, streak: bestStreak);
  } catch (_) {
    return null;
  }
});

/// Stream de todas as partidas cadastradas (ordenadas por createdAt desc).
final homeAllMatchesProvider = StreamProvider<List<MatchEntry>>((ref) {
  return ref.watch(matchRepositoryProvider).watchAllMatches();
});

/// Stream dos eventos de rali de uma partida específica.
final homeMatchEventsProvider = StreamProvider.family<List<MatchEvent>, String>(
  (ref, matchId) {
    return ref.watch(matchEventRepositoryProvider).watchEvents(matchId);
  },
);

/// Última partida com status `finalizada` e placar projetado via [projectMatch].
final homeLastFinishedMatchProvider = Provider<HomeLastMatchSummary?>((ref) {
  final matches = ref.watch(homeAllMatchesProvider).asData?.value;
  if (matches == null || matches.isEmpty) return null;

  MatchEntry? lastFinished;
  for (final m in matches) {
    if (MatchStatus.isFinishedWithResult(m.status)) {
      lastFinished = m;
      break;
    }
  }
  if (lastFinished == null) return null;

  final eventsAsync = ref.watch(homeMatchEventsProvider(lastFinished.id));
  final events = eventsAsync.asData?.value ?? const <MatchEvent>[];
  final rules = _tryParseRules(lastFinished.regras);
  final (homeName, awayName) = _tryParseTeamNames(lastFinished.times);
  final score = projectMatch(events, rules: rules);
  final teams = MatchTeams.tryParse(lastFinished.times);
  final winnerIds = switch (score.leader) {
    Side.home => teams.homePlayerIds.toSet(),
    Side.away => teams.awayPlayerIds.toSet(),
    null => const <String>{},
  };

  return HomeLastMatchSummary(
    match: lastFinished,
    homeName: homeName,
    awayName: awayName,
    score: score,
    mvp: electMvp(events, winnerIds: winnerIds),
  );
});

/// Eficiência de ataque agregada (`%`) das partidas encerradas com toques de scout.
/// Retorna `null` quando ainda não há toques de ataque gravados.
final homeAttackEfficiencyProvider = Provider<String?>((ref) {
  final matches = ref.watch(homeAllMatchesProvider).asData?.value;
  if (matches == null || matches.isEmpty) return null;

  var kills = 0;
  var errors = 0;
  var total = 0;

  for (final m in matches) {
    if (!MatchStatus.isEndedOrSaved(m.status)) continue;
    final events = ref.watch(homeMatchEventsProvider(m.id)).asData?.value;
    if (events == null || events.isEmpty) continue;
    for (final e in effectiveRallies(events)) {
      for (final t in e.touches) {
        if (t.skill == 'attack') {
          total++;
          if (t.quality == '#') kills++;
          if (t.quality == '=') errors++;
        }
      }
    }
  }

  if (total == 0) return null;
  final pct = (((kills - errors) / total) * 100).round();
  return '$pct%';
});

/// Quantidade de treinos customizados salvos no banco Drift.
final homeWorkoutsCountProvider = StreamProvider<int>((ref) {
  return ref
      .watch(drillRepositoryProvider)
      .watchAllDrills()
      .map((drills) => drills.length);
});

/// Calcula o formato `NxN` da pelada a partir da sessão ativa ou capacidade da turma.
String resolvePeladaFormat(TurmaEntry turma, PeladaSessionEntry? session) {
  if (session != null && session.regras.trim().isNotEmpty) {
    try {
      final decoded = jsonDecode(session.regras);
      if (decoded is Map && decoded['playersPerSide'] is num) {
        final n = (decoded['playersPerSide'] as num).toInt();
        if (n > 0) return '${n}x$n';
      }
    } catch (_) {}
  }
  if (turma.capacity <= 4) return '2x2';
  if (turma.capacity == 8) return '4x4';
  return '6x6';
}

MatchRules _tryParseRules(String raw) {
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

(String, String) _tryParseTeamNames(String raw) {
  if (raw.trim().isEmpty) return ('', '');
  try {
    final decoded = jsonDecode(raw);
    if (decoded is Map) {
      final h = decoded['home'];
      final a = decoded['away'];
      final home = h is String ? h.trim() : '';
      final away = a is String ? a.trim() : '';
      return (home, away);
    }
  } catch (_) {}
  return ('', '');
}
