import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:volei/data/database/app_database.dart';
import 'package:volei/data/providers.dart';
import 'package:volei/features/feedback/feedback.dart';

import '../../helpers/db.dart';

void main() {
  group('FeedbackNotifier', () {
    late AppDatabase db;
    late ProviderContainer container;

    setUp(() {
      db = memoryDb();
      container = ProviderContainer(
        overrides: [
          feedbackAutoTimersProvider.overrideWithValue(false),
          dbOverride(db),
        ],
      );
    });

    tearDown(() async {
      container.dispose();
      await db.close();
    });

    test('estado inicial limpo conforme regra de app vazio', () {
      final state = container.read(feedbackControllerProvider);

      expect(state.kind, equals(FeedbackKind.bug));
      expect(state.text, isEmpty);
      expect(state.images, isEmpty);
      expect(state.audioState, equals(FeedbackAudioState.idle));
      expect(state.audioSecs, equals(0));
      expect(state.audioPos, equals(0));
      expect(state.includeDeviceInfo, isTrue);
      expect(state.sent, isFalse);
      expect(state.canSend, isFalse);
      expect(
        state.sendButtonLabel,
        equals('Escreva, anexe uma imagem ou grave um áudio'),
      );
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

    test('digitação atualiza texto e habilita envio', () {
      final notifier = container.read(feedbackControllerProvider.notifier);

      expect(container.read(feedbackControllerProvider).canSend, isFalse);

      notifier.setText('Botão não respondeu');
      final state = container.read(feedbackControllerProvider);
      expect(state.text, equals('Botão não respondeu'));
      expect(state.attachmentsSummary, equals('texto'));
      expect(state.sendButtonLabel, equals('ENVIAR · texto'));
      expect(state.canSend, isTrue);
    });

    test('gerenciamento de imagens respeita limite máximo de 3', () {
      final notifier = container.read(feedbackControllerProvider.notifier);

      expect(container.read(feedbackControllerProvider).images, isEmpty);

      notifier.addImage();
      expect(
        container.read(feedbackControllerProvider).images,
        equals(['galeria 1']),
      );
      expect(container.read(feedbackControllerProvider).canSend, isTrue);

      notifier.addImage();
      expect(
        container.read(feedbackControllerProvider).images,
        equals(['galeria 1', 'galeria 2']),
      );

      notifier.addImage();
      expect(
        container.read(feedbackControllerProvider).images,
        equals(['galeria 1', 'galeria 2', 'galeria 3']),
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
        equals(['galeria 1', 'galeria 3']),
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
      expect(state.canSend, isTrue);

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
      expect(state.canSend, isFalse);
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

    test(
      'envio grava no banco drift e persiste entre containers com mesmo db',
      () async {
        final notifier = container.read(feedbackControllerProvider.notifier);

        notifier.setText('Bug no placar');
        notifier.setKind(FeedbackKind.bug);
        await notifier.send();

        final state = container.read(feedbackControllerProvider);
        expect(state.sent, isTrue);
        expect(state.text, isEmpty);
        expect(state.images, isEmpty);

        // Verifica gravação no repositório drift
        final repo = container.read(feedbackRepositoryProvider);
        final all = await repo.getAllFeedback();
        expect(all.length, equals(1));
        expect(all.first.tipo, equals('bug'));
        expect(all.first.texto, equals('Bug no placar'));
        expect(all.first.status, equals('sent'));

        // Tocar em enviar outro restaura formulário mantendo app pronto
        notifier.sendAnother();
        final resetState = container.read(feedbackControllerProvider);
        expect(resetState.sent, isFalse);
        expect(resetState.images, isEmpty);

        // Recria container com o MESMO banco drift para provar persistência
        final container2 = ProviderContainer(
          overrides: [
            feedbackAutoTimersProvider.overrideWithValue(false),
            dbOverride(db),
          ],
        );
        addTearDown(container2.dispose);

        final repo2 = container2.read(feedbackRepositoryProvider);
        final all2 = await repo2.getAllFeedback();
        expect(all2.length, equals(1));
        expect(all2.first.texto, equals('Bug no placar'));
      },
    );
  });
}
