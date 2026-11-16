import 'package:flutter/foundation.dart';

/// Tipos de reporte disponíveis para feedback.
enum FeedbackKind {
  bug(
    id: 'bug',
    icon: '!',
    label: 'Bug',
    prompt: 'O QUE ACONTECEU?',
    placeholder: 'Ex.: marquei ponto e o placar não mudou. O que você esperava que acontecesse?',
  ),
  idea(
    id: 'sug',
    icon: '+',
    label: 'Ideia',
    prompt: 'QUAL A SUA IDEIA?',
    placeholder: 'Ex.: poder escolher a cor dos times',
  ),
  praise(
    id: 'elo',
    icon: '♥',
    label: 'Elogio',
    prompt: 'O QUE VOCÊ CURTIU?',
    placeholder: 'Conta pra gente!',
  ),
  other(
    id: 'out',
    icon: '?',
    label: 'Outro',
    prompt: 'MENSAGEM',
    placeholder: 'Escreva aqui',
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
  inAnalysis('em análise'),
  resolved('resolvido'),
  sent('enviado');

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
