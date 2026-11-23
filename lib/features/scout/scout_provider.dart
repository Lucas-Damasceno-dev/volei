import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/match/match.dart';
import '../../core/match/teams.dart';
import '../../data/database/app_database.dart';
import '../../data/providers.dart';
import '../../data/session.dart';
import '../../l10n/l10n.dart';
import '../../ui/court_cues.dart';
import '../match_admin/match_admin.dart';
import '../settings/settings.dart';
import 'fixtures.dart';
import 'scout_state.dart';

AppLocalizations _loc([AppLocalizations? l10n]) =>
    l10n ?? lookupAppLocalizations(const Locale('pt'));

/// Provider da partida atualmente em andamento ou pausada no banco SQLite Drift.
final activeMatchProvider = StreamProvider<MatchEntry?>((ref) {
  return ref.watch(matchRepositoryProvider).watchAllMatches().map((matches) {
    for (final m in matches) {
      if (MatchStatus.isActive(m.status)) {
        return m;
      }
    }
    return null;
  });
});

/// Stream dos eventos de rali de uma partida específica em ordem crescente de seq.
final matchEventsStreamProvider =
    StreamProvider.family<List<MatchEvent>, String>((ref, matchId) {
      return ref.watch(matchEventRepositoryProvider).watchEvents(matchId);
    });

/// Gerenciador de estado para a tela de Scout conectado ao banco Drift.
class ScoutNotifier extends Notifier<ScoutState> {
  MatchRules _rules = MatchRules.official6x6;

