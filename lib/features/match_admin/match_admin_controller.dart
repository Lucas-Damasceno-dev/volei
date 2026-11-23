import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/match/match.dart';
import '../../core/match/teams.dart';
import '../../core/mvp/mvp.dart';
import '../../core/rating/rating.dart';
import '../../data/database/app_database.dart';
import '../../data/providers.dart';
import '../../data/session.dart';
import '../../l10n/l10n.dart';
import '../notifications/notification_mapper.dart';
import '../pelada/pelada.dart';
import '../scout/scout_provider.dart';
import 'fixtures.dart';
import 'match_admin_state.dart';

/// Notifier que gerencia todo o estado da tela de administração da partida,
/// persistindo eventos de rali e status no banco drift.
class MatchAdminNotifier extends Notifier<MatchAdminState> {
  final Set<String> _endingMatchIds = {};

  @override
  MatchAdminState build() {
    final activeMatchAsync = ref.watch(activeMatchProvider);
    final activeMatch = activeMatchAsync.value;

    if (activeMatch == null) {
      return MatchAdminState.empty();
    }

    final eventsAsync = ref.watch(matchEventsStreamProvider(activeMatch.id));
    final events = eventsAsync.value ?? const [];

    final playersAsync = ref.watch(playersProvider);
    final players = playersAsync.value ?? const [];

    final previous = stateOrNull;
    if (previous != null && previous.matchId == activeMatch.id) {
      return _buildStateFromMatch(
        activeMatch,
        events,
        players,
        previous: previous,
      );
    }

    return _buildStateFromMatch(activeMatch, events, players);
  }

  MatchAdminState _buildStateFromMatch(
    MatchEntry match,
    List<MatchEvent> events,
    List<PlayerEntry> players, {
    MatchAdminState? previous,
  }) {
    String teamHome = 'LARANJA';
    String teamAway = 'AZUL';
    try {
      if (match.times.isNotEmpty) {
        final Map<String, dynamic> parsed =
            jsonDecode(match.times) as Map<String, dynamic>;
        teamHome = parsed['home'] as String? ?? 'LARANJA';
        teamAway = parsed['away'] as String? ?? 'AZUL';
      }
    } catch (_) {}

    final onCourt = <String>[];
    final bench = <String>[];
    if (previous != null && previous.matchId == match.id) {
      onCourt.addAll(previous.onCourt);
      bench.addAll(previous.bench);
    } else if (players.isNotEmpty) {
      for (var i = 0; i < players.length; i++) {
        final p = players[i];
        final name = p.apelido.isNotEmpty ? p.apelido : p.nome;
        if (i < 6) {
          onCourt.add(name);
        } else {
          bench.add(name);
        }
      }
      while (onCourt.length < 6 && onCourt.length < defaultOnCourt.length) {
        onCourt.add(defaultOnCourt[onCourt.length]);
      }
      if (bench.isEmpty) {
        bench.addAll(defaultBench);
      }
    } else {
      onCourt.addAll(defaultOnCourt);
      bench.addAll(defaultBench);
    }

    final items = _buildHistoryFromEvents(events, teamHome, teamAway);
    final (scoreA, scoreB, computedItems) = _recalculate(items);
    final isPaused = match.status.trim().toLowerCase() == MatchStatus.paused;
    final nextSeq = events.isEmpty ? 1 : events.last.seq + 1;

    return MatchAdminState(
      matchId: match.id,
      teamHome: teamHome,
      teamAway: teamAway,
      coreLog: events,
      items: computedItems,
      onCourt: onCourt,
      bench: bench,
      subsCount: previous?.subsCount ?? 0,
      selectedSubOut: previous?.selectedSubOut ?? 0,
      selectedSubIn: previous?.selectedSubIn ?? 0,
      panel: previous?.panel ?? MatchAdminPanel.none,
      paused: isPaused,
      endedStatus: previous?.endedStatus,
      openItemId: previous?.openItemId,
      scoreHome: scoreA,
      scoreAway: scoreB,
      nextSeq: nextSeq,
      undoStack: previous?.undoStack ?? const [],
    );
  }

