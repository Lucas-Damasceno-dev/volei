// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appTitle => 'Vôlei';

  @override
  String get navHome => 'Início';

  @override
  String get navGroup => 'Turma';

  @override
  String get navGame => 'Jogo';

  @override
  String get navTraining => 'Treinos';

  @override
  String get navStats => 'Stats';

  @override
  String confirmedPlayers(int count) {
    return '$count confirmados';
  }

  @override
  String get sunMode => 'Modo Sol';

  @override
  String get underConstruction => 'Em construção';

  @override
  String get underConstructionBody =>
      'Esta tela está sendo construída na próxima onda. O design está em docs/design/v2.';

  @override
  String get feedbackKicker => 'AJUDA E FEEDBACK · OU SACUDA O CELULAR';

  @override
  String get feedbackTitle => 'FALE COM A GENTE';

  @override
  String get feedbackBack => 'Voltar';

  @override
  String get feedbackKindBug => 'Bug';

  @override
  String get feedbackKindBugPrompt => 'O QUE ACONTECEU?';

  @override
  String get feedbackKindBugPlaceholder =>
      'Ex.: marquei ponto e o placar não mudou. O que você esperava que acontecesse?';

  @override
  String get feedbackKindIdea => 'Ideia';

  @override
  String get feedbackKindIdeaPrompt => 'QUAL A SUA IDEIA?';

  @override
  String get feedbackKindIdeaPlaceholder =>
      'Ex.: poder escolher a cor dos times';

  @override
  String get feedbackKindPraise => 'Elogio';

  @override
  String get feedbackKindPraisePrompt => 'O QUE VOCÊ CURTIU?';

  @override
  String get feedbackKindPraisePlaceholder => 'Conta pra gente!';

  @override
  String get feedbackKindOther => 'Outro';

  @override
  String get feedbackKindOtherPrompt => 'MENSAGEM';

  @override
  String get feedbackKindOtherPlaceholder => 'Escreva aqui';

  @override
  String get feedbackAttachmentsTitle => 'ANEXOS (OPCIONAL)';

  @override
  String get feedbackAddImageText => 'Imagem';

  @override
  String get feedbackRemoveImageLabel => 'Remover imagem';

  @override
  String get feedbackRecordAudio => 'Gravar áudio';

  @override
  String get feedbackPlayAudio => 'Ouvir áudio';

  @override
  String get feedbackPauseAudio => 'Pausar áudio';

  @override
  String get feedbackDiscardAudio => 'Apagar áudio';

  @override
  String feedbackRecordingStatus(String time) {
    return 'GRAVANDO $time · toque p/ parar';
  }

  @override
  String feedbackAudioTimeLabel(String time) {
    return 'Áudio · $time';
  }

  @override
  String get feedbackIncludeDeviceInfo => 'Incluir informações do aparelho';

  @override
  String get feedbackDeviceInfoSubtitle =>
      'v0.4.0 · Android 15 · tela: Scout ao vivo · sem dados pessoais';

  @override
  String get feedbackCantSendHelp =>
      'Escreva, anexe uma imagem ou grave um áudio';

  @override
  String get feedbackSendPrefix => 'ENVIAR · ';

  @override
  String get feedbackSuccessTitle => 'VALEU! RECEBEMOS.';

  @override
  String feedbackSuccessProtocol(int id) {
    return 'Protocolo #$id. Sem internet? Fica guardado e sobe sozinho quando conectar. Você acompanha o status abaixo.';
  }

  @override
  String get feedbackSendAnother => 'Enviar outro';

  @override
  String get feedbackMySubmissions => 'MEUS ENVIOS';

  @override
  String get feedbackStatusResolved => 'resolvido';

  @override
  String get feedbackStatusInAnalysis => 'em análise';

  @override
  String get feedbackStatusSent => 'enviado';

  @override
  String get statsConfrontosBanner =>
      'Confrontos · com e contra quem você joga melhor';

  @override
  String get statsPeriodGroupLabel => 'Período';

  @override
  String get statsPeriodLastGame => 'Último jogo';

  @override
  String get statsPeriodMonth => 'Mês';

  @override
  String get statsPeriodSeason => 'Temporada';

  @override
  String get statsKpiAttack => 'ATAQUE';

  @override
  String get statsKpiPoints => 'PONTOS';

  @override
  String get statsKpiPointsPerSet => 'PTS/SET';

  @override
  String get statsKpiReceptionPlus => 'RECEP. +';

  @override
  String get statsKpiServeError => 'ERRO SAQ.';

  @override
  String get statsTechnicalProfile => 'PERFIL TÉCNICO';

  @override
  String get statsWhereAttacks => 'ONDE ATACA';

  @override
  String get statsAttackEfficiency8Games => 'EFICIÊNCIA DE ATAQUE · 8 JOGOS';

  @override
  String get statsScoutLegend => 'scout';

  @override
  String get statsManualLegend => 'manual';

  @override
  String statsAttackZoneTop(int zone, int pct) {
    return 'Zona mais acionada: z$zone ($pct% dos ataques).';
  }

  @override
  String get statsAttackZonesEmpty =>
      'Sem ataques por zona registrados neste período.';

  @override
  String get statsEfficiencyEmpty =>
      'Sem partidas com eventos registrados para traçar evolução.';

  @override
  String get statsTrainingSuggestedPrefix => 'treino sugerido';

  @override
  String statsSkillShort(String skill) {
    String _temp0 = intl.Intl.selectLogic(skill, {
      'serve': 'Saque',
      'reception': 'Recep.',
      'set': 'Levant.',
      'attack': 'Ataque',
      'block': 'Bloq.',
      'dig': 'Defesa',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String statsSkillFull(String skill) {
    String _temp0 = intl.Intl.selectLogic(skill, {
      'serve': 'Saque',
      'reception': 'Recepção',
      'set': 'Levantamento',
      'attack': 'Ataque',
      'block': 'Bloqueio',
      'dig': 'Defesa',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get statsRadarSemantics =>
      'Radar de fundamentos: ataque e bloqueio fortes, recepção abaixo da nota manual';

  @override
  String get statsAttackMapSemantics =>
      'Mapa de ataques por zona da quadra adversária';

  @override
  String get statsAttackEfficiencySemantics =>
      'Eficiência de ataque subiu de 24% para 38% nos últimos 8 jogos';

  @override
  String get onboardingBack => 'Voltar';

  @override
  String onboardingProgressAria(int step, int total) {
    return 'Passo $step de $total';
  }

  @override
  String get onboardingHeroTitle => 'O VÔLEI DA SUA TURMA, ORGANIZADO.';

  @override
  String get onboardingFeature1Num => '01';

  @override
  String get onboardingFeature1Text =>
      'Lista de presença e times equilibrados em segundos';

  @override
  String get onboardingFeature2Num => '02';

  @override
  String get onboardingFeature2Text => 'Placar, fila e scout direto no celular';

  @override
  String get onboardingFeature3Num => '03';

  @override
  String get onboardingFeature3Text =>
      'Treinos com exercícios animados e regras na mão';

  @override
  String get onboardingBtnStart => 'COMEÇAR';

  @override
  String get onboardingDisclaimer =>
      'Funciona sem internet. Sem anúncios, sem pagamentos.';

  @override
  String get onboardingUseTitle => 'COMO VOCÊ VAI USAR?';

  @override
  String get onboardingUseSubtitle => 'Dá para mudar depois.';

  @override
  String get onboardingUseCreateTitle => 'Criar uma turma';

  @override
  String get onboardingUseCreateDesc => 'Sou quem organiza a pelada ou o time';

  @override
  String get onboardingUseJoinTitle => 'Entrar com convite';

  @override
  String get onboardingUseJoinDesc => 'Recebi um link ou código da turma';

  @override
  String get onboardingUseSoloTitle => 'Só marcar placar';

  @override
  String get onboardingUseSoloDesc => 'Sem turma: placar, scout e regras';

  @override
  String get onboardingInviteCodeLabel => 'CÓDIGO OU LINK DO CONVITE';

  @override
  String get onboardingInviteCodePlaceholder => 'Ex.: VQ-7K2P';

  @override
  String get onboardingBtnContinue => 'CONTINUAR';

  @override
  String get onboardingPermsTitle => 'DUAS PERMISSÕES';

  @override
  String get onboardingPermsSubtitle =>
      'Pedimos só o necessário, e cada uma explica para quê.';

  @override
  String get onboardingPermNotifTitle => 'Notificações';

  @override
  String get onboardingPermNotifWhy =>
      'Avisar quando a lista abrir, quando você sair da espera e lembrar do jogo.';

  @override
  String get onboardingPermMicTitle => 'Microfone';

  @override
  String get onboardingPermMicWhy =>
      'Só para mandar feedback em áudio. Nunca grava sem você tocar.';

  @override
  String get onboardingBtnAllow => 'Permitir';

  @override
  String get onboardingBtnAllowed => 'Permitido ✓';

  @override
  String get onboardingBtnLater => 'Agora não';

  @override
  String get onboardingBtnDone => 'TUDO PRONTO';

  @override
  String get turmaName => 'Vôlei de Quinta';

  @override
  String turmaHeaderSubtitle(int totalMembers, int fixosCount) {
    return '$totalMembers membros · $fixosCount fixos · você é admin';
  }

  @override
  String get turmaSettingsAria => 'Configurações da turma';

  @override
  String get turmaInfoQuandoLabel => 'QUANDO';

  @override
  String turmaInfoQuandoVal(String weekday, String startTime, String endTime) {
    return 'Toda $weekday · $startTime–$endTime';
  }

  @override
  String get turmaInfoOndeLabel => 'ONDE';

  @override
  String get turmaInfoOndeVal => 'Ginásio [LOCAL]';

  @override
  String get turmaInfoListaAbreLabel => 'LISTA ABRE';

  @override
  String turmaInfoListaAbreVal(int hours, String detail) {
    return '$hours h antes ($detail)';
  }

  @override
  String get turmaInfoVagasLabel => 'VAGAS';

  @override
  String turmaInfoVagasVal(int capacity) {
    return '$capacity + espera automática';
  }

  @override
  String turmaInfoFixedPriorityNote(int hours) {
    return 'Membros fixos têm vaga garantida até $hours h antes; depois disso a vaga vai para a espera.';
  }

  @override
  String get turmaStatusOpen => 'LISTA ABERTA';

  @override
  String get turmaBtnBuildTeams => 'Montar times';

  @override
  String get turmaBtnVou => 'Vou ✓ (toque p/ sair)';

  @override
  String get turmaBtnInWait => 'Na espera';

  @override
  String get turmaBtnJoinWait => 'Entrar na espera';

  @override
  String get turmaBtnConfirmPresence => 'Confirmar presença';

  @override
  String turmaWaitingCountText(int count) {
    return '$count na espera';
  }

  @override
  String turmaCapacityText(int capacity) {
    return '/$capacity';
  }

  @override
  String get turmaSectionConfirmed => 'CONFIRMADOS';

  @override
  String get turmaBtnAddGuest => '+ convidado';

  @override
  String get turmaFixedBadge => 'F';

  @override
  String get turmaAriaYou => 'Você';

  @override
  String turmaAriaDrop(String name) {
    return 'Simular desistência de $name';
  }

  @override
  String get turmaSectionWaiting =>
      'LISTA DE ESPERA · SOBE SOZINHA QUANDO ABRE VAGA';

  @override
  String get turmaEmptyWaiting => 'Ninguém na espera';

  @override
  String get turmaNoteYouJoinedWaiting => 'Lista cheia: você entrou na espera';

  @override
  String get turmaNoteYouLeftWaiting => 'Você saiu da espera';

  @override
  String turmaNoteYouLeft(String promoted) {
    String _temp0 = intl.Intl.selectLogic(promoted, {
      'none': 'Você saiu da lista',
      'other': 'Você saiu da lista → $promoted subiu da espera',
    });
    return '$_temp0';
  }

  @override
  String turmaNotePlayerDropped(String name, String promoted) {
    String _temp0 = intl.Intl.selectLogic(promoted, {
      'none': '$name desistiu',
      'other': '$name desistiu → $promoted saiu da espera e foi avisado',
    });
    return '$_temp0';
  }

  @override
  String get turmaSectionNextDates => 'PRÓXIMAS DATAS';

  @override
  String get turmaStatusCancelled => 'cancelada';

  @override
  String get turmaStatusScheduled => 'agendada';

  @override
  String get confrontosKicker => 'VÔLEI DE QUINTA · TEMPORADA 2026';

  @override
  String get confrontosTitle => 'CONFRONTOS';

  @override
  String get confrontosBack => 'Voltar';

  @override
  String get confrontosTabGroupLabel => 'Ver';

  @override
  String get confrontosTabTeams => 'Times';

  @override
  String get confrontosTabPlayers => 'Com e contra';

  @override
  String confrontosVictoriesInGames(int games) {
    return 'VITÓRIAS\nEM $games JOGOS';
  }

  @override
  String get confrontosStatSets => 'SETS';

  @override
  String get confrontosStatPointsPerSet => 'PONTOS/SET';

  @override
  String get confrontosStatLongestStreak => 'MAIOR SEQUÊNCIA';

  @override
  String get confrontosLabelRecent => 'ÚLTIMOS';

  @override
  String get confrontosAllMatchupsHeader => 'TODOS OS CONFRONTOS';

  @override
  String get confrontosPlayerGroupLabel => 'Jogador';

  @override
  String get confrontosCuriosity => 'CURIOSIDADE';

  @override
  String get confrontosBestPartnersHeader =>
      'MELHORES PARCEIROS · VITÓRIAS JUNTOS';

  @override
  String get confrontosToughestRivalsHeader =>
      'RIVAIS MAIS DUROS · SUAS VITÓRIAS CONTRA';

  @override
  String get confrontosChemistryFootnote =>
      'Só aparecem duplas com 5+ jogos juntos ou contra. A química também pode ser usada no sorteio para separar “panelinhas”.';

  @override
  String confrontosGamesCount(int count) {
    return '$count j';
  }

  @override
  String confrontosPercentage(int pct) {
    return '$pct%';
  }

  @override
  String get trainingKicker => 'TIME LARANJA';

  @override
  String get trainingTitle => 'TREINOS';

  @override
  String get trainingNewDrill => 'Exercício';

  @override
  String get trainingSoloTitle => 'Treino sozinho';

  @override
  String get trainingSoloSubtitle => 'Em casa ou na parede, com ou sem bola';

  @override
  String get trainingTabSessions => 'Sessões';

  @override
  String get trainingTabLibrary => 'Biblioteca';

  @override
  String get trainingTabAttendance => 'Presença';

  @override
  String get trainingNextSessionKicker => 'PRÓXIMA SESSÃO';

  @override
  String get trainingNextSessionTitle => 'TER 17 · 19:00';

  @override
  String get trainingNextSessionSubtitle =>
      '90 min · foco: recepção e transição';

  @override
  String get trainingConfirmedBadge => '12/14 confirmados';

  @override
  String get trainingStartTraining => 'INICIAR TREINO';

  @override
  String get trainingScoutKicker => 'SUGESTÃO DO SCOUT';

  @override
  String get trainingScoutSuggestion =>
      'Recepção do time caiu 3 pts e R4 tem 41% de side-out. Adicionar “Recepção em 3 na R4”?';

  @override
  String get trainingAdd => 'Adicionar';

  @override
  String get trainingAdded => 'Adicionado';

  @override
  String trainingAttendanceKicker(String date) {
    return 'Chamada · $date · toque para marcar';
  }

  @override
  String get playerKickerGuest => 'CONVIDADO · VÔLEI DE QUINTA';

  @override
  String get playerKickerMember => 'MEMBRO · VÔLEI DE QUINTA';

  @override
  String get playerBack => 'Voltar';

  @override
  String get playerChangePhoto => 'Trocar foto';

  @override
  String get playerNameLabel => 'NOME';

  @override
  String get playerNicknameLabel => 'APELIDO NO PLACAR';

  @override
  String get playerTypeSection => 'TIPO';

  @override
  String get playerTypeApp => 'Tem o app';

  @override
  String get playerTypeGuest => 'Convidado (sem app)';

  @override
  String get playerGuestNotice =>
      'Convidado não precisa instalar nada: o admin confirma a presença por ele e ele entra no sorteio, na fila e no scout normalmente.';

  @override
  String get playerInviteToApp =>
      'Convidar para o app (leva o histórico junto)';

  @override
  String get playerPreferredPositionSection => 'POSIÇÃO PREFERIDA';

  @override
  String get playerPositionSetter => 'Levantador';

  @override
  String get playerPositionOpposite => 'Oposto';

  @override
  String get playerPositionMiddle => 'Central';

  @override
  String get playerPositionOutside => 'Ponteiro';

  @override
  String get playerPositionLibero => 'Líbero';

  @override
  String get playerPositionAny => 'Qualquer';

  @override
  String get playerHandRight => 'Destro';

  @override
  String get playerHandLeft => 'Canhoto';

  @override
  String get playerSkillsSection => 'NOTAS POR FUNDAMENTO';

  @override
  String get playerScoutHint => 'scout entre parênteses';

  @override
  String get playerSkillServe => 'Saque';

  @override
  String get playerSkillReception => 'Recepção';

  @override
  String get playerSkillSet => 'Levant.';

  @override
  String get playerSkillAttack => 'Ataque';

  @override
  String get playerSkillBlock => 'Bloqueio';

  @override
  String get playerSkillDig => 'Defesa';

  @override
  String get playerSkillsFootnote =>
      'A nota final mistura a sua com o scout: quanto mais jogos com scout, mais peso para os números.';

  @override
  String get playerPrivacyTitle => 'Notas: admins e o próprio jogador';

  @override
  String get playerPrivacySubtitle =>
      'O jogador vê as próprias; ninguém vê a nota dos outros';

  @override
  String get playerPrivacyAction => 'Alterar';

  @override
  String get playerSave => 'SALVAR';

  @override
  String get playerSaved => 'Salvo ✓';

  @override
  String playerSkillDotAria(String skillName, int rating) {
    return '$skillName $rating';
  }

  @override
  String get soloKicker => 'EM CASA, NA PRAÇA OU NA PAREDE';

  @override
  String get soloTitle => 'TREINO SOZINHO';

  @override
  String get soloBack => 'Voltar';

  @override
  String get soloSectionWhere => 'ONDE';

  @override
  String get soloPlaceHome => 'Casa';

  @override
  String get soloPlaceWall => 'Muro / parede';

  @override
  String get soloPlaceSquare => 'Praça / rua';

  @override
  String get soloPlaceCourt => 'Quadra vazia';

  @override
  String get soloSectionGear => 'O QUE VOCÊ TEM · TOQUE PARA MARCAR';

  @override
  String get soloGearBall => 'Bola';

  @override
  String get soloGearWall => 'Parede';

  @override
  String get soloGearElastic => 'Elástico';

  @override
  String get soloGearRope => 'Corda';

  @override
  String get soloGearChair => 'Cadeira';

  @override
  String get soloGearNone => 'Nada';

  @override
  String get soloSectionGoal => 'OBJETIVO';

  @override
  String get soloGoalFundamentals => 'Fundamentos com bola';

  @override
  String get soloGoalJump => 'Salto e explosão';

  @override
  String get soloGoalPhysical => 'Físico e agilidade';

  @override
  String get soloGoalPrevention => 'Prevenção de lesão';

  @override
  String get soloTimeUnit => 'min';

  @override
  String get soloApartmentMode => 'Modo\napartamento';

  @override
  String get soloApartmentModeDesc =>
      'Sem saltos, sem bola batendo no chão e sem impacto: só controle, força e mobilidade.';

  @override
  String get soloSectionSession => 'SUA SESSÃO';

  @override
  String get soloSessionTitleFundamentals => 'Bola na mão';

  @override
  String get soloSessionTitleJump => 'Explosão';

  @override
  String get soloSessionTitlePhysical => 'Motor ligado';

  @override
  String get soloSessionTitlePrevention => 'Ombro e joelho em dia';

  @override
  String get soloStartSession => 'COMEÇAR · COM TIMER E VOZ';

  @override
  String get soloRecordReps => '47';

  @override
  String get soloRecordDesc =>
      'toques seguidos na parede: seu recorde. O app conta pelo microfone (som da bola) ou você marca no fim.';

  @override
  String get soloNeedsNone => 'nada';

  @override
  String get soloNeedsBall => 'bola';

  @override
  String get soloNeedsBallWall => 'bola + parede';

  @override
  String get soloNeedsRope => 'corda';

  @override
  String get soloNeedsElastic => 'elástico';

  @override
  String get soloNeedsChair => 'cadeira';

  @override
  String get drillEditorScreenKicker => 'EDITOR DE EXERCÍCIO';

  @override
  String get drillEditorBack => 'Voltar';

  @override
  String get drillEditorSave => 'Salvar';

  @override
  String get drillEditorOpponentSide => 'LADO ADVERSÁRIO';

  @override
  String get drillEditorFreeZoneStations => 'ZONA LIVRE · ESTAÇÕES';

  @override
  String get drillEditorCourtSemantics =>
      'Quadra: toque para posicionar itens e definir movimentos';

  @override
  String get drillEditorToolItem => 'Item';

  @override
  String get drillEditorToolMove => 'Mover';

  @override
  String get drillEditorToolRun => 'Corrida';

  @override
  String get drillEditorToolBall => 'Bola';

  @override
  String get drillEditorToolErase => 'Apagar';

  @override
  String get drillEditorSnap => 'Ímã';

  @override
  String get drillEditorPlay => 'Reproduzir animação';

  @override
  String get drillEditorPause => 'Pausar animação';

  @override
  String get drillEditorAddStep => 'Adicionar passo';

  @override
  String get drillEditorLevel => 'Intermediário';

  @override
  String get drillEditorFocus => 'Recepção · Ataque';

  @override
  String drillEditorHintAdd(String label) {
    return 'Toque na quadra para colocar: $label';
  }

  @override
  String drillEditorHintMoveSelected(String name) {
    return 'Toque na quadra para mover $name (posição inicial)';
  }

  @override
  String get drillEditorHintMoveNone => 'Toque num item para selecionar';

  @override
  String drillEditorHintRunSelected(int step, String name) {
    return 'Passo $step: toque no destino da corrida de $name';
  }

  @override
  String get drillEditorHintRunNone =>
      'Toque num atleta para definir a corrida';

  @override
  String drillEditorHintBall(int step) {
    return 'Passo $step: toque onde a bola deve chegar';
  }

  @override
  String get drillEditorHintErase =>
      'Toque num item para apagar (e seus movimentos)';

  @override
  String get drillEditorDefaultStepNote =>
      'Toque na quadra para definir movimentos deste passo.';

  @override
  String get rulesKicker => 'BASEADO NAS REGRAS OFICIAIS FIVB';

  @override
  String get rulesTitle => 'REGRAS';

  @override
  String get rulesBack => 'Voltar';

  @override
  String get rulesCourtKind => 'Quadra';

  @override
  String get rulesBeachKind => 'Praia';

  @override
  String get rulesSearchPlaceholder => 'Ex.: líbero pode sacar? bola na linha?';

  @override
  String get rulesSearchAriaLabel => 'Buscar regra';

  @override
  String get rulesClearSearch => 'Limpar busca';

  @override
  String get rulesEmptySearch =>
      'Nada encontrado. Tente “saque”, “rede”, “líbero”…';

  @override
  String rulesQuizKicker(int current, int total) {
    return 'QUIZ DO DIA · $current/$total';
  }

  @override
  String rulesQuizScore(int score) {
    String _temp0 = intl.Intl.pluralLogic(
      score,
      locale: localeName,
      other: '$score acertos',
      one: '$score acerto',
      zero: '$score acertos',
    );
    return '$_temp0';
  }

  @override
  String get rulesQuizCorrect => '✓ certo';

  @override
  String get rulesQuizWrong => '✗';

  @override
  String get rulesQuizNext => 'Próxima →';

  @override
  String get rulesCourtSectionTitle => 'CAPÍTULOS · QUADRA 6x6';

  @override
  String get rulesBeachSectionTitle => 'CAPÍTULOS · PRAIA 2x2';

  @override
  String get rulesSearchResultsTitle => 'RESULTADOS';

  @override
  String rulesReadCount(int read, int total) {
    return '$read/$total lidas';
  }

  @override
  String get rulesReadSemanticsLabel => 'lida';

  @override
  String get rulesInPractice => 'NA PRÁTICA';

  @override
  String get rulesDisclaimer =>
      'Resumos em linguagem simples, escritos pelo app. Em caso de dúvida vale o texto oficial da FIVB (e da CBV no Brasil); o app abre o documento oficial atualizado.';

  @override
  String get rulesCourtBadge => 'REGRA';

  @override
  String get rulesBeachBadge => 'PRAIA';

  @override
  String drawAppSubtitle(int count, int perSide) {
    return '$count PRESENTES · ${perSide}x$perSide';
  }

  @override
  String get drawTitle => 'MONTAR TIMES';

  @override
  String get drawRestart => 'Recomeçar';

  @override
  String get drawBack => 'Voltar';

  @override
  String get drawModeLiveDraw => 'Sorteio ao vivo';

  @override
  String get drawModeCaptains => 'Capitães escolhem';

  @override
  String get drawCodeTitle => 'CÓDIGO DO SORTEIO';

  @override
  String get drawNewCode => 'Novo código';

  @override
  String get drawExplanation =>
      'Com o mesmo código e a mesma lista de presentes, qualquer pessoa refaz o sorteio e chega ao mesmo resultado. Ninguém “arma” os times.';

  @override
  String get drawBtnDrawLive => 'SORTEAR AO VIVO';

  @override
  String get drawBtnDrawing => 'SORTEANDO…';

  @override
  String get drawBtnDrawAgain => 'SORTEAR DE NOVO (MESMO CÓDIGO)';

  @override
  String get drawCaptainsSetters => 'Capitães: levantadores (Bruno × Gui)';

  @override
  String get drawCaptainsManual => 'Capitães: escolhidos à mão';

  @override
  String get drawSnakeOrderBadge => 'Ordem em cobra · 20 s';

  @override
  String get drawTeamsComplete => 'Times completos';

  @override
  String get drawCheckBalanceAndConfirm => 'Confira o equilíbrio e confirme';

  @override
  String drawTurnOf(String captain, String team) {
    return 'Vez de $captain ($team)';
  }

  @override
  String drawNextOrder(String sequence) {
    return 'Próximas: $sequence · se o tempo acabar, o app escolhe a maior nota';
  }

  @override
  String get drawTeamA => 'LARANJA';

  @override
  String get drawTeamB => 'AZUL';

  @override
  String get drawTeamAName => 'Laranja';

  @override
  String get drawTeamBName => 'Azul';

  @override
  String get drawPredictedBalance => 'equilíbrio previsto';

  @override
  String drawAvailableTitle(int count) {
    return 'DISPONÍVEIS · $count';
  }

  @override
  String get drawConfirmTeams => 'CONFIRMAR TIMES';

  @override
  String get queueKicker => 'PELADA DE QUINTA · 4 TIMES DE 6';

  @override
  String get queueTitle => 'FILA';

  @override
  String get queueBack => 'Voltar';

  @override
  String get queueRuleWinnerStays => 'QUEM GANHA FICA';

  @override
  String get queueRuleTwoWinsRest => '2 VITÓRIAS SEGUIDAS → DESCANSA';

  @override
  String queueInCourtGame(int gameNo) {
    return 'EM QUADRA · JOGO $gameNo';
  }

  @override
  String get queueChallengerTitle => 'VALE VAGA CONTRA O CAMPEÃO';

  @override
  String get queueVs => '×';

  @override
  String get queueNoStreak => 'sem sequência';

  @override
  String get queueOneWinStreak => '1 vitória seguida';

  @override
  String queueNWinsStreak(int n) {
    return '$n seguidas';
  }

  @override
  String get queueRestingHeader => 'DESCANSANDO · CAMPEÃO';

  @override
  String queueRestingSubtitle(String teamName) {
    return '$teamName enfrenta o vencedor deste jogo. A sequência zera quando voltar.';
  }

  @override
  String get queueSection => 'FILA';

  @override
  String get queueNextInQueue => 'próximo';

  @override
  String get queueHistorySection => 'HISTÓRICO';

  @override
  String get queueEmptyHistoryPlaceholder => '—';

  @override
  String get queueRestTag => 'DESCANSA';

  @override
  String queueMatchLog(String winner, String loser) {
    return '$winner venceu $loser';
  }

  @override
  String queueMatchLogConsecutive(String winner, String loser) {
    return '$winner venceu $loser (2ª seguida)';
  }

  @override
  String get scoutExitGameAria => 'Sair do jogo';

  @override
  String get scoutManageButton => 'GERENCIAR';

  @override
  String get scoutManageAria =>
      'Gerenciar partida: corrigir, pausar, substituir, encerrar';

  @override
  String get scoutSunButton => 'SOL';

  @override
  String get scoutSunAria => 'Modo Sol (alto contraste)';

  @override
  String scoutRotationAria(int rotation) {
    return 'Ver rotação atual (R$rotation)';
  }

  @override
  String get scoutTeamA => 'LARANJA';

  @override
  String get scoutTeamB => 'AZUL';

  @override
  String get scoutServingBadge => 'SACA';

  @override
  String get scoutMomentumAria => 'Momento: últimos pontos';

  @override
  String get scoutModeGroupAria => 'Modo de scout';

  @override
  String get scoutModeQuick => 'Rápido';

  @override
  String get scoutModeFull => 'Rali completo';

  @override
  String get scoutRallySectionAria => 'Rali atual';

  @override
  String get scoutRallyBadge => 'RALI';

  @override
  String get scoutOurServe => 'Saque Laranja';

  @override
  String get scoutOppServe => 'Saque Azul';

  @override
  String get scoutFundsGroupAria => 'Fundamento (sugerido automaticamente)';

  @override
  String get scoutPlayerGroupAria => '1. Jogador';

  @override
  String get scoutPlayerGroupQuickAria => 'Jogador';

  @override
  String get scoutQualGroupAria => '2. Qualidade (registra o toque)';

  @override
  String get scoutHelperNote =>
      '2 toques por ação: jogador → qualidade. Ponto direto (#) e erro (=) encerram o rali sozinhos.';

  @override
  String get scoutOurPoint => 'PONTO\nNOSSO';

  @override
  String get scoutOppError => 'ERRO\nDELES';

  @override
  String get scoutOurError => 'ERRO\nNOSSO';

  @override
  String get scoutOppPoint => 'PONTO\nDELES';

  @override
  String get scoutErrorTypesGroupAria => 'Tipo de erro nosso';

  @override
  String get scoutErrorNet => 'Rede';

  @override
  String get scoutErrorInvasion => 'Invasão';

  @override
  String get scoutErrorServeOut => 'Saque fora';

  @override
  String get scoutErrorAttackOut => 'Ataque fora';

  @override
  String get scoutErrorDoubleTouch => 'Dois toques';

  @override
  String get scoutErrorLift => 'Condução';

  @override
  String get scoutErrorRotation => 'Rotação';

  @override
  String get scoutRecentRalliesTitle => 'ÚLTIMOS RALIS';

  @override
  String get scoutRecentRalliesAria => 'Últimos ralis';

  @override
  String get scoutUndo => 'DESFAZER';

  @override
  String get scoutPointOurTeam => 'Ponto Laranja';

  @override
  String get scoutPointOpponent => 'Ponto Azul';

  @override
  String get scoutOppErrorGeneral => 'erro do Azul';

  @override
  String get scoutPointDefault => 'ponto';

  @override
  String get scoutErrorDefault => 'erro';

  @override
  String scoutPointByPlayer(String playerName) {
    return 'ponto $playerName';
  }

  @override
  String scoutOurErrorDescription(String errorType, String playerName) {
    return 'erro nosso: $errorType ($playerName)';
  }

  @override
  String get settingsTitle => 'Configurações';

  @override
  String get settingsBack => 'Voltar';

  @override
  String get settingsMyProfile => 'Meu perfil';

  @override
  String get settingsDefaultProfileSubtitle =>
      'Ponteiro · destro · admin do Vôlei de Quinta';

  @override
  String get settingsDefaultProfileInitials => 'LD';

  @override
  String get settingsAppearanceAndLanguage => 'APARÊNCIA E IDIOMA';

  @override
  String get settingsThemeNight => 'Night';

  @override
  String get settingsThemeSun => 'Sol';

  @override
  String get settingsThemeAuto => 'Automático';

  @override
  String get settingsThemeHintAuto =>
      'Automático usa o sensor de luz: muito sol → Modo Sol.';

  @override
  String get settingsThemeHintSun =>
      'Claro de alto contraste, para quadra aberta.';

  @override
  String get settingsThemeHintNight => 'Escuro, padrão do app.';

  @override
  String get settingsLangPt => 'Português';

  @override
  String get settingsLangEn => 'English';

  @override
  String get settingsNotifications => 'NOTIFICAÇÕES';

  @override
  String get settingsNotifTurmaOpened => 'Lista da turma abriu';

  @override
  String get settingsNotifWaitlistLeft => 'Você saiu da lista de espera';

  @override
  String get settingsNotifGameReminder => 'Lembrete 2 h antes do jogo';

  @override
  String get settingsNotifFeedbackReply => 'Resposta do seu feedback';

  @override
  String get settingsDefaultTurmaRules => 'REGRAS PADRÃO DA TURMA · ADMIN';

  @override
  String get settingsPointsPerSet => 'Pontos por set';

  @override
  String get settingsPointsPerSetHint => '5º set sempre a 15';

  @override
  String get settingsWinsToRest => 'Vitórias para descansar';

  @override
  String get settingsWinsToRestHint => 'regra da fila · 0 = desligada';

  @override
  String get settingsSpotsPerDate => 'Vagas por data';

  @override
  String get settingsSpotsPerDateHint => 'o resto vai para a espera';

  @override
  String get settingsListOpensBefore => 'Lista abre antes';

  @override
  String get settingsListOpensBeforeHint => 'horas antes do jogo';

  @override
  String get settingsOff => 'off';

  @override
  String settingsHoursFormat(int hours) {
    return '${hours}h';
  }

  @override
  String settingsDecreaseLabel(String label) {
    return 'Diminuir $label';
  }

  @override
  String settingsIncreaseLabel(String label) {
    return 'Aumentar $label';
  }

  @override
  String get settingsPrivacy => 'PRIVACIDADE';

  @override
  String get settingsWhoSeesPlayerNotes => 'Quem vê as notas dos jogadores';

  @override
  String get settingsNoteVisAdmins => 'Só admins';

  @override
  String get settingsNoteVisAdminsDesc => 'Nem o próprio jogador vê a nota';

  @override
  String get settingsNoteVisSelf => 'Admins e o próprio';

  @override
  String get settingsNoteVisSelfDesc => 'Cada um vê só a própria (padrão)';

  @override
  String get settingsNoteVisAll => 'Todos da turma';

  @override
  String get settingsNoteVisAllDesc =>
      'Transparência total — pode gerar atrito';

  @override
  String get settingsEloRankingMatches => 'Elo, ranking e confrontos';

  @override
  String get settingsEloAll => 'Todos veem';

  @override
  String get settingsEloSelf => 'Só o próprio';

  @override
  String get settingsYourDataLgpd => 'SEUS DADOS (LGPD)';

  @override
  String get settingsExportData => 'Exportar meus dados';

  @override
  String get settingsExportDataReady => 'Arquivo pronto ✓ (salvo em Downloads)';

  @override
  String get settingsExportFormats => 'JSON + CSV';

  @override
  String get settingsDeleteAccount => 'Apagar minha conta e meus dados';

  @override
  String get settingsDeleteConfirmationText =>
      'Isso apaga seu perfil, notas e histórico pessoal. Os placares das partidas continuam para a turma, com seu nome trocado por “Ex-membro”.';

  @override
  String get settingsCancel => 'Cancelar';

  @override
  String get settingsDeleteForGood => 'Apagar de vez';

  @override
  String get settingsHelp => 'AJUDA';

  @override
  String get settingsFeedbackBugsSuggestions => 'Feedback, bugs e sugestões';

  @override
  String get settingsVolleyballRules => 'Regras do vôlei';

  @override
  String get settingsReplayOnboarding => 'Ver a apresentação de novo';

  @override
  String get settingsFooterVersion =>
      'Vôlei v0.4.0 · sem anúncios · sem pagamentos';

  @override
  String get matchAdminKicker => 'LARANJA × AZUL · SET 3';

  @override
  String get matchAdminTitle => 'GERENCIAR PARTIDA';

  @override
  String get matchAdminBackLabel => 'Voltar ao placar';

  @override
  String get matchAdminStatusLive => 'AO VIVO';

  @override
  String get matchAdminStatusPaused => 'PAUSADA';

  @override
  String get matchAdminStatusEnded => 'FINALIZADA';

  @override
  String get matchAdminStatusSaved => 'SALVA';

  @override
  String get matchAdminStatusVoid => 'ANULADA';

  @override
  String get matchAdminTeamHome => 'LARANJA';

  @override
  String get matchAdminTeamAway => 'AZUL';

  @override
  String get matchAdminTeamHomeShort => 'LAR';

  @override
  String get matchAdminTeamAwayShort => 'AZU';

  @override
  String get matchAdminNoAdjustments => 'sem ajustes';

  @override
  String matchAdminAdjustmentsCount(int count) {
    return '$count ajuste(s)';
  }

  @override
  String get matchAdminPause => 'Pausar';

  @override
  String get matchAdminResume => 'Retomar';

  @override
  String get matchAdminSubstitute => 'Substituir';

  @override
  String get matchAdminAdjust => 'Ajustar';

  @override
  String get matchAdminEnd => 'Encerrar';

  @override
  String get matchAdminAdjustExplanation =>
      'Ajuste manual do placar — fica registrado no histórico e ';

  @override
  String get matchAdminAdjustExplanationHighlight => 'não gera estatística';

  @override
  String get matchAdminAdjustMinusHome => 'Tirar ponto do Laranja';

  @override
  String get matchAdminAdjustPlusHome => 'Dar ponto ao Laranja';

  @override
  String get matchAdminAdjustMinusAway => 'Tirar ponto do Azul';

  @override
  String get matchAdminAdjustPlusAway => 'Dar ponto ao Azul';

  @override
  String get matchAdminSubOutTitle => 'SAI (EM QUADRA)';

  @override
  String get matchAdminSubInTitle => 'ENTRA (BANCO)';

  @override
  String get matchAdminConfirmSub => 'Confirmar';

  @override
  String matchAdminSubsRemaining(int left) {
    return '$left substituições restantes no set · stats e Elo contam só os ralis jogados';
  }

  @override
  String matchAdminSubLog(String outPlayer, String inPlayer) {
    return 'Substituição: sai $outPlayer, entra $inPlayer';
  }

  @override
  String get matchAdminEndOption1Title => 'Finalizar com o placar atual';

  @override
  String get matchAdminEndOption1Desc =>
      'Conta para resultado, estatísticas e Elo';

  @override
  String get matchAdminEndOption2Title => 'Salvar e continuar depois';

  @override
  String get matchAdminEndOption2Desc =>
      'A partida fica pausada no Início, pronta para retomar';

  @override
  String get matchAdminEndOption3Title => 'Anular partida';

  @override
  String get matchAdminEndOption3Desc =>
      'Não conta para Elo nem estatísticas (fica no histórico como anulada)';

  @override
  String get matchAdminHistoryTitle => 'HISTÓRICO DO SET · TOQUE PARA CORRIGIR';

  @override
  String get matchAdminUndo => 'DESFAZER';

  @override
  String matchAdminPointWas(String otherTeam) {
    return 'Ponto foi do $otherTeam';
  }

  @override
  String get matchAdminRemoveRally => 'Remover rali';

  @override
  String get matchAdminMatchPausedNote => 'Partida pausada';

  @override
  String get matchAdminMatchResumedNote => 'Partida retomada';

  @override
  String matchAdminAdjustLog(String signedDelta, String teamName) {
    return 'Ajuste: $signedDelta $teamName';
  }

  @override
  String get notificationsTitle => 'NOTIFICAÇÕES';

  @override
  String get notificationsBack => 'Voltar';

  @override
  String get notificationsMarkAllAsRead => 'Marcar lidas';

  @override
  String get notificationsUnreadDotLabel => 'não lida';

  @override
  String get notificationsEmptyFilter => 'Nada por aqui nesse filtro.';

  @override
  String get notificationsSettingsLink => 'Escolher o que notificar →';

  @override
  String notificationsUnreadCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count NÃO LIDAS',
      zero: 'TUDO LIDO',
    );
    return '$_temp0';
  }

  @override
  String get notificationsFilterAll => 'Todas';

  @override
  String get notificationsFilterTurma => 'Turma';

  @override
  String get notificationsFilterJogos => 'Jogos';

  @override
  String get notificationsFilterSistema => 'Sistema';

  @override
  String get notificationsGroupToday => 'HOJE';

  @override
  String get notificationsGroupYesterday => 'ONTEM';

  @override
  String get notificationsGroupThisWeek => 'ESTA SEMANA';

  @override
  String get drillPlayerCloseTraining => 'Encerrar treino';

  @override
  String get drillPlayerBlockProgress =>
      'BLOCO 2/4 · FUNDAMENTOS · 41 MIN RESTANTES';

  @override
  String get drillPlayerExerciseCounter => 'EXERCÍCIO 2 DE 3';

  @override
  String get drillPlayerDrillTitle => 'Recepção + ataque de entrada';

  @override
  String get drillPlayerCourtAnimationSemantics => 'Animação do exercício';

  @override
  String get drillPlayerCountRepSemantics => 'Contar repetição';

  @override
  String get drillPlayerCountRepButton => '+1';

  @override
  String get drillPlayerPause => 'Pausar';

  @override
  String get drillPlayerContinuePlay => 'Continuar';

  @override
  String get drillPlayerNextExerciseSemantics => 'Próximo exercício';

  @override
  String get drillPlayerNextUpLabel => 'A SEGUIR';

  @override
  String get drillPlayerNextDrillTitle => 'Manchete em W';

  @override
  String get drillPlayerNextDrillDuration => '8\'';

  @override
  String drillPlayerSetAndRep(int set, int maxSets, int rep, int maxReps) {
    return 'Série $set/$maxSets · Rep $rep/$maxReps';
  }

  @override
  String get rotationHeaderKicker => 'TIME LARANJA · 6x6 + LÍBERO';

  @override
  String rotationTitle(int rot) {
    return 'ROTAÇÃO R$rot';
  }

  @override
  String get rotationSemSobreposicao => '✓ sem sobreposição';

  @override
  String get rotationSobreposicao => '! sobreposição';

  @override
  String get rotationVoltar => 'Voltar';

  @override
  String get rotationSistema => 'Sistema';

  @override
  String get rotationFase => 'Fase';

  @override
  String get rotationFaseSaque => 'Saque';

  @override
  String get rotationFaseRecepcao => 'Recepção';

  @override
  String get rotationQuadra => 'Quadra';

  @override
  String get rotationRotacoes => 'Rotações';

  @override
  String rotationRotAria(int n, int pct) {
    return 'Rotação $n, side-out $pct%';
  }

  @override
  String rotationInsightWeakTitle(int rot, int pct) {
    return 'R$rot · ROTAÇÃO MAIS FRACA · $pct% SIDE-OUT';
  }

  @override
  String get rotationInsightWeakText =>
      'Levantador no fundo e só 2 atacantes na rede. Teste recepção em 3 (líbero + 2 ponteiros) e bola rápida no central.';

  @override
  String rotationInsightNormalTitle(int rot, int pct) {
    return 'R$rot · $pct% SIDE-OUT';
  }

  @override
  String get rotationInsightNormalText =>
      'Rotação saudável. As linhas tracejadas mostram o deslocamento do saque para a recepção.';

  @override
  String get turmaSetupStep1Kicker => 'PASSO 1 DE 2 · TURMA';

  @override
  String get turmaSetupStep1Title => 'Criar turma';

  @override
  String get turmaSetupNomeLabel => 'Nome da turma';

  @override
  String get turmaSetupNomeHint => 'ex. Pelada de Terça';

  @override
  String get turmaSetupNomeError => 'Informe o nome da turma';

  @override
  String get turmaSetupLocalLabel => 'Local (opcional)';

  @override
  String get turmaSetupLocalHint => 'ex. Quadra do Parque';

  @override
  String get turmaSetupWeekdayLabel => 'Dia da semana';

  @override
  String get turmaSetupHourLabel => 'Horário';

  @override
  String get turmaSetupCapacityLabel => 'Vagas';

  @override
  String get turmaSetupBtnAdvance => 'Avançar para jogadores';

  @override
  String get turmaSetupStep2Kicker => 'PASSO 2 DE 2 · JOGADORES';

  @override
  String get turmaSetupStep2Title => 'Cadastrar jogadores';

  @override
  String get turmaSetupPlayerNomeLabel => 'Nome do jogador';

  @override
  String get turmaSetupPlayerNomeHint => 'ex. Carlos Silva';

  @override
  String get turmaSetupPlayerNomeError => 'Informe o nome do jogador';

  @override
  String get turmaSetupPlayerApelidoLabel => 'Apelido (opcional)';

  @override
  String get turmaSetupPlayerApelidoHint => 'ex. Carlão';

  @override
  String get turmaSetupPlayerPosLabel => 'Posição';

  @override
  String get turmaSetupPlayerHandLabel => 'Mão dominante';

  @override
  String get turmaSetupBtnAddPlayer => 'Adicionar jogador';

  @override
  String turmaSetupAddedPlayersLabel(int count) {
    return 'Jogadores adicionados ($count)';
  }

  @override
  String get turmaSetupNoPlayersYet => 'Nenhum jogador adicionado ainda';

  @override
  String get turmaSetupBtnFinish => 'Concluir';

  @override
  String get turmaSetupBtnRemove => 'Remover';

  @override
  String get turmaSetupPosSetter => 'Levantador';

  @override
  String get turmaSetupPosOutside => 'Ponteiro';

  @override
  String get turmaSetupPosOpposite => 'Oposto';

  @override
  String get turmaSetupPosMiddle => 'Central';

  @override
  String get turmaSetupPosLibero => 'Líbero';

  @override
  String get turmaSetupPosAny => 'Qualquer';

  @override
  String get turmaSetupHandRight => 'Destro';

  @override
  String get turmaSetupHandLeft => 'Canhoto';

  @override
  String get homeKicker => 'INÍCIO';

  @override
  String get homeEmptyTitle => 'Quadra vazia por enquanto';

  @override
  String get homeEmptyMessage =>
      'Crie a turma da sua pelada ou entre numa com o convite que te mandaram.';

  @override
  String get homeBtnCreateTurma => 'Criar turma';

  @override
  String get homeBtnJoinWithInvite => 'Entrar com convite';

  @override
  String get homeBtnSoloScout => 'Só marcar um placar agora →';

  @override
  String get homeJoinUnavailableSoon => 'Disponível em breve';

  @override
  String get homeQuickLinksTitle => 'ATALHOS';

  @override
  String get homeLinkSettings => 'Configurações';

  @override
  String get homeLinkProfile => 'Perfil';

  @override
  String get homeLinkNotifications => 'Notificações';

  @override
  String get homeLinkFeedback => 'Feedback';

  @override
  String get homeLinkOnboarding => 'Primeiro uso';

  @override
  String get turmaEmptyTitle => 'Quadra vazia por enquanto';

  @override
  String get turmaEmptyMessage =>
      'Crie a turma da sua pelada ou entre numa com o convite que te mandaram.';

  @override
  String get turmaEmptyCreateLink => 'Criar turma';

  @override
  String get drawEmptyTitle => 'Poucos jogadores';

  @override
  String get drawEmptyMessage =>
      'Cadastre ou confirme pelo menos 4 jogadores na turma para montar os times.';

  @override
  String get drawEmptyCreateLink => 'Configurar turma';

  @override
  String get statsEmptyTitle => 'Ainda sem partidas';

  @override
  String get statsEmptyMessage =>
      'Depois do primeiro jogo aparecem aqui: evolução, ranking da temporada e confrontos. Com scout, também o radar por fundamento.';

  @override
  String get statsEmptyAction => 'Montar times e começar';

  @override
  String get confrontosEmptyTitle => 'Ainda sem confrontos';

  @override
  String get confrontosEmptyMessage =>
      'Depois dos primeiros jogos, veja aqui o retrospecto entre times e a química entre parceiros e rivais.';

  @override
  String get confrontosEmptyAction => 'Montar times e começar';

  @override
  String get playerEmptyTitle => 'Nenhum jogador cadastrado';

  @override
  String get playerEmptyMessage =>
      'Cadastre os jogadores da turma para ver e gerenciar perfis, notas e posições.';

  @override
  String get playerEmptyAction => 'Cadastrar jogadores';

  @override
  String get feedbackEmptyTitle => 'NENHUM ENVIO AINDA';

  @override
  String get feedbackEmptyMessage =>
      'Bugs, ideias e mensagens enviadas aparecerão aqui com status de atendimento.';

  @override
  String get settingsClearAllData => 'Apagar todos os dados do aparelho';

  @override
  String get settingsClearAllDataConfirm => 'Toque de novo para confirmar';

  @override
  String get matchAdminEmptyTitle => 'SEM PARTIDA EM ANDAMENTO';

  @override
  String get matchAdminEmptyMessage =>
      'Inicie uma partida no Scout ao vivo para acompanhar e gerenciar o placar.';

  @override
  String get matchAdminEmptyGoToScout => 'Ir para o Scout ao vivo';

  @override
  String get matchAdminEmptyBackToGame => 'Voltar para o Jogo';

  @override
  String get trainingMyDrillsSection => 'MEUS EXERCÍCIOS';

  @override
  String get trainingCatalogSection => 'CATÁLOGO';

  @override
  String get trainingMyDrillsEmptyTitle => 'Nenhum exercício criado';

  @override
  String get trainingMyDrillsEmptyMessage =>
      'Crie suas próprias pranchetas táticas no editor de exercícios.';

  @override
  String get trainingMyDrillsEmptyAction => '+ Criar exercício';

  @override
  String get trainingNoTurmaNoticeTitle => 'Nenhuma turma ativa';

  @override
  String get trainingNoTurmaNoticeMessage =>
      'Crie uma turma para gerenciar a chamada de presença nos treinos.';

  @override
  String get trainingNoTurmaNoticeAction => 'Configurar turma';

  @override
  String get trainingNoPlayersNoticeTitle => 'Nenhum jogador cadastrado';

  @override
  String get trainingNoPlayersNoticeMessage =>
      'Cadastre jogadores na turma para realizar a chamada de presença.';

  @override
  String get drillEditorSavedSuccess => 'Exercício salvo com sucesso';

  @override
  String get trainingFilterEmpty =>
      'Nenhum exercício encontrado com o filtro selecionado.';

  @override
  String trainingAttendanceSemanticsPresent(String name) {
    return '$name, presença: presente';
  }

  @override
  String trainingAttendanceSemanticsAbsent(String name) {
    return '$name, presença: ausente';
  }

  @override
  String trainingDrillMinutes(int min) {
    return '$min min';
  }

  @override
  String get drillEditorItemTypeCone => 'Cone';

  @override
  String get drillEditorItemTypeBarrier => 'Barreira';

  @override
  String get drillEditorItemTypeLadder => 'Escada';

  @override
  String get drillEditorItemTypeTarget => 'Alvo';

  @override
  String get drillEditorItemTypeBall => 'Bola';

  @override
  String get drillEditorItemTypeCart => 'Carrinho';

  @override
  String get drillEditorItemTypeAthleteA => 'Atleta A';

  @override
  String get drillEditorItemTypeAthleteB => 'Atleta B';

  @override
  String get drillEditorItemTypeCoach => 'Técnico';

  @override
  String drillEditorStepLabel(int index, String name) {
    return 'Passo $index: $name';
  }

  @override
  String get feedbackAttachmentText => 'texto';

  @override
  String get feedbackAttachmentImageSingle => '1 imagem';

  @override
  String feedbackAttachmentImageMultiple(int count) {
    return '$count imagens';
  }

  @override
  String feedbackAttachmentAudioWithDuration(String time) {
    return 'áudio $time';
  }

  @override
  String get feedbackAttachmentAudio => 'áudio';

  @override
  String get feedbackSendDefaultLabel =>
      'Escreva, anexe uma imagem ou grave um áudio';

  @override
  String feedbackErrorLoadingHistory(String error) {
    return 'Erro ao carregar envios: $error';
  }

  @override
  String feedbackAudioTitle(String time) {
    return 'Áudio de $time';
  }

  @override
  String get feedbackImageAttached => 'Imagem anexada';

  @override
  String get feedbackWhenNow => 'agora';

  @override
  String playerErrorLoading(String error) {
    return 'Erro ao carregar dados: $error';
  }

  @override
  String rotationPlayerZoneSemantics(String name, String role, int zone) {
    return '$name, $role, Zona $zone';
  }

  @override
  String get settingsThemeLabel => 'Tema';

  @override
  String get settingsLanguageLabel => 'Idioma';

  @override
  String get settingsEloVisibilityLabel => 'Visibilidade do Elo';

  @override
  String statsPlayerSubtitle(String position, int matches, int winRate) {
    return '$position · $matches jogos · $winRate% vitórias';
  }

  @override
  String turmaNoteGuestConfirmed(String guestName) {
    return '$guestName confirmado na pelada';
  }

  @override
  String turmaNoteGuestEnteredWaiting(String guestName) {
    return 'Lista cheia: $guestName entrou na espera';
  }

  @override
  String turmaErrorLoading(String error) {
    return 'Erro: $error';
  }

  @override
  String homeErrorLoadingData(String error) {
    return 'Erro ao carregar dados: $error';
  }

  @override
  String get onboardingHeroAriaLabel => 'Ilustração da quadra de vôlei';

  @override
  String scoutPlayerGeneric(String number) {
    return 'Jogador $number';
  }

  @override
  String get scoutQualityPoint => 'ponto/perf.';

  @override
  String get scoutQualityGood => 'bom';

  @override
  String get scoutQualityRegular => 'regular';

  @override
  String get scoutQualityBad => 'ruim';

  @override
  String get scoutQualityError => 'erro';

  @override
  String scoutQualityAria(String label) {
    return 'Registrar $label';
  }

  @override
  String get gameHubKicker => 'JOGO';

  @override
  String get gameHubMarkScore => 'Marcar placar';

  @override
  String get gameHubContinue => 'Continuar';

  @override
  String get gameHubManageMatch => 'Gerenciar partida';

  @override
  String get gameHubQueue => 'Fila';

  @override
  String get gameHubRotation => 'Rotação';

  @override
  String get gameHubActiveMatch => 'Partida em andamento';

  @override
  String get gameHubQuickLinksTitle => 'AÇÕES RÁPIDAS';

  @override
  String get drawStartActiveMatchError => 'Já existe uma partida em andamento';

  @override
  String get matchPresetOfficial6x6 => 'Oficial 6x6';

  @override
  String get matchPresetPelada25 => 'Pelada 25';

  @override
  String get matchPresetPelada21 => 'Pelada 21';

  @override
  String get matchPresetPelada15 => 'Pelada 15';

  @override
  String get matchPresetQuarteto4x4 => 'Quarteto 4x4';

  @override
  String get matchPresetDupla2x2 => 'Dupla 2x2';

  @override
  String matchPresetSummary(int sets, int points) {
    String _temp0 = intl.Intl.pluralLogic(
      sets,
      locale: localeName,
      other: '$sets sets · $points pts',
      one: '1 set · $points pts',
    );
    return '$_temp0';
  }

  @override
  String get drawNIncomplete => 'incompleto';

  @override
  String drawNSpread(String diff) {
    return 'Diferença entre times completos: $diff';
  }

  @override
  String get drawNPlayersPerSide => 'POR LADO';

  @override
  String get shareAttendance => 'Compartilhar presença';

  @override
  String get shareTeams => 'Compartilhar times';

  @override
  String get queueSessionEmptyTitle => 'Nenhuma pelada em andamento';

  @override
  String get queueSessionEmptyMessage =>
      'Sorteie os times para iniciar a pelada e acompanhar a fila em tempo real.';

  @override
  String get queueSessionDrawTeams => 'Sortear times';

  @override
  String get queueSessionOpenScoreboard => 'Abrir placar';

  @override
  String get queueSessionStartNextMatch => 'Começar próximo jogo';

  @override
  String get queueSessionEnd => 'Encerrar pelada';

  @override
  String get queueSessionEndConfirmTitle => 'Encerrar pelada?';

  @override
  String get queueSessionEndConfirmMessage =>
      'A sessão atual será finalizada e a fila será reiniciada.';

  @override
  String get queueSessionEndConfirmAction => 'Encerrar';

  @override
  String get queueSessionCancel => 'Cancelar';

  @override
  String gameHubNextMatch(String teamA, String teamB) {
    return 'Próximo jogo: $teamA × $teamB';
  }

  @override
  String get gameHubNextStart => 'Começar próximo jogo';

  @override
  String get shareQueue => 'Compartilhar fila';

  @override
  String teamColorName(String color) {
    String _temp0 = intl.Intl.selectLogic(color, {
      'orange': 'Laranja',
      'blue': 'Azul',
      'green': 'Verde',
      'purple': 'Roxo',
      'yellow': 'Amarelo',
      'other': 'Vermelho',
    });
    return '$_temp0';
  }

  @override
  String get homeV2Title => 'Bora pro jogo';

  @override
  String get homeV2RulesTooltip => 'Regras do vôlei';

  @override
  String get homeV2MenuTooltip => 'Menu e atalhos';

  @override
  String homeV2NextPeladaKicker(String format) {
    return 'PRÓXIMA PELADA · $format';
  }

  @override
  String get homeV2CountdownRemaining => 'FALTAM';

  @override
  String get homeV2CountdownNow => 'AGORA';

  @override
  String homeV2ConfirmedCount(int count, int capacity) {
    return '$count/$capacity confirmados';
  }

  @override
  String get homeV2BtnConfirmPresence => 'Confirmar presença';

  @override
  String get homeV2BtnPresenceConfirmed => 'Presença confirmada ✓';

  @override
  String get homeV2BtnDraw => 'Sortear';

  @override
  String get homeV2HegemonyKicker => 'ALERTA DE HEGEMONIA';

  @override
  String homeV2HegemonyTitle(String team, int streak) {
    return '$team venceu $streak seguidas';
  }

  @override
  String get homeV2HegemonySubtitle => '1 troca deixa o próximo jogo em 50/50';

  @override
  String get homeV2MetricElo => 'SEU ELO';

  @override
  String get homeV2MetricAttack => 'ATAQUE';

  @override
  String get homeV2MetricWorkouts => 'TREINOS';

  @override
  String get homeV2MetricNoData => '—';

  @override
  String get homeV2LastMatchKicker => 'ÚLTIMO JOGO';

  @override
  String homeV2LastMatchMvp(String name, int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '$points pontos',
      one: '1 ponto',
    );
    return 'MVP · $name · $_temp0';
  }

  @override
  String homeV2LastMatchWithDate(String date) {
    return 'ÚLTIMO JOGO · $date';
  }

  @override
  String turmaV2StatusOpensOn(String day) {
    return 'abre $day';
  }

  @override
  String queueV2KickerWithGroup(
    String groupName,
    int teamCount,
    int playersPerSide,
  ) {
    return '$groupName · $teamCount TIMES DE $playersPerSide';
  }

  @override
  String queueV2KickerNoGroup(int teamCount, int playersPerSide) {
    return 'PELADA · $teamCount TIMES DE $playersPerSide';
  }

  @override
  String get queueV2RuleOneWinRest => '1 VITÓRIA SEGUIDA → DESCANSA';

  @override
  String queueV2RuleNWinsRest(int n) {
    return '$n VITÓRIAS SEGUIDAS → DESCANSA';
  }

  @override
  String queueV2RuleGameToPoints(int points) {
    return 'JOGO ATÉ $points';
  }

  @override
  String queueV2RuleSetsToPoints(int sets, int points) {
    return '$sets SETS ATÉ $points';
  }

  @override
  String get queueV2WaitingEmpty => 'Nenhum time aguardando na fila';

  @override
  String get queueV2EmptyHistory => 'Nenhuma partida encerrada nesta pelada';

  @override
  String queueV2MatchLogNConsecutive(String winner, String loser, int n) {
    return '$winner venceu $loser ($nª seguida)';
  }

  @override
  String playerRosterButton(int count) {
    return 'Elenco ($count)';
  }

  @override
  String get playerRosterTitle => 'Elenco da turma';

  @override
  String get playerRosterSearchHint => 'Buscar por nome ou apelido...';

  @override
  String get playerFilterAll => 'Todos';

  @override
  String get playerFilterMembers => 'Membros';

  @override
  String get playerFilterGuests => 'Convidados';

  @override
  String get playerAddToggle => '+ Novo atleta';

  @override
  String get playerAddNameHint => 'Nome do atleta';

  @override
  String get playerAddSubmit => 'Cadastrar';

  @override
  String get playerDeleteButton => 'Excluir';

  @override
  String get playerDeleteConfirm => 'Confirmar exclusão';

  @override
  String get playerRosterEmpty => 'Nenhum atleta encontrado.';

  @override
  String get statsSelectPlayerLabel => 'Atleta';

  @override
  String get drillEditorExportPng => 'Exportar PNG';

  @override
  String get drillEditorExportSuccess => 'Imagem PNG pronta para compartilhar';

  @override
  String get settingsCourtSounds => 'Sons e vibração em quadra';

  @override
  String get statsSeasonBanner => 'Temporada · ranking e conquistas';

  @override
  String seasonKicker(int year) {
    final intl.NumberFormat yearNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String yearString = yearNumberFormat.format(year);

    return 'TEMPORADA $yearString';
  }

  @override
  String get seasonTitle => 'Ranking';

  @override
  String get seasonBack => 'Voltar';

  @override
  String get seasonTabGroupLabel => 'Seções da temporada';

  @override
  String get seasonTabRanking => 'Ranking';

  @override
  String get seasonTabAchievements => 'Conquistas';

  @override
  String get seasonEmptyTitle => 'Temporada sem jogos';

  @override
  String get seasonEmptyMessage =>
      'Finalize uma partida com placar para abrir o ranking e as conquistas.';

  @override
  String get seasonEmptyAction => 'Marcar placar';

  @override
  String seasonRowRecord(int wins, int games, int rate) {
    return '${wins}V · ${games}J · $rate%';
  }

  @override
  String seasonRowMvps(int count) {
    return '$count× MVP';
  }

  @override
  String get seasonEloLabel => 'ELO';

  @override
  String get seasonSelectPlayerLabel => 'Ver conquistas de';

  @override
  String seasonUnlockedCount(int unlocked, int total) {
    return '$unlocked de $total desbloqueadas';
  }

  @override
  String seasonAchievementProgress(int progress, int target) {
    return '$progress/$target';
  }

  @override
  String seasonAchievementTitle(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'first_game': 'Estreia',
      'mvp': 'MVP',
      'streak': 'Sequência de fogo',
      'ace': 'Ás do saque',
      'wall': 'Muralha',
      'golden_libero': 'Líbero de ouro',
      'dream_duo': 'Dupla imbatível',
      'attendance': 'Presença em dia',
      'other': 'Conquista',
    });
    return '$_temp0';
  }

  @override
  String seasonAchievementGoal(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'first_game': 'Jogue a primeira partida',
      'mvp': 'Seja MVP de uma partida',
      'streak': 'Vença 3 partidas seguidas',
      'ace': 'Faça 5 aces',
      'wall': 'Faça 5 pontos de bloqueio',
      'golden_libero': '20 recepções ou defesas perfeitas',
      'dream_duo': 'Vença 5 vezes com o mesmo parceiro',
      'attendance': 'Confirme presença em 10 peladas',
      'other': '—',
    });
    return '$_temp0';
  }

  @override
  String get notificationsGroupEarlier => 'ANTES';

  @override
  String notifListOpenedTitle(String date) {
    return 'Lista de $date abriu';
  }

  @override
  String notifListOpenedBody(String turma) {
    return '$turma · confirme presença na aba Turma.';
  }

  @override
  String notifGameReminderTitle(String time) {
    return 'Pelada hoje às $time';
  }

  @override
  String notifGameReminderBody(String turma) {
    return '$turma · bora pra quadra!';
  }

  @override
  String notifWaitlistPromotedTitle(String name) {
    return '$name saiu da espera';
  }

  @override
  String notifWaitlistPromotedBody(String date) {
    return 'Vaga confirmada para $date.';
  }

  @override
  String notifMatchFinishedTitle(String home, String score, String away) {
    return '$home $score $away';
  }

  @override
  String get notifMatchFinishedBody => 'Partida encerrada · Elo atualizado.';

  @override
  String notifMatchFinishedMvp(String name) {
    return 'Partida encerrada · MVP: $name.';
  }

  @override
  String get confrontosTeamsEmpty =>
      'Sem confrontos entre times registrados ainda.';

  @override
  String get confrontosPlayersEmpty =>
      'Sem jogos com atletas identificados ainda.';

  @override
  String get confrontosNoPartnersYet => 'Sem jogos em dupla registrados ainda.';

  @override
  String get confrontosNoRivalsYet =>
      'Sem jogos contra rivais registrados ainda.';

  @override
  String get drawLessPlayers => 'Menos jogadores';

  @override
  String get drawMorePlayers => 'Mais jogadores';

  @override
  String get drawApply => 'Aplicar';

  @override
  String get statsKpiWins => 'VITÓRIAS';

  @override
  String get demoSectionTitle => 'Dados de demonstração';

  @override
  String get demoSectionSubtitle =>
      'Popula turma, jogadores, partidas, scout e fila para testar todas as telas.';

  @override
  String get demoLoadEmptyButton => 'Carregar dados de demonstração';

  @override
  String get demoLoadButton => 'Carregar dados demo';

  @override
  String get demoClearButton => 'Limpar dados';

  @override
  String get demoLoadedMessage => 'Dados de demonstração carregados!';

  @override
  String get demoClearedMessage => 'Dados removidos!';

  @override
  String get demoClearDialogTitle => 'Limpar dados';

  @override
  String get demoClearDialogBody =>
      'Remover turma, jogadores, partidas, fila e notificações?';

  @override
  String get demoClearDialogConfirm => 'Limpar';

  @override
  String get queueRecordResult => 'Registrar resultado';

  @override
  String get queueChallengerBadge => 'Desafiante';

  @override
  String queueStreakBadge(int streak, String label) {
    return '${streak}V · $label';
  }
}