  static MatchRules _parseRules(String? raw) {
    if (raw == null || raw.isEmpty) return MatchRules.official6x6;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return MatchRules.fromJson(decoded);
      }
      if (decoded is Map) {
        return MatchRules.fromJson(decoded.cast<String, dynamic>());
      }
    } catch (_) {}
    return MatchRules.official6x6;
  }

  @override
  ScoutState build() {
    final activeMatchAsync = ref.watch(activeMatchProvider);
    final activeMatch = activeMatchAsync.value;

    final playersAsync = ref.watch(playersProvider);
    final players = playersAsync.value ?? const [];
    final preferredIds = activeMatch != null
        ? MatchTeams.tryParse(activeMatch.times).homePlayerIds
        : const <String>[];
    final roster = _buildRoster(players, preferredIds: preferredIds);

    final previous = stateOrNull;

    if (activeMatch == null) {
      _rules = MatchRules.official6x6;
      if (previous != null) {
        if (previous.endedStatus != null || previous.isMatchOver) {
          return previous;
        }
        if (previous.matchId == null) {
          return previous.copyWith(roster: roster);
        }
      }
      return ScoutState.initial(roster: roster);
    }

    _rules = _parseRules(activeMatch.regras);

    final eventsAsync = ref.watch(matchEventsStreamProvider(activeMatch.id));
    final events = eventsAsync.value ?? const [];

    return _buildStateFromMatch(
      activeMatch,
      events,
      roster,
      previous: previous,
    );
  }

  static List<ScoutPlayer> _buildRoster(
    List<PlayerEntry> players, {
    List<String> preferredIds = const [],
  }) {
    if (players.isEmpty) return createGenericScoutRoster();

    final ordered = <PlayerEntry>[];
    if (preferredIds.isNotEmpty) {
      final byId = {for (final p in players) p.id: p};
      for (final id in preferredIds) {
        final matchPlayer = byId[id];
        if (matchPlayer != null) ordered.add(matchPlayer);
      }
      for (final p in players) {
        if (!preferredIds.contains(p.id)) ordered.add(p);
      }
    } else {
      ordered.addAll(players);
    }

    final roster = <ScoutPlayer>[];
    for (var i = 0; i < ordered.length && i < 6; i++) {
      final p = ordered[i];
      final name = p.apelido.isNotEmpty ? p.apelido : p.nome;
      final role = _mapPositionToRole(p.posicao);
      roster.add(
        ScoutPlayer(id: p.id, number: '${i + 1}', name: name, role: role),
      );
    }
    if (roster.length < 6) {
      for (var i = roster.length; i < 6; i++) {
        roster.add(
          ScoutPlayer(
            number: '${i + 1}',
            name: '',
            role: i == 0 ? 'P' : (i == 5 ? 'L' : 'Pt'),
          ),
        );
      }
    }
    return roster;
  }

  static String _mapPositionToRole(String posicao) {
    final pos = posicao.toLowerCase();
    if (pos.contains('setter') || pos.contains('levantador') || pos == 'p') {
      return 'P';
    }
    if (pos.contains('outside') || pos.contains('ponteiro') || pos == 'pt') {
      return 'Pt';
    }
    if (pos.contains('middle') || pos.contains('central') || pos == 'c') {
      return 'C';
    }
    if (pos.contains('opposite') || pos.contains('oposto') || pos == 'o') {
      return 'O';
    }
    if (pos.contains('libero') ||
        pos.replaceAll('í', 'i').contains('libero') ||
        pos == 'l') {
      return 'L';
    }
    return 'Pt';
  }

  ScoutState _buildStateFromMatch(
    MatchEntry match,
    List<MatchEvent> events,
    List<ScoutPlayer> roster, {
    ScoutState? previous,
  }) {
    final teams = MatchTeams.tryParse(match.times);
    final teamA = teams.homeName;
    final teamB = teams.awayName;

    final score = projectMatch(events, rules: _rules);

    final mom = <String>[];
    for (final e in events) {
      if (e is RallyWon) {
        mom.add(e.winner == Side.home ? 'A' : 'B');
      }
    }
    final trimmedMom = mom.length > 10 ? mom.sublist(mom.length - 10) : mom;
    final rallyLog = _reconstructRallyLog(events);

    final serveA = score.serving == Side.home;
    final nextFund = serveA ? ScoutSkill.saque : ScoutSkill.recepcao;

    if (previous != null && previous.matchId == match.id) {
      return previous.copyWith(
        roster: roster,
        matchEvents: events,
        matchScore: score,
        momentum: trimmedMom,
        rallyLog: previous.rallyLog.isNotEmpty ? previous.rallyLog : rallyLog,
        teamAName: teamA.isNotEmpty ? teamA : previous.teamAName,
        teamBName: teamB.isNotEmpty ? teamB : previous.teamBName,
        homePlayerIds: teams.homePlayerIds,
        awayPlayerIds: teams.awayPlayerIds,
      );
    }

    final setterIdx = roster.indexWhere((p) => p.isSetter);
    return ScoutState(
      mode: previous?.mode ?? ScoutMode.full,
      roster: List.unmodifiable(roster),
      selectedPlayerIndex: setterIdx != -1 ? setterIdx : 0,
      selectedSkill: nextFund,
      rallyTouches: const [],
      momentum: List.unmodifiable(trimmedMom),
      rallyLog: List.unmodifiable(rallyLog),
      matchEvents: List.unmodifiable(events),
      matchScore: score,
      errorMenuOpen: false,
      history: const [],
      matchId: match.id,
      teamAName: teamA,
      teamBName: teamB,
      homePlayerIds: List.unmodifiable(teams.homePlayerIds),
      awayPlayerIds: List.unmodifiable(teams.awayPlayerIds),
    );
  }

  static List<ScoutRallyLogEntry> _reconstructRallyLog(
    List<MatchEvent> events,
  ) {
    final rallies = <ScoutRallyLogEntry>[];
    var scoreHome = 0;
    var scoreAway = 0;
    for (final event in events) {
      if (event is RallyWon) {
        if (event.winner == Side.home) {
          scoreHome++;
        } else {
          scoreAway++;
        }
        final winnerCode = event.winner == Side.home ? 'A' : 'B';
        final text = event.winner == Side.home ? 'Ponto Laranja' : 'Ponto Azul';
        rallies.insert(
          0,
          ScoutRallyLogEntry(
            winner: winnerCode,
            text: text,
            score: '$scoreHome–$scoreAway',
          ),
        );
      } else if (event is ScoreAdjusted) {
        if (event.side == Side.home) {
          scoreHome = (scoreHome + event.delta).clamp(0, 999);
        } else {
          scoreAway = (scoreAway + event.delta).clamp(0, 999);
        }
      }
    }
    return rallies.take(3).toList();
  }

  /// Alterna entre os modos Rápido e Rali completo.
  void setMode(ScoutMode mode) {
    if (state.mode == mode) return;
    state = state.copyWith(mode: mode, errorMenuOpen: false);
  }

  /// Seleciona o jogador ativo no grid.
  void selectPlayer(int index) {
    if (index < 0 || index >= state.roster.length) return;
    state = state.copyWith(selectedPlayerIndex: index);
  }

  /// Seleciona manualmente o fundamento no modo rali completo.
  void selectSkill(ScoutSkill skill) {
    state = state.copyWith(selectedSkill: skill);
  }

  /// Registra um toque com a qualidade indicada.
  void recordTouch(ScoutQuality quality, [AppLocalizations? l10n]) {
    final loc = _loc(l10n);
    final player = state.selectedPlayer;
    final playerName = player.displayName(loc);
    final short =
        '${state.selectedSkill.shortCode} ${quality.symbol} $playerName';
    final playerId = player.id.isNotEmpty
        ? player.id
        : 'player_${player.number}';
    final touch = ScoutTouch(
      playerId: playerId,
      skill: state.selectedSkill,
      quality: quality,
      playerName: playerName,
      short: short,
    );

    // Erro nosso encerra o rali com ponto do adversário (B)
    if (quality.isError) {
      _endRally(
        winner: Side.away,
        why: loc.scoutErrorDefault,
        extra: touch,
        l10n: loc,
      );
      return;
    }

    // Ponto direto (#) em Saque, Ataque ou Bloqueio encerra com ponto nosso (A)
    if (quality.isPoint && state.selectedSkill.canKillDirectly) {
      _endRally(
        winner: Side.home,
        why: loc.scoutPointDefault,
        extra: touch,
        l10n: loc,
      );
      return;
    }

    // Continua a sequência do rali
    final next = state.selectedSkill.next;
    final setterIndex = state.roster.indexWhere((p) => p.isSetter);
    final nextPlayerIndex =
        (next == ScoutSkill.levantamento && setterIndex != -1)
        ? setterIndex
        : state.selectedPlayerIndex;

    final snapshot = state.toSnapshot();
    final newHistory = [...state.history, snapshot];
    final trimmedHistory = newHistory.length > 20
        ? newHistory.sublist(newHistory.length - 20)
        : newHistory;

    state = state.copyWith(
      rallyTouches: [...state.rallyTouches, touch],
      selectedSkill: next,
      selectedPlayerIndex: nextPlayerIndex,
      history: trimmedHistory,
    );
  }

  /// Botão "PONTO NOSSO": registra vitória do Time A no rali.
  void recordOurPoint([AppLocalizations? l10n]) {
    final loc = _loc(l10n);
    final why = state.isQuickMode
        ? loc.scoutPointByPlayer(state.selectedPlayer.displayName(loc))
        : loc.scoutPointDefault;
    _endRally(winner: Side.home, why: why, l10n: loc);
  }

  /// Botão "ERRO DELES": registra vitória do Time A por erro do adversário.
  void recordOppError([AppLocalizations? l10n]) {
    final loc = _loc(l10n);
    _endRally(winner: Side.home, why: loc.scoutOppErrorGeneral, l10n: loc);
  }

  /// Alterna o menu expansível de tipos de erro nosso.
  void toggleErrorMenu() {
    state = state.copyWith(errorMenuOpen: !state.errorMenuOpen);
  }

  /// Registra um erro nosso específico (ponto do Time B).
  void recordOurError(String errorType, [AppLocalizations? l10n]) {
    final loc = _loc(l10n);
    final why = loc.scoutOurErrorDescription(
      errorType.toLowerCase(),
      state.selectedPlayer.displayName(loc),
    );
    _endRally(winner: Side.away, why: why, l10n: loc);
  }

  /// Botão "PONTO DELES": registra vitória do Time B no rali.
  void recordOppPoint([AppLocalizations? l10n]) {
    final loc = _loc(l10n);
    final why = state.isQuickMode ? '' : loc.scoutPointOpponent;
    _endRally(winner: Side.away, why: why, l10n: loc);
  }

  static String _skillCode(ScoutSkill skill) => switch (skill) {
    ScoutSkill.saque => 'serve',
    ScoutSkill.recepcao => 'reception',
    ScoutSkill.levantamento => 'set',
    ScoutSkill.ataque => 'attack',
    ScoutSkill.bloqueio => 'block',
    ScoutSkill.defesa => 'dig',
  };

  /// Finaliza o rali, persiste o evento no Drift e atualiza o estado visual.
  Future<void> _endRally({
    required Side winner,
    required String why,
    ScoutTouch? extra,
    AppLocalizations? l10n,
  }) async {
    final loc = _loc(l10n);
    final snapshot = state.toSnapshot();
    final prevServing = state.matchScore.serving;

    var currentMatchId = state.matchId;
    if (currentMatchId == null) {
      final active = ref.read(activeMatchProvider).value;
      if (active != null) {
        currentMatchId = active.id;
        _rules = _parseRules(active.regras);
      } else {
        currentMatchId = DateTime.now().microsecondsSinceEpoch.toString();
        _rules = MatchRules.official6x6;
        final teamA = state.teamAName.isNotEmpty
            ? state.teamAName
            : loc.scoutTeamA;
        final teamB = state.teamBName.isNotEmpty
            ? state.teamBName
            : loc.scoutTeamB;
        await ref
            .read(matchRepositoryProvider)
            .createMatch(
              MatchesCompanion.insert(
                id: currentMatchId,
                regras: jsonEncode(MatchRules.official6x6.toJson()),
                times: jsonEncode(
                  MatchTeams(
                    homeName: teamA,
                    awayName: teamB,
                    homePlayerIds: const [],
                    awayPlayerIds: const [],
                  ).toJson(),
                ),
                status: MatchStatus.inProgress,
                createdAt: Value(DateTime.now()),
              ),
            );
      }
    }

    final touches = extra != null
        ? [...state.rallyTouches, extra]
        : state.rallyTouches;
    final touchRecords = [
      for (final t in touches)
        RallyTouchRecord(
          playerId: t.playerId,
          playerName: t.playerName,
          skill: _skillCode(t.skill),
          quality: t.quality.symbol,
        ),
    ];

    final nextSeq = state.matchEvents.isEmpty
        ? 1
        : state.matchEvents.last.seq + 1;
    final event = RallyWon(nextSeq, winner, touches: touchRecords);

    await ref
        .read(matchEventRepositoryProvider)
        .appendEvent(matchId: currentMatchId, event: event);

    final newMatchEvents = [...state.matchEvents, event];
    final newScore = projectMatch(newMatchEvents, rules: _rules);
    final chain = touches.map((t) => t.short).join(' → ');

    final String text;
    if (chain.isNotEmpty) {
      text = chain + (why.isNotEmpty ? ' · $why' : '');
    } else if (why.isNotEmpty) {
      text = why;
    } else {
      text = winner == Side.home
          ? loc.scoutPointOurTeam
          : loc.scoutPointOpponent;
    }

    final winnerCode = winner == Side.home ? 'A' : 'B';
    final logEntry = ScoutRallyLogEntry(
      winner: winnerCode,
      text: text,
      score: '${newScore.home}–${newScore.away}',
    );

    final newLog = [logEntry, ...state.rallyLog].take(3).toList();

    final newMom = [...state.momentum, winnerCode];
    final trimmedMom = newMom.length > 10
        ? newMom.sublist(newMom.length - 10)
        : newMom;

    final serveA = newScore.serving == Side.home;
    final nextFund = serveA ? ScoutSkill.saque : ScoutSkill.recepcao;

    final newHistory = [...state.history, snapshot];
    final trimmedHistory = newHistory.length > 20
        ? newHistory.sublist(newHistory.length - 20)
        : newHistory;

    state = state.copyWith(
      matchId: currentMatchId,
      matchEvents: newMatchEvents,
      matchScore: newScore,
      rallyTouches: const [],
      selectedSkill: nextFund,
      momentum: trimmedMom,
      rallyLog: newLog,
      errorMenuOpen: false,
      history: trimmedHistory,
    );

    if (ref.read(settingsProvider).courtSoundsEnabled) {
      final cues = ref.read(courtCuesProvider);
      if (newScore.winner != null) {
        cues.playMatchWon();
      } else if (newScore.serving != prevServing) {
        cues.playSideOut();
      } else {
        cues.playPoint();
      }
    }
  }

  /// Desfaz o último rali ou toque através de [UndoLast] persistido no banco Drift.
  Future<void> undo() async {
    if (state.history.isEmpty && state.matchEvents.isEmpty) return;

    final snapshot = state.history.isNotEmpty ? state.history.last : null;
    final trimmedHistory = state.history.isNotEmpty
        ? state.history.sublist(0, state.history.length - 1)
        : const <ScoutUiSnapshot>[];

    final nextSeq = state.matchEvents.isEmpty
        ? 1
        : state.matchEvents.last.seq + 1;
    final event = UndoLast(nextSeq);

    if (state.matchId != null) {
      await ref
          .read(matchEventRepositoryProvider)
          .appendEvent(matchId: state.matchId!, event: event);
    }

    final newMatchEvents = [...state.matchEvents, event];
    final newScore = projectMatch(newMatchEvents, rules: _rules);

    state = state.copyWith(
      matchEvents: newMatchEvents,
      matchScore: newScore,
      selectedPlayerIndex:
          snapshot?.selectedPlayerIndex ?? state.selectedPlayerIndex,
      selectedSkill: snapshot?.selectedSkill ?? state.selectedSkill,
      rallyTouches: snapshot?.rallyTouches ?? const [],
      momentum:
          snapshot?.momentum ??
          (state.momentum.isNotEmpty
              ? state.momentum.sublist(0, state.momentum.length - 1)
              : const []),
      rallyLog:
          snapshot?.rallyLog ??
          (state.rallyLog.isNotEmpty ? state.rallyLog.sublist(1) : const []),
      errorMenuOpen: false,
      history: trimmedHistory,
    );
  }

  /// Encerra a partida atual, atualizando Elo e status no Drift.
  Future<void> finishMatch() async {
    await ref.read(matchAdminProvider.notifier).endMatch('finalizada');
    state = state.copyWith(endedStatus: 'finalizada');
  }

  /// Reinicia o estado do scout para os padrões limpos.
  void reset() {
    _rules = MatchRules.official6x6;
    state = ScoutState.initial(roster: state.roster);
  }
}

final scoutProvider = NotifierProvider<ScoutNotifier, ScoutState>(
  ScoutNotifier.new,
);
