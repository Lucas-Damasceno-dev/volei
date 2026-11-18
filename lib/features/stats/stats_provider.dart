import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/match/match.dart';
import '../../core/match/teams.dart';
import '../../core/rating/rating.dart';
import '../../data/database/app_database.dart';
import '../../data/providers.dart';
import '../../data/repositories/player_repository.dart';
import '../../data/session.dart';
import '../../l10n/app_localizations.dart';
import 'fixtures.dart';
import 'stats_state.dart';

/// Stream com todas as partidas do repositório.
final allMatchesStreamProvider = StreamProvider<List<MatchEntry>>((ref) {
  return ref.watch(matchRepositoryProvider).watchAllMatches();
});

/// Partidas que já foram concluídas/encerradas.
final endedMatchesProvider = Provider<List<MatchEntry>>((ref) {
  final matches = ref.watch(allMatchesStreamProvider).value ?? const [];
  return matches.where((m) => MatchStatus.isEndedOrSaved(m.status)).toList();
});

/// Stream dos eventos de rali de uma partida encerrada específica.
final endedMatchEventsStreamProvider =
    StreamProvider.family<List<MatchEvent>, String>((ref, matchId) {
      return ref.watch(matchEventRepositoryProvider).watchEvents(matchId);
    });

/// Mapa reativo `matchId -> List<MatchEvent>` para todas as partidas encerradas.
final endedMatchEventsProvider = Provider<Map<String, List<MatchEvent>>>((ref) {
  final ended = ref.watch(endedMatchesProvider);
  final map = <String, List<MatchEvent>>{};
  for (final m in ended) {
    final events = ref
        .watch(endedMatchEventsStreamProvider(m.id))
        .asData
        ?.value;
    if (events != null) {
      map[m.id] = events;
    }
  }
  return map;
});

/// Gerenciador de estado para a tela de estatísticas conectado ao banco SQLite Drift.
class StatsNotifier extends Notifier<StatsState> {
  StatsPeriod _selectedPeriod = StatsPeriod.season;
  String _selectedPlayerId = '';

  @override
  StatsState build() {
    final ended = ref.watch(endedMatchesProvider);
    final players = ref.watch(playersProvider).value ?? const [];
    final eventsByMatch = ref.watch(endedMatchEventsProvider);
    return _createState(
      _selectedPeriod,
      _selectedPlayerId,
      ended,
      players,
      eventsByMatch,
    );
  }

  /// Altera o período selecionado e recalcula KPIs e radar de scout.
  void selectPeriod(StatsPeriod period) {
    if (_selectedPeriod == period) return;
    _selectedPeriod = period;
    final ended = ref.read(endedMatchesProvider);
    final players = ref.read(playersProvider).value ?? const [];
    final eventsByMatch = ref.read(endedMatchEventsProvider);
    state = _createState(
      period,
      _selectedPlayerId,
      ended,
      players,
      eventsByMatch,
    );
  }

  /// Seleciona o atleta ativo para exibição das estatísticas.
  void selectPlayer(String playerId) {
    if (_selectedPlayerId == playerId) return;
    _selectedPlayerId = playerId;
    final ended = ref.read(endedMatchesProvider);
    final players = ref.read(playersProvider).value ?? const [];
    final eventsByMatch = ref.read(endedMatchEventsProvider);
    state = _createState(
      _selectedPeriod,
      playerId,
      ended,
      players,
      eventsByMatch,
    );
  }

