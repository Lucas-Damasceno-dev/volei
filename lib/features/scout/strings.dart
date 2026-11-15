/// Textos em pt-BR da feature de scout e acompanhamento de ralis.
abstract final class ScoutStrings {
  static const appTitle = 'Scout';

  // Cabeçalho e navegação
  static const exitGameAria = 'Sair do jogo';
  static const manageButton = 'GERENCIAR';
  static const manageAria =
      'Gerenciar partida: corrigir, pausar, substituir, encerrar';
  static const sunButton = 'SOL';
  static const sunAria = 'Modo Sol (alto contraste)';

  static String setHeader({
    required int setNumber,
    required int setsHome,
    required int setsAway,
    required int rotationHome,
  }) => 'SET $setNumber · SETS $setsHome–$setsAway · R$rotationHome ›';

  static String rotationAria(int rotation) => 'Ver rotação atual (R$rotation)';

  // Times e placar
  static const teamA = 'LARANJA';
  static const teamB = 'AZUL';
  static const teamAName = 'Laranja';
  static const teamBName = 'Azul';
  static const servingBadge = 'SACA';
  static const momentumAria = 'Momento: últimos pontos';

  // Modos de scout
  static const modeGroupAria = 'Modo de scout';
  static const modeQuick = 'Rápido';
  static const modeFull = 'Rali completo';

  // Seções do rali completo
  static const rallySectionAria = 'Rali atual';
  static const rallyBadge = 'RALI';
  static const ourServe = 'Saque Laranja';
  static const oppServe = 'Saque Azul';
  static const fundsGroupAria = 'Fundamento (sugerido automaticamente)';
  static const playerGroupAria = '1. Jogador';
  static const playerGroupQuickAria = 'Jogador';
  static const qualGroupAria = '2. Qualidade (registra o toque)';
  static const helperNote =
      '2 toques por ação: jogador → qualidade. Ponto direto (#) e erro (=) encerram o rali sozinhos.';

  // Botões principais de encerramento de rali
  static const ourPoint = 'PONTO\nNOSSO';
  static const oppError = 'ERRO\nDELES';
  static const ourError = 'ERRO\nNOSSO';
  static const oppPoint = 'PONTO\nDELES';

  // Tipos de erro nosso
  static const errorTypesGroupAria = 'Tipo de erro nosso';
  static const errorTypes = [
    'Rede',
    'Invasão',
    'Saque fora',
    'Ataque fora',
    'Dois toques',
    'Condução',
    'Rotação',
  ];

  // Histórico de ralis (log)
  static const recentRalliesTitle = 'ÚLTIMOS RALIS';
  static const recentRalliesAria = 'Últimos ralis';
  static const undo = 'DESFAZER';

  // Mensagens geradas para log
  static const pointOurTeam = 'Ponto Laranja';
  static const pointOpponent = 'Ponto Azul';
  static const oppErrorGeneral = 'erro do Azul';
  static const pointDefault = 'ponto';
  static const errorDefault = 'erro';

  static String pointByPlayer(String playerName) => 'ponto $playerName';

  static String ourErrorDescription(String errorType, String playerName) =>
      'erro nosso: ${errorType.toLowerCase()} ($playerName)';
}
