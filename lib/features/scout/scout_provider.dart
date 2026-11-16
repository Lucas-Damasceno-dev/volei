import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/match/match.dart';
import '../../l10n/l10n.dart';
import 'scout_state.dart';

AppLocalizations _loc([AppLocalizations? l10n]) =>
    l10n ?? lookupAppLocalizations(const Locale('pt'));

/// Gerenciador de estado em memória para a tela de Scout.
class ScoutNotifier extends Notifier<ScoutState> {
  @override
  ScoutState build() => ScoutState.initial();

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
    final short =
        '${state.selectedSkill.shortCode} ${quality.symbol} ${player.name}';
    final touch = ScoutTouch(
      skill: state.selectedSkill,
      quality: quality,
      playerName: player.name,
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
        ? loc.scoutPointByPlayer(state.selectedPlayer.name)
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
      state.selectedPlayer.name,
    );
    _endRally(winner: Side.away, why: why, l10n: loc);
  }

  /// Botão "PONTO DELES": registra vitória do Time B no rali.
  void recordOppPoint([AppLocalizations? l10n]) {
    final loc = _loc(l10n);
    final why = state.isQuickMode ? '' : loc.scoutPointOpponent;
    _endRally(winner: Side.away, why: why, l10n: loc);
  }

  /// Finaliza o rali, atualiza o placar e adiciona ao log visual.
  void _endRally({
    required Side winner,
    required String why,
    ScoutTouch? extra,
    AppLocalizations? l10n,
  }) {
    final loc = _loc(l10n);
    final snapshot = state.toSnapshot();

    final nextSeq = state.matchEvents.isEmpty
        ? 1
        : state.matchEvents.last.seq + 1;
    final newMatchEvents = [...state.matchEvents, RallyWon(nextSeq, winner)];
    final newScore = projectMatch(newMatchEvents);

    final touches = extra != null
        ? [...state.rallyTouches, extra]
        : state.rallyTouches;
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
      matchEvents: newMatchEvents,
      matchScore: newScore,
      rallyTouches: const [],
      selectedSkill: nextFund,
      momentum: trimmedMom,
      rallyLog: newLog,
      errorMenuOpen: false,
      history: trimmedHistory,
    );
  }

  /// Desfaz o último rali ou toque através de [UndoLast] e restauração de estado.
  void undo() {
    if (state.history.isEmpty) return;

    final snapshot = state.history.last;
    final trimmedHistory = state.history.sublist(0, state.history.length - 1);

    final nextSeq = state.matchEvents.isEmpty
        ? 1
        : state.matchEvents.last.seq + 1;
    final newMatchEvents = [...state.matchEvents, UndoLast(nextSeq)];
    final newScore = projectMatch(newMatchEvents);

    state = state.copyWith(
      matchEvents: newMatchEvents,
      matchScore: newScore,
      selectedPlayerIndex: snapshot.selectedPlayerIndex,
      selectedSkill: snapshot.selectedSkill,
      rallyTouches: snapshot.rallyTouches,
      momentum: snapshot.momentum,
      rallyLog: snapshot.rallyLog,
      errorMenuOpen: false,
      history: trimmedHistory,
    );
  }

  /// Reinicia o estado do scout para os padrões de fábrica.
  void reset() {
    state = ScoutState.initial();
  }
}

final scoutProvider = NotifierProvider<ScoutNotifier, ScoutState>(
  ScoutNotifier.new,
);
