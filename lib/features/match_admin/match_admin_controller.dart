import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/match/match.dart';
import 'fixtures.dart';
import 'match_admin_state.dart';

import 'package:flutter/widgets.dart';

import '../../l10n/l10n.dart';

/// Notifier que gerencia todo o estado da tela de administração da partida.
class MatchAdminNotifier extends Notifier<MatchAdminState> {
  @override
  MatchAdminState build() {
    final initialItems = createInitialHistoryItems();
    final initialCoreLog = createInitialCoreLog();
    final (scoreA, scoreB, computedItems) = _recalculate(initialItems);

    return MatchAdminState(
      coreLog: initialCoreLog,
      items: computedItems,
      onCourt: List.of(defaultOnCourt),
      bench: List.of(defaultBench),
      subsCount: 1,
      selectedSubOut: 4, // 'Edu'
      selectedSubIn: 0, // 'Marcos'
      panel: MatchAdminPanel.none,
      paused: false,
      endedStatus: null,
      openItemId: null,
      scoreHome: scoreA,
      scoreAway: scoreB,
      nextSeq: 100,
      undoStack: const [],
    );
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

  /// Cria um snapshot do estado atual para ser empilhado no `undoStack`.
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

  /// Alterna entre pausar e retomar a partida.
  void togglePause([AppLocalizations? l10n]) {
    final loc = l10n ?? lookupAppLocalizations(const Locale("pt"));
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
    final loc = l10n ?? lookupAppLocalizations(const Locale("pt"));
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

  /// Ajusta a pontuação manualmente (+1 / -1) para um time específico.
  void adjustScore(Side side, int delta, [AppLocalizations? l10n]) {
    final loc = l10n ?? lookupAppLocalizations(const Locale("pt"));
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

  /// Encerra a partida com uma das 3 opções ('FINALIZADA', 'SALVA', 'ANULADA').
  void endMatch(String status) {
    final memento = _createMemento();
    state = state.copyWith(
      endedStatus: status,
      panel: MatchAdminPanel.none,
      paused: false,
      undoStack: [...state.undoStack, memento],
    );
  }

  /// Alterna a expansão da linha de um rali no histórico para correções.
  void toggleItemOpen(String itemId) {
    if (state.openItemId == itemId) {
      state = state.copyWith(clearOpenItem: true);
    } else {
      state = state.copyWith(openItemId: itemId);
    }
  }

  /// Corrige o vencedor de um rali no histórico ("Ponto foi do outro").
  void flipRally(String itemId) {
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
      newCoreLog.add(
        RallyCorrected(
          nextSeq,
          targetSeq: targetItem.targetSeq!,
          winner: newWinner,
        ),
      );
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

  /// Remove um rali do histórico ("Remover rali").
  void removeRally(String itemId) {
    final targetIndex = state.items.indexWhere((it) => it.id == itemId);
    if (targetIndex < 0) return;

    final targetItem = state.items[targetIndex];
    final memento = _createMemento();
    final nextSeq = state.nextSeq + 1;

    final updatedItems = state.items.where((it) => it.id != itemId).toList();
    final (scoreA, scoreB, computed) = _recalculate(updatedItems);

    final newCoreLog = List.of(state.coreLog);
    if (targetItem.targetSeq != null) {
      newCoreLog.add(RallyRemoved(nextSeq, targetSeq: targetItem.targetSeq!));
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

  /// Desfaz a última ação realizada (Undo).
  void undo() {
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

    // Se a pilha de mementos locais estiver vazia mas houver itens no histórico:
    if (state.items.isNotEmpty) {
      final nextSeq = state.nextSeq + 1;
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
