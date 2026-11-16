import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../app/theme.dart';
import '../../data/database/app_database.dart';
import '../../l10n/l10n.dart';
import 'feedback_controller.dart';
import 'feedback_state.dart';
import 'fixtures.dart';

/// Tela pública de feedback e ajuda do app de vôlei.
///
/// Reproduz o protótipo `docs/design/v2/Feedback-v2.dc.html`:
/// - Tipos de feedback: Bug, Ideia, Elogio e Outro
/// - Entrada de texto com prompt dinâmico por tipo
/// - Anexos simulados: galeria de imagens e gravação de áudio com ondas sonoras
/// - Alternância de inclusão de dados do aparelho
/// - Confirmação de envio com número de protocolo
/// - Lista de envios anteriores ("Meus Envios") com badges de status
/// - Compatível com temas Night e Sol, e alvos de toque >= 44 px

String _kindLabel(FeedbackKind kind, AppLocalizations l10n) => switch (kind) {
  FeedbackKind.bug => l10n.feedbackKindBug,
  FeedbackKind.idea => l10n.feedbackKindIdea,
  FeedbackKind.praise => l10n.feedbackKindPraise,
  FeedbackKind.other => l10n.feedbackKindOther,
};

String _kindPrompt(FeedbackKind kind, AppLocalizations l10n) => switch (kind) {
  FeedbackKind.bug => l10n.feedbackKindBugPrompt,
  FeedbackKind.idea => l10n.feedbackKindIdeaPrompt,
  FeedbackKind.praise => l10n.feedbackKindPraisePrompt,
  FeedbackKind.other => l10n.feedbackKindOtherPrompt,
};

String _kindPlaceholder(FeedbackKind kind, AppLocalizations l10n) =>
    switch (kind) {
      FeedbackKind.bug => l10n.feedbackKindBugPlaceholder,
      FeedbackKind.idea => l10n.feedbackKindIdeaPlaceholder,
      FeedbackKind.praise => l10n.feedbackKindPraisePlaceholder,
      FeedbackKind.other => l10n.feedbackKindOtherPlaceholder,
    };

String _statusLabel(FeedbackStatus status, AppLocalizations l10n) =>
    switch (status) {
      FeedbackStatus.inAnalysis => l10n.feedbackStatusInAnalysis,
      FeedbackStatus.resolved => l10n.feedbackStatusResolved,
      FeedbackStatus.sent => l10n.feedbackStatusSent,
    };

class FeedbackScreen extends ConsumerStatefulWidget {
  const FeedbackScreen({super.key, this.onBack});

  final VoidCallback? onBack;