  static StatsState _createState(
    StatsPeriod period,
    String requestedPlayerId,
    List<MatchEntry> endedMatches,
    List<PlayerEntry> players,
    Map<String, List<MatchEvent>> eventsByMatch,
  ) {
    final primaryPlayer =
        players.where((p) => p.id == requestedPlayerId).firstOrNull ??
        players.firstOrNull;
    final selectedId = primaryPlayer?.id ?? '';

    final matchesWithEvents = endedMatches
        .where((m) => (eventsByMatch[m.id] ?? const []).isNotEmpty)
        .toList();

    final manualRatings =
        primaryPlayer != null && primaryPlayer.notas.isNotEmpty
        ? _parseManualRatings(primaryPlayer.notas)
        : defaultManualRatings;

    // Fallback fiel ao protótipo quando ainda não há eventos reais gravados no banco.
    if (matchesWithEvents.isEmpty) {
      final profile = StatsPlayerProfile(
        number: 7,
        name: primaryPlayer != null && primaryPlayer.apelido.isNotEmpty
            ? primaryPlayer.apelido
            : (primaryPlayer?.nome.isNotEmpty == true
                  ? primaryPlayer!.nome
                  : 'Rafael'),
        position: primaryPlayer != null
            ? _positionLabel(primaryPlayer.posicao)
            : 'Oposto',
        matchesPlayed: primaryPlayer != null && primaryPlayer.jogos > 0
            ? primaryPlayer.jogos
            : (endedMatches.isNotEmpty ? endedMatches.length : 23),
        winRatePercentage: 61,
        elo: primaryPlayer != null ? primaryPlayer.elo.round() : 1284,
        eloDelta: 32,
      );

      final scout = period == StatsPeriod.game
          ? defaultScoutRatingsGame
          : defaultScoutRatingsGeneral;

      final kpis =
          defaultKpisByPeriod[period] ??
          defaultKpisByPeriod[StatsPeriod.season]!;

      return StatsState(
        selectedPeriod: period,
        selectedPlayerId: selectedId,
        playerProfile: profile,
        manualRatings: manualRatings,
        scoutRatings: scout,
        kpis: kpis,
        attackZones: defaultAttackZones,
        efficiencyPoints: defaultEfficiencyPoints,
        latestEfficiencyPercentage: 38,
        trainingSuggestion: defaultTrainingSuggestion,
      );
    }

    // Cálculo real a partir dos eventos gravados em match_events.
    final playerMatchesAll = _filterMatchesForPlayer(
      matchesWithEvents,
      selectedId,
    );
    final seasonMetrics = _computeMetrics(
      matches: playerMatchesAll,
      eventsByMatch: eventsByMatch,
      playerId: selectedId,
      manualRatings: manualRatings,
    );

    final periodMatches = _filterByPeriod(playerMatchesAll, period);
    final periodMetrics = period == StatsPeriod.season
        ? seasonMetrics
        : _computeMetrics(
            matches: periodMatches,
            eventsByMatch: eventsByMatch,
            playerId: selectedId,
            manualRatings: manualRatings,
          );

    final profile = StatsPlayerProfile(
      number: _playerNumber(players, primaryPlayer),
      name: primaryPlayer != null && primaryPlayer.apelido.isNotEmpty
          ? primaryPlayer.apelido
          : (primaryPlayer?.nome.isNotEmpty == true
                ? primaryPlayer!.nome
                : 'Rafael'),
      position: primaryPlayer != null
          ? _positionLabel(primaryPlayer.posicao)
          : 'Oposto',
      matchesPlayed: seasonMetrics.matchesCount > 0
          ? seasonMetrics.matchesCount
          : (primaryPlayer?.jogos ?? 0),
      winRatePercentage: seasonMetrics.winRatePct,
      elo: primaryPlayer != null ? primaryPlayer.elo.round() : 1200,
      eloDelta: primaryPlayer != null ? primaryPlayer.elo.round() - 1200 : 0,
    );

    return StatsState(
      selectedPeriod: period,
      selectedPlayerId: selectedId,
      playerProfile: profile,
      manualRatings: manualRatings,
      scoutRatings: periodMetrics.scoutRatings,
      kpis: periodMetrics.kpis,
      attackZones: periodMetrics.attackZones,
      efficiencyPoints: seasonMetrics.efficiencyCurve,
      latestEfficiencyPercentage: seasonMetrics.latestAttackEffPct,
      trainingSuggestion: _deriveTrainingSuggestion(
        periodMetrics.scoutRatings,
        manualRatings,
      ),
    );
  }