  static List<MatchHistoryItem> _buildHistoryFromEvents(
    List<MatchEvent> events,
    String homeName,
    String awayName,
  ) {
    final active = <MatchEvent>[];
    for (final e in events) {
      if (e is UndoLast) {
        if (active.isNotEmpty) active.removeLast();
      } else {
        active.add(e);
      }
    }

    final rallies = <int, RallyWon>{};
    for (final e in active) {
      if (e is RallyWon) rallies[e.seq] = e;
    }
    final correctedSeqs = <int, Side>{};
    final removedSeqs = <int>{};
    for (final e in active) {
      if (e is RallyCorrected) {
        correctedSeqs[e.targetSeq] = e.winner;
      } else if (e is RallyRemoved) {
        removedSeqs.add(e.targetSeq);
      }
    }

    final items = <MatchHistoryItem>[];
    for (final e in active) {
      if (e is RallyWon) {
        if (removedSeqs.contains(e.seq)) continue;
        final winner = correctedSeqs[e.seq] ?? e.winner;
        final isCorrected = correctedSeqs.containsKey(e.seq);
        final team = winner == Side.home ? homeName : awayName;
        final text = isCorrected ? 'Ponto $team (corrigido)' : 'Ponto $team';
        items.add(
          MatchHistoryItem(
            id: 'r${e.seq}',
            seq: e.seq,
            kind: MatchHistoryItemKind.point,
            text: text,
            side: winner,
            targetSeq: e.seq,
            isCorrected: isCorrected,
          ),
        );
      } else if (e is ScoreAdjusted) {
        final team = e.side == Side.home ? homeName : awayName;
        final signed = e.delta > 0 ? '+${e.delta}' : '${e.delta}';
        items.add(
          MatchHistoryItem(
            id: 'e${e.seq}',
            seq: e.seq,
            kind: MatchHistoryItemKind.adjustment,
            text: 'Ajuste: $signed $team',
            side: e.side,
            da: e.side == Side.home ? e.delta : 0,
            db: e.side == Side.away ? e.delta : 0,
          ),
        );
      }
    }
    return items;
  }

  /// Recalcula o placar acumulado e o placar total a partir dos itens.
  (int, int, List<MatchHistoryItem>) _recalculate(
    List<MatchHistoryItem> sourceItems,
  ) {
    var a = 0;
    var b = 0;
    final updated = <MatchHistoryItem>[];
    for (final item in sourceItems) {
      if (item.kind == MatchHistoryItemKind.point) {
        if (item.side == Side.home) {
          a++;
        } else if (item.side == Side.away) {
          b++;
        }
      } else if (item.kind == MatchHistoryItemKind.adjustment) {
        a = math.max(0, a + item.da);
        b = math.max(0, b + item.db);
      }
      updated.add(item.copyWith(score: '$a–$b'));
    }
    return (a, b, updated);
  }

  MatchAdminMemento _createMemento() {
    return MatchAdminMemento(
      coreLog: List.of(state.coreLog),
      items: List.of(state.items),
      onCourt: List.of(state.onCourt),
      bench: List.of(state.bench),
      subsCount: state.subsCount,
      paused: state.paused,
      endedStatus: state.endedStatus,
      scoreHome: state.scoreHome,
      scoreAway: state.scoreAway,
    );
  }

  /// Alterna o painel [panel]: se já estava aberto, fecha; senão, abre.
  void togglePanel(MatchAdminPanel panel) {
    if (state.panel == panel) {
      state = state.copyWith(panel: MatchAdminPanel.none);
    } else {
      state = state.copyWith(panel: panel);
    }
  }

  /// Fecha qualquer painel aberto.
  void closePanel() {
    if (state.panel != MatchAdminPanel.none) {
      state = state.copyWith(panel: MatchAdminPanel.none);
    }
  }

  /// Alterna entre pausar e retomar a partida e atualiza status no banco.
  Future<void> togglePause([AppLocalizations? l10n]) async {
    final loc = l10n ?? lookupAppLocalizations(const Locale('pt'));
    final memento = _createMemento();
    final newPaused = !state.paused;
    final nextSeq = state.nextSeq + 1;

    final noteText = newPaused
        ? loc.matchAdminMatchPausedNote
        : loc.matchAdminMatchResumedNote;

    final noteItem = MatchHistoryItem(
      id: 'e$nextSeq',
      seq: nextSeq,
      kind: MatchHistoryItemKind.note,
      text: noteText,
    );

    final newItems = [...state.items, noteItem];
    final (scoreA, scoreB, computed) = _recalculate(newItems);

    final matchId = state.matchId;
    if (matchId != null) {
      final newStatus = newPaused ? MatchStatus.paused : MatchStatus.inProgress;
      await ref
          .read(matchRepositoryProvider)
          .updateMatchStatus(matchId, newStatus);
    }

    state = state.copyWith(
      paused: newPaused,
      items: computed,
      scoreHome: scoreA,
      scoreAway: scoreB,
      nextSeq: nextSeq,
      undoStack: [...state.undoStack, memento],
    );
  }

