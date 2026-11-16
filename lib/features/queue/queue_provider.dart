import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/queue/queue.dart';
import 'fixtures.dart';
import '../../l10n/l10n.dart';

/// Entrada de histórico de partida na fila.
@immutable
class QueueLogEntry {
  const QueueLogEntry({
    required this.gameNumber,
    required this.text,
    required this.star,
    this.winner,
    this.loser,
  });

  final int gameNumber;
  final String text;
  final bool star;
  final String? winner;
  final String? loser;

  String localizedText(AppLocalizations l10n) {
    if (winner != null && loser != null) {
      return star
          ? l10n.queueMatchLogConsecutive(winner!, loser!)
          : l10n.queueMatchLog(winner!, loser!);
    }
    return text;
  }
}

/// Estado da tela de fila.
@immutable
class QueueFeatureState {
  const QueueFeatureState({
    required this.queueState,
    required this.gameNumber,
    required this.history,
  });

  final QueueState queueState;
  final int gameNumber;
  final List<QueueLogEntry> history;

  QueueFeatureState copyWith({
    QueueState? queueState,
    int? gameNumber,
    List<QueueLogEntry>? history,
  }) {
    return QueueFeatureState(
      queueState: queueState ?? this.queueState,
      gameNumber: gameNumber ?? this.gameNumber,
      history: history ?? this.history,
    );
  }
}

/// Gerenciador de estado em memória para a fila da pelada.
class QueueNotifier extends Notifier<QueueFeatureState> {
  @override
  QueueFeatureState build() {
    return QueueFeatureState(
      queueState: startQueue(
        defaultQueueTeams.map((t) => t.id).toList(),
        winsToRest: 2,
      ),
      gameNumber: 1,
      history: const [],
    );
  }

  /// Registra a vitória de [winnerId] usando a regra de domínio de `core/queue`.
  void recordMatchWin(String winnerId) {
    final current = state.queueState;
    final next = recordWin(current, winnerId);

    final loserId = current.playing[0] == winnerId
        ? current.playing[1]
        : current.playing[0];

    final winnerTeam = getQueueTeam(winnerId);
    final loserTeam = getQueueTeam(loserId);

    final didRest = next.resting == winnerId;
    final text = didRest
        ? '${winnerTeam.name} venceu ${loserTeam.name} (2ª seguida)'
        : '${winnerTeam.name} venceu ${loserTeam.name}';

    final logEntry = QueueLogEntry(
      gameNumber: state.gameNumber,
      text: text,
      star: didRest,
      winner: winnerTeam.name,
      loser: loserTeam.name,
    );

    state = QueueFeatureState(
      queueState: next,
      gameNumber: state.gameNumber + 1,
      history: [logEntry, ...state.history].take(6).toList(),
    );
  }

  /// Reinicia a fila para o estado inicial.
  void reset() {
    state = QueueFeatureState(
      queueState: startQueue(
        defaultQueueTeams.map((t) => t.id).toList(),
        winsToRest: 2,
      ),
      gameNumber: 1,
      history: const [],
    );
  }
}

final queueProvider = NotifierProvider<QueueNotifier, QueueFeatureState>(
  QueueNotifier.new,
);
