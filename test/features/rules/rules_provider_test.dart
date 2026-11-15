import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:volei/features/rules/rules.dart';

void main() {
  group('RulesNotifier & RulesState', () {
    test('estado inicial corresponde ao protótipo', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final state = container.read(rulesProvider);

      expect(state.kind, RulesKind.court);
      expect(state.query, '');
      expect(state.openChapterId, 'quadra7');
      expect(state.readChapterIds, {'quadra6', 'quadra7'});
      expect(state.quizIndex, 0);
      expect(state.chosenAnswerIndex, isNull);
      expect(state.score, 0);
      expect(state.showQuiz, isTrue);
      expect(state.currentKindTotalCount, 10);
      expect(state.currentKindReadCount, 2);
      expect(state.readCountText, '2/10 lidas');
      expect(state.listTitle, 'CAPÍTULOS · QUADRA 6x6');
      expect(state.isChapterOpen('quadra7'), isTrue);
      expect(state.isChapterOpen('quadra6'), isFalse);
      expect(state.isChapterRead('quadra6'), isTrue);
      expect(state.isChapterRead('quadra7'), isTrue);
    });

    test(
      'alternar modalidade fecha capítulos e atualiza títulos e contagens',
      () {
        final container = ProviderContainer();
        addTearDown(container.dispose);

        final notifier = container.read(rulesProvider.notifier);

        notifier.setKind(RulesKind.beach);
        var state = container.read(rulesProvider);

        expect(state.kind, RulesKind.beach);
        expect(state.openChapterId, isNull);
        expect(state.currentKindTotalCount, 4);
        expect(state.currentKindReadCount, 0);
        expect(state.readCountText, '0/4 lidas');
        expect(state.listTitle, 'CAPÍTULOS · PRAIA 2x2');

        // Tocar em Praia novamente não altera
        notifier.setKind(RulesKind.beach);
        expect(container.read(rulesProvider).kind, RulesKind.beach);
      },
    );

    test(
      'busca sem acentos e multi-palavras filtra capítulos e esconde quiz',
      () {
        final container = ProviderContainer();
        addTearDown(container.dispose);

        final notifier = container.read(rulesProvider.notifier);

        // Busca sem acento para encontrar "Líbero"
        notifier.setSearchQuery('libero');
        var state = container.read(rulesProvider);
        expect(state.showQuiz, isFalse);
        expect(state.listTitle, 'RESULTADOS');
        expect(state.filteredChapters.length, 1);
        expect(state.filteredChapters.first.number, 19);

        // Busca multi-palavras específica
        notifier.setSearchQuery('antena teto');
        state = container.read(rulesProvider);
        expect(state.filteredChapters.length, 1);
        expect(state.filteredChapters.first.number, 8);

        // Busca sem correspondência
        notifier.setSearchQuery('termo inexitente');
        state = container.read(rulesProvider);
        expect(state.filteredChapters, isEmpty);

        // Limpar busca
        notifier.clearSearch();
        state = container.read(rulesProvider);
        expect(state.showQuiz, isTrue);
        expect(state.query, '');
        expect(state.filteredChapters.length, 10);
      },
    );

    test('toggleChapter abre, marca como lido e fecha', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(rulesProvider.notifier);

      // Abre a regra 8
      notifier.toggleChapter('quadra8');
      var state = container.read(rulesProvider);
      expect(state.openChapterId, 'quadra8');
      expect(state.isChapterRead('quadra8'), isTrue);
      expect(state.currentKindReadCount, 3);
      expect(state.readCountText, '3/10 lidas');

      // Toca novamente na regra 8 -> fecha, mas continua lida
      notifier.toggleChapter('quadra8');
      state = container.read(rulesProvider);
      expect(state.openChapterId, isNull);
      expect(state.isChapterRead('quadra8'), isTrue);
      expect(state.currentKindReadCount, 3);
    });

    test(
      'quiz: acerto incrementa placar, bloqueia múltiplas respostas e avança',
      () {
        final container = ProviderContainer();
        addTearDown(container.dispose);

        final notifier = container.read(rulesProvider.notifier);

        // Pergunta 1: gabarito é opção 0 ("Dentro")
        expect(container.read(rulesProvider).currentQuiz.answerIndex, 0);

        // Acerta
        notifier.chooseAnswer(0);
        var state = container.read(rulesProvider);
        expect(state.chosenAnswerIndex, 0);
        expect(state.score, 1);
        expect(state.isQuizAnswered, isTrue);

        // Segunda resposta na mesma pergunta é ignorada
        notifier.chooseAnswer(1);
        state = container.read(rulesProvider);
        expect(state.chosenAnswerIndex, 0);
        expect(state.score, 1);

        // Próxima pergunta
        notifier.nextQuiz();
        state = container.read(rulesProvider);
        expect(state.quizIndex, 1);
        expect(state.chosenAnswerIndex, isNull);
        expect(state.isQuizAnswered, isFalse);
        expect(state.score, 1);

        // Pergunta 2: gabarito é 1 ("Não"). Usuário erra escolhendo 0 ("Sim")
        notifier.chooseAnswer(0);
        state = container.read(rulesProvider);
        expect(state.chosenAnswerIndex, 0);
        expect(state.score, 1); // não incrementa

        // Reset
        notifier.reset();
        state = container.read(rulesProvider);
        expect(state.quizIndex, 0);
        expect(state.score, 0);
        expect(state.chosenAnswerIndex, isNull);
      },
    );
  });
}