  /// Seleciona o índice do jogador em quadra que sairá na substituição.
  void selectSubOut(int index) {
    state = state.copyWith(selectedSubOut: index);
  }

  /// Seleciona o índice do jogador do banco que entrará na substituição.
  void selectSubIn(int index) {
    state = state.copyWith(selectedSubIn: index);
  }

  /// Confirma a substituição entre o jogador em quadra e o do banco selecionados.
  void confirmSub([AppLocalizations? l10n]) {
    final loc = l10n ?? lookupAppLocalizations(const Locale('pt'));
    if (state.selectedSubOut < 0 ||
        state.selectedSubOut >= state.onCourt.length ||
        state.selectedSubIn < 0 ||
        state.selectedSubIn >= state.bench.length) {
      return;
    }

    final memento = _createMemento();
    final outPlayer = state.onCourt[state.selectedSubOut];
    final inPlayer = state.bench[state.selectedSubIn];

    final newOnCourt = List.of(state.onCourt)
      ..[state.selectedSubOut] = inPlayer;
    final newBench = List.of(state.bench)..[state.selectedSubIn] = outPlayer;

    final nextSeq = state.nextSeq + 1;
    final subItem = MatchHistoryItem(
      id: 'e$nextSeq',
      seq: nextSeq,
      kind: MatchHistoryItemKind.substitution,
      text: loc.matchAdminSubLog(outPlayer, inPlayer),
    );

    final newItems = [...state.items, subItem];
    final (scoreA, scoreB, computed) = _recalculate(newItems);

    state = state.copyWith(
      onCourt: newOnCourt,
      bench: newBench,
      subsCount: state.subsCount + 1,
      panel: MatchAdminPanel.none,
      items: computed,
      scoreHome: scoreA,
      scoreAway: scoreB,
      nextSeq: nextSeq,
      undoStack: [...state.undoStack, memento],
    );
  }

  /// Ajusta a pontuação manualmente (+1 / -1) gravando [ScoreAdjusted] no Drift.
  Future<void> adjustScore(
    Side side,
    int delta, [
    AppLocalizations? l10n,
  ]) async {
    final loc = l10n ?? lookupAppLocalizations(const Locale('pt'));
    final memento = _createMemento();
    final nextSeq = state.nextSeq + 1;

    final teamName = side == Side.home
        ? loc.matchAdminTeamHome
        : loc.matchAdminTeamAway;
    final signedDelta = delta > 0 ? '+$delta' : '$delta';
    final text = loc.matchAdminAdjustLog(signedDelta, teamName);

    final adjItem = MatchHistoryItem(
      id: 'e$nextSeq',
      seq: nextSeq,
      kind: MatchHistoryItemKind.adjustment,
      text: text,
      side: side,
      da: side == Side.home ? delta : 0,
      db: side == Side.away ? delta : 0,
    );

    final newCoreEvent = ScoreAdjusted(nextSeq, side: side, delta: delta);

    final matchId = state.matchId;
    if (matchId != null) {
      await ref
          .read(matchEventRepositoryProvider)
          .appendEvent(matchId: matchId, event: newCoreEvent);
    }

    final newCoreLog = [...state.coreLog, newCoreEvent];
    final newItems = [...state.items, adjItem];
    final (scoreA, scoreB, computed) = _recalculate(newItems);

    state = state.copyWith(
      coreLog: newCoreLog,
      items: computed,
      scoreHome: scoreA,
      scoreAway: scoreB,
      nextSeq: nextSeq,
      undoStack: [...state.undoStack, memento],
    );
  }

