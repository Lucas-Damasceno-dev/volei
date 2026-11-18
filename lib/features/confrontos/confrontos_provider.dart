import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import '../../core/match/match.dart';
import '../../core/match/teams.dart';
import '../../data/database/app_database.dart';
import '../../data/session.dart';
import '../stats/stats_provider.dart';
import 'confrontos_state.dart';
import 'fixtures.dart';

/// Gerenciador de estado para a tela de confrontos conectado ao banco Drift.
class ConfrontosNotifier extends Notifier<ConfrontosState> {
  ConfrontosTab _selectedTab = ConfrontosTab.players;
  String _selectedPlayer = 'Rafael';

  @override
  ConfrontosState build() {
    final players = ref.watch(playersProvider).value ?? const [];
    final endedMatches = ref.watch(endedMatchesProvider);
    final eventsByMatch = ref.watch(endedMatchEventsProvider);

    final realData = _aggregateFromDatabase(
      players: players,
      endedMatches: endedMatches,
      eventsByMatch: eventsByMatch,
    );

    if (realData != null) {
      final effectivePlayer = realData.profiles.containsKey(_selectedPlayer)
          ? _selectedPlayer
          : realData.profiles.keys.first;
      return ConfrontosState(
        selectedTab: _selectedTab,
        selectedPlayer: effectivePlayer,
        featuredMatchup: realData.featured,
        matchups: realData.matchups,
        profiles: realData.profiles,
      );
    }

    // Fallback fiel ao protótipo quando ainda não há confrontos completos gravados.
    final profiles = Map<String, PlayerChemistryProfile>.from(defaultProfiles);
    if (players.isNotEmpty) {
      for (final p in players) {
        final displayName = p.apelido.isNotEmpty ? p.apelido : p.nome;
        if (!profiles.containsKey(displayName)) {
          profiles[displayName] = PlayerChemistryProfile(
            name: displayName,
            curiosityFact:
                '$displayName tem ${p.jogos} jogos e Elo ${p.elo.round()}.',
            partners: const [],
            rivals: const [],
          );
        }
      }
    }

    final effectivePlayer = profiles.containsKey(_selectedPlayer)
        ? _selectedPlayer
        : (players.isNotEmpty
              ? (players.first.apelido.isNotEmpty
                    ? players.first.apelido
                    : players.first.nome)
              : (profiles.keys.firstOrNull ?? 'Rafael'));

    return ConfrontosState(
      selectedTab: _selectedTab,
      selectedPlayer: effectivePlayer,
      featuredMatchup: defaultFeaturedMatchup,
      matchups: defaultMatchups,
      profiles: profiles,
    );
  }

  /// Altera a aba ativa entre Times e Com e contra.
  void selectTab(ConfrontosTab tab) {
    if (_selectedTab == tab) return;
    _selectedTab = tab;
    state = state.copyWith(selectedTab: tab);
  }

  /// Altera o jogador ativo para visualização de parceiros e rivais.
  void selectPlayer(String playerName) {
    if (_selectedPlayer == playerName) return;
    _selectedPlayer = playerName;
    state = state.copyWith(selectedPlayer: playerName);
  }