  static int _playerNumber(List<PlayerEntry> players, PlayerEntry? current) {
    if (current == null || players.isEmpty) return 7;
    final idx = players.indexWhere((p) => p.id == current.id);
    return idx >= 0 ? idx + 1 : 7;
  }

  static List<MatchEntry> _filterMatchesForPlayer(
    List<MatchEntry> matches,
    String playerId,
  ) {
    if (playerId.isEmpty) return matches;
    final participating = <MatchEntry>[];
    for (final m in matches) {
      final teams = MatchTeams.tryParse(m.times);
      if (teams.homePlayerIds.contains(playerId) ||
          teams.awayPlayerIds.contains(playerId)) {
        participating.add(m);
      }
    }
    if (participating.isNotEmpty) return participating;

    // Se nenhuma partida gravou rosters de jogadores, usa as partidas gerais.
    final anyRoster = matches.any((m) {
      final teams = MatchTeams.tryParse(m.times);
      return teams.homePlayerIds.isNotEmpty || teams.awayPlayerIds.isNotEmpty;
    });
    return anyRoster ? const [] : matches;
  }

  static List<MatchEntry> _filterByPeriod(
    List<MatchEntry> matches,
    StatsPeriod period,
  ) {
    if (matches.isEmpty || period == StatsPeriod.season) return matches;
    final sorted = List<MatchEntry>.of(matches)
      ..sort((a, b) {
        final da = a.createdAt;
        final db = b.createdAt;
        if (da != null && db != null) return db.compareTo(da);
        return b.id.compareTo(a.id);
      });
    if (period == StatsPeriod.game) {
      return [sorted.first];
    }
    // StatsPeriod.month -> últimos 30 dias a partir da partida mais recente
    final anchor = sorted.first.createdAt ?? DateTime.now();
    final cutoff = anchor.subtract(const Duration(days: 30));
    return sorted
        .where((m) => m.createdAt == null || !m.createdAt!.isBefore(cutoff))
        .toList();
  }