  Future<MatchEntry?> _resolveActiveMatch() async {
    final matchRepo = ref.read(matchRepositoryProvider);
    final currentId = state.matchId ?? ref.read(scoutProvider).matchId;
    if (currentId != null) {
      final current = await matchRepo.getMatch(currentId);
      if (current != null &&
          PeladaController.isActiveMatchStatus(current.status)) {
        return current;
      }
    }
    final allMatches = await matchRepo.getAllMatches();
    for (final m in allMatches) {
      if (PeladaController.isActiveMatchStatus(m.status)) {
        return m;
      }
    }
    return null;
  }

  /// Encerra a partida com uma das 3 opções e atualiza o status final no Drift.
  /// Caso a partida seja finalizada com resultado, recalcula o Elo dos jogadores
  /// de ambos os times e incrementa seus jogos.
  Future<void> endMatch(String status) async {
    final memento = _createMemento();

    final targetMatch = await _resolveActiveMatch();
    if (targetMatch != null && _endingMatchIds.add(targetMatch.id)) {
      final matchId = targetMatch.id;
      try {
        if (_isFinishedWithResult(status)) {
          await _applyEloAndGamesUpdate(matchId);

          final eventRepo = ref.read(matchEventRepositoryProvider);
          final events = await eventRepo.getEvents(matchId);
          final winner = _calculateWinner(targetMatch, events);
          if (winner != null) {
            await ref
                .read(peladaControllerProvider)
                .recordResult(targetMatch, winner);
          }
          await _pushFinishedNotification(targetMatch, events, winner);
        }

        await ref
            .read(matchRepositoryProvider)
            .updateMatchStatus(matchId, status.toLowerCase());
      } finally {
        _endingMatchIds.remove(matchId);
      }

      state = state.copyWith(
        matchId: matchId,
        endedStatus: status,
        panel: MatchAdminPanel.none,
        paused: false,
        undoStack: [...state.undoStack, memento],
      );
      return;
    }

    state = state.copyWith(
      endedStatus: status,
      panel: MatchAdminPanel.none,
      paused: false,
      undoStack: [...state.undoStack, memento],
    );
  }

  /// Registra no feed local o resultado da partida (com o MVP do scout).
  Future<void> _pushFinishedNotification(
    MatchEntry match,
    List<MatchEvent> events,
    Side? winner,
  ) async {
    final teams = MatchTeams.tryParse(match.times);
    final score = projectMatch(events, rules: _rulesOf(match));
    final mvp = electMvp(
      events,
      winnerIds: switch (winner) {
        Side.home => teams.homePlayerIds.toSet(),
        Side.away => teams.awayPlayerIds.toSet(),
        null => const {},
      },
    );
    await ref
        .read(notificationRepositoryProvider)
        .push(
          id: '$kindMatchFinished:${match.id}',
          kind: kindMatchFinished,
          payload: {
            'home': teams.homeName.isNotEmpty ? teams.homeName : state.teamHome,
            'away': teams.awayName.isNotEmpty ? teams.awayName : state.teamAway,
            'score': score.sets.isNotEmpty
                ? '${score.setsHome}–${score.setsAway}'
                : '${score.home}–${score.away}',
            if (mvp != null && mvp.playerName.isNotEmpty) 'mvp': mvp.playerName,
          },
        );
  }

  /// Calcula o lado vencedor da partida projetada a partir das regras e eventos.
  /// Retorna null em caso de empate ou sem vencedor definido.
  Side? _calculateWinner(MatchEntry match, List<MatchEvent> events) {
    final score = projectMatch(events, rules: _rulesOf(match));

    if (score.winner != null) {
      return score.winner;
    } else if (score.setsHome != score.setsAway) {
      return score.setsHome > score.setsAway ? Side.home : Side.away;
    } else if (score.home != score.away) {
      return score.home > score.away ? Side.home : Side.away;
    }
    return null;
  }

  MatchRules _rulesOf(MatchEntry match) {
    MatchRules rules = const MatchRules();
    if (match.regras.isNotEmpty) {
      try {
        final decoded = jsonDecode(match.regras);
        if (decoded is Map<String, dynamic>) {
          rules = MatchRules.fromJson(decoded);
        } else if (decoded is Map) {
          rules = MatchRules.fromJson(decoded.cast<String, dynamic>());
        }
      } catch (_) {}
    }
    return rules;
  }

