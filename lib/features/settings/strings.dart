abstract final class SettingsStrings {
  // Cabeçalho
  static const title = 'Configurações';
  static const back = 'Voltar';

  // Perfil
  static const myProfile = 'Meu perfil';
  static const defaultProfileSubtitle =
      'Ponteiro · destro · admin do Vôlei de Quinta';
  static const defaultProfileInitials = 'LD';

  // Aparência e idioma
  static const appearanceAndLanguage = 'APARÊNCIA E IDIOMA';
  static const themeNight = 'Night';
  static const themeSun = 'Sol';
  static const themeAuto = 'Automático';
  static const themeHintAuto =
      'Automático usa o sensor de luz: muito sol → Modo Sol.';
  static const themeHintSun = 'Claro de alto contraste, para quadra aberta.';
  static const themeHintNight = 'Escuro, padrão do app.';
  static const langPt = 'Português';
  static const langEn = 'English';

  // Notificações
  static const notifications = 'NOTIFICAÇÕES';
  static const notifTurmaOpened = 'Lista da turma abriu';
  static const notifWaitlistLeft = 'Você saiu da lista de espera';
  static const notifGameReminder = 'Lembrete 2 h antes do jogo';
  static const notifFeedbackReply = 'Resposta do seu feedback';

  // Regras padrão da turma · Admin
  static const defaultTurmaRules = 'REGRAS PADRÃO DA TURMA · ADMIN';
  static const pointsPerSet = 'Pontos por set';
  static const pointsPerSetHint = '5º set sempre a 15';
  static const winsToRest = 'Vitórias para descansar';
  static const winsToRestHint = 'regra da fila · 0 = desligada';
  static const spotsPerDate = 'Vagas por data';
  static const spotsPerDateHint = 'o resto vai para a espera';
  static const listOpensBefore = 'Lista abre antes';
  static const listOpensBeforeHint = 'horas antes do jogo';
  static const off = 'off';
  static String hoursFormat(int hours) => '${hours}h';
  static String decreaseLabel(String label) => 'Diminuir $label';
  static String increaseLabel(String label) => 'Aumentar $label';

  // Privacidade
  static const privacy = 'PRIVACIDADE';
  static const whoSeesPlayerNotes = 'Quem vê as notas dos jogadores';
  static const noteVisAdmins = 'Só admins';
  static const noteVisAdminsDesc = 'Nem o próprio jogador vê a nota';
  static const noteVisSelf = 'Admins e o próprio';
  static const noteVisSelfDesc = 'Cada um vê só a própria (padrão)';
  static const noteVisAll = 'Todos da turma';
  static const noteVisAllDesc = 'Transparência total — pode gerar atrito';

  static const eloRankingMatches = 'Elo, ranking e confrontos';
  static const eloAll = 'Todos veem';
  static const eloSelf = 'Só o próprio';

  // Seus dados (LGPD)
  static const yourDataLgpd = 'SEUS DADOS (LGPD)';
  static const exportData = 'Exportar meus dados';
  static const exportDataReady = 'Arquivo pronto ✓ (salvo em Downloads)';
  static const exportFormats = 'JSON + CSV';
  static const deleteAccount = 'Apagar minha conta e meus dados';
  static const deleteConfirmationText =
      'Isso apaga seu perfil, notas e histórico pessoal. Os placares das partidas continuam para a turma, com seu nome trocado por “Ex-membro”.';
  static const cancel = 'Cancelar';
  static const deleteForGood = 'Apagar de vez';

  // Ajuda
  static const help = 'AJUDA';
  static const feedbackBugsSuggestions = 'Feedback, bugs e sugestões';
  static const volleyballRules = 'Regras do vôlei';
  static const replayOnboarding = 'Ver a apresentação de novo';
  static const footerVersion = 'Vôlei v0.4.0 · sem anúncios · sem pagamentos';
}
