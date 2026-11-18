/// Temporada: ranking dos jogadores e conquistas desbloqueadas.
///
/// Tudo é derivado das partidas encerradas (log de eventos + elencos) e das
/// presenças confirmadas — nada é persistido à parte.
///
/// Domínio puro: sem dependência de Flutter.
library;

import '../match/match.dart';
import '../mvp/mvp.dart';

/// Partida encerrada da temporada, já com o lado vencedor resolvido.
class SeasonMatch {
  const SeasonMatch({
    required this.id,
    required this.homeIds,
    required this.awayIds,
    required this.events,
    this.winner,
    this.playedAt,
  });

  final String id;
  final List<String> homeIds;
  final List<String> awayIds;
  final List<MatchEvent> events;
  final Side? winner;
  final DateTime? playedAt;

  Side? sideOf(String playerId) {
    if (homeIds.contains(playerId)) return Side.home;
    if (awayIds.contains(playerId)) return Side.away;
    return null;
  }

  List<String> idsOf(Side side) => side == Side.home ? homeIds : awayIds;
}

class SeasonPlayer {
  const SeasonPlayer({required this.id, required this.name, this.elo = 1200});

  final String id;
  final String name;
  final double elo;
}

class SeasonRow {
  const SeasonRow({
    required this.playerId,
    required this.name,
    required this.elo,
    required this.games,
    required this.wins,
    required this.mvps,
  });

  final String playerId;
  final String name;
  final double elo;
  final int games;
  final int wins;
  final int mvps;

  /// Aproveitamento em % (0 sem jogos).
  int get winRate => games == 0 ? 0 : (wins * 100 / games).round();
}

/// Conquistas; o `name` casa com o SVG em `assets/badges/<name>.svg`.
enum AchievementId {
  firstGame('first_game', 1),
  mvp('mvp', 1),
  streak('streak', 3),
  ace('ace', 5),
  wall('wall', 5),
  goldenLibero('golden_libero', 20),
  dreamDuo('dream_duo', 5),
  attendance('attendance', 10);

  const AchievementId(this.asset, this.target);

  final String asset;
  final int target;
}

class Achievement {
  const Achievement(this.id, this.progress);

  final AchievementId id;
  final int progress;

  bool get unlocked => progress >= id.target;
}

/// Partidas em ordem cronológica (sem data vão para o início, por id).
List<SeasonMatch> _chronological(List<SeasonMatch> matches) =>
    List.of(matches)..sort((a, b) {
      final da = a.playedAt, db = b.playedAt;
      if (da != null && db != null && da != db) return da.compareTo(db);
      if (da == null && db != null) return -1;
      if (da != null && db == null) return 1;
      return a.id.compareTo(b.id);
    });

/// MVP de cada partida, por id da partida.
Map<String, String> mvpByMatch(List<SeasonMatch> matches) => {
  for (final m in matches)
    if (electMvp(
          m.events,
          winnerIds: m.winner == null ? const {} : m.idsOf(m.winner!).toSet(),
        )
        case final mvp?)
      m.id: mvp.playerId,
};

/// Ranking da temporada: Elo desc, depois vitórias, MVPs e nome.
/// Só entra quem jogou ao menos uma partida da temporada.
List<SeasonRow> seasonRanking(
  List<SeasonPlayer> players,
  List<SeasonMatch> matches,
) {
  final mvps = mvpByMatch(matches);
  final rows = <SeasonRow>[];
  for (final p in players) {
    var games = 0, wins = 0;
    for (final m in matches) {
      final side = m.sideOf(p.id);
      if (side == null) continue;
      games++;
      if (m.winner == side) wins++;
    }
    if (games == 0) continue;
    rows.add(
      SeasonRow(
        playerId: p.id,
        name: p.name,
        elo: p.elo,
        games: games,
        wins: wins,
        mvps: mvps.values.where((id) => id == p.id).length,
      ),
    );
  }
  rows.sort((a, b) {
    final byElo = b.elo.compareTo(a.elo);
    if (byElo != 0) return byElo;
    final byWins = b.wins.compareTo(a.wins);
    if (byWins != 0) return byWins;
    final byMvps = b.mvps.compareTo(a.mvps);
    if (byMvps != 0) return byMvps;
    return a.name.compareTo(b.name);
  });
  return rows;
}

/// Progresso de todas as conquistas de [playerId], na ordem de [AchievementId].
List<Achievement> achievementsFor(
  String playerId,
  List<SeasonMatch> matches, {
  int attendances = 0,
}) {
  final mvps = mvpByMatch(matches);
  var games = 0, streak = 0, bestStreak = 0;
  var aces = 0, blocks = 0, digs = 0;
  final winsWith = <String, int>{};

  for (final m in _chronological(matches)) {
    final side = m.sideOf(playerId);
    if (side == null) continue;
    games++;
    if (m.winner == side) {
      streak++;
      for (final mate in m.idsOf(side)) {
        if (mate != playerId) winsWith[mate] = (winsWith[mate] ?? 0) + 1;
      }
    } else {
      streak = 0;
    }
    if (streak > bestStreak) bestStreak = streak;

    for (final rally in effectiveRallies(m.events)) {
      for (final t in rally.touches) {
        if (t.playerId != playerId || t.quality != '#') continue;
        switch (t.skill) {
          case 'serve':
            aces++;
          case 'block':
            blocks++;
          case 'reception' || 'dig':
            digs++;
        }
      }
    }
  }

  final bestDuo = winsWith.values.fold(0, (a, b) => a > b ? a : b);
  int progressOf(AchievementId id) => switch (id) {
    AchievementId.firstGame => games,
    AchievementId.mvp => mvps.values.where((p) => p == playerId).length,
    AchievementId.streak => bestStreak,
    AchievementId.ace => aces,
    AchievementId.wall => blocks,
    AchievementId.goldenLibero => digs,
    AchievementId.dreamDuo => bestDuo,
    AchievementId.attendance => attendances,
  };

  return [
    for (final id in AchievementId.values) Achievement(id, progressOf(id)),
  ];
}
