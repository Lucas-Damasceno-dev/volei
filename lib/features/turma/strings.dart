/// Textos em pt-BR da tela de Turma (Turma-v2.dc.html).
abstract final class TurmaStrings {
  // Cabeçalho da turma
  static const turmaName = 'Vôlei de Quinta';
  static const avatarInitials = 'VQ';
  static const headerSubtitle = '22 membros · 9 fixos · você é admin';
  static const settingsAria = 'Configurações da turma';

  // Informações da turma e recorrência
  static const infoQuandoLabel = 'QUANDO';
  static const infoQuandoVal = 'Toda quinta · 19:30–21:30';
  static const infoOndeLabel = 'ONDE';
  static const infoOndeVal = 'Ginásio [LOCAL]';
  static const infoListaAbreLabel = 'LISTA ABRE';
  static const infoListaAbreVal = '48 h antes (ter 19:30)';
  static const infoVagasLabel = 'VAGAS';
  static const infoVagasVal = '18 + espera automática';
  static const infoFixedPriorityNote =
      'Membros fixos têm vaga garantida até 24 h antes; depois disso a vaga vai para a espera.';

  // Status e ações da lista
  static const statusOpen = 'LISTA ABERTA';
  static const defaultDateHeader = 'QUI 19 NOV';
  static const btnBuildTeams = 'Montar times';
  static const btnVou = 'Vou ✓ (toque p/ sair)';
  static const btnInWait = 'Na espera';
  static const btnJoinWait = 'Entrar na espera';
  static const btnConfirmPresence = 'Confirmar presença';

  static String waitingCountText(int count) => '$count na espera';
  static String capacityText(int capacity) => '/$capacity';

  // Seção de confirmados
  static const sectionConfirmed = 'CONFIRMADOS';
  static const btnAddGuest = '+ convidado';
  static const fixedBadge = 'F';
  static const ariaYou = 'Você';
  static String ariaDrop(String name) => 'Simular desistência de $name';

  // Seção de espera
  static const sectionWaiting =
      'LISTA DE ESPERA · SOBE SOZINHA QUANDO ABRE VAGA';
  static const emptyWaiting = 'Ninguém na espera';

  // Notas e notificações de estado
  static const noteYouJoinedWaiting = 'Lista cheia: você entrou na espera';
  static const noteYouLeftWaiting = 'Você saiu da espera';

  static String noteYouLeft(String? promoted) =>
      'Você saiu da lista${promoted != null ? ' → $promoted subiu da espera' : ''}';

  static String notePlayerDropped(String name, String? promoted) =>
      '$name desistiu${promoted != null ? ' → $promoted saiu da espera e foi avisado' : ''}';

  // Próximas datas
  static const sectionNextDates = 'PRÓXIMAS DATAS';
  static const statusCancelled = 'cancelada';
  static const statusOpensTuesday = 'abre ter';
  static const statusScheduled = 'agendada';
}
