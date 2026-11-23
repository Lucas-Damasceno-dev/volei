import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import 'content.dart';
import 'rules_provider.dart';
import 'rules_state.dart';
import '../../l10n/l10n.dart';

/// Tela pública de regras oficiais do vôlei (quadra e praia).
///
/// Reproduz fielmente o protótipo `docs/design/v2/Regras-v2.dc.html`:
/// - Seletor de modalidade no cabeçalho (Quadra 6x6 e Praia 2x2)
/// - Busca sem acentos em tempo real com filtro por palavras-chave
/// - Quiz diário com placar acumulado de acertos e feedback interativo
/// - Lista de capítulos com badge numérico colorido, "Na prática" e marcação de lidas
/// - Suporte total a temas Night e Sol com alvos de toque ≥ 44 px.
class RulesScreen extends ConsumerStatefulWidget {
  const RulesScreen({super.key, this.onBack});

  /// Ação customizada ao tocar no botão de voltar.
  /// Se omitido, executa `Navigator.maybePop(context)`.
  final VoidCallback? onBack;

  @override
  ConsumerState<RulesScreen> createState() => _RulesScreenState();
}

class _RulesScreenState extends ConsumerState<RulesScreen> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    final initialQuery = ref.read(rulesProvider).query;
    _searchController = TextEditingController(text: initialQuery);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _handleBack() {
    if (widget.onBack != null) {
      widget.onBack!();
    } else if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(rulesProvider);
    final notifier = ref.read(rulesProvider.notifier);

    // Sincroniza se o controller divergir externamente
    if (_searchController.text != state.query) {
      _searchController.value = _searchController.value.copyWith(
        text: state.query,
        selection: TextSelection.collapsed(offset: state.query.length),
      );
    }

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: [
          _RulesHeader(
            selectedKind: state.kind,
            onBack: _handleBack,
            onKindChanged: notifier.setKind,
          ),
          const SizedBox(height: 12),
          _SearchBar(
            controller: _searchController,
            hasText: state.query.isNotEmpty,
            onChanged: notifier.setSearchQuery,
            onClear: () {
              _searchController.clear();
              notifier.clearSearch();
            },
          ),
          if (state.showQuiz) ...[
            const SizedBox(height: 12),
            _QuizCard(
              state: state,
              onChooseAnswer: notifier.chooseAnswer,
              onNextQuiz: notifier.nextQuiz,
            ),
          ],
          const SizedBox(height: 12),
          _ChaptersSection(
            state: state,
            onToggleChapter: notifier.toggleChapter,
          ),
          const SizedBox(height: 12),
          const _DisclaimerText(),
        ],
      ),
    );
  }
}

/// Cabeçalho da tela com botão voltar, título e seletor de modalidade.
class _RulesHeader extends StatelessWidget {
  const _RulesHeader({
    required this.selectedKind,
    required this.onBack,
    required this.onKindChanged,
  });

  final RulesKind selectedKind;
  final VoidCallback onBack;
  final ValueChanged<RulesKind> onKindChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Semantics(
          label: context.l10n.rulesBack,
          button: true,
          child: SizedBox(
            width: 44,
            height: 44,
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(22),
                onTap: onBack,
                child: Icon(
                  Icons.chevron_left_rounded,
                  size: 28,
                  color: c.text,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 4),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                context.l10n.rulesKicker,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.4,
                  color: c.muted,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                context.l10n.rulesTitle,
                style: TextStyle(
                  fontFamily: displayFont,
                  fontWeight: FontWeight.w800,
                  fontSize: 30,
                  height: 1.05,
                  color: c.text,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        _KindSelector(selectedKind: selectedKind, onKindChanged: onKindChanged),
      ],
    );
  }
}

/// Seletor segmentado compacto de modalidade (Quadra / Praia).
class _KindSelector extends StatelessWidget {
  const _KindSelector({
    required this.selectedKind,
    required this.onKindChanged,
  });

  final RulesKind selectedKind;
  final ValueChanged<RulesKind> onKindChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: c.line, width: c.borderWidth),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final kind in RulesKind.values)
            _KindOptionButton(
              label: _kindLabel(context.l10n, kind),
              isSelected: kind == selectedKind,
              onTap: () => onKindChanged(kind),
            ),
        ],
      ),
    );
  }
}

