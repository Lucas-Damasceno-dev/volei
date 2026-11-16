import 'package:flutter/widgets.dart';

import 'fixtures.dart';
import '../../l10n/app_localizations.dart';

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
    this.lastIdString,
    this.nextId,
    this.history = const [],
  });

  /// Estado inicial padrão sem dados mockados.
  factory FeedbackState.initial({
    FeedbackKind kind = FeedbackKind.bug,
    List<String> images = const [],
    List<FeedbackHistoryItem> history = const [],
    String? lastIdString,
    int? nextId,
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
      lastIdString: lastIdString,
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
  final String? lastIdString;
  final int? nextId;
  final List<FeedbackHistoryItem> history;

  /// Protocolo numérico para o template l10n.
  int get lastProtocolId =>
      int.tryParse(lastIdString ?? '') ?? (nextId != null ? nextId! - 1 : 1000);

  /// Protocolo gerado no último envio bem-sucedido.
  int get lastId => lastProtocolId;

  /// Indica se há gravação de áudio pronta ou em reprodução.
  bool get hasAudio => audioState.hasAudio;

  /// Validação de envio: texto, ao menos uma imagem ou áudio gravado.
  bool get canSend => text.trim().isNotEmpty || images.isNotEmpty || hasAudio;

  /// Resumo dos anexos presentes para o rótulo do botão de envio e do histórico.
  String get attachmentsSummary =>
      localizedAttachmentsSummary(lookupAppLocalizations(const Locale('pt')));

  String localizedAttachmentsSummary(AppLocalizations l10n) {
    final parts = <String>[];
    if (text.trim().isNotEmpty) {
      parts.add(l10n.feedbackAttachmentText);
    }
    if (images.isNotEmpty) {
      parts.add(
        images.length == 1
            ? l10n.feedbackAttachmentImageSingle
            : l10n.feedbackAttachmentImageMultiple(images.length),
      );
    }
    if (hasAudio) {
      parts.add(
        l10n.feedbackAttachmentAudioWithDuration(formatFeedbackTime(audioSecs)),
      );
    }
    return parts.join(' + ');
  }

  /// Rótulo dinâmico do botão de envio.
  String get sendButtonLabel =>
      localizedSendButtonLabel(lookupAppLocalizations(const Locale('pt')));

  String localizedSendButtonLabel(AppLocalizations l10n) {
    if (!canSend) {
      return l10n.feedbackSendDefaultLabel;
    }
    return '${l10n.feedbackSendPrefix}${localizedAttachmentsSummary(l10n)}';
  }

  FeedbackState copyWith({
    FeedbackKind? kind,
    String? text,
    List<String>? images,
    FeedbackAudioState? audioState,
    int? audioSecs,
    int? audioPos,
    bool? includeDeviceInfo,
    bool? sent,
    String? lastIdString,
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
      lastIdString: lastIdString ?? this.lastIdString,
      nextId: nextId ?? this.nextId,
      history: history ?? this.history,
    );
  }
}
