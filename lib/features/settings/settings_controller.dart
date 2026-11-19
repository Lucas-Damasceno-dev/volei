import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme_mode.dart';
import '../../data/providers.dart';
import '../../data/repositories/data_export.dart';
import '../../ui/local_notifications.dart';
import '../../ui/share.dart';
import 'settings_state.dart';

bool? _parseBool(String? raw) {
  if (raw == 'true') return true;
  if (raw == 'false') return false;
  return null;
}

T? _parseEnum<T extends Enum>(List<T> values, String? raw) {
  if (raw == null) return null;
  for (final v in values) {
    if (v.name == raw) return v;
  }
  return null;
}

/// Gerenciador de estado das configurações, persistido em `app_preferences`.
class SettingsNotifier extends Notifier<SettingsState> {
  final Set<String> _dirtyKeys = {};
  Future<void>? _hydration;

  @override
  SettingsState build() {
    _dirtyKeys.clear();
    _hydration = Future.microtask(hydrate);
    return const SettingsState();
  }

  /// Aguarda a carga inicial do SQLite.
  Future<void> ensureHydrated() => _hydration ??= hydrate();

  /// Carrega preferências salvas em `app_preferences` sem sobrescrever mutações locais.
  Future<void> hydrate() async {
    if (!ref.mounted) return;
    try {
      final raw = await ref.read(preferencesRepositoryProvider).loadAll();
      if (!ref.mounted || raw.isEmpty) return;

      var next = state;
      if (!_dirtyKeys.contains(SettingsKeys.language)) {
        final lang = _parseEnum(
          LanguagePref.values,
          raw[SettingsKeys.language],
        );
        if (lang != null) next = next.copyWith(language: lang);
      }
      if (!_dirtyKeys.contains(SettingsKeys.notifTurmaOpened)) {
        final v = _parseBool(raw[SettingsKeys.notifTurmaOpened]);
        if (v != null) next = next.copyWith(notifTurmaOpened: v);
      }
      if (!_dirtyKeys.contains(SettingsKeys.notifWaitlistLeft)) {
        final v = _parseBool(raw[SettingsKeys.notifWaitlistLeft]);
        if (v != null) next = next.copyWith(notifWaitlistLeft: v);
      }
      if (!_dirtyKeys.contains(SettingsKeys.notifGameReminder)) {
        final v = _parseBool(raw[SettingsKeys.notifGameReminder]);
        if (v != null) next = next.copyWith(notifGameReminder: v);
      }
      if (!_dirtyKeys.contains(SettingsKeys.notifFeedbackReply)) {
        final v = _parseBool(raw[SettingsKeys.notifFeedbackReply]);
        if (v != null) next = next.copyWith(notifFeedbackReply: v);
      }
      if (!_dirtyKeys.contains(SettingsKeys.courtSoundsEnabled)) {
        final v = _parseBool(raw[SettingsKeys.courtSoundsEnabled]);
        if (v != null) next = next.copyWith(courtSoundsEnabled: v);
      }
      if (!_dirtyKeys.contains(SettingsKeys.pointsPerSet)) {
        final v = int.tryParse(raw[SettingsKeys.pointsPerSet] ?? '');
        if (v != null) {
          next = next.copyWith(pointsPerSet: v.clamp(15, 25));
        }
      }
      if (!_dirtyKeys.contains(SettingsKeys.winsToRest)) {
        final v = int.tryParse(raw[SettingsKeys.winsToRest] ?? '');
        if (v != null) {
          next = next.copyWith(winsToRest: v.clamp(0, 3));
        }
      }
      if (!_dirtyKeys.contains(SettingsKeys.spotsPerDate)) {
        final v = int.tryParse(raw[SettingsKeys.spotsPerDate] ?? '');
        if (v != null) {
          next = next.copyWith(spotsPerDate: v.clamp(6, 30));
        }
      }
      if (!_dirtyKeys.contains(SettingsKeys.listOpensBeforeHours)) {
        final v = int.tryParse(raw[SettingsKeys.listOpensBeforeHours] ?? '');
        if (v != null) {
          next = next.copyWith(listOpensBeforeHours: v.clamp(12, 96));
        }
      }
      if (!_dirtyKeys.contains(SettingsKeys.noteVisibility)) {
        final vis = _parseEnum(
          NoteVisibility.values,
          raw[SettingsKeys.noteVisibility],
        );
        if (vis != null) next = next.copyWith(noteVisibility: vis);
      }
      if (!_dirtyKeys.contains(SettingsKeys.eloVisibility)) {
        final vis = _parseEnum(
          EloVisibility.values,
          raw[SettingsKeys.eloVisibility],
        );
        if (vis != null) next = next.copyWith(eloVisibility: vis);
      }
      if (!_dirtyKeys.contains(SettingsKeys.onboardingCompleted)) {
        final v = _parseBool(raw[SettingsKeys.onboardingCompleted]);
        if (v != null) next = next.copyWith(onboardingCompleted: v);
      }
      state = next;
    } catch (_) {
      // Ignora erro caso o banco não esteja disponível (ex.: teardown).
    }
  }