  static _AggregatedConfrontos? _aggregateFromDatabase({
    required List<PlayerEntry> players,
    required List<MatchEntry> endedMatches,
    required Map<String, List<MatchEvent>> eventsByMatch,
  }) {
    final validMatches = <MatchEntry>[];
    for (final m in endedMatches) {
      final events = eventsByMatch[m.id] ?? const <MatchEvent>[];
      if (events.isEmpty) continue;
      final teams = MatchTeams.tryParse(m.times);
      final hasTeamNames =
          teams.homeName.trim().isNotEmpty && teams.awayName.trim().isNotEmpty;
      final hasBothRosters =
          teams.homePlayerIds.isNotEmpty && teams.awayPlayerIds.isNotEmpty;
      if (hasTeamNames || hasBothRosters) {
        validMatches.add(m);
      }
    }
    if (validMatches.isEmpty) return null;

    final playerNames = <String, String>{
      for (final p in players) p.id: p.apelido.isNotEmpty ? p.apelido : p.nome,
    };

    // Ordena cronologicamente para cálculo de sequência e sets recentes
    final chrono = List<MatchEntry>.of(validMatches)
      ..sort((a, b) {
        final da = a.createdAt;
        final db = b.createdAt;
        if (da != null && db != null) return da.compareTo(db);
        return a.id.compareTo(b.id);
      });

    final pairMap = <String, _TeamPairAcc>{};
    // playerName -> teammate/rival -> [wins, games]
    final partnerStats = <String, Map<String, _Record>>{};
    final rivalStats = <String, Map<String, _Record>>{};

    for (final m in chrono) {
      final events = eventsByMatch[m.id] ?? const <MatchEvent>[];
      final teams = MatchTeams.tryParse(m.times);
      final rules = _parseRules(m.regras);
      final score = projectMatch(events, rules: rules);

      final winner = _winnerSide(score);
      final nameA = teams.homeName.trim().isNotEmpty
          ? teams.homeName.trim()
          : 'Time A';
      final nameB = teams.awayName.trim().isNotEmpty
          ? teams.awayName.trim()
          : 'Time B';

      // Agregação entre pares de times (ordem canônica alfabética)
      final aFirst = nameA.toLowerCase().compareTo(nameB.toLowerCase()) <= 0;
      final team1 = aFirst ? nameA : nameB;
      final team2 = aFirst ? nameB : nameA;
      final key = '${team1.toLowerCase()}::${team2.toLowerCase()}';
      final acc = pairMap.putIfAbsent(
        key,
        () => _TeamPairAcc(team1: team1, team2: team2),
      );

      final team1Won = aFirst ? (winner == Side.home) : (winner == Side.away);
      acc.addMatch(score: score, team1IsHome: aFirst, team1Won: team1Won);

      // Agregação de química entre atletas
      final homeNames = [
        for (final id in teams.homePlayerIds) playerNames[id] ?? id,
      ];
      final awayNames = [
        for (final id in teams.awayPlayerIds) playerNames[id] ?? id,
      ];

      void recordPartners(List<String> roster, bool won) {
        for (var i = 0; i < roster.length; i++) {
          final p = roster[i];
          final map = partnerStats.putIfAbsent(p, () => {});
          for (var j = 0; j < roster.length; j++) {
            if (i == j) continue;
            final other = roster[j];
            final rec = map.putIfAbsent(other, () => _Record());
            rec.games++;
            if (won) rec.wins++;
          }
        }
      }

      void recordRivals(List<String> mine, List<String> opp, bool won) {
        for (final p in mine) {
          final map = rivalStats.putIfAbsent(p, () => {});
          for (final o in opp) {
            final rec = map.putIfAbsent(o, () => _Record());
            rec.games++;
            if (won) rec.wins++;
          }
        }
      }

      recordPartners(homeNames, winner == Side.home);
      recordPartners(awayNames, winner == Side.away);
      recordRivals(homeNames, awayNames, winner == Side.home);
      recordRivals(awayNames, homeNames, winner == Side.away);
    }

    final sortedPairs = pairMap.values.toList()
      ..sort((a, b) => b.totalGames.compareTo(a.totalGames));

    final topPair = sortedPairs.first;
    final avgDiff = topPair.totalSets > 0
        ? topPair.pointDiff / topPair.totalSets
        : 0.0;
    final diffSign = avgDiff >= 0 ? '+' : '−';
    final featured = FeaturedTeamMatchup(
      teamAName: topPair.team1.toUpperCase(),
      teamBName: topPair.team2.toUpperCase(),
      winsA: topPair.wins1,
      winsB: topPair.wins2,
      totalGames: topPair.totalGames,
      setsScore: '${topPair.sets1}–${topPair.sets2}',
      pointsPerSet:
          '$diffSign${avgDiff.abs().toStringAsFixed(1).replaceAll('.', ',')}',
      longestStreak: topPair.longestStreak,
      recentSets: topPair.recentSets.length > 5
          ? topPair.recentSets.sublist(topPair.recentSets.length - 5)
          : topPair.recentSets,
    );

    final matchups = <TeamMatchup>[
      for (final p in sortedPairs)
        TeamMatchup(
          teamAName: p.team1,
          teamBName: p.team2,
          winsA: p.wins1,
          winsB: p.wins2,
          teamAColor: _colorForTeam(p.team1, 0),
          teamBColor: _colorForTeam(p.team2, 1),
        ),
    ];

    final profiles = <String, PlayerChemistryProfile>{};
    final allNames = <String>{
      ...partnerStats.keys,
      ...rivalStats.keys,
      for (final p in players) p.apelido.isNotEmpty ? p.apelido : p.nome,
    };

    for (final name in allNames) {
      final pMap = partnerStats[name] ?? const <String, _Record>{};
      final rMap = rivalStats[name] ?? const <String, _Record>{};

      final partners =
          [
            for (final e in pMap.entries)
              PlayerHeadToHeadItem(
                name: e.key,
                winPercentage: e.value.winPct,
                gamesCount: e.value.games,
              ),
          ]..sort((a, b) {
            final cmp = b.winPercentage.compareTo(a.winPercentage);
            return cmp != 0 ? cmp : b.gamesCount.compareTo(a.gamesCount);
          });

      final rivals =
          [
            for (final e in rMap.entries)
              PlayerHeadToHeadItem(
                name: e.key,
                winPercentage: e.value.winPct,
                gamesCount: e.value.games,
              ),
          ]..sort((a, b) {
            final cmp = a.winPercentage.compareTo(b.winPercentage);
            return cmp != 0 ? cmp : b.gamesCount.compareTo(a.gamesCount);
          });

      final String curiosity;
      if (partners.isNotEmpty) {
        final top = partners.first;
        final topRec = pMap[top.name]!;
        curiosity =
            '$name e ${top.name} juntos: ${topRec.wins} vitórias em ${top.gamesCount} jogos (${top.winPercentage}%).';
      } else {
        final playerRow = players.where((p) {
          final dn = p.apelido.isNotEmpty ? p.apelido : p.nome;
          return dn == name;
        }).firstOrNull;
        curiosity = playerRow != null
            ? '$name tem ${playerRow.jogos} jogos e Elo ${playerRow.elo.round()}.'
            : '$name — sem jogos em dupla registrados ainda.';
      }

      profiles[name] = PlayerChemistryProfile(
        name: name,
        curiosityFact: curiosity,
        partners: partners.take(5).toList(),
        rivals: rivals.take(5).toList(),
      );
    }

    if (profiles.isEmpty) {
      profiles.addAll(defaultProfiles);
    }

    return _AggregatedConfrontos(
      featured: featured,
      matchups: matchups,
      profiles: profiles,
    );
  }