  static _ComputedStatsMetrics _computeMetrics({
    required List<MatchEntry> matches,
    required Map<String, List<MatchEvent>> eventsByMatch,
    required String playerId,
    required Map<Skill, double> manualRatings,
  }) {
    if (matches.isEmpty) {
      return _ComputedStatsMetrics(
        matchesCount: 0,
        winRatePct: 0,
        kpis: const [
          KpiData(
            label: 'SIDE-OUT',
            value: '0%',
            delta: '0/0',
            isPositive: true,
          ),
          KpiData(
            label: 'PTS/SET',
            value: '0,0',
            delta: '0 sets',
            isPositive: true,
          ),
          KpiData(
            label: 'BREAK %',
            value: '0%',
            delta: '0/0',
            isPositive: true,
          ),
          KpiData(
            label: 'VITÓRIAS',
            value: '0%',
            delta: '0/0',
            isPositive: false,
          ),
        ],
        scoutRatings: manualRatings,
        attackZones: defaultAttackZones,
        efficiencyCurve: defaultEfficiencyPoints,
        latestAttackEffPct: 0,
      );
    }

    var wins = 0;
    var sideOutWon = 0;
    var sideOutTotal = 0;
    var breakWon = 0;
    var breakTotal = 0;
    var totalSets = 0;
    var totalMyPoints = 0;

    final touchesAll = <RallyTouchRecord>[];
    final perMatchAttackEff = <double>[];
    final perMatchWinRate = <double>[];

    // Ordem cronológica para curva de evolução
    final chrono = List<MatchEntry>.of(matches)
      ..sort((a, b) {
        final da = a.createdAt;
        final db = b.createdAt;
        if (da != null && db != null) return da.compareTo(db);
        return a.id.compareTo(b.id);
      });

    for (final m in chrono) {
      final events = eventsByMatch[m.id] ?? const <MatchEvent>[];
      if (events.isEmpty) continue;

      final rules = _parseRules(m.regras);
      final teams = MatchTeams.tryParse(m.times);
      final mySide =
          playerId.isNotEmpty && teams.awayPlayerIds.contains(playerId)
          ? Side.away
          : Side.home;

      final score = projectMatch(events, rules: rules);
      final won = _didWin(score, mySide);
      if (won) wins++;

      final setsInMatch =
          score.sets.length + ((score.home > 0 || score.away > 0) ? 1 : 0);
      totalSets += math.max(1, setsInMatch);

      for (final s in score.sets) {
        totalMyPoints += mySide == Side.home ? s.home : s.away;
      }
      totalMyPoints += mySide == Side.home ? score.home : score.away;

      // Analisa ralis efetivos para side-out %, break % e toques
      final List<MatchEvent> activeEvents = effectiveRallies(events);
      var serving = Side.home;
      var matchAttTotal = 0;
      var matchAttKills = 0;
      var matchAttErrors = 0;

      for (final e in activeEvents) {
        if (e is RallyWon) {
          if (serving == mySide) {
            breakTotal++;
            if (e.winner == mySide) breakWon++;
          } else {
            sideOutTotal++;
            if (e.winner == mySide) sideOutWon++;
          }
          serving = e.winner;

          for (final t in e.touches) {
            touchesAll.add(t);
            final belongsToPlayer =
                playerId.isEmpty ||
                t.playerId.isEmpty ||
                t.playerId == playerId;
            if (belongsToPlayer && t.skill == 'attack') {
              matchAttTotal++;
              if (t.quality == '#') matchAttKills++;
              if (t.quality == '=') matchAttErrors++;
            }
          }
        }
      }

      if (matchAttTotal > 0) {
        perMatchAttackEff.add(
          ((matchAttKills - matchAttErrors) / matchAttTotal) * 100.0,
        );
      }
      perMatchWinRate.add(won ? 80.0 : 25.0);
    }

    // Filtra toques do atleta se houver identificação por playerId
    final hasPlayerTaggedTouches =
        playerId.isNotEmpty && touchesAll.any((t) => t.playerId == playerId);
    final relevantTouches = hasPlayerTaggedTouches
        ? touchesAll.where((t) => t.playerId == playerId).toList()
        : touchesAll;

    final attTouches = relevantTouches
        .where((t) => t.skill == 'attack')
        .toList();
    final recTouches = relevantTouches
        .where((t) => t.skill == 'reception')
        .toList();
    final srvTouches = relevantTouches
        .where((t) => t.skill == 'serve')
        .toList();

    final attKills = attTouches.where((t) => t.quality == '#').length;
    final attErrs = attTouches.where((t) => t.quality == '=').length;
    final attEffPct = attTouches.isNotEmpty
        ? (((attKills - attErrs) / attTouches.length) * 100).round()
        : (sideOutTotal > 0 ? ((sideOutWon * 100) / sideOutTotal).round() : 0);

    final recGood = recTouches
        .where((t) => t.quality == '#' || t.quality == '+')
        .length;
    final recPct = recTouches.isNotEmpty
        ? ((recGood * 100) / recTouches.length).round()
        : 0;

    final srvErrs = srvTouches.where((t) => t.quality == '=').length;
    final srvErrPct = srvTouches.isNotEmpty
        ? ((srvErrs * 100) / srvTouches.length).round()
        : 0;

    final sideOutPct = sideOutTotal > 0
        ? ((sideOutWon * 100) / sideOutTotal).round()
        : 0;
    final breakPct = breakTotal > 0
        ? ((breakWon * 100) / breakTotal).round()
        : 0;
    final ptsPerSet = totalMyPoints / math.max(1, totalSets);
    final winRatePct = ((wins * 100) / chrono.length).round();

    final kpis = <KpiData>[
      attTouches.isNotEmpty
          ? KpiData(
              label: 'ATAQUE',
              value: '$attEffPct%',
              delta: '$attKills/${attTouches.length}',
              isPositive: attEffPct >= 20,
            )
          : KpiData(
              label: 'SIDE-OUT',
              value: '$sideOutPct%',
              delta: '$sideOutWon/$sideOutTotal',
              isPositive: sideOutPct >= 50,
            ),
      KpiData(
        label: 'PTS/SET',
        value: ptsPerSet.toStringAsFixed(1).replaceAll('.', ','),
        delta: '$totalSets sets',
        isPositive: ptsPerSet >= 12.0,
      ),
      recTouches.isNotEmpty
          ? KpiData(
              label: 'RECEP. +',
              value: '$recPct%',
              delta: '$recGood/${recTouches.length}',
              isPositive: recPct >= 45,
            )
          : KpiData(
              label: 'BREAK %',
              value: '$breakPct%',
              delta: '$breakWon/$breakTotal',
              isPositive: breakPct >= 35,
            ),
      srvTouches.isNotEmpty
          ? KpiData(
              label: 'ERRO SAQ.',
              value: '$srvErrPct%',
              delta: '$srvErrs/${srvTouches.length}',
              isPositive: srvErrPct <= 12,
            )
          : KpiData(
              label: 'VITÓRIAS',
              value: '$winRatePct%',
              delta: '$wins/${chrono.length}',
              isPositive: winRatePct >= 50,
            ),
    ];

    // Radar de scout via QualityCounts -> scoutRating
    final scoutRatings = <Skill, double>{};
    for (final s in Skill.values) {
      final code = s.name;
      final skillTouches = relevantTouches.where((t) => t.skill == code);
      var perfect = 0;
      var good = 0;
      var fair = 0;
      var poor = 0;
      var error = 0;
      for (final t in skillTouches) {
        switch (t.quality) {
          case '#':
            perfect++;
          case '+':
            good++;
          case '!':
            fair++;
          case '-':
            poor++;
          case '=':
            error++;
        }
      }
      final rating = scoutRating(
        QualityCounts(
          perfect: perfect,
          good: good,
          fair: fair,
          poor: poor,
          error: error,
        ),
      );
      scoutRatings[s] = rating ?? (manualRatings[s] ?? 3.0);
    }

    // Zonas de ataque (se houver zonas gravadas nos toques de ataque)
    final zonedAttacks = attTouches
        .where((t) => t.zone != null && t.zone! >= 1 && t.zone! <= 6)
        .toList();
    final List<AttackZoneData> attackZones;
    if (zonedAttacks.isNotEmpty) {
      final counts = <int, int>{
        for (final z in [4, 3, 2, 5, 6, 1]) z: 0,
      };
      for (final t in zonedAttacks) {
        counts[t.zone!] = (counts[t.zone!] ?? 0) + 1;
      }
      final maxCount = counts.values.fold<int>(1, math.max);
      attackZones = [
        for (final z in [4, 3, 2, 5, 6, 1])
          AttackZoneData(
            zone: z,
            percentage: ((counts[z]! * 100) / zonedAttacks.length).round(),
            intensity: (counts[z]! / maxCount).clamp(0.0, 1.0),
          ),
      ];
    } else {
      attackZones = defaultAttackZones;
    }

    // Curva de evolução nos últimos até 8 jogos
    final curveValues = perMatchAttackEff.isNotEmpty
        ? perMatchAttackEff
        : perMatchWinRate;
    final recentCurve = curveValues.length > 8
        ? curveValues.sublist(curveValues.length - 8)
        : curveValues;
    final efficiencyCurve = _buildCurveOffsets(recentCurve);
    final latestEffPct = perMatchAttackEff.isNotEmpty
        ? perMatchAttackEff.last.round()
        : winRatePct;

    return _ComputedStatsMetrics(
      matchesCount: chrono.length,
      winRatePct: winRatePct,
      kpis: kpis,
      scoutRatings: scoutRatings,
      attackZones: attackZones,
      efficiencyCurve: efficiencyCurve,
      latestAttackEffPct: latestEffPct,
    );
  }

