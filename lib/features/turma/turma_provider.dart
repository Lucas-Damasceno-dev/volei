import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/turma/turma.dart';
import 'turma_state.dart';

/// Gerenciador de estado em memória para a tela de Turma.
class TurmaNotifier extends Notifier<TurmaState> {
  @override
  TurmaState build() {
    return TurmaState.initial();
  }

  /// Alterna a presença do usuário logado:
  /// - Se confirmado: desiste e promove da espera (se houver).
  /// - Se na espera: sai da espera.
  /// - Se fora: confirma presença (vai para confirmados se houver vaga, ou entra na espera se cheio).
  void toggleMe() {
    final uid = state.currentUserId;
    if (state.isMeConfirmed) {
      final change = withdraw(state.roster, uid);
      final promoted = change.promoted.firstOrNull;
      state = state.copyWith(
        roster: change.roster,
        promotedPlayer: () => null,
        note: () => promoted != null
            ? 'Você saiu da lista → $promoted subiu da espera'
            : 'Você saiu da lista',
      );
    } else if (state.isMeWaiting) {
      final change = withdraw(state.roster, uid);
      state = state.copyWith(
        roster: change.roster,
        promotedPlayer: () => null,
        note: () => 'Você saiu da espera',
      );
    } else {
      final nextRoster = confirmPresence(state.roster, uid);
      final inWait = nextRoster.waiting.contains(uid);
      state = state.copyWith(
        roster: nextRoster,
        promotedPlayer: () => null,
        note: () => inWait ? 'Lista cheia: você entrou na espera' : '',
      );
    }
  }

  /// Simula a desistência de um jogador da lista (ou sai se for o próprio usuário).
  /// Promove o próximo da fila de espera automaticamente se houver vaga.
  void dropPlayer(String name) {
    if (name == state.currentUserId) {
      toggleMe();
      return;
    }
    final change = withdraw(state.roster, name);
    final promoted = change.promoted.firstOrNull;
    state = state.copyWith(
      roster: change.roster,
      promotedPlayer: () => promoted,
      note: () => promoted != null
          ? '$name desistiu → $promoted saiu da espera e foi avisado'
          : '$name desistiu',
    );
  }

  /// Alterna o cancelamento de uma data futura da pelada.
  void toggleDateCancellation(DateTime date) {
    final updated = Set<DateTime>.from(state.cancelledDates);
    final existing = updated
        .where(
          (c) =>
              c.year == date.year && c.month == date.month && c.day == date.day,
        )
        .toList();

    if (existing.isNotEmpty) {
      updated.removeWhere(
        (c) =>
            c.year == date.year && c.month == date.month && c.day == date.day,
      );
    } else {
      updated.add(date);
    }

    state = state.copyWith(cancelledDates: Set.unmodifiable(updated));
  }

  /// Adiciona um convidado à lista via regra de domínio [confirmPresence].
  void addGuest([String? name]) {
    final guestName = name ?? 'Convidado ${state.roster.confirmed.length + 1}';
    final nextRoster = confirmPresence(state.roster, guestName);
    final inWait = nextRoster.waiting.contains(guestName);
    state = state.copyWith(
      roster: nextRoster,
      note: () => inWait
          ? 'Lista cheia: $guestName entrou na espera'
          : '$guestName confirmado na pelada',
    );
  }

  /// Reinicia a tela para o estado inicial padrão.
  void reset() {
    state = TurmaState.initial(
      recurrence: state.recurrence,
      occurrenceDate: state.occurrenceDate,
      currentUserId: state.currentUserId,
    );
  }
}

/// Provider do estado da turma.
final turmaProvider = NotifierProvider<TurmaNotifier, TurmaState>(
  TurmaNotifier.new,
);