  void _save(String key, String value) {
    _dirtyKeys.add(key);
    unawaited(_persistKey(key, value));
  }

  Future<void> _persistKey(String key, String value) async {
    if (!ref.mounted) return;
    try {
      await ref.read(preferencesRepositoryProvider).set(key, value);
    } catch (_) {
      // Ignora erro caso o banco não esteja disponível (ex.: teardown).
    }
  }

  /// Altera a preferência de idioma da interface.
  void setLanguage(LanguagePref language) {
    state = state.copyWith(language: language);
    _save(SettingsKeys.language, language.name);
  }

  /// Alterna a notificação de abertura da lista da turma.
  void toggleTurmaOpened() {
    final next = !state.notifTurmaOpened;
    state = state.copyWith(notifTurmaOpened: next);
    _save(SettingsKeys.notifTurmaOpened, next.toString());
  }

  /// Alterna a notificação de saída da lista de espera.
  void toggleWaitlistLeft() {
    final next = !state.notifWaitlistLeft;
    state = state.copyWith(notifWaitlistLeft: next);
    _save(SettingsKeys.notifWaitlistLeft, next.toString());
  }

  /// Alterna o lembrete de jogo.
  void toggleGameReminder() {
    final next = !state.notifGameReminder;
    state = state.copyWith(notifGameReminder: next);
    _save(SettingsKeys.notifGameReminder, next.toString());
  }

  /// Alterna a notificação de resposta de feedback.
  void toggleFeedbackReply() {
    final next = !state.notifFeedbackReply;
    state = state.copyWith(notifFeedbackReply: next);
    _save(SettingsKeys.notifFeedbackReply, next.toString());
  }

  /// Alterna sinais sonoros e táteis em quadra (placar e cronômetro).
  void toggleCourtSounds() {
    final next = !state.courtSoundsEnabled;
    state = state.copyWith(courtSoundsEnabled: next);
    _save(SettingsKeys.courtSoundsEnabled, next.toString());
  }

  /// Aumenta pontos por set (passo 2, máx 25).
  void increasePointsPerSet() {
    final next = math.min(25, state.pointsPerSet + 2);
    state = state.copyWith(pointsPerSet: next);
    _save(SettingsKeys.pointsPerSet, next.toString());
  }

  /// Diminui pontos por set (passo 2, mín 15).
  void decreasePointsPerSet() {
    final next = math.max(15, state.pointsPerSet - 2);
    state = state.copyWith(pointsPerSet: next);
    _save(SettingsKeys.pointsPerSet, next.toString());
  }

  /// Aumenta vitórias para descansar (passo 1, máx 3).
  void increaseWinsToRest() {
    final next = math.min(3, state.winsToRest + 1);
    state = state.copyWith(winsToRest: next);
    _save(SettingsKeys.winsToRest, next.toString());
  }

  /// Diminui vitórias para descansar (passo 1, mín 0).
  void decreaseWinsToRest() {
    final next = math.max(0, state.winsToRest - 1);
    state = state.copyWith(winsToRest: next);
    _save(SettingsKeys.winsToRest, next.toString());
  }

