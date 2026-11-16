import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/database/app_database.dart';
import '../../data/providers.dart';
import '../../l10n/app_localizations.dart';
import 'feedback_state.dart';
import 'fixtures.dart';

/// Provider reativo com a lista de todos os feedbacks gravados no banco drift.
final feedbackHistoryProvider = StreamProvider<List<FeedbackEntry>>((ref) {
  return ref.watch(feedbackRepositoryProvider).watchAllFeedback();
});

/// Provider que controla se os timers de áudio (gravação/playback) rodam periodicamente.
/// Em testes de widget sem controle de fakeAsync, pode ser sobreposto para false.
final feedbackAutoTimersProvider = Provider<bool>((ref) => true);

/// Notifier que gerencia o estado da tela de feedback e ajuda.
class FeedbackNotifier extends Notifier<FeedbackState> {
  Timer? _timer;

  @override
  FeedbackState build() {
    ref.onDispose(_cancelTimer);
    return FeedbackState.initial();
  }

  void _cancelTimer() {
    _timer?.cancel();
    _timer = null;
  }

  /// Seleciona o tipo de feedback (Bug, Ideia, Elogio, Outro).
  void setKind(FeedbackKind kind) {
    state = state.copyWith(kind: kind);
  }

  /// Atualiza o texto da mensagem.
  void setText(String text) {
    state = state.copyWith(text: text);
  }

  /// Adiciona uma nova imagem simulada da galeria (limite de 3 imagens conforme protótipo).
  void addImage() {
    if (state.images.length >= 3) return;
    final nextNumber = state.images.length + 1;
    final updated = [...state.images, 'galeria $nextNumber'];
    state = state.copyWith(images: updated);
  }

  /// Remove a imagem do índice especificado.
  void removeImage(int index) {
    if (index < 0 || index >= state.images.length) return;
    final updated = [...state.images]..removeAt(index);
    state = state.copyWith(images: updated);
  }

  /// Inicia a gravação simulada de áudio.
  void startRecording() {
    _cancelTimer();
    state = state.copyWith(
      audioState: FeedbackAudioState.recording,
      audioSecs: 0,
      audioPos: 0,
    );

    if (ref.read(feedbackAutoTimersProvider)) {
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (state.audioState != FeedbackAudioState.recording) {
          _cancelTimer();
          return;
        }
        final nextSecs = math.min(120, state.audioSecs + 1);
        state = state.copyWith(audioSecs: nextSecs);
      });
    }
  }

  /// Para a gravação simulada de áudio e define o estado como pronto para reprodução.
  void stopRecording() {
    _cancelTimer();
    final secs = math.max(1, state.audioSecs);
    state = state.copyWith(
      audioState: FeedbackAudioState.ready,
      audioSecs: secs,
      audioPos: 0,
    );
  }

  /// Alterna reprodução e pausa do áudio gravado.
  void togglePlayAudio() {
    if (state.audioState == FeedbackAudioState.playing) {
      _cancelTimer();
      state = state.copyWith(audioState: FeedbackAudioState.ready);
      return;
    }

    if (state.audioState == FeedbackAudioState.ready) {
      state = state.copyWith(audioState: FeedbackAudioState.playing);
      if (ref.read(feedbackAutoTimersProvider)) {
        _timer = Timer.periodic(const Duration(seconds: 1), (_) {
          if (state.audioState != FeedbackAudioState.playing) {
            _cancelTimer();
            return;
          }
          final nextPos = state.audioPos + 1;
          if (nextPos >= state.audioSecs) {
            _cancelTimer();
            state = state.copyWith(
              audioState: FeedbackAudioState.ready,
              audioPos: 0,
            );
          } else {
            state = state.copyWith(audioPos: nextPos);
          }
        });
      }
    }
  }

  /// Descarta o áudio gravado voltando ao estado inicial (idle).
  void discardAudio() {
    _cancelTimer();
    state = state.copyWith(
      audioState: FeedbackAudioState.idle,
      audioSecs: 0,
      audioPos: 0,
    );
  }

  /// Alterna o envio de dados do aparelho (versão, SO, tela atual).
  void toggleDeviceInfo() {
    state = state.copyWith(includeDeviceInfo: !state.includeDeviceInfo);
  }

  /// Envia o feedback, gravando no banco drift e atualizando o estado.
  Future<void> send([AppLocalizations? l10n]) async {
    if (!state.canSend) return;

    final loc = l10n ?? lookupAppLocalizations(const Locale('pt'));
    final id = DateTime.now().microsecondsSinceEpoch.toString();
    final repo = ref.read(feedbackRepositoryProvider);

    final title = state.text.trim().isNotEmpty
        ? state.text.trim()
        : (state.hasAudio
              ? loc.feedbackAudioTitle(formatFeedbackTime(state.audioSecs))
              : loc.feedbackImageAttached);

    final audioPath = state.hasAudio ? 'audio_${state.audioSecs}s.m4a' : null;

    await repo.submitFeedback(
      id: id,
      tipo: state.kind.id,
      texto: title,
      images: state.images,
      audioPath: audioPath,
      status: 'sent',
      createdAt: DateTime.now(),
    );

    final numId =
        int.tryParse(id) ?? (DateTime.now().microsecondsSinceEpoch % 1000000);

    final newItem = FeedbackHistoryItem(
      id: numId,
      idString: id,
      kind: state.kind,
      title: title,
      when: loc.feedbackWhenNow,
      att: state.localizedAttachmentsSummary(loc),
      status: FeedbackStatus.sent,
    );

    _cancelTimer();
    state = state.copyWith(
      sent: true,
      lastIdString: id,
      nextId: numId + 1,
      history: [newItem, ...state.history],
      text: '',
      images: const [],
      audioState: FeedbackAudioState.idle,
      audioSecs: 0,
      audioPos: 0,
    );
  }

  /// Volta para o formulário de edição para enviar outro feedback.
  void sendAnother() {
    _cancelTimer();
    state = state.copyWith(
      sent: false,
      images: const [],
      text: '',
      audioState: FeedbackAudioState.idle,
      audioSecs: 0,
      audioPos: 0,
    );
  }

  /// Reinicia todo o estado para valores iniciais.
  void reset() {
    _cancelTimer();
    state = FeedbackState.initial();
  }

  /// Método utilitário para avançar o tempo em testes determinísticos sem timers periódicos.
  void simulateAudioTick() {
    if (state.audioState == FeedbackAudioState.recording) {
      state = state.copyWith(audioSecs: math.min(120, state.audioSecs + 1));
    } else if (state.audioState == FeedbackAudioState.playing) {
      final nextPos = state.audioPos + 1;
      if (nextPos >= state.audioSecs) {
        state = state.copyWith(
          audioState: FeedbackAudioState.ready,
          audioPos: 0,
        );
      } else {
        state = state.copyWith(audioPos: nextPos);
      }
    }
  }
}

final feedbackControllerProvider =
    NotifierProvider<FeedbackNotifier, FeedbackState>(FeedbackNotifier.new);
