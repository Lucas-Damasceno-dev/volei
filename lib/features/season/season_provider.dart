import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/match/match.dart';
import '../../core/match/teams.dart';
import '../../core/season/season.dart';
import '../../data/data.dart';

/// Ano da temporada exibida (sobrescrito nos testes).
final seasonYearProvider = Provider<int>((ref) => DateTime.now().year);

final _seasonMatchesProvider = StreamProvider<List<MatchEntry>>((ref) {
  return ref.watch(matchRepositoryProvider).watchAllMatches();
});

final _seasonPlayersProvider = StreamProvider<List<PlayerEntry>>((ref) {
  return ref.watch(playerRepositoryProvider).watchAllPlayers();
});

final _seasonAttendanceProvider = StreamProvider<Map<String, int>>((ref) {
  final year = ref.watch(seasonYearProvider);
  return ref
      .watch(attendanceRepositoryProvider)
      .watchConfirmedCountsInYear(year);
});

@immutable
class SeasonData {
  const SeasonData({
    required this.year,
    required this.ranking,
    required this.matches,
    required this.attendances,
  });

  final int year;
  final List<SeasonRow> ranking;
  final List<SeasonMatch> matches;
  final Map<String, int> attendances;

  List<Achievement> achievementsOf(String playerId) => achievementsFor(
    playerId,
    matches,
    attendances: attendances[playerId] ?? 0,
  );
}

/// Ranking e base das conquistas: partidas com resultado do ano corrente
/// (linhas sem data contam) + presenças confirmadas.
final seasonProvider = FutureProvider<SeasonData>((ref) async {
  final year = ref.watch(seasonYearProvider);
  final entries = await ref.watch(_seasonMatchesProvider.future);
  final players = await ref.watch(_seasonPlayersProvider.future);
  final attendances = await ref.watch(_seasonAttendanceProvider.future);
  final eventRepo = ref.read(matchEventRepositoryProvider);

  final matches = <SeasonMatch>[];
  for (final e in entries) {
    if (!MatchStatus.isFinishedWithResult(e.status)) continue;
    if (e.createdAt != null && e.createdAt!.year != year) continue;
    final events = await eventRepo.getEvents(e.id);
    final teams = MatchTeams.tryParse(e.times);
    matches.add(
      SeasonMatch(
        id: e.id,
        homeIds: teams.homePlayerIds,
        awayIds: teams.awayPlayerIds,
        events: events,
        winner: projectMatch(events, rules: _rules(e.regras)).leader,
        playedAt: e.createdAt,
      ),
    );
  }

  final seasonPlayers = [
    for (final p in players)
      SeasonPlayer(
        id: p.id,
        name: p.apelido.isNotEmpty ? p.apelido : p.nome,
        elo: p.elo,
      ),
  ];

  return SeasonData(
    year: year,
    ranking: seasonRanking(seasonPlayers, matches),
    matches: matches,
    attendances: attendances,
  );
});

/// Jogador cujas conquistas estão abertas (null = líder do ranking).
class SeasonSelectedPlayer extends Notifier<String?> {
  @override
  String? build() => null;

  void select(String id) => state = id;
}

final seasonSelectedPlayerProvider =
    NotifierProvider<SeasonSelectedPlayer, String?>(SeasonSelectedPlayer.new);

MatchRules _rules(String raw) {
  try {
    final decoded = jsonDecode(raw);
    if (decoded is Map && decoded.isNotEmpty) {
      return MatchRules.fromJson(decoded.cast<String, dynamic>());
    }
  } catch (_) {}
  return const MatchRules();
}