class _KindOptionButton extends StatelessWidget {
  const _KindOptionButton({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return Semantics(
      selected: isSelected,
      button: true,
      label: label,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(9),
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            height: 44,
            constraints: const BoxConstraints(minWidth: 44),
            padding: const EdgeInsets.symmetric(horizontal: 12),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: isSelected ? c.text : Colors.transparent,
              borderRadius: BorderRadius.circular(9),
            ),
            child: Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 13,
                color: isSelected ? c.bg : c.muted,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Barra de pesquisa com suporte a limpeza rápida e alvo de toque de 48 px.
class _SearchBar extends StatelessWidget {
  const _SearchBar({
    required this.controller,
    required this.hasText,
    required this.onChanged,
    required this.onClear,
  });

  final TextEditingController controller;
  final bool hasText;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return Semantics(
      label: context.l10n.rulesSearchAriaLabel,
      child: Container(
        height: 48,
        padding: const EdgeInsets.only(left: 12, right: 4),
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: c.line, width: c.borderWidth),
        ),
        child: Row(
          children: [
            Icon(Icons.search_rounded, size: 20, color: c.muted),
            const SizedBox(width: 8),
            Expanded(
              child: TextField(
                controller: controller,
                onChanged: onChanged,
                style: TextStyle(
                  color: c.text,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
                decoration: InputDecoration(
                  hintText: context.l10n.rulesSearchPlaceholder,
                  hintStyle: TextStyle(
                    color: c.muted,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                  border: InputBorder.none,
                  isDense: true,
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ),
            if (hasText)
              SizedBox(
                width: 44,
                height: 44,
                child: IconButton(
                  tooltip: context.l10n.rulesClearSearch,
                  icon: Icon(Icons.close_rounded, size: 18, color: c.muted),
                  onPressed: onClear,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Card do Quiz do Dia com marca d'água geométrica e feedback em tempo real.
class _QuizCard extends StatelessWidget {
  const _QuizCard({
    required this.state,
    required this.onChooseAnswer,
    required this.onNextQuiz,
  });

  final RulesState state;
  final ValueChanged<int> onChooseAnswer;
  final VoidCallback onNextQuiz;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final isEn = Localizations.localeOf(context).languageCode == 'en';
    final quiz = state.localizedQuiz(isEn: isEn);
    final answered = state.isQuizAnswered;

    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: Container(
        decoration: BoxDecoration(
          color: c.teamA,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: c.line,
            width: c.borderWidth > 1 ? c.borderWidth : 0,
          ),
        ),
        child: Stack(
          children: [
            // Marca d'água geométrica angular do protótipo
            Positioned(
              right: -30,
              top: -30,
              child: Transform.rotate(
                angle: 18 * math.pi / 180,
                child: Container(
                  width: 140,
                  height: 140,
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: c.onTeam.withValues(alpha: 0.14),
                      width: 3,
                    ),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        context.l10n.rulesQuizKicker(
                          state.quizIndex + 1,
                          quizQuestions.length,
                        ),
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.4,
                          color: c.onTeam,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: c.bg,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                            color: c.line,
                            width: c.borderWidth > 1 ? c.borderWidth : 0,
                          ),
                        ),
                        child: Text(
                          context.l10n.rulesQuizScore(state.score),
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: c.text,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    quiz.question,
                    style: TextStyle(
                      fontFamily: displayFont,
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      height: 1.05,
                      color: c.onTeam,
                    ),
                  ),
                  const SizedBox(height: 10),
                  for (int i = 0; i < quiz.options.length; i++)
                    _QuizOptionButton(
                      text: quiz.options[i],
                      optionIndex: i,
                      isAnswered: answered,
                      isCorrect: i == quiz.answerIndex,
                      isChosen: state.chosenAnswerIndex == i,
                      onTap: () => onChooseAnswer(i),
                    ),
                  if (answered) ...[
                    const SizedBox(height: 6),
                    _QuizExplanationBox(
                      why: quiz.why,
                      reference: quiz.reference,
                      onNextQuiz: onNextQuiz,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Alternativa de resposta do quiz com estilização condicional pós-resposta.
class _QuizOptionButton extends StatelessWidget {
  const _QuizOptionButton({
    required this.text,
    required this.optionIndex,
    required this.isAnswered,
    required this.isCorrect,
    required this.isChosen,
    required this.onTap,
  });

  final String text;
  final int optionIndex;
  final bool isAnswered;
  final bool isCorrect;
  final bool isChosen;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    Color bg;
    Color fg;
    String mark = '';

    if (isAnswered && isCorrect) {
      bg = c.onTeam;
      fg = c.success;
      mark = context.l10n.rulesQuizCorrect;
    } else if (isAnswered && isChosen) {
      bg = c.onTeam.withValues(alpha: 0.28);
      fg = c.onTeam;
      mark = context.l10n.rulesQuizWrong;
    } else {
      bg = c.onTeam.withValues(alpha: 0.10);
      fg = c.onTeam;
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Semantics(
        button: true,
        selected: isChosen,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: isAnswered ? null : onTap,
            child: Container(
              constraints: const BoxConstraints(minHeight: 48),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: bg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: c.onTeam, width: 2),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      text,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: fg,
                      ),
                    ),
                  ),
                  if (mark.isNotEmpty)
                    Text(
                      mark,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: fg,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Caixa de explicação e referência do quiz após resposta.
class _QuizExplanationBox extends StatelessWidget {
  const _QuizExplanationBox({
    required this.why,
    required this.reference,
    required this.onNextQuiz,
  });

  final String why;
  final String reference;
  final VoidCallback onNextQuiz;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: c.bg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: c.line,
          width: c.borderWidth > 1 ? c.borderWidth : 0,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(why, style: TextStyle(fontSize: 13, height: 1.4, color: c.text)),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  reference,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: c.warning,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                height: 44,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: c.teamA,
                    foregroundColor: c.onTeam,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: onNextQuiz,
                  child: Text(
                    context.l10n.rulesQuizNext,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 13,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Seção com contagem de lidas e lista de capítulos.
class _ChaptersSection extends StatelessWidget {
  const _ChaptersSection({required this.state, required this.onToggleChapter});

  final RulesState state;
  final ValueChanged<String> onToggleChapter;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final isEn = Localizations.localeOf(context).languageCode == 'en';
    final chapters = state.localizedFilteredChapters(isEn: isEn);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(
              state.localizedListTitle(context.l10n),
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.4,
                color: c.muted,
              ),
            ),
            Text(
              state.localizedReadCountText(context.l10n),
              style: TextStyle(fontSize: 11, color: c.muted),
            ),
          ],
        ),
        const SizedBox(height: 6),
        if (chapters.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Text(
              context.l10n.rulesEmptySearch,
              style: TextStyle(fontSize: 13, color: c.muted),
            ),
          )
        else
          for (final chapter in chapters)
            _ChapterCard(
              chapter: chapter,
              isOpen: state.isChapterOpen(chapter.id),
              isRead: state.isChapterRead(chapter.id),
              onTap: () => onToggleChapter(chapter.id),
            ),
      ],
    );
  }
}

/// Card expansível de um capítulo de regras.
class _ChapterCard extends StatelessWidget {
  const _ChapterCard({
    required this.chapter,
    required this.isOpen,
    required this.isRead,
    required this.onTap,
  });

  final RuleChapter chapter;
  final bool isOpen;
  final bool isRead;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final badgeColor = chapter.color.resolve(c);

    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isOpen ? badgeColor : c.line,
          width: c.borderWidth,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            InkWell(
              onTap: onTap,
              child: Container(
                constraints: const BoxConstraints(minHeight: 60),
                padding: const EdgeInsets.fromLTRB(10, 8, 14, 8),
                child: Row(
                  children: [
                    Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: badgeColor,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            _chapterBadgeLabel(context.l10n, chapter.kind),
                            style: TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.8,
                              color: c.onTeam,
                            ),
                          ),
                          Text(
                            '${chapter.number}',
                            style: TextStyle(
                              fontFamily: displayFont,
                              fontSize: 24,
                              fontWeight: FontWeight.w800,
                              height: 0.9,
                              color: c.onTeam,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            chapter.title,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: c.text,
                            ),
                          ),
                          Text(
                            chapter.hook,
                            style: TextStyle(fontSize: 12, color: c.muted),
                          ),
                        ],
                      ),
                    ),
                    if (isRead)
                      Semantics(
                        label: context.l10n.rulesReadSemanticsLabel,
                        container: true,
                        child: Text(
                          '✓',
                          style: TextStyle(
                            color: c.success,
                            fontWeight: FontWeight.w800,
                            fontSize: 16,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            if (isOpen)
              Padding(
                padding: const EdgeInsets.fromLTRB(72, 0, 12, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final point in chapter.points) ...[
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 6,
                            height: 6,
                            margin: const EdgeInsets.only(top: 7, right: 8),
                            decoration: BoxDecoration(
                              color: badgeColor,
                              shape: BoxShape.circle,
                            ),
                          ),
                          Expanded(
                            child: Text(
                              point,
                              style: TextStyle(
                                fontSize: 13,
                                height: 1.4,
                                color: c.text,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                    ],
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: c.surface2,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: c.line, width: c.borderWidth),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            context.l10n.rulesInPractice,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.2,
                              color: c.warning,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            chapter.practice,
                            style: TextStyle(
                              fontSize: 13,
                              height: 1.4,
                              color: c.text,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Aviso informativo e disclaimer oficial no rodapé.
class _DisclaimerText extends StatelessWidget {
  const _DisclaimerText();

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return Text(
      context.l10n.rulesDisclaimer,
      style: TextStyle(fontSize: 11, height: 1.5, color: c.muted),
    );
  }
}

String _kindLabel(AppLocalizations l10n, RulesKind kind) => switch (kind) {
  RulesKind.court => l10n.rulesCourtKind,
  RulesKind.beach => l10n.rulesBeachKind,
};

String _chapterBadgeLabel(AppLocalizations l10n, RulesKind kind) =>
    switch (kind) {
      RulesKind.court => l10n.rulesCourtBadge,
      RulesKind.beach => l10n.rulesBeachBadge,
    };