  static Color Function(VoleiColors) _colorForTeam(String name, int fallback) {
    final lower = name.toLowerCase();
    if (lower.contains('laranja')) return (c) => c.teamA;
    if (lower.contains('azul')) return (c) => c.teamB;
    if (lower.contains('verde')) return (c) => c.success;
    if (lower.contains('roxo')) return (c) => c.warning;
    return fallback.isEven ? (c) => c.teamA : (c) => c.teamB;
  }

  static Side _winnerSide(MatchScore score) {
    if (score.winner != null) return score.winner!;
    if (score.setsHome != score.setsAway) {
      return score.setsHome >= score.setsAway ? Side.home : Side.away;
    }
    return score.home >= score.away ? Side.home : Side.away;
  }

  static MatchRules _parseRules(String raw) {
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
}

class _AggregatedConfrontos {
  const _AggregatedConfrontos({
    required this.featured,
    required this.matchups,
    required this.profiles,
  });

  final FeaturedTeamMatchup featured;
  final List<TeamMatchup> matchups;
  final Map<String, PlayerChemistryProfile> profiles;
}

class _Record {
  int wins = 0;
  int games = 0;
  int get winPct => games > 0 ? ((wins * 100) / games).round() : 0;
}

class _TeamPairAcc {
  _TeamPairAcc({required this.team1, required this.team2});

  final String team1;
  final String team2;
  int wins1 = 0;
  int wins2 = 0;
  int sets1 = 0;
  int sets2 = 0;
  int pointDiff = 0;
  int totalSets = 0;
  int currentStreak = 0;
  bool? lastTeam1Won;
  int longestStreak = 0;
  final List<RecentSetResult> recentSets = [];

  int get totalGames => wins1 + wins2;

  void addMatch({
    required MatchScore score,
    required bool team1IsHome,
    required bool team1Won,
  }) {
    if (team1Won) {
      wins1++;
    } else {
      wins2++;
    }

    if (lastTeam1Won == team1Won) {
      currentStreak++;
    } else {
      currentStreak = 1;
      lastTeam1Won = team1Won;
    }
    longestStreak = math.max(longestStreak, currentStreak);

    final setEntries = score.sets.isNotEmpty
        ? score.sets
        : [SetScore(score.home, score.away)];

    for (final s in setEntries) {
      final p1 = team1IsHome ? s.home : s.away;
      final p2 = team1IsHome ? s.away : s.home;
      if (p1 >= p2) {
        sets1++;
      } else {
        sets2++;
      }
      pointDiff += p1 - p2;
      totalSets++;
      recentSets.add(
        RecentSetResult(
          score: '$p1–$p2',
          winner: p1 >= p2 ? MatchWinner.teamA : MatchWinner.teamB,
        ),
      );
    }
  }
}

final confrontosProvider =
    NotifierProvider<ConfrontosNotifier, ConfrontosState>(
      ConfrontosNotifier.new,
    );
