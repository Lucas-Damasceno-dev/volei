import 'package:flutter/foundation.dart';

import 'strings.dart';

/// Tipos de reporte disponíveis para feedback.
enum FeedbackKind {
  bug(
    id: 'bug',
    icon: '!',
    label: FeedbackStrings.kindBug,
    prompt: FeedbackStrings.kindBugPrompt,
    placeholder: FeedbackStrings.kindBugPlaceholder,
  ),
  idea(
    id: 'sug',
    icon: '+',
    label: FeedbackStrings.kindIdea,
    prompt: FeedbackStrings.kindIdeaPrompt,
    placeholder: FeedbackStrings.kindIdeaPlaceholder,
  ),
  praise(
    id: 'elo',
    icon: '♥',
    label: FeedbackStrings.kindPraise,
    prompt: FeedbackStrings.kindPraisePrompt,
    placeholder: FeedbackStrings.kindPraisePlaceholder,
  ),
  other(
    id: 'out',
    icon: '?',
    label: FeedbackStrings.kindOther,
    prompt: FeedbackStrings.kindOtherPrompt,
    placeholder: FeedbackStrings.kindOtherPlaceholder,
  );

  const FeedbackKind({
    required this.id,
    required this.icon,
    required this.label,
    required this.prompt,
    required this.placeholder,
  });

  final String id;
  final String icon;
  final String label;
  final String prompt;
  final String placeholder;
}

/// Estado do anexo de áudio simulado.
enum FeedbackAudioState {
  idle,
  recording,
  ready,
  playing;

  bool get isRecording => this == FeedbackAudioState.recording;
  bool get isReady => this == FeedbackAudioState.ready;
  bool get isPlaying => this == FeedbackAudioState.playing;
  bool get hasAudio => isReady || isPlaying;
}

/// Status de acompanhamento do feedback.
enum FeedbackStatus {
  inAnalysis(FeedbackStrings.statusInAnalysis),
  resolved(FeedbackStrings.statusResolved),
  sent(FeedbackStrings.statusSent);

  const FeedbackStatus(this.label);
  final String label;
}

/// Registro no histórico de feedbacks enviados.
@immutable
class FeedbackHistoryItem {
  const FeedbackHistoryItem({
    required this.id,
    required this.kind,
    required this.title,
    required this.when,
    required this.att,
    required this.status,
  });

  final int id;
  final FeedbackKind kind;
  final String title;
  final String when;
  final String att;
  final FeedbackStatus status;

  FeedbackHistoryItem copyWith({
    int? id,
    FeedbackKind? kind,
    String? title,
    String? when,
    String? att,
    FeedbackStatus? status,
  }) {
    return FeedbackHistoryItem(
      id: id ?? this.id,
      kind: kind ?? this.kind,
      title: title ?? this.title,
      when: when ?? this.when,
      att: att ?? this.att,
      status: status ?? this.status,
    );
  }
}

/// Alturas das barras de onda simulando áudio gravando (docs/design/v2/Feedback-v2.dc.html).
const audioWaveformHeights = <double>[
  6,
  14,
  9,
  18,
  11,
  20,
  8,
  16,
  12,
  19,
  7,
  13,
];

/// ID inicial do próximo feedback a ser enviado.
const defaultFeedbackNextId = 1043;

/// Lista inicial de anexos de imagem do protótipo (simula abertura a partir da tela).
const defaultFeedbackImages = <String>['captura · Scout'];

/// Histórico inicial de envios do protótipo (docs/design/v2/Feedback-v2.dc.html).
const defaultFeedbackHistory = <FeedbackHistoryItem>[
  FeedbackHistoryItem(
    id: 1038,
    kind: FeedbackKind.idea,
    title: 'Poder escolher a cor dos times',
    when: '12 nov',
    att: 'texto',
    status: FeedbackStatus.inAnalysis,
  ),
  FeedbackHistoryItem(
    id: 1021,
    kind: FeedbackKind.bug,
    title: 'Placar não girou a rotação no side-out',
    when: '05 nov',
    att: 'texto + imagem',
    status: FeedbackStatus.resolved,
  ),
];