  /// Aumenta vagas por data (passo 1, máx 30).
  void increaseSpotsPerDate() {
    final next = math.min(30, state.spotsPerDate + 1);
    state = state.copyWith(spotsPerDate: next);
    _save(SettingsKeys.spotsPerDate, next.toString());
  }

  /// Diminui vagas por data (passo 1, mín 6).
  void decreaseSpotsPerDate() {
    final next = math.max(6, state.spotsPerDate - 1);
    state = state.copyWith(spotsPerDate: next);
    _save(SettingsKeys.spotsPerDate, next.toString());
  }

  /// Aumenta antecedência de abertura da lista (passo 12h, máx 96h).
  void increaseListOpensBefore() {
    final next = math.min(96, state.listOpensBeforeHours + 12);
    state = state.copyWith(listOpensBeforeHours: next);
    _save(SettingsKeys.listOpensBeforeHours, next.toString());
  }

  /// Diminui antecedência de abertura da lista (passo 12h, mín 12h).
  void decreaseListOpensBefore() {
    final next = math.max(12, state.listOpensBeforeHours - 12);
    state = state.copyWith(listOpensBeforeHours: next);
    _save(SettingsKeys.listOpensBeforeHours, next.toString());
  }

  /// Define quem vê as notas dos jogadores.
  void setNoteVisibility(NoteVisibility visibility) {
    state = state.copyWith(noteVisibility: visibility);
    _save(SettingsKeys.noteVisibility, visibility.name);
  }

  /// Define a visibilidade de Elo, ranking e confrontos.
  void setEloVisibility(EloVisibility visibility) {
    state = state.copyWith(eloVisibility: visibility);
    _save(SettingsKeys.eloVisibility, visibility.name);
  }

  /// Marca o onboarding de primeiro acesso como concluído.
  Future<void> markOnboardingCompleted() async {
    _dirtyKeys.add(SettingsKeys.onboardingCompleted);
    state = state.copyWith(onboardingCompleted: true);
    await _persistKey(SettingsKeys.onboardingCompleted, 'true');
  }

  /// Exporta todo o banco SQLite em JSON e compartilha via [FileSharer].
  Future<String> exportData() async {
    final db = ref.read(databaseProvider);
    final json = await exportDatabaseToJson(db);
    await ref
        .read(fileSharerProvider)
        .shareFile(
          bytes: Uint8List.fromList(utf8.encode(json)),
          fileName: 'volei_backup.json',
          mimeType: 'application/json',
        );
    if (ref.mounted) {
      state = state.copyWith(isExported: true);
    }
    return json;
  }

  /// Abre confirmação de primeiro toque para apagar todos os dados do aparelho.
  void requestClearData() {
    state = state.copyWith(isConfirmingClearData: true);
  }

  /// Cancela a confirmação de exclusão dos dados do aparelho.
  void cancelClearData() {
    state = state.copyWith(isConfirmingClearData: false);
  }

  /// Apaga todas as tabelas salvas no SQLite Drift, cancela lembretes e reseta preferências.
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
      await db.delete(db.peladaSessions).go();
      await db.delete(db.appNotifications).go();
      await db.delete(db.appPreferences).go();
    });
    await ref.read(localNotifierProvider).replaceScheduled(const []);
    if (!ref.mounted) return;
    ref.read(themePrefProvider.notifier).resetToDefault();
    _dirtyKeys.clear();
    state = const SettingsState(isDataCleared: true);
  }

  /// Abre diálogo/caixa de confirmação de exclusão.
  void askDelete() {
    state = state.copyWith(isConfirmingDelete: true);
  }

  /// Cancela o processo de exclusão da conta.
  void cancelDelete() {
    state = state.copyWith(isConfirmingDelete: false);
  }

  /// Executa a exclusão completa da conta e dados locais.
  Future<void> confirmDeleteAccount() async {
    await clearAllData();
  }
}

/// Provider do estado das configurações.
final settingsProvider = NotifierProvider<SettingsNotifier, SettingsState>(
  SettingsNotifier.new,
);