  static List<Offset> _buildCurveOffsets(List<double> values) {
    if (values.isEmpty) return defaultEfficiencyPoints;
    if (values.length == 1) {
      final y = (60.0 - (values.first.clamp(0.0, 100.0) / 100.0) * 44.0);
      return [Offset(8, y), Offset(318, y)];
    }
    final out = <Offset>[];
    const startX = 8.0;
    const endX = 318.0;
    final step = (endX - startX) / (values.length - 1);
    for (var i = 0; i < values.length; i++) {
      final x = startX + step * i;
      final norm = values[i].clamp(-20.0, 100.0);
      final pct = (norm + 20.0) / 120.0;
      final y = 60.0 - pct * 44.0;
      out.add(Offset(x, y));
    }
    return out;
  }

  static bool _didWin(MatchScore score, Side side) {
    if (score.winner != null) return score.winner == side;
    if (score.setsHome != score.setsAway) {
      return side == Side.home
          ? score.setsHome > score.setsAway
          : score.setsAway > score.setsHome;
    }
    return side == Side.home
        ? score.home >= score.away
        : score.away > score.home;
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

  static String _positionLabel(String raw, [AppLocalizations? l10n]) {
    final loc = l10n ?? lookupAppLocalizations(const Locale('pt'));
    return switch (raw.toLowerCase()) {
      'setter' || 'p' => loc.playerPositionSetter,
      'opposite' || 'o' => loc.playerPositionOpposite,
      'middleblocker' || 'c' => loc.playerPositionMiddle,
      'outsidehitter' || 'pt' => loc.playerPositionOutside,
      'libero' || 'l' => loc.playerPositionLibero,
      _ => raw.isNotEmpty ? raw : loc.playerPositionOpposite,
    };
  }

  static Map<Skill, double> _parseManualRatings(String notasJson) {
    final parsed = PlayerRepository.parseRatings(notasJson);
    if (parsed.isEmpty) return defaultManualRatings;
    return <Skill, double>{
      for (final s in Skill.values) s: (parsed[s] ?? 3).toDouble(),
    };
  }

  static TrainingSuggestion _deriveTrainingSuggestion(
    Map<Skill, double> scout,
    Map<Skill, double> manual,
  ) {
    var worstSkill = Skill.reception;
    var bestGap = double.negativeInfinity;
    for (final s in Skill.values) {
      final sr = scout[s] ?? 3.0;
      final mr = manual[s] ?? 3.0;
      final gap = (mr - sr) + (5.0 - sr) * 0.25;
      if (gap > bestGap) {
        bestGap = gap;
        worstSkill = s;
      }
    }
    final drillTitle = switch (worstSkill) {
      Skill.serve => 'Saque por zona alvo',
      Skill.reception => 'Manchete em W',
      Skill.set => 'Levantamento na antena',
      Skill.attack => 'Ataque na paralela',
      Skill.block => 'Bloqueio duplo na entrada',
      Skill.dig => 'Defesa baixa em diagonal',
    };
    return TrainingSuggestion(
      skill: worstSkill,
      scoutRating: scout[worstSkill] ?? 3.0,
      manualRating: manual[worstSkill] ?? 3.0,
      suggestedDrill: drillTitle,
    );
  }
}

class _ComputedStatsMetrics {
  const _ComputedStatsMetrics({
    required this.matchesCount,
    required this.winRatePct,
    required this.kpis,
    required this.scoutRatings,
    required this.attackZones,
    required this.efficiencyCurve,
    required this.latestAttackEffPct,
  });

  final int matchesCount;
  final int winRatePct;
  final List<KpiData> kpis;
  final Map<Skill, double> scoutRatings;
  final List<AttackZoneData> attackZones;
  final List<Offset> efficiencyCurve;
  final int latestAttackEffPct;
}

final statsProvider = NotifierProvider<StatsNotifier, StatsState>(
  StatsNotifier.new,
);
