import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'content.dart';
import 'rules_state.dart';

/// Notifier que gerencia as interações e o estado da tela de regras.
class RulesNotifier extends Notifier<RulesState> {
  @override
  RulesState build() => const RulesState();

  /// Altera a modalidade (Quadra ou Praia), fechando qualquer capítulo aberto.
  void setKind(RulesKind kind) {
    if (state.kind == kind) return;
    state = state.copyWith(kind: kind, openChapterId: null);
  }

  /// Atualiza o texto da busca.
  void setSearchQuery(String query) {
    state = state.copyWith(query: query);
  }

  /// Limpa o texto da busca.
  void clearSearch() {
    if (state.query.isEmpty) return;
    state = state.copyWith(query: '');
  }

  /// Alterna o estado de expansão de um capítulo.
  /// Ao abrir, marca automaticamente o capítulo como lido.
  void toggleChapter(String chapterId) {
    final isOpen = state.openChapterId == chapterId;
    if (isOpen) {
      state = state.copyWith(openChapterId: null);
    } else {
      final updatedRead = {...state.readChapterIds, chapterId};
      state = state.copyWith(
        openChapterId: chapterId,
        readChapterIds: updatedRead,
      );
    }
  }

  /// Registra a resposta do usuário no quiz atual.
  /// Só processa a primeira escolha por pergunta.
  void chooseAnswer(int answerIndex) {
    if (state.isQuizAnswered) return;

    final isCorrect = answerIndex == state.currentQuiz.answerIndex;
    state = state.copyWith(
      chosenAnswerIndex: answerIndex,
      score: state.score + (isCorrect ? 1 : 0),
    );
  }

  /// Avança para a próxima pergunta do quiz (ciclando ao final).
  void nextQuiz() {
    final nextIndex = (state.quizIndex + 1) % quizQuestions.length;
    state = state.copyWith(quizIndex: nextIndex, chosenAnswerIndex: null);
  }

  /// Restaura o estado para os valores iniciais.
  void reset() {
    state = const RulesState();
  }
}

/// Provider do estado e controlador da tela de regras.
final rulesProvider = NotifierProvider<RulesNotifier, RulesState>(
  RulesNotifier.new,
);
