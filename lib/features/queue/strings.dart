abstract final class QueueStrings {
  static const kicker = 'PELADA DE QUINTA · 4 TIMES DE 6';
  static const title = 'FILA';
  static const reset = 'Reiniciar';
  static const back = 'Voltar';

  // Regras
  static const ruleWinnerStays = 'QUEM GANHA FICA';
  static const ruleTwoWinsRest = '2 VITÓRIAS SEGUIDAS → DESCANSA';
  static const ruleGameTo15 = 'JOGO ATÉ 15';

  // Em quadra
  static String inCourtGame(int gameNo) => 'EM QUADRA · JOGO $gameNo';
  static const challengerTitle = 'VALE VAGA CONTRA O CAMPEÃO';
  static const vs = '×';
  static const noStreak = 'sem sequência';
  static const oneWinStreak = '1 vitória seguida';
  static String nWinsStreak(int n) => '$n seguidas';
  static String teamWon(String teamName) => '$teamName venceu';

  // Descansando
  static const restingHeader = 'DESCANSANDO · CAMPEÃO';
  static String restingSubtitle(String teamName) =>
      '$teamName enfrenta o vencedor deste jogo. A sequência zera quando voltar.';

  // Fila
  static const queueSection = 'FILA';
  static const nextInQueue = 'próximo';

  // Histórico
  static const historySection = 'HISTÓRICO';
  static const emptyHistoryPlaceholder = '—';
  static const emptyHistoryMessage = 'Toque em quem venceu para avançar a fila';
  static const restTag = 'DESCANSA';
  static String matchLog(
    String winner,
    String loser, {
    bool consecutive = false,
  }) => consecutive
      ? '$winner venceu $loser (2ª seguida)'
      : '$winner venceu $loser';
}
