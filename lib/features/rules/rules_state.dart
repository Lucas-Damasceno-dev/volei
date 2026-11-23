import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'content.dart';
import '../../l10n/app_localizations.dart';
import '../../l10n/l10n.dart';

/// Estado imutável da tela de regras.
@immutable
class RulesState {
  const RulesState({
    this.kind = RulesKind.court,
    this.query = '',
    this.openChapterId = 'quadra7',
    this.readChapterIds = const {'quadra6', 'quadra7'},
    this.quizIndex = 0,
    this.chosenAnswerIndex,
    this.score = 0,
  });

  /// Modalidade selecionada (Quadra ou Praia).
  final RulesKind kind;

  /// Texto atual da barra de pesquisa.
  final String query;

  /// ID do capítulo atualmente expandido (null se nenhum).
  final String? openChapterId;

  /// Conjunto de IDs de capítulos já lidos pelo usuário.
  final Set<String> readChapterIds;

  /// Índice da pergunta atual do quiz (0 .. N-1).
  final int quizIndex;

  /// Alternativa escolhida pelo usuário na pergunta atual (null se não respondida).
  final int? chosenAnswerIndex;

  /// Total de respostas corretas acumuladas no quiz.
  final int score;

  /// Lista completa de capítulos da modalidade ativa.
  List<RuleChapter> get currentKindChapters => switch (kind) {
    RulesKind.court => courtChapters,
    RulesKind.beach => beachChapters,
  };

  /// Lista de capítulos filtrada pelo termo de busca.
  List<RuleChapter> get filteredChapters =>
      currentKindChapters.where((c) => matchRuleSearch(c, query)).toList();

  /// Lista de capítulos filtrada considerando o idioma ativo.
  List<RuleChapter> localizedFilteredChapters({required bool isEn}) {
    final base = switch ((kind, isEn)) {
      (RulesKind.court, false) => courtChapters,
      (RulesKind.court, true) => courtChaptersEn,
      (RulesKind.beach, false) => beachChapters,
      (RulesKind.beach, true) => beachChaptersEn,
    };
    return base.where((c) => matchRuleSearch(c, query)).toList();
  }

  /// Pergunta ativa do quiz considerando o idioma ativo.
  QuizQuestion localizedQuiz({required bool isEn}) {
    final list = isEn ? quizQuestionsEn : quizQuestions;
    return list[quizIndex % list.length];
  }

  /// Pergunta ativa do quiz.
  QuizQuestion get currentQuiz =>
      quizQuestions[quizIndex % quizQuestions.length];

  /// Indica se a pergunta atual já foi respondida.
  bool get isQuizAnswered => chosenAnswerIndex != null;

  /// Indica se há termo de busca ativo.
  bool get isSearchActive => query.trim().isNotEmpty;

  /// Exibe o quiz se não houver busca ativa.
  bool get showQuiz => !isSearchActive;

  /// Quantidade de capítulos lidos na modalidade atual.
  int get currentKindReadCount =>
      readChapterIds.where((id) => id.startsWith(kind.prefix)).length;

  /// Total de capítulos na modalidade atual.
  int get currentKindTotalCount => currentKindChapters.length;

  /// Título dinâmico da seção de lista.
  String get listTitle =>
      localizedListTitle(lookupAppLocalizations(const Locale('pt')));

  String localizedListTitle(AppLocalizations l10n) => isSearchActive
      ? l10n.rulesSearchResultsTitle
      : (kind == RulesKind.court
            ? l10n.rulesCourtSectionTitle
            : l10n.rulesBeachSectionTitle);

  /// Texto formatado do contador de lidas (ex.: "2/10 lidas").
  String get readCountText =>
      localizedReadCountText(lookupAppLocalizations(const Locale('pt')));

  String localizedReadCountText(AppLocalizations l10n) =>
      l10n.rulesReadCount(currentKindReadCount, currentKindTotalCount);

  /// Verifica se um capítulo está expandido.
  bool isChapterOpen(String id) => openChapterId == id;

  /// Verifica se um capítulo está marcado como lido.
  bool isChapterRead(String id) => readChapterIds.contains(id);

  RulesState copyWith({
    RulesKind? kind,
    String? query,
    Object? openChapterId = _noChange,
    Set<String>? readChapterIds,
    int? quizIndex,
    Object? chosenAnswerIndex = _noChange,
    int? score,
  }) {
    return RulesState(
      kind: kind ?? this.kind,
      query: query ?? this.query,
      openChapterId: identical(openChapterId, _noChange)
          ? this.openChapterId
          : openChapterId as String?,
      readChapterIds: readChapterIds ?? this.readChapterIds,
      quizIndex: quizIndex ?? this.quizIndex,
      chosenAnswerIndex: identical(chosenAnswerIndex, _noChange)
          ? this.chosenAnswerIndex
          : chosenAnswerIndex as int?,
      score: score ?? this.score,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RulesState &&
          runtimeType == other.runtimeType &&
          kind == other.kind &&
          query == other.query &&
          openChapterId == other.openChapterId &&
          setEquals(readChapterIds, other.readChapterIds) &&
          quizIndex == other.quizIndex &&
          chosenAnswerIndex == other.chosenAnswerIndex &&
          score == other.score;

  @override
  int get hashCode => Object.hash(
    kind,
    query,
    openChapterId,
    Object.hashAll(readChapterIds),
    quizIndex,
    chosenAnswerIndex,
    score,
  );
}

const _noChange = Object();
