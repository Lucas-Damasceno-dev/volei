/// Textos em pt-BR da feature de sorteio e escolha de times.
abstract final class DrawStrings {
  static const appSubtitle = 'QUI 19 NOV · 12 PRESENTES · 6x6';
  static const title = 'MONTAR TIMES';
  static const restart = 'Recomeçar';
  static const back = 'Voltar';

  // Modos
  static const modeLiveDraw = 'Sorteio ao vivo';
  static const modeCaptains = 'Capitães escolhem';

  // Sorteio ao vivo
  static const drawCodeTitle = 'CÓDIGO DO SORTEIO';
  static const newCode = 'Novo código';
  static const drawExplanation =
      'Com o mesmo código e a mesma lista de presentes, qualquer pessoa '
      'refaz o sorteio e chega ao mesmo resultado. Ninguém “arma” os times.';
  static const btnDrawLive = 'SORTEAR AO VIVO';
  static const btnDrawing = 'SORTEANDO…';
  static const btnDrawAgain = 'SORTEAR DE NOVO (MESMO CÓDIGO)';

  // Capitães escolhem
  static const captainsSetters = 'Capitães: levantadores (Bruno × Gui)';
  static const captainsManual = 'Capitães: escolhidos à mão';
  static const snakeOrderBadge = 'Ordem em cobra · 20 s';
  static const teamsComplete = 'Times completos';
  static const checkBalanceAndConfirm = 'Confira o equilíbrio e confirme';

  static String turnOf(String captain, String team) =>
      'Vez de ${captain.toUpperCase()} ($team)';

  static String nextOrder(String sequence) =>
      'Próximas: $sequence · se o tempo acabar, o app escolhe a maior nota';

  // Times e equilíbrio
  static const teamA = 'LARANJA';
  static const teamB = 'AZUL';
  static const teamAName = 'Laranja';
  static const teamBName = 'Azul';
  static const predictedBalance = 'equilíbrio previsto';

  static String availableTitle(int count) => 'DISPONÍVEIS · $count';
  static const confirmTeams = 'CONFIRMAR TIMES';
}
