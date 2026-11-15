/// Textos e rótulos da tela de confrontos (pt-BR).
abstract final class ConfrontosStrings {
  static const kicker = 'VÔLEI DE QUINTA · TEMPORADA 2026';
  static const title = 'CONFRONTOS';
  static const back = 'Voltar';

  // Abas
  static const tabGroupLabel = 'Ver';
  static const tabTeams = 'Times';
  static const tabPlayers = 'Com e contra';

  // Times
  static const labelVictories = 'VITÓRIAS';
  static String victoriesInGames(int games) => 'VITÓRIAS\nEM $games JOGOS';
  static const statSets = 'SETS';
  static const statPointsPerSet = 'PONTOS/SET';
  static const statLongestStreak = 'MAIOR SEQUÊNCIA';
  static const labelRecent = 'ÚLTIMOS';
  static const allMatchupsHeader = 'TODOS OS CONFRONTOS';

  // Jogadores
  static const playerGroupLabel = 'Jogador';
  static const curiosity = 'CURIOSIDADE';
  static const bestPartnersHeader = 'MELHORES PARCEIROS · VITÓRIAS JUNTOS';
  static const toughestRivalsHeader =
      'RIVAIS MAIS DUROS · SUAS VITÓRIAS CONTRA';
  static const chemistryFootnote =
      'Só aparecem duplas com 5+ jogos juntos ou contra. A química também pode ser usada no sorteio para separar “panelinhas”.';
  static String gamesCount(int count) => '$count j';
  static String percentage(int pct) => '$pct%';
}
