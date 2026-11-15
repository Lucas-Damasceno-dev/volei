import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:volei/features/feedback/feedback.dart';

void main() {
  group('FeedbackNotifier', () {
    late ProviderContainer container;

    setUp(() {
      container = ProviderContainer(
        overrides: [feedbackAutoTimersProvider.overrideWithValue(false)],
      );
    });

    tearDown(() {
      container.dispose();
    });

    test('estado inicial reproduz o protótipo do design', () {
      final state = container.read(feedbackControllerProvider);

      expect(state.kind, equals(FeedbackKind.bug));
      expect(state.text, isEmpty);
      expect(state.images, equals(['captura · Scout']));
      expect(state.audioState, equals(FeedbackAudioState.idle));
      expect(state.audioSecs, equals(0));
      expect(state.audioPos, equals(0));
      expect(state.includeDeviceInfo, isTrue);
      expect(state.sent, isFalse);
      expect(state.nextId, equals(1043));
      expect(state.history.length, equals(2));
      expect(state.history.first.id, equals(1038));
      expect(state.canSend, isTrue);
      expect(state.sendButtonLabel, equals('ENVIAR · 1 imagem'));
    });

    test('alterna tipos de feedback e seus metadados', () {
      final notifier = container.read(feedbackControllerProvider.notifier);

      notifier.setKind(FeedbackKind.idea);
      var state = container.read(feedbackControllerProvider);
      expect(state.kind, equals(FeedbackKind.idea));
      expect(state.kind.icon, equals('+'));
      expect(state.kind.prompt, equals('QUAL A SUA IDEIA?'));

      notifier.setKind(FeedbackKind.praise);
      state = container.read(feedbackControllerProvider);
      expect(state.kind, equals(FeedbackKind.praise));
      expect(state.kind.icon, equals('♥'));

      notifier.setKind(FeedbackKind.other);
      state = container.read(feedbackControllerProvider);
      expect(state.kind, equals(FeedbackKind.other));
      expect(state.kind.icon, equals('?'));
    });

    test('digitação atualiza texto e rótulo de envio', () {
      final notifier = container.read(feedbackControllerProvider.notifier);

      notifier.setText('Botão não respondeu');
      final state = container.read(feedbackControllerProvider);
      expect(state.text, equals('Botão não respondeu'));
      expect(state.attachmentsSummary, equals('texto + 1 imagem'));
      expect(state.sendButtonLabel, equals('ENVIAR · texto + 1 imagem'));
    });

    test('gerenciamento de imagens respeita limite máximo de 3', () {
      final notifier = container.read(feedbackControllerProvider.notifier);

      // Começa com 1 imagem: ['captura · Scout']
      notifier.addImage();
      expect(
        container.read(feedbackControllerProvider).images,
        equals(['captura · Scout', 'galeria 2']),
      );

      notifier.addImage();
      expect(
        container.read(feedbackControllerProvider).images,
        equals(['captura · Scout', 'galeria 2', 'galeria 3']),
      );

      // Tentar adicionar quarta imagem não ultrapassa 3
      notifier.addImage();
      expect(
        container.read(feedbackControllerProvider).images.length,
        equals(3),
      );

      // Remover do meio
      notifier.removeImage(1);
      expect(
        container.read(feedbackControllerProvider).images,
        equals(['captura · Scout', 'galeria 3']),
      );

      // Remover restantes
      notifier.removeImage(0);
      notifier.removeImage(0);
      expect(container.read(feedbackControllerProvider).images, isEmpty);
      expect(container.read(feedbackControllerProvider).canSend, isFalse);
    });

    test('fluxo de gravação, playback e descarte de áudio', () {
      final notifier = container.read(feedbackControllerProvider.notifier);

      notifier.startRecording();
      var state = container.read(feedbackControllerProvider);
      expect(state.audioState, equals(FeedbackAudioState.recording));
      expect(state.audioSecs, equals(0));

      notifier.simulateAudioTick();
      notifier.simulateAudioTick();
      state = container.read(feedbackControllerProvider);
      expect(state.audioSecs, equals(2));

      notifier.stopRecording();
      state = container.read(feedbackControllerProvider);
      expect(state.audioState, equals(FeedbackAudioState.ready));
      expect(state.audioSecs, equals(2));
      expect(state.hasAudio, isTrue);

      // Reprodução
      notifier.togglePlayAudio();
      state = container.read(feedbackControllerProvider);
      expect(state.audioState, equals(FeedbackAudioState.playing));

      notifier.simulateAudioTick();
      state = container.read(feedbackControllerProvider);
      expect(state.audioPos, equals(1));

      // Pausar
      notifier.togglePlayAudio();
      state = container.read(feedbackControllerProvider);
      expect(state.audioState, equals(FeedbackAudioState.ready));

      // Descartar áudio
      notifier.discardAudio();
      state = container.read(feedbackControllerProvider);
      expect(state.audioState, equals(FeedbackAudioState.idle));
      expect(state.audioSecs, equals(0));
      expect(state.audioPos, equals(0));
    });

    test('toggle de dados do aparelho', () {
      final notifier = container.read(feedbackControllerProvider.notifier);
      expect(
        container.read(feedbackControllerProvider).includeDeviceInfo,
        isTrue,
      );

      notifier.toggleDeviceInfo();
      expect(
        container.read(feedbackControllerProvider).includeDeviceInfo,
        isFalse,
      );

      notifier.toggleDeviceInfo();
      expect(
        container.read(feedbackControllerProvider).includeDeviceInfo,
        isTrue,
      );
    });

    test('envio de feedback cria protocolo e insere no histórico', () {
      final notifier = container.read(feedbackControllerProvider.notifier);

      notifier.setText('Bug no placar');
      notifier.setKind(FeedbackKind.bug);
      notifier.send();

      final state = container.read(feedbackControllerProvider);
      expect(state.sent, isTrue);
      expect(state.lastId, equals(1043));
      expect(state.nextId, equals(1044));
      expect(state.text, isEmpty);
      expect(state.images, isEmpty);
      expect(state.history.length, equals(3));

      final first = state.history.first;
      expect(first.id, equals(1043));
      expect(first.kind, equals(FeedbackKind.bug));
      expect(first.title, equals('Bug no placar'));
      expect(first.status, equals(FeedbackStatus.sent));
      expect(first.when, equals('agora'));

      // Tocar em enviar outro restaura formulário
      notifier.sendAnother();
      final resetState = container.read(feedbackControllerProvider);
      expect(resetState.sent, isFalse);
      expect(resetState.images, equals(['captura · Scout']));
      expect(resetState.history.length, equals(3));
    });
  });
}
