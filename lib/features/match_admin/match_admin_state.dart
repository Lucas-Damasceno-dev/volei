import 'package:flutter/foundation.dart';

import '../../core/match/match.dart';
import 'fixtures.dart';

/// Painéis secundários que podem ser abertos na tela.
enum MatchAdminPanel { none, substitution, adjustment, end }

/// Tipos de itens presentes no histórico do set.
enum MatchHistoryItemKind { point, adjustment, substitution, note }

/// Item exibido no histórico do set.
@immutable
class MatchHistoryItem {
  const MatchHistoryItem({
    required this.id,
    required this.seq,
    required this.kind,
    required this.text,
    this.side,
    this.targetSeq,
    this.da = 0,
    this.db = 0,
    this.score = '',
    this.isCorrected = false,
  });

  final String id;
  final int seq;
  final MatchHistoryItemKind kind;
  final String text;
  final Side? side;
  final int? targetSeq;
  final int da;
  final int db;
  final String score;
  final bool isCorrected;

  MatchHistoryItem copyWith({
    String? id,
    int? seq,
    MatchHistoryItemKind? kind,
    String? text,
    Side? side,
    int? targetSeq,
    int? da,
    int? db,
    String? score,
    bool? isCorrected,
  }) {
    return MatchHistoryItem(
      id: id ?? this.id,
      seq: seq ?? this.seq,
      kind: kind ?? this.kind,
      text: text ?? this.text,
      side: side ?? this.side,
      targetSeq: targetSeq ?? this.targetSeq,
      da: da ?? this.da,
      db: db ?? this.db,
      score: score ?? this.score,
      isCorrected: isCorrected ?? this.isCorrected,
    );
  }
}

/// Snapshot para desfazer (undo) do histórico e estado.
@immutable
class MatchAdminMemento {
  const MatchAdminMemento({
    required this.coreLog,
    required this.items,
    required this.onCourt,
    required this.bench,
    required this.subsCount,
    required this.paused,
    required this.endedStatus,
    required this.scoreHome,
    required this.scoreAway,
  });

  final List<MatchEvent> coreLog;
  final List<MatchHistoryItem> items;
  final List<String> onCourt;
  final List<String> bench;
  final int subsCount;
  final bool paused;
  final String? endedStatus;
  final int scoreHome;
  final int scoreAway;
}

/// Estado imutável do gerenciador de partida.
@immutable
class MatchAdminState {
  const MatchAdminState({
    this.matchId,
    this.teamHome = 'LARANJA',
    this.teamAway = 'AZUL',
    required this.coreLog,
    required this.items,
    required this.onCourt,
    required this.bench,
    required this.subsCount,
    required this.selectedSubOut,
    required this.selectedSubIn,
    required this.panel,
    required this.paused,
    required this.endedStatus,
    required this.openItemId,
    required this.scoreHome,
    required this.scoreAway,
    required this.nextSeq,
    this.undoStack = const [],
  });

  factory MatchAdminState.empty() {
    return const MatchAdminState(
      matchId: null,
      teamHome: 'LARANJA',
      teamAway: 'AZUL',
      coreLog: [],
      items: [],
      onCourt: defaultOnCourt,
      bench: defaultBench,
      subsCount: 0,
      selectedSubOut: 0,
      selectedSubIn: 0,
      panel: MatchAdminPanel.none,
      paused: false,
      endedStatus: null,
      openItemId: null,
      scoreHome: 0,
      scoreAway: 0,
      nextSeq: 1,
      undoStack: [],
    );
  }

  /// ID da partida ativa no banco drift, ou null se não houver partida em andamento.
  final String? matchId;

  /// Nome do time mandante (casa / laranja).
  final String teamHome;

  /// Nome do time visitante (fora / azul).
  final String teamAway;

  /// Log do core domain (`lib/core/match/match.dart`).
  final List<MatchEvent> coreLog;

  /// Linhas de histórico exibidas na tela.
  final List<MatchHistoryItem> items;

  /// Jogadores atualmente em quadra (6 posições).
  final List<String> onCourt;

  /// Jogadores disponíveis no banco de reservas.
  final List<String> bench;

  /// Quantidade de substituições realizadas no set atual.
  final int subsCount;

  /// Índice do jogador selecionado para sair na substituição (0..5).
  final int selectedSubOut;

  /// Índice do jogador selecionado para entrar na substituição.
  final int selectedSubIn;

  /// Painel aberto atualmente (ou `none` se fechado).
  final MatchAdminPanel panel;

  /// Se a partida está pausada.
  final bool paused;

  /// Status final da partida ('FINALIZADA', 'SALVA', 'ANULADA' ou null).
  final String? endedStatus;

  /// ID do item do histórico aberto para edição/correção.
  final String? openItemId;

  /// Placar do set para o time da casa (Laranja).
  final int scoreHome;

  /// Placar do set para o time visitante (Azul).
  final int scoreAway;

  /// Próximo número de sequência para eventos.
  final int nextSeq;

  /// Pilha de mementos para a ação de desfazer (Undo).
  final List<MatchAdminMemento> undoStack;

  /// Quantidade de ajustes manuais feitos no histórico ativo.
  int get adjustmentCount =>
      items.where((i) => i.kind == MatchHistoryItemKind.adjustment).length;

  /// Quantidade de substituições restantes no set (máx 6).
  int get subsRemaining => 6 - subsCount;

  MatchAdminState copyWith({
    String? matchId,
    bool clearMatchId = false,
    String? teamHome,
    String? teamAway,
    List<MatchEvent>? coreLog,
    List<MatchHistoryItem>? items,
    List<String>? onCourt,
    List<String>? bench,
    int? subsCount,
    int? selectedSubOut,
    int? selectedSubIn,
    MatchAdminPanel? panel,
    bool? paused,
    String? endedStatus,
    bool clearEndedStatus = false,
    String? openItemId,
    bool clearOpenItem = false,
    int? scoreHome,
    int? scoreAway,
    int? nextSeq,
    List<MatchAdminMemento>? undoStack,
  }) {
    return MatchAdminState(
      matchId: clearMatchId ? null : (matchId ?? this.matchId),
      teamHome: teamHome ?? this.teamHome,
      teamAway: teamAway ?? this.teamAway,
      coreLog: coreLog ?? this.coreLog,
      items: items ?? this.items,
      onCourt: onCourt ?? this.onCourt,
      bench: bench ?? this.bench,
      subsCount: subsCount ?? this.subsCount,
      selectedSubOut: selectedSubOut ?? this.selectedSubOut,
      selectedSubIn: selectedSubIn ?? this.selectedSubIn,
      panel: panel ?? this.panel,
      paused: paused ?? this.paused,
      endedStatus: clearEndedStatus ? null : (endedStatus ?? this.endedStatus),
      openItemId: clearOpenItem ? null : (openItemId ?? this.openItemId),
      scoreHome: scoreHome ?? this.scoreHome,
      scoreAway: scoreAway ?? this.scoreAway,
      nextSeq: nextSeq ?? this.nextSeq,
      undoStack: undoStack ?? this.undoStack,
    );
  }
}
