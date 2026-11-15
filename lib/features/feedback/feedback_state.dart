import 'package:flutter/foundation.dart';

import 'fixtures.dart';
import 'strings.dart';

/// Formata segundos no padrão mm:ss ou m:ss conforme protótipo (ex.: 0:00).
String formatFeedbackTime(int seconds) {
  final m = seconds ~/ 60;
  final s = (seconds % 60).toString().padLeft(2, '0');
  return '$m:$s';
}

/// Estado imutável da tela de Feedback.
@immutable
class FeedbackState {
  const FeedbackState({
    required this.kind,
    required this.text,
    required this.images,
    required this.audioState,
    required this.audioSecs,
    required this.audioPos,
    required this.includeDeviceInfo,
    required this.sent,
    required this.nextId,
    required this.history,
  });

  /// Estado inicial padrão conforme o protótipo (docs/design/v2/Feedback-v2.dc.html).
  factory FeedbackState.initial({
    FeedbackKind kind = FeedbackKind.bug,
    List<String> images = defaultFeedbackImages,
    List<FeedbackHistoryItem> history = defaultFeedbackHistory,
    int nextId = defaultFeedbackNextId,
  }) {
    return FeedbackState(
      kind: kind,
      text: '',
      images: List.unmodifiable(images),
      audioState: FeedbackAudioState.idle,
      audioSecs: 0,
      audioPos: 0,
      includeDeviceInfo: true,
      sent: false,
      nextId: nextId,
      history: List.unmodifiable(history),
    );
  }

  final FeedbackKind kind;
  final String text;
  final List<String> images;
  final FeedbackAudioState audioState;
  final int audioSecs;
  final int audioPos;
  final bool includeDeviceInfo;
  final bool sent;
  final int nextId;
  final List<FeedbackHistoryItem> history;

  /// Indica se há gravação de áudio pronta ou em reprodução.
  bool get hasAudio => audioState.hasAudio;

  /// Validação de envio: texto, ao menos uma imagem ou áudio gravado.
  bool get canSend => text.trim().isNotEmpty || images.isNotEmpty || hasAudio;

  /// Resumo dos anexos presentes para o rótulo do botão de envio e do histórico.
  String get attachmentsSummary {
    final parts = <String>[];
    if (text.trim().isNotEmpty) {
      parts.add('texto');
    }
    if (images.isNotEmpty) {
      parts.add(images.length == 1 ? '1 imagem' : '${images.length} imagens');
    }
    if (hasAudio) {
      parts.add('áudio ${formatFeedbackTime(audioSecs)}');
    }
    return parts.join(' + ');
  }

  /// Rótulo dinâmico do botão de envio.
  String get sendButtonLabel {
    if (!canSend) {
      return FeedbackStrings.cantSendHelp;
    }
    return '${FeedbackStrings.sendPrefix}$attachmentsSummary';
  }

  /// Protocolo gerado no último envio bem-sucedido.
  int get lastId => nextId - 1;

  FeedbackState copyWith({
    FeedbackKind? kind,
    String? text,
    List<String>? images,
    FeedbackAudioState? audioState,
    int? audioSecs,
    int? audioPos,
    bool? includeDeviceInfo,
    bool? sent,
    int? nextId,
    List<FeedbackHistoryItem>? history,
  }) {
    return FeedbackState(
      kind: kind ?? this.kind,
      text: text ?? this.text,
      images: images ?? this.images,
      audioState: audioState ?? this.audioState,
      audioSecs: audioSecs ?? this.audioSecs,
      audioPos: audioPos ?? this.audioPos,
      includeDeviceInfo: includeDeviceInfo ?? this.includeDeviceInfo,
      sent: sent ?? this.sent,
      nextId: nextId ?? this.nextId,
      history: history ?? this.history,
    );
  }
}