  /// Verifica se o status indica encerramento com resultado (não anulação nem pausa/salvamento).
  bool _isFinishedWithResult(String status) {
    return MatchStatus.isFinishedWithResult(status);
  }

  /// Recalcula o Elo dos jogadores e incrementa os jogos disputados quando há resultado.
  Future<void> _applyEloAndGamesUpdate(String matchId) async {
    final matchRepo = ref.read(matchRepositoryProvider);
    final match = await matchRepo.getMatch(matchId);
    if (match == null) return;

    final (rawIdsA, rawIdsB) = _parseTeamPlayerIds(match.times);
    if (rawIdsA.isEmpty || rawIdsB.isEmpty) return;

    final playerRepo = ref.read(playerRepositoryProvider);

    final playersA = <PlayerEntry>[];
    final seenA = <String>{};
    for (final id in rawIdsA) {
      if (seenA.add(id)) {
        final p = await playerRepo.getPlayer(id);
        if (p != null) {
          playersA.add(p);
        }
      }
    }

    final playersB = <PlayerEntry>[];
    final seenB = <String>{};
    for (final id in rawIdsB) {
      if (!seenA.contains(id) && seenB.add(id)) {
        final p = await playerRepo.getPlayer(id);
        if (p != null) {
          playersB.add(p);
        }
      }
    }

    if (playersA.isEmpty || playersB.isEmpty) return;

    final eventRepo = ref.read(matchEventRepositoryProvider);
    final events = await eventRepo.getEvents(matchId);

    final winner = _calculateWinner(match, events);
    if (winner == null) return;
    final bool aWon = winner == Side.home;

    final eloResult = updateElo(
      a: playersA.map((p) => p.elo).toList(),
      b: playersB.map((p) => p.elo).toList(),
      gamesA: playersA.map((p) => p.jogos).toList(),
      gamesB: playersB.map((p) => p.jogos).toList(),
      aWon: aWon,
    );

    for (var i = 0; i < playersA.length; i++) {
      await playerRepo.updateEloAndGames(
        id: playersA[i].id,
        newElo: eloResult.a[i],
        gamesPlayed: playersA[i].jogos + 1,
      );
    }

    for (var i = 0; i < playersB.length; i++) {
      await playerRepo.updateEloAndGames(
        id: playersB[i].id,
        newElo: eloResult.b[i],
        gamesPlayed: playersB[i].jogos + 1,
      );
    }
  }

  /// Extrai as listas de IDs dos jogadores dos times home e away a partir do JSON de `times`.
  /// Formato esperado: `{"home": "<nome>", "away": "<nome>", "homePlayers": ["<id>", ...], "awayPlayers": ["<id>", ...]}`.
  (List<String>, List<String>) _parseTeamPlayerIds(String timesJson) {
    if (timesJson.trim().isEmpty) return (const [], const []);
    try {
      final decoded = jsonDecode(timesJson);
      if (decoded is Map) {
        final homeRaw = decoded['homePlayers'];
        final awayRaw = decoded['awayPlayers'];

        final homeIds = <String>[];
        if (homeRaw is List) {
          for (final item in homeRaw) {
            if (item is String) {
              final trimmed = item.trim();
              if (trimmed.isNotEmpty) homeIds.add(trimmed);
            }
          }
        }

        final awayIds = <String>[];
        if (awayRaw is List) {
          for (final item in awayRaw) {
            if (item is String) {
              final trimmed = item.trim();
              if (trimmed.isNotEmpty) awayIds.add(trimmed);
            }
          }
        }

        return (homeIds, awayIds);
      }
    } catch (_) {}
    return (const [], const []);
  }

  /// Alterna a expansão da linha de um rali no histórico para correções.
  void toggleItemOpen(String itemId) {
    if (state.openItemId == itemId) {
      state = state.copyWith(clearOpenItem: true);
    } else {
      state = state.copyWith(openItemId: itemId);
    }
  }

