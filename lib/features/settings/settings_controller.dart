import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers.dart';
import 'settings_state.dart';

/// Gerenciador de estado local em memória para a tela de configurações.
class SettingsNotifier extends Notifier<SettingsState> {
  @override
  SettingsState build() => const SettingsState();

  /// Altera a preferência de idioma da interface.
  void setLanguage(LanguagePref language) {
    state = state.copyWith(language: language);
  }

  /// Alterna a notificação de abertura da lista da turma.
  void toggleTurmaOpened() {
    state = state.copyWith(notifTurmaOpened: !state.notifTurmaOpened);
  }

  /// Alterna a notificação de saída da lista de espera.
  void toggleWaitlistLeft() {
    state = state.copyWith(notifWaitlistLeft: !state.notifWaitlistLeft);
  }

  /// Alterna o lembrete de jogo.
  void toggleGameReminder() {
    state = state.copyWith(notifGameReminder: !state.notifGameReminder);
  }

  /// Alterna a notificação de resposta de feedback.
  void toggleFeedbackReply() {
    state = state.copyWith(notifFeedbackReply: !state.notifFeedbackReply);
  }

  /// Alterna sinais sonoros e táteis em quadra (placar e cronômetro).
  void toggleCourtSounds() {
    state = state.copyWith(courtSoundsEnabled: !state.courtSoundsEnabled);
  }

  /// Aumenta pontos por set (passo 2, máx 25).
  void increasePointsPerSet() {
    state = state.copyWith(pointsPerSet: math.min(25, state.pointsPerSet + 2));
  }

  /// Diminui pontos por set (passo 2, mín 15).
  void decreasePointsPerSet() {
    state = state.copyWith(pointsPerSet: math.max(15, state.pointsPerSet - 2));
  }

  /// Aumenta vitórias para descansar (passo 1, máx 3).
  void increaseWinsToRest() {
    state = state.copyWith(winsToRest: math.min(3, state.winsToRest + 1));
  }

  /// Diminui vitórias para descansar (passo 1, mín 0).
  void decreaseWinsToRest() {
    state = state.copyWith(winsToRest: math.max(0, state.winsToRest - 1));
  }

  /// Aumenta vagas por data (passo 1, máx 30).
  void increaseSpotsPerDate() {
    state = state.copyWith(spotsPerDate: math.min(30, state.spotsPerDate + 1));
  }

  /// Diminui vagas por data (passo 1, mín 6).
  void decreaseSpotsPerDate() {
    state = state.copyWith(spotsPerDate: math.max(6, state.spotsPerDate - 1));
  }

  /// Aumenta antecedência de abertura da lista (passo 12h, máx 96h).
  void increaseListOpensBefore() {
    state = state.copyWith(
      listOpensBeforeHours: math.min(96, state.listOpensBeforeHours + 12),
    );
  }

  /// Diminui antecedência de abertura da lista (passo 12h, mín 12h).
  void decreaseListOpensBefore() {
    state = state.copyWith(
      listOpensBeforeHours: math.max(12, state.listOpensBeforeHours - 12),
    );
  }

  /// Define quem vê as notas dos jogadores.
  void setNoteVisibility(NoteVisibility visibility) {
    state = state.copyWith(noteVisibility: visibility);
  }

  /// Define a visibilidade de Elo, ranking e confrontos.
  void setEloVisibility(EloVisibility visibility) {
    state = state.copyWith(eloVisibility: visibility);
  }

  /// Marca os dados como exportados.
  void exportData() {
    state = state.copyWith(isExported: true);
  }

  /// Abre confirmação de primeiro toque para apagar todos os dados do aparelho.
  void requestClearData() {
    state = state.copyWith(isConfirmingClearData: true);
  }

  /// Cancela a confirmação de exclusão dos dados do aparelho.
  void cancelClearData() {
    state = state.copyWith(isConfirmingClearData: false);
  }

  /// Apaga todas as tabelas salvas no SQLite Drift através do databaseProvider.
  Future<void> clearAllData() async {
    final db = ref.read(databaseProvider);
    await db.transaction(() async {
      await db.delete(db.attendance).go();
      await db.delete(db.occurrences).go();
      await db.delete(db.matchEvents).go();
      await db.delete(db.matches).go();
      await db.delete(db.players).go();
      await db.delete(db.turmas).go();
      await db.delete(db.drills).go();
      await db.delete(db.feedbacks).go();
    });
    state = state.copyWith(isConfirmingClearData: false, isDataCleared: true);
  }

  /// Abre diálogo/caixa de confirmação de exclusão.
  void askDelete() {
    state = state.copyWith(isConfirmingDelete: true);
  }

  /// Cancela o processo de exclusão da conta.
  void cancelDelete() {
    state = state.copyWith(isConfirmingDelete: false);
  }
}

/// Provider do estado das configurações.
final settingsProvider = NotifierProvider<SettingsNotifier, SettingsState>(
  SettingsNotifier.new,
);