  @override
  ConsumerState<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends ConsumerState<FeedbackScreen> {
  late final TextEditingController _textController;

  AppLocalizations get l10n => context.l10n;

  @override
  void initState() {
    super.initState();
    _textController = TextEditingController();
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(feedbackControllerProvider);
    final notifier = ref.read(feedbackControllerProvider.notifier);
    final c = context.colors;
    final l10n = context.l10n;

    // Sincroniza o controller de texto se o formulário foi limpo (ex.: após envio ou reset)
    if (state.text.isEmpty && _textController.text.isNotEmpty) {
      _textController.clear();
    }

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildHeader(context, c, l10n),
            const SizedBox(height: 12),
            if (!state.sent) ...[
              _buildTypeSelector(state, notifier, c, l10n),
              const SizedBox(height: 12),
              _buildTextInput(state, notifier, c, l10n),
              const SizedBox(height: 12),
              _buildAttachmentsSection(state, notifier, c, l10n),
              const SizedBox(height: 12),
              _buildDeviceInfoToggle(state, notifier, c, l10n),
              const SizedBox(height: 12),
              _buildSendButton(state, notifier, c, l10n),
            ] else ...[
              _buildSuccessCard(state, notifier, c, l10n),
            ],
            const SizedBox(height: 20),
            _buildHistorySection(state, c, l10n),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(
    BuildContext context,
    VoleiColors c,
    AppLocalizations l10n,
  ) {
    return Row(
      children: [
        SizedBox(
          width: 44,
          height: 44,
          child: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(22),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap:
                  widget.onBack ??
                  () {
                    if (Navigator.canPop(context)) {
                      Navigator.maybePop(context);
                    }
                  },
              child: Tooltip(
                message: l10n.feedbackBack,
                child: Icon(
                  Icons.arrow_back_ios_new_rounded,
                  size: 20,
                  color: c.text,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.feedbackKicker,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.4,
                  color: c.muted,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                l10n.feedbackTitle,
                style: TextStyle(
                  fontFamily: displayFont,
                  fontWeight: FontWeight.w800,
                  fontSize: 28,
                  height: 1.05,
                  color: c.text,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTypeSelector(
    FeedbackState state,
    FeedbackNotifier notifier,
    VoleiColors c,
    AppLocalizations l10n,
  ) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const spacing = 6.0;
        final totalSpacing = spacing * (FeedbackKind.values.length - 1);
        final itemWidth =
            (constraints.maxWidth - totalSpacing) / FeedbackKind.values.length;

        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: FeedbackKind.values.map((kind) {
            final isSelected = state.kind == kind;
            return SizedBox(
              width: itemWidth,
              height: 60,
              child: Material(
                color: isSelected ? c.teamA.withValues(alpha: 0.16) : c.surface,
                clipBehavior: Clip.antiAlias,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: BorderSide(
                    color: isSelected ? c.teamA : c.line,
                    width: isSelected ? 1.5 : c.borderWidth,
                  ),
                ),
                child: InkWell(
                  onTap: () => notifier.setKind(kind),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        kind.icon,
                        style: TextStyle(
                          fontFamily: displayFont,
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          height: 1.0,
                          color: isSelected ? c.teamA : c.text,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _kindLabel(kind, l10n),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: isSelected ? c.teamA : c.text,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }

  Widget _buildTextInput(
    FeedbackState state,
    FeedbackNotifier notifier,
    VoleiColors c,
    AppLocalizations l10n,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _kindPrompt(state.kind, l10n),
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.2,
            color: c.muted,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          decoration: BoxDecoration(
            color: c.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: c.line, width: c.borderWidth),
          ),
          child: TextField(
            controller: _textController,
            onChanged: notifier.setText,
            minLines: 4,
            maxLines: 5,
            style: TextStyle(
              fontSize: 14,
              height: 1.45,
              fontWeight: FontWeight.w500,
              color: c.text,
            ),
            decoration: InputDecoration(
              hintText: _kindPlaceholder(state.kind, l10n),
              hintStyle: TextStyle(
                fontSize: 14,
                color: c.muted,
                fontWeight: FontWeight.w400,
              ),
              contentPadding: const EdgeInsets.all(12),
              border: InputBorder.none,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAttachmentsSection(
    FeedbackState state,
    FeedbackNotifier notifier,
    VoleiColors c,
    AppLocalizations l10n,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.feedbackAttachmentsTitle,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.2,
            color: c.muted,
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 96,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ...state.images.asMap().entries.map((entry) {
                final index = entry.key;
                final label = entry.value;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: _buildImageThumbnail(
                    label,
                    () => notifier.removeImage(index),
                    c,
                  ),
                );
              }),
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: _buildAddImageButton(notifier, c),
              ),
              Expanded(child: _buildAudioAttachmentBox(state, notifier, c)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildImageThumbnail(
    String label,
    VoidCallback onRemove,
    VoleiColors c,
  ) {
    return Container(
      width: 72,
      height: 96,
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: c.line, width: c.borderWidth),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned(
            left: 8,
            right: 8,
            top: 8,
            height: 10,
            child: Container(
              decoration: BoxDecoration(
                color: c.line,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
          Positioned(
            left: 8,
            right: 20,
            top: 24,
            height: 26,
            child: Container(
              decoration: BoxDecoration(
                color: c.teamA.withValues(alpha: 0.8),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
          Positioned(
            left: 8,
            right: 8,
            top: 56,
            height: 8,
            child: Container(
              decoration: BoxDecoration(
                color: c.line,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 3),
              color: c.bg.withValues(alpha: 0.85),
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                  color: c.text,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
          Positioned(
            top: 0,
            right: 0,
            child: SizedBox(
              width: 44,
              height: 44,
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: onRemove,
                  borderRadius: BorderRadius.circular(22),
                  child: Center(
                    child: Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: c.bg.withValues(alpha: 0.85),
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: Tooltip(
                        message: l10n.feedbackRemoveImageLabel,
                        child: Text(
                          '×',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            height: 1.0,
                            color: c.text,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAddImageButton(FeedbackNotifier notifier, VoleiColors c) {
    return SizedBox(
      width: 72,
      height: 96,
      child: Material(
        color: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: c.muted.withValues(alpha: 0.5),
            width: c.borderWidth,
          ),
        ),
        child: InkWell(
          onTap: notifier.addImage,
          borderRadius: BorderRadius.circular(12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.image_outlined, size: 22, color: c.muted),
              const SizedBox(height: 4),
              Text(
                l10n.feedbackAddImageText,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: c.muted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAudioAttachmentBox(
    FeedbackState state,
    FeedbackNotifier notifier,
    VoleiColors c,
  ) {
    final audioState = state.audioState;

    if (audioState == FeedbackAudioState.idle) {
      return Container(
        height: 96,
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: c.line, width: c.borderWidth),
        ),
        clipBehavior: Clip.antiAlias,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: notifier.startRecording,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: c.danger,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.mic_none_rounded,
                    size: 22,
                    color: c.onTeam,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  l10n.feedbackRecordAudio,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: c.text,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (audioState == FeedbackAudioState.recording) {
      final timeStr = formatFeedbackTime(state.audioSecs);
      return Container(
        height: 96,
        decoration: BoxDecoration(
          color: c.danger.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: c.danger, width: c.borderWidth),
        ),
        clipBehavior: Clip.antiAlias,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: notifier.stopRecording,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: c.danger,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Container(
                      width: 14,
                      height: 14,
                      decoration: BoxDecoration(
                        color: c.onTeam,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          height: 22,
                          child: Row(
                            children: audioWaveformHeights.map((h) {
                              return Container(
                                width: 3,
                                height: h,
                                margin: const EdgeInsets.symmetric(
                                  horizontal: 1.5,
                                ),
                                decoration: BoxDecoration(
                                  color: c.danger.withValues(alpha: 0.8),
                                  borderRadius: BorderRadius.circular(2),
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          l10n.feedbackRecordingStatus(timeStr),
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: c.danger,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    // Estado ready ou playing
    final isPlaying = audioState == FeedbackAudioState.playing;
    final timeStr = isPlaying
        ? '${formatFeedbackTime(state.audioPos)} / ${formatFeedbackTime(state.audioSecs)}'
        : formatFeedbackTime(state.audioSecs);
    final progressFraction = state.audioSecs > 0
        ? (state.audioPos / state.audioSecs).clamp(0.0, 1.0)
        : 0.0;

    return Container(
      height: 96,
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: c.line, width: c.borderWidth),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        children: [
          SizedBox(
            width: 44,
            height: 44,
            child: Material(
              color: c.text,
              shape: const CircleBorder(),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: notifier.togglePlayAudio,
                child: Tooltip(
                  message: isPlaying
                      ? l10n.feedbackPauseAudio
                      : l10n.feedbackPlayAudio,
                  child: Icon(
                    isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                    size: 20,
                    color: c.bg,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(2),
                  child: Container(
                    height: 4,
                    color: c.line,
                    alignment: Alignment.centerLeft,
                    child: FractionallySizedBox(
                      widthFactor: progressFraction,
                      child: Container(color: c.teamA),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  l10n.feedbackAudioTimeLabel(timeStr),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: c.text,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 44,
            height: 44,
            child: Material(
              color: c.danger.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: notifier.discardAudio,
                child: Tooltip(
                  message: l10n.feedbackDiscardAudio,
                  child: Icon(
                    Icons.delete_outline_rounded,
                    size: 20,
                    color: c.danger,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDeviceInfoToggle(
    FeedbackState state,
    FeedbackNotifier notifier,
    VoleiColors c,
    AppLocalizations l10n,
  ) {
    return Material(
      color: c.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: c.line, width: c.borderWidth),
      ),
      child: InkWell(
        onTap: notifier.toggleDeviceInfo,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 26,
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(13),
                  color: state.includeDeviceInfo
                      ? c.success
                      : c.muted.withValues(alpha: 0.3),
                ),
                alignment: state.includeDeviceInfo
                    ? Alignment.centerRight
                    : Alignment.centerLeft,
                child: Container(
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: c.text,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.feedbackIncludeDeviceInfo,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: c.text,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l10n.feedbackDeviceInfoSubtitle,
                      style: TextStyle(fontSize: 11, color: c.muted),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSendButton(
    FeedbackState state,
    FeedbackNotifier notifier,
    VoleiColors c,
    AppLocalizations l10n,
  ) {
    final canSend = state.canSend;

    return SizedBox(
      height: 52,
      child: Material(
        color: canSend ? c.teamA : c.surface2,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          onTap: canSend ? () => notifier.send(l10n) : null,
          borderRadius: BorderRadius.circular(14),
          child: Center(
            child: Text(
              state.canSend
                  ? "${l10n.feedbackSendPrefix}${state.localizedAttachmentsSummary(l10n)}"
                  : l10n.feedbackCantSendHelp,
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 14,
                color: canSend ? c.onTeam : c.muted,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSuccessCard(
    FeedbackState state,
    FeedbackNotifier notifier,
    VoleiColors c,
    AppLocalizations l10n,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: c.success.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: c.success.withValues(alpha: 0.35),
          width: c.borderWidth,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(color: c.success, shape: BoxShape.circle),
            alignment: Alignment.center,
            child: Text(
              '✓',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: c.onTeam,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.feedbackSuccessTitle,
            style: TextStyle(
              fontFamily: displayFont,
              fontSize: 26,
              fontWeight: FontWeight.w800,
              height: 1.0,
              color: c.text,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            l10n.feedbackSuccessProtocol(state.lastId),
            style: TextStyle(fontSize: 13, height: 1.4, color: c.text),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 44,
            child: Material(
              color: c.success,
              borderRadius: BorderRadius.circular(12),
              child: InkWell(
                onTap: notifier.sendAnother,
                borderRadius: BorderRadius.circular(12),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: Center(
                    child: Text(
                      l10n.feedbackSendAnother,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: c.onTeam,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  FeedbackKind _kindFromId(String tipo) {
    for (final k in FeedbackKind.values) {
      if (k.id == tipo || k.name == tipo) return k;
    }
    return FeedbackKind.other;
  }

  FeedbackStatus _statusFromString(String status) {
    if (status == 'resolved') return FeedbackStatus.resolved;
    if (status == 'in_analysis') return FeedbackStatus.inAnalysis;
    return FeedbackStatus.sent;
  }

  String _formatDate(DateTime? dt) {
    if (dt == null) return 'agora';
    final now = DateTime.now();
    final diff = now.difference(dt);
    if (diff.inMinutes < 2) return 'agora';
    final months = [
      'jan',
      'fev',
      'mar',
      'abr',
      'mai',
      'jun',
      'jul',
      'ago',
      'set',
      'out',
      'nov',
      'dez',
    ];
    final day = dt.day.toString().padLeft(2, '0');
    final mon = months[dt.month - 1];
    return '$day $mon';
  }

  FeedbackHistoryItem feedbackEntryToHistoryItem(
    FeedbackEntry entry, [
    AppLocalizations? l10n,
  ]) {
    final loc = l10n ?? lookupAppLocalizations(const Locale('pt'));
    final kind = _kindFromId(entry.tipo);
    final status = _statusFromString(entry.status);

    String att = loc.feedbackAttachmentText;
    try {
      final decoded = jsonDecode(entry.anexos);
      if (decoded is Map<String, dynamic>) {
        final imgs = decoded['images'] as List?;
        final audio = decoded['audio'];
        final parts = <String>[loc.feedbackAttachmentText];
        if (imgs != null && imgs.isNotEmpty) {
          parts.add(
            imgs.length == 1
                ? loc.feedbackAttachmentImageSingle
                : loc.feedbackAttachmentImageMultiple(imgs.length),
          );
        }
        if (audio != null) {
          parts.add(loc.feedbackAttachmentAudio);
        }
        att = parts.join(' + ');
      }
    } catch (_) {
      att = loc.feedbackAttachmentText;
    }

    final numId = int.tryParse(entry.id) ?? (entry.id.hashCode.abs() % 100000);

    return FeedbackHistoryItem(
      id: numId,
      idString: entry.id,
      kind: kind,
      title: entry.texto,
      when: _formatDate(entry.createdAt),
      att: att,
      status: status,
    );
  }

  Widget _buildEmptyHistory(VoleiColors c, AppLocalizations l10n) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: c.line, width: c.borderWidth),
      ),
      child: Column(
        children: [
          SizedBox(
            height: 96,
            child: SvgPicture.asset('assets/illustrations/empty_court.svg'),
          ),
          const SizedBox(height: 12),
          Text(
            l10n.feedbackEmptyTitle,
            style: TextStyle(
              fontFamily: displayFont,
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: c.text,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            l10n.feedbackEmptyMessage,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: c.muted),
          ),
        ],
      ),
    );
  }

  Widget _buildHistorySection(
    FeedbackState state,
    VoleiColors c,
    AppLocalizations l10n,
  ) {
    final historyAsync = ref.watch(feedbackHistoryProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.feedbackMySubmissions,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.4,
            color: c.muted,
          ),
        ),
        const SizedBox(height: 8),
        historyAsync.when(
          loading: () => Padding(
            padding: const EdgeInsets.symmetric(vertical: 20),
            child: Center(
              child: SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator.adaptive(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(c.muted),
                ),
              ),
            ),
          ),
          error: (err, _) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Text(
              l10n.feedbackErrorLoadingHistory(err.toString()),
              style: TextStyle(fontSize: 12, color: c.danger),
            ),
          ),
          data: (entries) {
            if (entries.isEmpty) {
              return _buildEmptyHistory(c, l10n);
            }
            return Column(
              children: entries.map((entry) {
                final item = feedbackEntryToHistoryItem(entry, l10n);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: _buildHistoryCard(item, c, l10n),
                );
              }).toList(),
            );
          },
        ),
      ],
    );
  }

  Widget _buildHistoryCard(
    FeedbackHistoryItem item,
    VoleiColors c,
    AppLocalizations l10n,
  ) {
    Color badgeBg;
    Color badgeText;

    switch (item.status) {
      case FeedbackStatus.resolved:
        badgeBg = c.success.withValues(alpha: 0.14);
        badgeText = c.success;
      case FeedbackStatus.inAnalysis:
        badgeBg = c.warning.withValues(alpha: 0.14);
        badgeText = c.warning;
      case FeedbackStatus.sent:
        badgeBg = c.teamB.withValues(alpha: 0.16);
        badgeText = c.teamB;
    }

    return Container(
      constraints: const BoxConstraints(minHeight: 52),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: c.line, width: c.borderWidth),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          SizedBox(
            width: 22,
            child: Text(
              item.kind.icon,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: displayFont,
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: c.text,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  item.title,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: c.text,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  '#${item.displayId} · ${item.when} · ${item.att}',
                  style: TextStyle(fontSize: 11, color: c.muted),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
            decoration: BoxDecoration(
              color: badgeBg,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              _statusLabel(item.status, l10n),
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w800,
                color: badgeText,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