  /// Corrige o vencedor de um rali no histórico ("Ponto foi do outro") via [RallyCorrected].
  Future<void> flipRally(String itemId) async {
    final targetIndex = state.items.indexWhere((it) => it.id == itemId);
    if (targetIndex < 0) return;

    final targetItem = state.items[targetIndex];
    if (targetItem.kind != MatchHistoryItemKind.point) return;

    final memento = _createMemento();
    final nextSeq = state.nextSeq + 1;
    final newWinner = targetItem.side == Side.home ? Side.away : Side.home;

    final suffix = targetItem.text.endsWith(' (corrigido)')
        ? ''
        : ' (corrigido)';
    final updatedItem = targetItem.copyWith(
      side: newWinner,
      text: '${targetItem.text}$suffix',
      isCorrected: true,
    );

    final updatedItems = List.of(state.items)..[targetIndex] = updatedItem;
    final (scoreA, scoreB, computed) = _recalculate(updatedItems);

    final newCoreLog = List.of(state.coreLog);
    if (targetItem.targetSeq != null) {
      final event = RallyCorrected(
        nextSeq,
        targetSeq: targetItem.targetSeq!,
        winner: newWinner,
      );
      newCoreLog.add(event);

      final matchId = state.matchId;
      if (matchId != null) {
        await ref
            .read(matchEventRepositoryProvider)
            .appendEvent(matchId: matchId, event: event);
      }
    }

    state = state.copyWith(
      coreLog: newCoreLog,
      items: computed,
      scoreHome: scoreA,
      scoreAway: scoreB,
      clearOpenItem: true,
      nextSeq: nextSeq,
      undoStack: [...state.undoStack, memento],
    );
  }

  /// Remove um rali do histórico via [RallyRemoved] (sem apagar histórico append-only).
  Future<void> removeRally(String itemId) async {
    final targetIndex = state.items.indexWhere((it) => it.id == itemId);
    if (targetIndex < 0) return;

    final targetItem = state.items[targetIndex];
    final memento = _createMemento();
    final nextSeq = state.nextSeq + 1;

    final updatedItems = state.items.where((it) => it.id != itemId).toList();
    final (scoreA, scoreB, computed) = _recalculate(updatedItems);

    final newCoreLog = List.of(state.coreLog);
    if (targetItem.targetSeq != null) {
      final event = RallyRemoved(nextSeq, targetSeq: targetItem.targetSeq!);
      newCoreLog.add(event);

      final matchId = state.matchId;
      if (matchId != null) {
        await ref
            .read(matchEventRepositoryProvider)
            .appendEvent(matchId: matchId, event: event);
      }
    }

    state = state.copyWith(
      coreLog: newCoreLog,
      items: computed,
      scoreHome: scoreA,
      scoreAway: scoreB,
      clearOpenItem: true,
      nextSeq: nextSeq,
      undoStack: [...state.undoStack, memento],
    );
  }

  /// Desfaz a última ação realizada persistindo [UndoLast] no Drift.
  Future<void> undo() async {
    final nextSeq = state.nextSeq + 1;
    final matchId = state.matchId;
    if (matchId != null) {
      await ref
          .read(matchEventRepositoryProvider)
          .appendEvent(matchId: matchId, event: UndoLast(nextSeq));
    }

    if (state.undoStack.isNotEmpty) {
      final lastMemento = state.undoStack.last;
      final newStack = state.undoStack.sublist(0, state.undoStack.length - 1);
      state = state.copyWith(
        coreLog: lastMemento.coreLog,
        items: lastMemento.items,
        onCourt: lastMemento.onCourt,
        bench: lastMemento.bench,
        subsCount: lastMemento.subsCount,
        paused: lastMemento.paused,
        endedStatus: lastMemento.endedStatus,
        clearEndedStatus: lastMemento.endedStatus == null,
        clearOpenItem: true,
        scoreHome: lastMemento.scoreHome,
        scoreAway: lastMemento.scoreAway,
        undoStack: newStack,
      );
      return;
    }

    if (state.items.isNotEmpty) {
      final newItems = state.items.sublist(0, state.items.length - 1);
      final (scoreA, scoreB, computed) = _recalculate(newItems);
      final newCoreLog = [...state.coreLog, UndoLast(nextSeq)];

      state = state.copyWith(
        coreLog: newCoreLog,
        items: computed,
        scoreHome: scoreA,
        scoreAway: scoreB,
        clearOpenItem: true,
        nextSeq: nextSeq,
      );
    }
  }
}

final matchAdminProvider =
    NotifierProvider<MatchAdminNotifier, MatchAdminState>(
      MatchAdminNotifier.new,
    );
