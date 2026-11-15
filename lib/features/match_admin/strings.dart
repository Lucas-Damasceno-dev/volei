/// Textos em pt-BR da feature de gerenciamento de partida (Match Admin).
///
/// Reproduz fielmente os textos do protótipo `docs/design/v2/Partida-v2.dc.html`.
abstract final class MatchAdminStrings {
  // Cabeçalho
  static const kicker = 'LARANJA × AZUL · SET 3';
  static const title = 'GERENCIAR PARTIDA';
  static const backLabel = 'Voltar ao placar';

  // Status
  static const statusLive = 'AO VIVO';
  static const statusPaused = 'PAUSADA';
  static const statusEnded = 'FINALIZADA';
  static const statusSaved = 'SALVA';
  static const statusVoid = 'ANULADA';

  // Times e Placar
  static const teamHome = 'LARANJA';
  static const teamAway = 'AZUL';
  static const teamHomeShort = 'LAR';
  static const teamAwayShort = 'AZU';
  static const noAdjustments = 'sem ajustes';
  static String adjustmentsCount(int count) => '$count ajuste(s)';

  // Ações principais
  static const pause = 'Pausar';
  static const resume = 'Retomar';
  static const substitute = 'Substituir';
  static const adjust = 'Ajustar';
  static const end = 'Encerrar';

  // Painel de Ajuste
  static const adjustExplanation =
      'Ajuste manual do placar — fica registrado no histórico e ';
  static const adjustExplanationHighlight = 'não gera estatística';
  static const adjustMinusHome = 'Tirar ponto do Laranja';
  static const adjustPlusHome = 'Dar ponto ao Laranja';
  static const adjustMinusAway = 'Tirar ponto do Azul';
  static const adjustPlusAway = 'Dar ponto ao Azul';

  // Painel de Substituição
  static const subOutTitle = 'SAI (EM QUADRA)';
  static const subInTitle = 'ENTRA (BANCO)';
  static const confirmSub = 'Confirmar';
  static String subsRemaining(int left) =>
      '$left substituições restantes no set · stats e Elo contam só os ralis jogados';
  static String subLog(String outPlayer, String inPlayer) =>
      'Substituição: sai $outPlayer, entra $inPlayer';

  // Painel de Encerrar
  static const endOption1Title = 'Finalizar com o placar atual';
  static const endOption1Desc = 'Conta para resultado, estatísticas e Elo';

  static const endOption2Title = 'Salvar e continuar depois';
  static const endOption2Desc =
      'A partida fica pausada no Início, pronta para retomar';

  static const endOption3Title = 'Anular partida';
  static const endOption3Desc =
      'Não conta para Elo nem estatísticas (fica no histórico como anulada)';

  // Histórico
  static const historyTitle = 'HISTÓRICO DO SET · TOQUE PARA CORRIGIR';
  static const undo = 'DESFAZER';
  static String pointWas(String otherTeam) => 'Ponto foi do $otherTeam';
  static const removeRally = 'Remover rali';
  static const matchPausedNote = 'Partida pausada';
  static const matchResumedNote = 'Partida retomada';
  static String adjustLog(int delta, String teamName) {
    final sign = delta > 0 ? '+$delta' : '$delta';
    return 'Ajuste: $sign $teamName';
  }
}
