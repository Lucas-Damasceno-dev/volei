/// Textos e constantes da tela de regras (pt-BR).
abstract final class RulesStrings {
  static const kicker = 'BASEADO NAS REGRAS OFICIAIS FIVB';
  static const title = 'REGRAS';
  static const back = 'Voltar';

  // Modalidades
  static const courtKind = 'Quadra';
  static const beachKind = 'Praia';

  // Busca
  static const searchPlaceholder = 'Ex.: líbero pode sacar? bola na linha?';
  static const searchAriaLabel = 'Buscar regra';
  static const clearSearch = 'Limpar busca';
  static const emptySearch =
      'Nada encontrado. Tente “saque”, “rede”, “líbero”…';

  // Quiz
  static String quizKicker(int current, int total) =>
      'QUIZ DO DIA · $current/$total';
  static String quizScore(int score) =>
      '$score ${score == 1 ? "acerto" : "acertos"}';
  static const quizCorrect = '✓ certo';
  static const quizWrong = '✗';
  static const quizNext = 'Próxima →';

  // Seção de regras
  static const courtSectionTitle = 'CAPÍTULOS · QUADRA 6x6';
  static const beachSectionTitle = 'CAPÍTULOS · PRAIA 2x2';
  static const searchResultsTitle = 'RESULTADOS';
  static String readCount(int read, int total) => '$read/$total lidas';
  static const readSemanticsLabel = 'lida';
  static const inPractice = 'NA PRÁTICA';

  // Rodapé
  static const disclaimer =
      'Resumos em linguagem simples, escritos pelo app. '
      'Em caso de dúvida vale o texto oficial da FIVB (e da CBV no Brasil); '
      'o app abre o documento oficial atualizado.';

  // Badges
  static const courtBadge = 'REGRA';
  static const beachBadge = 'PRAIA';
}
