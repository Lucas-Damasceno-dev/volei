import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_pt.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('pt'),
  ];

  /// Título do aplicativo
  ///
  /// In pt, this message translates to:
  /// **'Vôlei'**
  String get appTitle;

  /// Navegação para Início
  ///
  /// In pt, this message translates to:
  /// **'Início'**
  String get navHome;

  /// Navegação para Pelada
  ///
  /// In pt, this message translates to:
  /// **'Turma'**
  String get navGroup;

  /// Navegação para Jogo
  ///
  /// In pt, this message translates to:
  /// **'Jogo'**
  String get navGame;

  /// Navegação para Treinos
  ///
  /// In pt, this message translates to:
  /// **'Treinos'**
  String get navTraining;

  /// Navegação para Stats
  ///
  /// In pt, this message translates to:
  /// **'Stats'**
  String get navStats;

  /// Contagem de jogadores confirmados
  ///
  /// In pt, this message translates to:
  /// **'{count} confirmados'**
  String confirmedPlayers(int count);

  /// Alternar para o tema claro de alto contraste
  ///
  /// In pt, this message translates to:
  /// **'Modo Sol'**
  String get sunMode;

  /// Título de tela ainda não implementada
  ///
  /// In pt, this message translates to:
  /// **'Em construção'**
  String get underConstruction;

  /// Texto de tela ainda não implementada
  ///
  /// In pt, this message translates to:
  /// **'Esta tela está sendo construída na próxima onda. O design está em docs/design/v2.'**
  String get underConstructionBody;

  /// Kicker da tela de feedback
  ///
  /// In pt, this message translates to:
  /// **'AJUDA E FEEDBACK · OU SACUDA O CELULAR'**
  String get feedbackKicker;

  /// Título da tela de feedback
  ///
  /// In pt, this message translates to:
  /// **'FALE COM A GENTE'**
  String get feedbackTitle;

  /// Ação de voltar na tela de feedback
  ///
  /// In pt, this message translates to:
  /// **'Voltar'**
  String get feedbackBack;

  /// Tipo de feedback: Bug
  ///
  /// In pt, this message translates to:
  /// **'Bug'**
  String get feedbackKindBug;

  /// Prompt para reporte de bug
  ///
  /// In pt, this message translates to:
  /// **'O QUE ACONTECEU?'**
  String get feedbackKindBugPrompt;

  /// Placeholder para reporte de bug
  ///
  /// In pt, this message translates to:
  /// **'Ex.: marquei ponto e o placar não mudou. O que você esperava que acontecesse?'**
  String get feedbackKindBugPlaceholder;

  /// Tipo de feedback: Ideia
  ///
  /// In pt, this message translates to:
  /// **'Ideia'**
  String get feedbackKindIdea;

  /// Prompt para envio de ideia
  ///
  /// In pt, this message translates to:
  /// **'QUAL A SUA IDEIA?'**
  String get feedbackKindIdeaPrompt;

  /// Placeholder para envio de ideia
  ///
  /// In pt, this message translates to:
  /// **'Ex.: poder escolher a cor dos times'**
  String get feedbackKindIdeaPlaceholder;

  /// Tipo de feedback: Elogio
  ///
  /// In pt, this message translates to:
  /// **'Elogio'**
  String get feedbackKindPraise;

  /// Prompt para envio de elogio
  ///
  /// In pt, this message translates to:
  /// **'O QUE VOCÊ CURTIU?'**
  String get feedbackKindPraisePrompt;

  /// Placeholder para envio de elogio
  ///
  /// In pt, this message translates to:
  /// **'Conta pra gente!'**
  String get feedbackKindPraisePlaceholder;

  /// Tipo de feedback: Outro
  ///
  /// In pt, this message translates to:
  /// **'Outro'**
  String get feedbackKindOther;

  /// Prompt para mensagem genérica
  ///
  /// In pt, this message translates to:
  /// **'MENSAGEM'**
  String get feedbackKindOtherPrompt;

  /// Placeholder para mensagem genérica
  ///
  /// In pt, this message translates to:
  /// **'Escreva aqui'**
  String get feedbackKindOtherPlaceholder;

  /// Título da seção de anexos
  ///
  /// In pt, this message translates to:
  /// **'ANEXOS (OPCIONAL)'**
  String get feedbackAttachmentsTitle;

  /// Texto do botão de adicionar imagem
  ///
  /// In pt, this message translates to:
  /// **'Imagem'**
  String get feedbackAddImageText;

  /// Rótulo de acessibilidade para remover imagem
  ///
  /// In pt, this message translates to:
  /// **'Remover imagem'**
  String get feedbackRemoveImageLabel;

  /// Ação de gravar áudio
  ///
  /// In pt, this message translates to:
  /// **'Gravar áudio'**
  String get feedbackRecordAudio;

  /// Ação de ouvir áudio
  ///
  /// In pt, this message translates to:
  /// **'Ouvir áudio'**
  String get feedbackPlayAudio;

  /// Ação de pausar áudio
  ///
  /// In pt, this message translates to:
  /// **'Pausar áudio'**
  String get feedbackPauseAudio;

  /// Ação de descartar áudio
  ///
  /// In pt, this message translates to:
  /// **'Apagar áudio'**
  String get feedbackDiscardAudio;

  /// Status de gravação de áudio em andamento
  ///
  /// In pt, this message translates to:
  /// **'GRAVANDO {time} · toque p/ parar'**
  String feedbackRecordingStatus(String time);

  /// Rótulo com tempo do áudio gravado
  ///
  /// In pt, this message translates to:
  /// **'Áudio · {time}'**
  String feedbackAudioTimeLabel(String time);

  /// Opção de incluir detalhes técnicos do dispositivo
  ///
  /// In pt, this message translates to:
  /// **'Incluir informações do aparelho'**
  String get feedbackIncludeDeviceInfo;

  /// Exemplo de dados do aparelho enviados
  ///
  /// In pt, this message translates to:
  /// **'v0.4.0 · Android 15 · tela: Scout ao vivo · sem dados pessoais'**
  String get feedbackDeviceInfoSubtitle;

  /// Dica exibida quando o botão de envio está desabilitado
  ///
  /// In pt, this message translates to:
  /// **'Escreva, anexe uma imagem ou grave um áudio'**
  String get feedbackCantSendHelp;

  /// Prefixo do botão de envio com resumo dos anexos
  ///
  /// In pt, this message translates to:
  /// **'ENVIAR · '**
  String get feedbackSendPrefix;

  /// Título exibido após o envio do feedback
  ///
  /// In pt, this message translates to:
  /// **'VALEU! RECEBEMOS.'**
  String get feedbackSuccessTitle;

  /// Mensagem de confirmação com número de protocolo
  ///
  /// In pt, this message translates to:
  /// **'Protocolo #{id}. Sem internet? Fica guardado e sobe sozinho quando conectar. Você acompanha o status abaixo.'**
  String feedbackSuccessProtocol(int id);

  /// Ação para enviar outro feedback
  ///
  /// In pt, this message translates to:
  /// **'Enviar outro'**
  String get feedbackSendAnother;

  /// Título da seção de histórico de feedbacks
  ///
  /// In pt, this message translates to:
  /// **'MEUS ENVIOS'**
  String get feedbackMySubmissions;

  /// Status de feedback resolvido
  ///
  /// In pt, this message translates to:
  /// **'resolvido'**
  String get feedbackStatusResolved;

  /// Status de feedback em análise
  ///
  /// In pt, this message translates to:
  /// **'em análise'**
  String get feedbackStatusInAnalysis;

  /// Status de feedback enviado
  ///
  /// In pt, this message translates to:
  /// **'enviado'**
  String get feedbackStatusSent;

  /// Banner de atalho para histórico de confrontos
  ///
  /// In pt, this message translates to:
  /// **'Confrontos · com e contra quem você joga melhor'**
  String get statsConfrontosBanner;

  /// Rótulo do grupo seletor de período
  ///
  /// In pt, this message translates to:
  /// **'Período'**
  String get statsPeriodGroupLabel;

  /// Opção de período: Último jogo
  ///
  /// In pt, this message translates to:
  /// **'Último jogo'**
  String get statsPeriodLastGame;

  /// Opção de período: Mês
  ///
  /// In pt, this message translates to:
  /// **'Mês'**
  String get statsPeriodMonth;

  /// Opção de período: Temporada
  ///
  /// In pt, this message translates to:
  /// **'Temporada'**
  String get statsPeriodSeason;

  /// Rótulo do KPI de ataque
  ///
  /// In pt, this message translates to:
  /// **'ATAQUE'**
  String get statsKpiAttack;

  /// Rótulo do KPI de pontos
  ///
  /// In pt, this message translates to:
  /// **'PONTOS'**
  String get statsKpiPoints;

  /// Rótulo do KPI de pontos por set
  ///
  /// In pt, this message translates to:
  /// **'PTS/SET'**
  String get statsKpiPointsPerSet;

  /// Rótulo do KPI de recepção positiva
  ///
  /// In pt, this message translates to:
  /// **'RECEP. +'**
  String get statsKpiReceptionPlus;

  /// Rótulo do KPI de erro de saque
  ///
  /// In pt, this message translates to:
  /// **'ERRO SAQ.'**
  String get statsKpiServeError;

  /// Título do card de radar de perfil técnico
  ///
  /// In pt, this message translates to:
  /// **'PERFIL TÉCNICO'**
  String get statsTechnicalProfile;

  /// Título do card com mapa de zonas de ataque
  ///
  /// In pt, this message translates to:
  /// **'ONDE ATACA'**
  String get statsWhereAttacks;

  /// Título do card de evolução de eficiência de ataque
  ///
  /// In pt, this message translates to:
  /// **'EFICIÊNCIA DE ATAQUE · 8 JOGOS'**
  String get statsAttackEfficiency8Games;

  /// Legenda para nota de scout
  ///
  /// In pt, this message translates to:
  /// **'scout'**
  String get statsScoutLegend;

  /// Legenda para nota manual
  ///
  /// In pt, this message translates to:
  /// **'manual'**
  String get statsManualLegend;

  /// Zona de ataque mais frequente no período
  ///
  /// In pt, this message translates to:
  /// **'Zona mais acionada: z{zone} ({pct}% dos ataques).'**
  String statsAttackZoneTop(int zone, int pct);

  /// Estado vazio do mapa de zonas de ataque
  ///
  /// In pt, this message translates to:
  /// **'Sem ataques por zona registrados neste período.'**
  String get statsAttackZonesEmpty;

  /// Estado vazio do gráfico de eficiência de ataque
  ///
  /// In pt, this message translates to:
  /// **'Sem partidas com eventos registrados para traçar evolução.'**
  String get statsEfficiencyEmpty;

  /// Prefixo do card de treino sugerido
  ///
  /// In pt, this message translates to:
  /// **'treino sugerido'**
  String get statsTrainingSuggestedPrefix;

  /// Nome abreviado do fundamento de voleibol
  ///
  /// In pt, this message translates to:
  /// **'{skill, select, serve{Saque} reception{Recep.} set{Levant.} attack{Ataque} block{Bloq.} dig{Defesa} other{}}'**
  String statsSkillShort(String skill);

  /// Nome completo do fundamento de voleibol
  ///
  /// In pt, this message translates to:
  /// **'{skill, select, serve{Saque} reception{Recepção} set{Levantamento} attack{Ataque} block{Bloqueio} dig{Defesa} other{}}'**
  String statsSkillFull(String skill);

  /// Acessibilidade para o gráfico de radar
  ///
  /// In pt, this message translates to:
  /// **'Radar de fundamentos: ataque e bloqueio fortes, recepção abaixo da nota manual'**
  String get statsRadarSemantics;

  /// Acessibilidade para o mapa de ataque
  ///
  /// In pt, this message translates to:
  /// **'Mapa de ataques por zona da quadra adversária'**
  String get statsAttackMapSemantics;

  /// Acessibilidade para a curva de eficiência de ataque
  ///
  /// In pt, this message translates to:
  /// **'Eficiência de ataque subiu de 24% para 38% nos últimos 8 jogos'**
  String get statsAttackEfficiencySemantics;

  /// Ação de voltar no fluxo de onboarding
  ///
  /// In pt, this message translates to:
  /// **'Voltar'**
  String get onboardingBack;

  /// Progresso acessível do onboarding
  ///
  /// In pt, this message translates to:
  /// **'Passo {step} de {total}'**
  String onboardingProgressAria(int step, int total);

  /// Título principal de boas-vindas do onboarding
  ///
  /// In pt, this message translates to:
  /// **'O VÔLEI DA SUA TURMA, ORGANIZADO.'**
  String get onboardingHeroTitle;

  /// Número do primeiro destaque
  ///
  /// In pt, this message translates to:
  /// **'01'**
  String get onboardingFeature1Num;

  /// Texto do primeiro destaque
  ///
  /// In pt, this message translates to:
  /// **'Lista de presença e times equilibrados em segundos'**
  String get onboardingFeature1Text;

  /// Número do segundo destaque
  ///
  /// In pt, this message translates to:
  /// **'02'**
  String get onboardingFeature2Num;

  /// Texto do segundo destaque
  ///
  /// In pt, this message translates to:
  /// **'Placar, fila e scout direto no celular'**
  String get onboardingFeature2Text;

  /// Número do terceiro destaque
  ///
  /// In pt, this message translates to:
  /// **'03'**
  String get onboardingFeature3Num;

  /// Texto do terceiro destaque
  ///
  /// In pt, this message translates to:
  /// **'Treinos com exercícios animados e regras na mão'**
  String get onboardingFeature3Text;

  /// Botão para começar o onboarding
  ///
  /// In pt, this message translates to:
  /// **'COMEÇAR'**
  String get onboardingBtnStart;

  /// Aviso de gratuidade e funcionamento offline
  ///
  /// In pt, this message translates to:
  /// **'Funciona sem internet. Sem anúncios, sem pagamentos.'**
  String get onboardingDisclaimer;

  /// Título da etapa de seleção de perfil de uso
  ///
  /// In pt, this message translates to:
  /// **'COMO VOCÊ VAI USAR?'**
  String get onboardingUseTitle;

  /// Subtítulo da etapa de seleção de perfil de uso
  ///
  /// In pt, this message translates to:
  /// **'Dá para mudar depois.'**
  String get onboardingUseSubtitle;

  /// Opção: criar turma
  ///
  /// In pt, this message translates to:
  /// **'Criar uma turma'**
  String get onboardingUseCreateTitle;

  /// Descrição da opção de criar turma
  ///
  /// In pt, this message translates to:
  /// **'Sou quem organiza a pelada ou o time'**
  String get onboardingUseCreateDesc;

  /// Opção: entrar com convite
  ///
  /// In pt, this message translates to:
  /// **'Entrar com convite'**
  String get onboardingUseJoinTitle;

  /// Descrição da opção de entrar com convite
  ///
  /// In pt, this message translates to:
  /// **'Recebi um link ou código da turma'**
  String get onboardingUseJoinDesc;

  /// Opção: uso individual para placar
  ///
  /// In pt, this message translates to:
  /// **'Só marcar placar'**
  String get onboardingUseSoloTitle;

  /// Descrição da opção de uso individual
  ///
  /// In pt, this message translates to:
  /// **'Sem turma: placar, scout e regras'**
  String get onboardingUseSoloDesc;

  /// Rótulo do campo de convite
  ///
  /// In pt, this message translates to:
  /// **'CÓDIGO OU LINK DO CONVITE'**
  String get onboardingInviteCodeLabel;

  /// Placeholder do campo de convite
  ///
  /// In pt, this message translates to:
  /// **'Ex.: VQ-7K2P'**
  String get onboardingInviteCodePlaceholder;

  /// Botão de continuar para a próxima etapa
  ///
  /// In pt, this message translates to:
  /// **'CONTINUAR'**
  String get onboardingBtnContinue;

  /// Título da etapa de permissões
  ///
  /// In pt, this message translates to:
  /// **'DUAS PERMISSÕES'**
  String get onboardingPermsTitle;

  /// Subtítulo explicativo sobre permissões
  ///
  /// In pt, this message translates to:
  /// **'Pedimos só o necessário, e cada uma explica para quê.'**
  String get onboardingPermsSubtitle;

  /// Título da permissão de notificações
  ///
  /// In pt, this message translates to:
  /// **'Notificações'**
  String get onboardingPermNotifTitle;

  /// Motivo do pedido de notificações
  ///
  /// In pt, this message translates to:
  /// **'Avisar quando a lista abrir, quando você sair da espera e lembrar do jogo.'**
  String get onboardingPermNotifWhy;

  /// Título da permissão de microfone
  ///
  /// In pt, this message translates to:
  /// **'Microfone'**
  String get onboardingPermMicTitle;

  /// Motivo do pedido de microfone
  ///
  /// In pt, this message translates to:
  /// **'Só para mandar feedback em áudio. Nunca grava sem você tocar.'**
  String get onboardingPermMicWhy;

  /// Botão para permitir uma permissão
  ///
  /// In pt, this message translates to:
  /// **'Permitir'**
  String get onboardingBtnAllow;

  /// Estado concedido de permissão
  ///
  /// In pt, this message translates to:
  /// **'Permitido ✓'**
  String get onboardingBtnAllowed;

  /// Botão para adiar concessão de permissão
  ///
  /// In pt, this message translates to:
  /// **'Agora não'**
  String get onboardingBtnLater;

  /// Botão de conclusão do onboarding
  ///
  /// In pt, this message translates to:
  /// **'TUDO PRONTO'**
  String get onboardingBtnDone;

  /// Nome padrão da turma de vôlei
  ///
  /// In pt, this message translates to:
  /// **'Vôlei de Quinta'**
  String get turmaName;

  /// Subtítulo do cabeçalho da turma
  ///
  /// In pt, this message translates to:
  /// **'{totalMembers} membros · {fixosCount} fixos · você é admin'**
  String turmaHeaderSubtitle(int totalMembers, int fixosCount);

  /// Rótulo acessível do botão de configurações da turma
  ///
  /// In pt, this message translates to:
  /// **'Configurações da turma'**
  String get turmaSettingsAria;

  /// Rótulo da informação Quando
  ///
  /// In pt, this message translates to:
  /// **'QUANDO'**
  String get turmaInfoQuandoLabel;

  /// Valor da informação Quando
  ///
  /// In pt, this message translates to:
  /// **'Toda {weekday} · {startTime}–{endTime}'**
  String turmaInfoQuandoVal(String weekday, String startTime, String endTime);

  /// Rótulo da informação Onde
  ///
  /// In pt, this message translates to:
  /// **'ONDE'**
  String get turmaInfoOndeLabel;

  /// Valor da informação Onde
  ///
  /// In pt, this message translates to:
  /// **'Ginásio [LOCAL]'**
  String get turmaInfoOndeVal;

  /// Rótulo da informação Lista Abre
  ///
  /// In pt, this message translates to:
  /// **'LISTA ABRE'**
  String get turmaInfoListaAbreLabel;

  /// Valor da informação Lista Abre
  ///
  /// In pt, this message translates to:
  /// **'{hours} h antes ({detail})'**
  String turmaInfoListaAbreVal(int hours, String detail);

  /// Rótulo da informação Vagas
  ///
  /// In pt, this message translates to:
  /// **'VAGAS'**
  String get turmaInfoVagasLabel;

  /// Valor da informação Vagas
  ///
  /// In pt, this message translates to:
  /// **'{capacity} + espera automática'**
  String turmaInfoVagasVal(int capacity);

  /// Nota explicativa sobre prioridade de membros fixos
  ///
  /// In pt, this message translates to:
  /// **'Membros fixos têm vaga garantida até {hours} h antes; depois disso a vaga vai para a espera.'**
  String turmaInfoFixedPriorityNote(int hours);

  /// Status da lista de presença quando aberta
  ///
  /// In pt, this message translates to:
  /// **'LISTA ABERTA'**
  String get turmaStatusOpen;

  /// Ação de montar os times da pelada
  ///
  /// In pt, this message translates to:
  /// **'Montar times'**
  String get turmaBtnBuildTeams;

  /// Estado e ação de presença confirmada
  ///
  /// In pt, this message translates to:
  /// **'Vou ✓ (toque p/ sair)'**
  String get turmaBtnVou;

  /// Estado do usuário na fila de espera
  ///
  /// In pt, this message translates to:
  /// **'Na espera'**
  String get turmaBtnInWait;

  /// Ação para entrar na lista de espera
  ///
  /// In pt, this message translates to:
  /// **'Entrar na espera'**
  String get turmaBtnJoinWait;

  /// Ação para confirmar presença na lista
  ///
  /// In pt, this message translates to:
  /// **'Confirmar presença'**
  String get turmaBtnConfirmPresence;

  /// Contador de jogadores na lista de espera
  ///
  /// In pt, this message translates to:
  /// **'{count} na espera'**
  String turmaWaitingCountText(int count);

  /// Capacidade máxima da turma
  ///
  /// In pt, this message translates to:
  /// **'/{capacity}'**
  String turmaCapacityText(int capacity);

  /// Título da seção de confirmados
  ///
  /// In pt, this message translates to:
  /// **'CONFIRMADOS'**
  String get turmaSectionConfirmed;

  /// Botão para adicionar convidado à lista
  ///
  /// In pt, this message translates to:
  /// **'+ convidado'**
  String get turmaBtnAddGuest;

  /// Badge identificador de membro fixo
  ///
  /// In pt, this message translates to:
  /// **'F'**
  String get turmaFixedBadge;

  /// Acessibilidade para o chip do usuário logado
  ///
  /// In pt, this message translates to:
  /// **'Você'**
  String get turmaAriaYou;

  /// Acessibilidade para simular desistência de um jogador
  ///
  /// In pt, this message translates to:
  /// **'Simular desistência de {name}'**
  String turmaAriaDrop(String name);

  /// Título da seção de espera
  ///
  /// In pt, this message translates to:
  /// **'LISTA DE ESPERA · SOBE SOZINHA QUANDO ABRE VAGA'**
  String get turmaSectionWaiting;

  /// Texto quando não há ninguém na espera
  ///
  /// In pt, this message translates to:
  /// **'Ninguém na espera'**
  String get turmaEmptyWaiting;

  /// Aviso quando o usuário entra na espera
  ///
  /// In pt, this message translates to:
  /// **'Lista cheia: você entrou na espera'**
  String get turmaNoteYouJoinedWaiting;

  /// Aviso quando o usuário sai da espera
  ///
  /// In pt, this message translates to:
  /// **'Você saiu da espera'**
  String get turmaNoteYouLeftWaiting;

  /// Aviso quando o usuário sai da lista com ou sem promoção
  ///
  /// In pt, this message translates to:
  /// **'{promoted, select, none{Você saiu da lista} other{Você saiu da lista → {promoted} subiu da espera}}'**
  String turmaNoteYouLeft(String promoted);

  /// Aviso quando um jogador desiste com ou sem promoção
  ///
  /// In pt, this message translates to:
  /// **'{promoted, select, none{{name} desistiu} other{{name} desistiu → {promoted} saiu da espera e foi avisado}}'**
  String turmaNotePlayerDropped(String name, String promoted);

  /// Título da seção de próximas datas
  ///
  /// In pt, this message translates to:
  /// **'PRÓXIMAS DATAS'**
  String get turmaSectionNextDates;

  /// Status de data cancelada
  ///
  /// In pt, this message translates to:
  /// **'cancelada'**
  String get turmaStatusCancelled;

  /// Status de data normalmente agendada
  ///
  /// In pt, this message translates to:
  /// **'agendada'**
  String get turmaStatusScheduled;

  /// Kicker da tela de confrontos
  ///
  /// In pt, this message translates to:
  /// **'VÔLEI DE QUINTA · TEMPORADA 2026'**
  String get confrontosKicker;

  /// Título da tela de confrontos
  ///
  /// In pt, this message translates to:
  /// **'CONFRONTOS'**
  String get confrontosTitle;

  /// Ação de voltar na tela de confrontos
  ///
  /// In pt, this message translates to:
  /// **'Voltar'**
  String get confrontosBack;

  /// Rótulo acessível das abas de confrontos
  ///
  /// In pt, this message translates to:
  /// **'Ver'**
  String get confrontosTabGroupLabel;

  /// Aba de confrontos entre times
  ///
  /// In pt, this message translates to:
  /// **'Times'**
  String get confrontosTabTeams;

  /// Aba de química entre jogadores
  ///
  /// In pt, this message translates to:
  /// **'Com e contra'**
  String get confrontosTabPlayers;

  /// Placar de vitórias no total de jogos
  ///
  /// In pt, this message translates to:
  /// **'VITÓRIAS\nEM {games} JOGOS'**
  String confrontosVictoriesInGames(int games);

  /// Rótulo da estatística de sets
  ///
  /// In pt, this message translates to:
  /// **'SETS'**
  String get confrontosStatSets;

  /// Rótulo da estatística de pontos por set
  ///
  /// In pt, this message translates to:
  /// **'PONTOS/SET'**
  String get confrontosStatPointsPerSet;

  /// Rótulo da maior sequência de vitórias
  ///
  /// In pt, this message translates to:
  /// **'MAIOR SEQUÊNCIA'**
  String get confrontosStatLongestStreak;

  /// Rótulo dos últimos confrontos
  ///
  /// In pt, this message translates to:
  /// **'ÚLTIMOS'**
  String get confrontosLabelRecent;

  /// Título da seção com todos os confrontos
  ///
  /// In pt, this message translates to:
  /// **'TODOS OS CONFRONTOS'**
  String get confrontosAllMatchupsHeader;

  /// Rótulo acessível do seletor de jogadores
  ///
  /// In pt, this message translates to:
  /// **'Jogador'**
  String get confrontosPlayerGroupLabel;

  /// Título do card de curiosidade
  ///
  /// In pt, this message translates to:
  /// **'CURIOSIDADE'**
  String get confrontosCuriosity;

  /// Título da seção de melhores parceiros
  ///
  /// In pt, this message translates to:
  /// **'MELHORES PARCEIROS · VITÓRIAS JUNTOS'**
  String get confrontosBestPartnersHeader;

  /// Título da seção de rivais mais duros
  ///
  /// In pt, this message translates to:
  /// **'RIVAIS MAIS DUROS · SUAS VITÓRIAS CONTRA'**
  String get confrontosToughestRivalsHeader;

  /// Nota explicativa sobre o cálculo de química
  ///
  /// In pt, this message translates to:
  /// **'Só aparecem duplas com 5+ jogos juntos ou contra. A química também pode ser usada no sorteio para separar “panelinhas”.'**
  String get confrontosChemistryFootnote;

  /// Quantidade de jogos de uma dupla
  ///
  /// In pt, this message translates to:
  /// **'{count} j'**
  String confrontosGamesCount(int count);

  /// Percentual de vitórias de uma dupla
  ///
  /// In pt, this message translates to:
  /// **'{pct}%'**
  String confrontosPercentage(int pct);

  /// Kicker da tela de treinos
  ///
  /// In pt, this message translates to:
  /// **'TIME LARANJA'**
  String get trainingKicker;

  /// Título da tela de treinos
  ///
  /// In pt, this message translates to:
  /// **'TREINOS'**
  String get trainingTitle;

  /// Ação de adicionar novo exercício
  ///
  /// In pt, this message translates to:
  /// **'Exercício'**
  String get trainingNewDrill;

  /// Título do card de treino solo
  ///
  /// In pt, this message translates to:
  /// **'Treino sozinho'**
  String get trainingSoloTitle;

  /// Subtítulo do card de treino solo
  ///
  /// In pt, this message translates to:
  /// **'Em casa ou na parede, com ou sem bola'**
  String get trainingSoloSubtitle;

  /// Aba de sessões de treino
  ///
  /// In pt, this message translates to:
  /// **'Sessões'**
  String get trainingTabSessions;

  /// Aba de biblioteca de treinos
  ///
  /// In pt, this message translates to:
  /// **'Biblioteca'**
  String get trainingTabLibrary;

  /// Aba de presença nos treinos
  ///
  /// In pt, this message translates to:
  /// **'Presença'**
  String get trainingTabAttendance;

  /// Kicker da próxima sessão de treino
  ///
  /// In pt, this message translates to:
  /// **'PRÓXIMA SESSÃO'**
  String get trainingNextSessionKicker;

  /// Título e horário da próxima sessão
  ///
  /// In pt, this message translates to:
  /// **'TER 17 · 19:00'**
  String get trainingNextSessionTitle;

  /// Duração e foco da próxima sessão
  ///
  /// In pt, this message translates to:
  /// **'90 min · foco: recepção e transição'**
  String get trainingNextSessionSubtitle;

  /// Badge com contagem de confirmados no treino
  ///
  /// In pt, this message translates to:
  /// **'12/14 confirmados'**
  String get trainingConfirmedBadge;

  /// Botão para iniciar a sessão de treino
  ///
  /// In pt, this message translates to:
  /// **'INICIAR TREINO'**
  String get trainingStartTraining;

  /// Kicker do card de sugestão do scout
  ///
  /// In pt, this message translates to:
  /// **'SUGESTÃO DO SCOUT'**
  String get trainingScoutKicker;

  /// Texto da sugestão do scout para a sessão de treino
  ///
  /// In pt, this message translates to:
  /// **'Recepção do time caiu 3 pts e R4 tem 41% de side-out. Adicionar “Recepção em 3 na R4”?'**
  String get trainingScoutSuggestion;

  /// Ação para adicionar exercício sugerido
  ///
  /// In pt, this message translates to:
  /// **'Adicionar'**
  String get trainingAdd;

  /// Estado indicando que o exercício foi adicionado
  ///
  /// In pt, this message translates to:
  /// **'Adicionado'**
  String get trainingAdded;

  /// Instrução para a lista de presença da sessão de treino
  ///
  /// In pt, this message translates to:
  /// **'Chamada · {date} · toque para marcar'**
  String trainingAttendanceKicker(String date);

  /// Kicker para jogador convidado
  ///
  /// In pt, this message translates to:
  /// **'CONVIDADO · VÔLEI DE QUINTA'**
  String get playerKickerGuest;

  /// Kicker para jogador membro
  ///
  /// In pt, this message translates to:
  /// **'MEMBRO · VÔLEI DE QUINTA'**
  String get playerKickerMember;

  /// Ação de voltar no perfil do jogador
  ///
  /// In pt, this message translates to:
  /// **'Voltar'**
  String get playerBack;

  /// Ação de trocar foto do jogador
  ///
  /// In pt, this message translates to:
  /// **'Trocar foto'**
  String get playerChangePhoto;

  /// Rótulo do campo de nome
  ///
  /// In pt, this message translates to:
  /// **'NOME'**
  String get playerNameLabel;

  /// Rótulo do campo de apelido no placar
  ///
  /// In pt, this message translates to:
  /// **'APELIDO NO PLACAR'**
  String get playerNicknameLabel;

  /// Título da seção de tipo de jogador
  ///
  /// In pt, this message translates to:
  /// **'TIPO'**
  String get playerTypeSection;

  /// Opção de tipo de jogador com app instalado
  ///
  /// In pt, this message translates to:
  /// **'Tem o app'**
  String get playerTypeApp;

  /// Opção de jogador convidado sem app
  ///
  /// In pt, this message translates to:
  /// **'Convidado (sem app)'**
  String get playerTypeGuest;

  /// Aviso informativo sobre jogador convidado
  ///
  /// In pt, this message translates to:
  /// **'Convidado não precisa instalar nada: o admin confirma a presença por ele e ele entra no sorteio, na fila e no scout normalmente.'**
  String get playerGuestNotice;

  /// Ação de convidar jogador para o app
  ///
  /// In pt, this message translates to:
  /// **'Convidar para o app (leva o histórico junto)'**
  String get playerInviteToApp;

  /// Título da seção de posição preferida
  ///
  /// In pt, this message translates to:
  /// **'POSIÇÃO PREFERIDA'**
  String get playerPreferredPositionSection;

  /// Posição levantador
  ///
  /// In pt, this message translates to:
  /// **'Levantador'**
  String get playerPositionSetter;

  /// Posição oposto
  ///
  /// In pt, this message translates to:
  /// **'Oposto'**
  String get playerPositionOpposite;

  /// Posição central
  ///
  /// In pt, this message translates to:
  /// **'Central'**
  String get playerPositionMiddle;

  /// Posição ponteiro
  ///
  /// In pt, this message translates to:
  /// **'Ponteiro'**
  String get playerPositionOutside;

  /// Posição líbero
  ///
  /// In pt, this message translates to:
  /// **'Líbero'**
  String get playerPositionLibero;

  /// Posição qualquer
  ///
  /// In pt, this message translates to:
  /// **'Qualquer'**
  String get playerPositionAny;

  /// Mão dominante destra
  ///
  /// In pt, this message translates to:
  /// **'Destro'**
  String get playerHandRight;

  /// Mão dominante canhota
  ///
  /// In pt, this message translates to:
  /// **'Canhoto'**
  String get playerHandLeft;

  /// Título da seção de notas por fundamento
  ///
  /// In pt, this message translates to:
  /// **'NOTAS POR FUNDAMENTO'**
  String get playerSkillsSection;

  /// Dica explicativa do scout entre parênteses
  ///
  /// In pt, this message translates to:
  /// **'scout entre parênteses'**
  String get playerScoutHint;

  /// Fundamento saque
  ///
  /// In pt, this message translates to:
  /// **'Saque'**
  String get playerSkillServe;

  /// Fundamento recepção
  ///
  /// In pt, this message translates to:
  /// **'Recepção'**
  String get playerSkillReception;

  /// Fundamento levantamento
  ///
  /// In pt, this message translates to:
  /// **'Levant.'**
  String get playerSkillSet;

  /// Fundamento ataque
  ///
  /// In pt, this message translates to:
  /// **'Ataque'**
  String get playerSkillAttack;

  /// Fundamento bloqueio
  ///
  /// In pt, this message translates to:
  /// **'Bloqueio'**
  String get playerSkillBlock;

  /// Fundamento defesa
  ///
  /// In pt, this message translates to:
  /// **'Defesa'**
  String get playerSkillDig;

  /// Nota de rodapé sobre o cálculo da nota final
  ///
  /// In pt, this message translates to:
  /// **'A nota final mistura a sua com o scout: quanto mais jogos com scout, mais peso para os números.'**
  String get playerSkillsFootnote;

  /// Título do aviso de privacidade de notas
  ///
  /// In pt, this message translates to:
  /// **'Notas: admins e o próprio jogador'**
  String get playerPrivacyTitle;

  /// Subtítulo do aviso de privacidade de notas
  ///
  /// In pt, this message translates to:
  /// **'O jogador vê as próprias; ninguém vê a nota dos outros'**
  String get playerPrivacySubtitle;

  /// Ação de alterar privacidade de notas
  ///
  /// In pt, this message translates to:
  /// **'Alterar'**
  String get playerPrivacyAction;

  /// Botão salvar perfil do jogador
  ///
  /// In pt, this message translates to:
  /// **'SALVAR'**
  String get playerSave;

  /// Texto indicando perfil salvo com sucesso
  ///
  /// In pt, this message translates to:
  /// **'Salvo ✓'**
  String get playerSaved;

  /// Acessibilidade: nota específica do fundamento
  ///
  /// In pt, this message translates to:
  /// **'{skillName} {rating}'**
  String playerSkillDotAria(String skillName, int rating);

  /// Kicker da tela de treino sozinho
  ///
  /// In pt, this message translates to:
  /// **'EM CASA, NA PRAÇA OU NA PAREDE'**
  String get soloKicker;

  /// Título da tela de treino sozinho
  ///
  /// In pt, this message translates to:
  /// **'TREINO SOZINHO'**
  String get soloTitle;

  /// Ação de voltar no treino sozinho
  ///
  /// In pt, this message translates to:
  /// **'Voltar'**
  String get soloBack;

  /// Título da seção de local de treino
  ///
  /// In pt, this message translates to:
  /// **'ONDE'**
  String get soloSectionWhere;

  /// Local casa
  ///
  /// In pt, this message translates to:
  /// **'Casa'**
  String get soloPlaceHome;

  /// Local muro ou parede
  ///
  /// In pt, this message translates to:
  /// **'Muro / parede'**
  String get soloPlaceWall;

  /// Local praça ou rua
  ///
  /// In pt, this message translates to:
  /// **'Praça / rua'**
  String get soloPlaceSquare;

  /// Local quadra vazia
  ///
  /// In pt, this message translates to:
  /// **'Quadra vazia'**
  String get soloPlaceCourt;

  /// Título da seção de equipamentos
  ///
  /// In pt, this message translates to:
  /// **'O QUE VOCÊ TEM · TOQUE PARA MARCAR'**
  String get soloSectionGear;

  /// Equipamento bola
  ///
  /// In pt, this message translates to:
  /// **'Bola'**
  String get soloGearBall;

  /// Equipamento parede
  ///
  /// In pt, this message translates to:
  /// **'Parede'**
  String get soloGearWall;

  /// Equipamento elástico
  ///
  /// In pt, this message translates to:
  /// **'Elástico'**
  String get soloGearElastic;

  /// Equipamento corda
  ///
  /// In pt, this message translates to:
  /// **'Corda'**
  String get soloGearRope;

  /// Equipamento cadeira
  ///
  /// In pt, this message translates to:
  /// **'Cadeira'**
  String get soloGearChair;

  /// Equipamento nenhum
  ///
  /// In pt, this message translates to:
  /// **'Nada'**
  String get soloGearNone;

  /// Título da seção de objetivo do treino
  ///
  /// In pt, this message translates to:
  /// **'OBJETIVO'**
  String get soloSectionGoal;

  /// Objetivo fundamentos com bola
  ///
  /// In pt, this message translates to:
  /// **'Fundamentos com bola'**
  String get soloGoalFundamentals;

  /// Objetivo salto e explosão
  ///
  /// In pt, this message translates to:
  /// **'Salto e explosão'**
  String get soloGoalJump;

  /// Objetivo físico e agilidade
  ///
  /// In pt, this message translates to:
  /// **'Físico e agilidade'**
  String get soloGoalPhysical;

  /// Objetivo prevenção de lesão
  ///
  /// In pt, this message translates to:
  /// **'Prevenção de lesão'**
  String get soloGoalPrevention;

  /// Unidade de tempo em minutos
  ///
  /// In pt, this message translates to:
  /// **'min'**
  String get soloTimeUnit;

  /// Botão modo apartamento com quebra de linha
  ///
  /// In pt, this message translates to:
  /// **'Modo\napartamento'**
  String get soloApartmentMode;

  /// Descrição do modo apartamento
  ///
  /// In pt, this message translates to:
  /// **'Sem saltos, sem bola batendo no chão e sem impacto: só controle, força e mobilidade.'**
  String get soloApartmentModeDesc;

  /// Título da seção da sessão de treino
  ///
  /// In pt, this message translates to:
  /// **'SUA SESSÃO'**
  String get soloSectionSession;

  /// Título de sessão para fundamentos
  ///
  /// In pt, this message translates to:
  /// **'Bola na mão'**
  String get soloSessionTitleFundamentals;

  /// Título de sessão para salto
  ///
  /// In pt, this message translates to:
  /// **'Explosão'**
  String get soloSessionTitleJump;

  /// Título de sessão para físico
  ///
  /// In pt, this message translates to:
  /// **'Motor ligado'**
  String get soloSessionTitlePhysical;

  /// Título de sessão para prevenção
  ///
  /// In pt, this message translates to:
  /// **'Ombro e joelho em dia'**
  String get soloSessionTitlePrevention;

  /// Botão iniciar sessão de treino
  ///
  /// In pt, this message translates to:
  /// **'COMEÇAR · COM TIMER E VOZ'**
  String get soloStartSession;

  /// Recorde de repetições na parede
  ///
  /// In pt, this message translates to:
  /// **'47'**
  String get soloRecordReps;

  /// Descrição do recorde na parede
  ///
  /// In pt, this message translates to:
  /// **'toques seguidos na parede: seu recorde. O app conta pelo microfone (som da bola) ou você marca no fim.'**
  String get soloRecordDesc;

  /// Requisito nenhum equipamento
  ///
  /// In pt, this message translates to:
  /// **'nada'**
  String get soloNeedsNone;

  /// Requisito bola
  ///
  /// In pt, this message translates to:
  /// **'bola'**
  String get soloNeedsBall;

  /// Requisito bola e parede
  ///
  /// In pt, this message translates to:
  /// **'bola + parede'**
  String get soloNeedsBallWall;

  /// Requisito corda
  ///
  /// In pt, this message translates to:
  /// **'corda'**
  String get soloNeedsRope;

  /// Requisito elástico
  ///
  /// In pt, this message translates to:
  /// **'elástico'**
  String get soloNeedsElastic;

  /// Requisito cadeira
  ///
  /// In pt, this message translates to:
  /// **'cadeira'**
  String get soloNeedsChair;

  /// Kicker da tela de editor de exercício
  ///
  /// In pt, this message translates to:
  /// **'EDITOR DE EXERCÍCIO'**
  String get drillEditorScreenKicker;

  /// Ação de voltar no editor de exercício
  ///
  /// In pt, this message translates to:
  /// **'Voltar'**
  String get drillEditorBack;

  /// Ação de salvar no editor de exercício
  ///
  /// In pt, this message translates to:
  /// **'Salvar'**
  String get drillEditorSave;

  /// Rótulo do lado adversário na quadra
  ///
  /// In pt, this message translates to:
  /// **'LADO ADVERSÁRIO'**
  String get drillEditorOpponentSide;

  /// Rótulo da zona livre na quadra
  ///
  /// In pt, this message translates to:
  /// **'ZONA LIVRE · ESTAÇÕES'**
  String get drillEditorFreeZoneStations;

  /// Semântica de acessibilidade da quadra
  ///
  /// In pt, this message translates to:
  /// **'Quadra: toque para posicionar itens e definir movimentos'**
  String get drillEditorCourtSemantics;

  /// Ferramenta item
  ///
  /// In pt, this message translates to:
  /// **'Item'**
  String get drillEditorToolItem;

  /// Ferramenta mover
  ///
  /// In pt, this message translates to:
  /// **'Mover'**
  String get drillEditorToolMove;

  /// Ferramenta corrida
  ///
  /// In pt, this message translates to:
  /// **'Corrida'**
  String get drillEditorToolRun;

  /// Ferramenta bola
  ///
  /// In pt, this message translates to:
  /// **'Bola'**
  String get drillEditorToolBall;

  /// Ferramenta apagar
  ///
  /// In pt, this message translates to:
  /// **'Apagar'**
  String get drillEditorToolErase;

  /// Controle de alinhamento ímã
  ///
  /// In pt, this message translates to:
  /// **'Ímã'**
  String get drillEditorSnap;

  /// Ação de reproduzir animação
  ///
  /// In pt, this message translates to:
  /// **'Reproduzir animação'**
  String get drillEditorPlay;

  /// Ação de pausar animação
  ///
  /// In pt, this message translates to:
  /// **'Pausar animação'**
  String get drillEditorPause;

  /// Ação de adicionar passo
  ///
  /// In pt, this message translates to:
  /// **'Adicionar passo'**
  String get drillEditorAddStep;

  /// Nível padrão do exercício
  ///
  /// In pt, this message translates to:
  /// **'Intermediário'**
  String get drillEditorLevel;

  /// Foco padrão do exercício
  ///
  /// In pt, this message translates to:
  /// **'Recepção · Ataque'**
  String get drillEditorFocus;

  /// Dica para posicionar item
  ///
  /// In pt, this message translates to:
  /// **'Toque na quadra para colocar: {label}'**
  String drillEditorHintAdd(String label);

  /// Dica para mover item selecionado
  ///
  /// In pt, this message translates to:
  /// **'Toque na quadra para mover {name} (posição inicial)'**
  String drillEditorHintMoveSelected(String name);

  /// Dica de mover sem item selecionado
  ///
  /// In pt, this message translates to:
  /// **'Toque num item para selecionar'**
  String get drillEditorHintMoveNone;

  /// Dica para definir corrida de atleta
  ///
  /// In pt, this message translates to:
  /// **'Passo {step}: toque no destino da corrida de {name}'**
  String drillEditorHintRunSelected(int step, String name);

  /// Dica de corrida sem atleta selecionado
  ///
  /// In pt, this message translates to:
  /// **'Toque num atleta para definir a corrida'**
  String get drillEditorHintRunNone;

  /// Dica para trajetória da bola
  ///
  /// In pt, this message translates to:
  /// **'Passo {step}: toque onde a bola deve chegar'**
  String drillEditorHintBall(int step);

  /// Dica para apagar item
  ///
  /// In pt, this message translates to:
  /// **'Toque num item para apagar (e seus movimentos)'**
  String get drillEditorHintErase;

  /// Nota padrão do passo do exercício
  ///
  /// In pt, this message translates to:
  /// **'Toque na quadra para definir movimentos deste passo.'**
  String get drillEditorDefaultStepNote;

  /// Kicker da tela de regras
  ///
  /// In pt, this message translates to:
  /// **'BASEADO NAS REGRAS OFICIAIS FIVB'**
  String get rulesKicker;

  /// Título da tela de regras
  ///
  /// In pt, this message translates to:
  /// **'REGRAS'**
  String get rulesTitle;

  /// Ação de voltar na tela de regras
  ///
  /// In pt, this message translates to:
  /// **'Voltar'**
  String get rulesBack;

  /// Modalidade quadra
  ///
  /// In pt, this message translates to:
  /// **'Quadra'**
  String get rulesCourtKind;

  /// Modalidade praia
  ///
  /// In pt, this message translates to:
  /// **'Praia'**
  String get rulesBeachKind;

  /// Placeholder do campo de busca de regras
  ///
  /// In pt, this message translates to:
  /// **'Ex.: líbero pode sacar? bola na linha?'**
  String get rulesSearchPlaceholder;

  /// Acessibilidade do campo de busca de regras
  ///
  /// In pt, this message translates to:
  /// **'Buscar regra'**
  String get rulesSearchAriaLabel;

  /// Ação de limpar busca de regras
  ///
  /// In pt, this message translates to:
  /// **'Limpar busca'**
  String get rulesClearSearch;

  /// Mensagem de busca sem resultados
  ///
  /// In pt, this message translates to:
  /// **'Nada encontrado. Tente “saque”, “rede”, “líbero”…'**
  String get rulesEmptySearch;

  /// Kicker do quiz do dia
  ///
  /// In pt, this message translates to:
  /// **'QUIZ DO DIA · {current}/{total}'**
  String rulesQuizKicker(int current, int total);

  /// Placar de acertos do quiz
  ///
  /// In pt, this message translates to:
  /// **'{score, plural, =0{{score} acertos} =1{{score} acerto} other{{score} acertos}}'**
  String rulesQuizScore(int score);

  /// Feedback de resposta correta no quiz
  ///
  /// In pt, this message translates to:
  /// **'✓ certo'**
  String get rulesQuizCorrect;

  /// Feedback de resposta errada no quiz
  ///
  /// In pt, this message translates to:
  /// **'✗'**
  String get rulesQuizWrong;

  /// Botão para avançar pergunta no quiz
  ///
  /// In pt, this message translates to:
  /// **'Próxima →'**
  String get rulesQuizNext;

  /// Título da seção de capítulos de quadra
  ///
  /// In pt, this message translates to:
  /// **'CAPÍTULOS · QUADRA 6x6'**
  String get rulesCourtSectionTitle;

  /// Título da seção de capítulos de praia
  ///
  /// In pt, this message translates to:
  /// **'CAPÍTULOS · PRAIA 2x2'**
  String get rulesBeachSectionTitle;

  /// Título da seção de resultados de busca
  ///
  /// In pt, this message translates to:
  /// **'RESULTADOS'**
  String get rulesSearchResultsTitle;

  /// Contador de regras lidas
  ///
  /// In pt, this message translates to:
  /// **'{read}/{total} lidas'**
  String rulesReadCount(int read, int total);

  /// Semântica de regra lida
  ///
  /// In pt, this message translates to:
  /// **'lida'**
  String get rulesReadSemanticsLabel;

  /// Rótulo da seção na prática da regra
  ///
  /// In pt, this message translates to:
  /// **'NA PRÁTICA'**
  String get rulesInPractice;

  /// Aviso legal sobre as regras oficiais
  ///
  /// In pt, this message translates to:
  /// **'Resumos em linguagem simples, escritos pelo app. Em caso de dúvida vale o texto oficial da FIVB (e da CBV no Brasil); o app abre o documento oficial atualizado.'**
  String get rulesDisclaimer;

  /// Badge de capítulo de quadra
  ///
  /// In pt, this message translates to:
  /// **'REGRA'**
  String get rulesCourtBadge;

  /// Badge de capítulo de praia
  ///
  /// In pt, this message translates to:
  /// **'PRAIA'**
  String get rulesBeachBadge;

  /// Subtítulo da tela de sorteio de times (a data da ocorrência é prefixada no código)
  ///
  /// In pt, this message translates to:
  /// **'{count} PRESENTES · {perSide}x{perSide}'**
  String drawAppSubtitle(int count, int perSide);

  /// Título da tela de sorteio
  ///
  /// In pt, this message translates to:
  /// **'MONTAR TIMES'**
  String get drawTitle;

  /// Ação de recomeçar sorteio
  ///
  /// In pt, this message translates to:
  /// **'Recomeçar'**
  String get drawRestart;

  /// Ação de voltar no sorteio
  ///
  /// In pt, this message translates to:
  /// **'Voltar'**
  String get drawBack;

  /// Modo sorteio ao vivo
  ///
  /// In pt, this message translates to:
  /// **'Sorteio ao vivo'**
  String get drawModeLiveDraw;

  /// Modo capitães escolhem
  ///
  /// In pt, this message translates to:
  /// **'Capitães escolhem'**
  String get drawModeCaptains;

  /// Título do código do sorteio
  ///
  /// In pt, this message translates to:
  /// **'CÓDIGO DO SORTEIO'**
  String get drawCodeTitle;

  /// Ação de gerar novo código de sorteio
  ///
  /// In pt, this message translates to:
  /// **'Novo código'**
  String get drawNewCode;

  /// Explicação sobre a reprodutibilidade do sorteio
  ///
  /// In pt, this message translates to:
  /// **'Com o mesmo código e a mesma lista de presentes, qualquer pessoa refaz o sorteio e chega ao mesmo resultado. Ninguém “arma” os times.'**
  String get drawExplanation;

  /// Botão para iniciar sorteio ao vivo
  ///
  /// In pt, this message translates to:
  /// **'SORTEAR AO VIVO'**
  String get drawBtnDrawLive;

  /// Botão durante animação de sorteio
  ///
  /// In pt, this message translates to:
  /// **'SORTEANDO…'**
  String get drawBtnDrawing;

  /// Botão para sortear de novo com mesmo código
  ///
  /// In pt, this message translates to:
  /// **'SORTEAR DE NOVO (MESMO CÓDIGO)'**
  String get drawBtnDrawAgain;

  /// Modo capitães levantadores
  ///
  /// In pt, this message translates to:
  /// **'Capitães: levantadores (Bruno × Gui)'**
  String get drawCaptainsSetters;

  /// Modo capitães manuais
  ///
  /// In pt, this message translates to:
  /// **'Capitães: escolhidos à mão'**
  String get drawCaptainsManual;

  /// Badge indicando escolha em ordem de cobra
  ///
  /// In pt, this message translates to:
  /// **'Ordem em cobra · 20 s'**
  String get drawSnakeOrderBadge;

  /// Texto indicando times completos
  ///
  /// In pt, this message translates to:
  /// **'Times completos'**
  String get drawTeamsComplete;

  /// Instrução para conferir equilíbrio e confirmar times
  ///
  /// In pt, this message translates to:
  /// **'Confira o equilíbrio e confirme'**
  String get drawCheckBalanceAndConfirm;

  /// Indicação da vez de escolha do capitão
  ///
  /// In pt, this message translates to:
  /// **'Vez de {captain} ({team})'**
  String drawTurnOf(String captain, String team);

  /// Sequência das próximas escolhas
  ///
  /// In pt, this message translates to:
  /// **'Próximas: {sequence} · se o tempo acabar, o app escolhe a maior nota'**
  String drawNextOrder(String sequence);

  /// Nome do time A em caixa alta
  ///
  /// In pt, this message translates to:
  /// **'LARANJA'**
  String get drawTeamA;

  /// Nome do time B em caixa alta
  ///
  /// In pt, this message translates to:
  /// **'AZUL'**
  String get drawTeamB;

  /// Nome do time A
  ///
  /// In pt, this message translates to:
  /// **'Laranja'**
  String get drawTeamAName;

  /// Nome do time B
  ///
  /// In pt, this message translates to:
  /// **'Azul'**
  String get drawTeamBName;

  /// Rótulo de equilíbrio previsto entre os times
  ///
  /// In pt, this message translates to:
  /// **'equilíbrio previsto'**
  String get drawPredictedBalance;

  /// Título da seção de jogadores disponíveis
  ///
  /// In pt, this message translates to:
  /// **'DISPONÍVEIS · {count}'**
  String drawAvailableTitle(int count);

  /// Botão de confirmação de times
  ///
  /// In pt, this message translates to:
  /// **'CONFIRMAR TIMES'**
  String get drawConfirmTeams;

  /// Kicker da tela de fila
  ///
  /// In pt, this message translates to:
  /// **'PELADA DE QUINTA · 4 TIMES DE 6'**
  String get queueKicker;

  /// Título da tela de fila
  ///
  /// In pt, this message translates to:
  /// **'FILA'**
  String get queueTitle;

  /// Ação de voltar na fila
  ///
  /// In pt, this message translates to:
  /// **'Voltar'**
  String get queueBack;

  /// Regra quem ganha fica
  ///
  /// In pt, this message translates to:
  /// **'QUEM GANHA FICA'**
  String get queueRuleWinnerStays;

  /// Regra 2 vitórias seguidas descansa
  ///
  /// In pt, this message translates to:
  /// **'2 VITÓRIAS SEGUIDAS → DESCANSA'**
  String get queueRuleTwoWinsRest;

  /// Identificação do jogo atual em quadra
  ///
  /// In pt, this message translates to:
  /// **'EM QUADRA · JOGO {gameNo}'**
  String queueInCourtGame(int gameNo);

  /// Título da partida desafiante contra campeão
  ///
  /// In pt, this message translates to:
  /// **'VALE VAGA CONTRA O CAMPEÃO'**
  String get queueChallengerTitle;

  /// Separador de confronto entre times
  ///
  /// In pt, this message translates to:
  /// **'×'**
  String get queueVs;

  /// Indicador de nenhuma vitória seguida
  ///
  /// In pt, this message translates to:
  /// **'sem sequência'**
  String get queueNoStreak;

  /// Indicador de uma vitória seguida
  ///
  /// In pt, this message translates to:
  /// **'1 vitória seguida'**
  String get queueOneWinStreak;

  /// Indicador de n vitórias seguidas
  ///
  /// In pt, this message translates to:
  /// **'{n} seguidas'**
  String queueNWinsStreak(int n);

  /// Cabeçalho do time campeão descansando
  ///
  /// In pt, this message translates to:
  /// **'DESCANSANDO · CAMPEÃO'**
  String get queueRestingHeader;

  /// Descrição do time descansando
  ///
  /// In pt, this message translates to:
  /// **'{teamName} enfrenta o vencedor deste jogo. A sequência zera quando voltar.'**
  String queueRestingSubtitle(String teamName);

  /// Título da seção de fila de espera
  ///
  /// In pt, this message translates to:
  /// **'FILA'**
  String get queueSection;

  /// Indicador do próximo time na fila
  ///
  /// In pt, this message translates to:
  /// **'próximo'**
  String get queueNextInQueue;

  /// Título da seção de histórico de partidas
  ///
  /// In pt, this message translates to:
  /// **'HISTÓRICO'**
  String get queueHistorySection;

  /// Placeholder de histórico vazio
  ///
  /// In pt, this message translates to:
  /// **'—'**
  String get queueEmptyHistoryPlaceholder;

  /// Tag de descanso no histórico
  ///
  /// In pt, this message translates to:
  /// **'DESCANSA'**
  String get queueRestTag;

  /// Registro no histórico de vitória normal
  ///
  /// In pt, this message translates to:
  /// **'{winner} venceu {loser}'**
  String queueMatchLog(String winner, String loser);

  /// Registro no histórico de 2 vitórias consecutivas
  ///
  /// In pt, this message translates to:
  /// **'{winner} venceu {loser} (2ª seguida)'**
  String queueMatchLogConsecutive(String winner, String loser);

  /// Acessibilidade para sair do jogo
  ///
  /// In pt, this message translates to:
  /// **'Sair do jogo'**
  String get scoutExitGameAria;

  /// Botão gerenciar partida
  ///
  /// In pt, this message translates to:
  /// **'GERENCIAR'**
  String get scoutManageButton;

  /// Acessibilidade do botão gerenciar
  ///
  /// In pt, this message translates to:
  /// **'Gerenciar partida: corrigir, pausar, substituir, encerrar'**
  String get scoutManageAria;

  /// Botão modo sol
  ///
  /// In pt, this message translates to:
  /// **'SOL'**
  String get scoutSunButton;

  /// Acessibilidade do botão modo sol
  ///
  /// In pt, this message translates to:
  /// **'Modo Sol (alto contraste)'**
  String get scoutSunAria;

  /// Acessibilidade da rotação atual
  ///
  /// In pt, this message translates to:
  /// **'Ver rotação atual (R{rotation})'**
  String scoutRotationAria(int rotation);

  /// Nome em maiúsculas do time mandante
  ///
  /// In pt, this message translates to:
  /// **'LARANJA'**
  String get scoutTeamA;

  /// Nome em maiúsculas do time visitante
  ///
  /// In pt, this message translates to:
  /// **'AZUL'**
  String get scoutTeamB;

  /// Distintivo indicando saque
  ///
  /// In pt, this message translates to:
  /// **'SACA'**
  String get scoutServingBadge;

  /// Acessibilidade do histórico de momento
  ///
  /// In pt, this message translates to:
  /// **'Momento: últimos pontos'**
  String get scoutMomentumAria;

  /// Acessibilidade do grupo de modos de scout
  ///
  /// In pt, this message translates to:
  /// **'Modo de scout'**
  String get scoutModeGroupAria;

  /// Modo rápido de scout
  ///
  /// In pt, this message translates to:
  /// **'Rápido'**
  String get scoutModeQuick;

  /// Modo rali completo de scout
  ///
  /// In pt, this message translates to:
  /// **'Rali completo'**
  String get scoutModeFull;

  /// Acessibilidade da seção de rali atual
  ///
  /// In pt, this message translates to:
  /// **'Rali atual'**
  String get scoutRallySectionAria;

  /// Distintivo da seção de rali
  ///
  /// In pt, this message translates to:
  /// **'RALI'**
  String get scoutRallyBadge;

  /// Rótulo de saque do nosso time
  ///
  /// In pt, this message translates to:
  /// **'Saque Laranja'**
  String get scoutOurServe;

  /// Rótulo de saque do adversário
  ///
  /// In pt, this message translates to:
  /// **'Saque Azul'**
  String get scoutOppServe;

  /// Acessibilidade do grupo de fundamentos
  ///
  /// In pt, this message translates to:
  /// **'Fundamento (sugerido automaticamente)'**
  String get scoutFundsGroupAria;

  /// Acessibilidade do passo 1 jogador
  ///
  /// In pt, this message translates to:
  /// **'1. Jogador'**
  String get scoutPlayerGroupAria;

  /// Acessibilidade do grupo de jogador no modo rápido
  ///
  /// In pt, this message translates to:
  /// **'Jogador'**
  String get scoutPlayerGroupQuickAria;

  /// Acessibilidade do passo 2 qualidade
  ///
  /// In pt, this message translates to:
  /// **'2. Qualidade (registra o toque)'**
  String get scoutQualGroupAria;

  /// Nota explicativa do modo de rali completo
  ///
  /// In pt, this message translates to:
  /// **'2 toques por ação: jogador → qualidade. Ponto direto (#) e erro (=) encerram o rali sozinhos.'**
  String get scoutHelperNote;

  /// Botão ponto nosso
  ///
  /// In pt, this message translates to:
  /// **'PONTO\nNOSSO'**
  String get scoutOurPoint;

  /// Botão erro deles
  ///
  /// In pt, this message translates to:
  /// **'ERRO\nDELES'**
  String get scoutOppError;

  /// Botão erro nosso
  ///
  /// In pt, this message translates to:
  /// **'ERRO\nNOSSO'**
  String get scoutOurError;

  /// Botão ponto deles
  ///
  /// In pt, this message translates to:
  /// **'PONTO\nDELES'**
  String get scoutOppPoint;

  /// Acessibilidade do seletor de tipos de erro nosso
  ///
  /// In pt, this message translates to:
  /// **'Tipo de erro nosso'**
  String get scoutErrorTypesGroupAria;

  /// Tipo de erro rede
  ///
  /// In pt, this message translates to:
  /// **'Rede'**
  String get scoutErrorNet;

  /// Tipo de erro invasão
  ///
  /// In pt, this message translates to:
  /// **'Invasão'**
  String get scoutErrorInvasion;

  /// Tipo de erro saque fora
  ///
  /// In pt, this message translates to:
  /// **'Saque fora'**
  String get scoutErrorServeOut;

  /// Tipo de erro ataque fora
  ///
  /// In pt, this message translates to:
  /// **'Ataque fora'**
  String get scoutErrorAttackOut;

  /// Tipo de erro dois toques
  ///
  /// In pt, this message translates to:
  /// **'Dois toques'**
  String get scoutErrorDoubleTouch;

  /// Tipo de erro condução
  ///
  /// In pt, this message translates to:
  /// **'Condução'**
  String get scoutErrorLift;

  /// Tipo de erro rotação
  ///
  /// In pt, this message translates to:
  /// **'Rotação'**
  String get scoutErrorRotation;

  /// Título da lista de últimos ralis
  ///
  /// In pt, this message translates to:
  /// **'ÚLTIMOS RALIS'**
  String get scoutRecentRalliesTitle;

  /// Acessibilidade da lista de últimos ralis
  ///
  /// In pt, this message translates to:
  /// **'Últimos ralis'**
  String get scoutRecentRalliesAria;

  /// Botão desfazer scout
  ///
  /// In pt, this message translates to:
  /// **'DESFAZER'**
  String get scoutUndo;

  /// Texto de log ponto do nosso time
  ///
  /// In pt, this message translates to:
  /// **'Ponto Laranja'**
  String get scoutPointOurTeam;

  /// Texto de log ponto do adversário
  ///
  /// In pt, this message translates to:
  /// **'Ponto Azul'**
  String get scoutPointOpponent;

  /// Texto de log erro do adversário
  ///
  /// In pt, this message translates to:
  /// **'erro do Azul'**
  String get scoutOppErrorGeneral;

  /// Texto padrão de ponto
  ///
  /// In pt, this message translates to:
  /// **'ponto'**
  String get scoutPointDefault;

  /// Texto padrão de erro
  ///
  /// In pt, this message translates to:
  /// **'erro'**
  String get scoutErrorDefault;

  /// Texto de log ponto de jogador
  ///
  /// In pt, this message translates to:
  /// **'ponto {playerName}'**
  String scoutPointByPlayer(String playerName);

  /// Descrição de erro nosso com tipo e jogador
  ///
  /// In pt, this message translates to:
  /// **'erro nosso: {errorType} ({playerName})'**
  String scoutOurErrorDescription(String errorType, String playerName);

  /// Título da tela de configurações
  ///
  /// In pt, this message translates to:
  /// **'Configurações'**
  String get settingsTitle;

  /// Botão voltar na tela de configurações
  ///
  /// In pt, this message translates to:
  /// **'Voltar'**
  String get settingsBack;

  /// Seção meu perfil
  ///
  /// In pt, this message translates to:
  /// **'Meu perfil'**
  String get settingsMyProfile;

  /// Subtítulo do perfil padrão
  ///
  /// In pt, this message translates to:
  /// **'Ponteiro · destro · admin do Vôlei de Quinta'**
  String get settingsDefaultProfileSubtitle;

  /// Iniciais do perfil padrão
  ///
  /// In pt, this message translates to:
  /// **'LD'**
  String get settingsDefaultProfileInitials;

  /// Título da seção aparência e idioma
  ///
  /// In pt, this message translates to:
  /// **'APARÊNCIA E IDIOMA'**
  String get settingsAppearanceAndLanguage;

  /// Tema escuro Night
  ///
  /// In pt, this message translates to:
  /// **'Night'**
  String get settingsThemeNight;

  /// Tema claro Sol
  ///
  /// In pt, this message translates to:
  /// **'Sol'**
  String get settingsThemeSun;

  /// Tema automático
  ///
  /// In pt, this message translates to:
  /// **'Automático'**
  String get settingsThemeAuto;

  /// Dica do tema automático
  ///
  /// In pt, this message translates to:
  /// **'Automático usa o sensor de luz: muito sol → Modo Sol.'**
  String get settingsThemeHintAuto;

  /// Dica do tema Sol
  ///
  /// In pt, this message translates to:
  /// **'Claro de alto contraste, para quadra aberta.'**
  String get settingsThemeHintSun;

  /// Dica do tema Night
  ///
  /// In pt, this message translates to:
  /// **'Escuro, padrão do app.'**
  String get settingsThemeHintNight;

  /// Opção idioma português
  ///
  /// In pt, this message translates to:
  /// **'Português'**
  String get settingsLangPt;

  /// Opção idioma inglês
  ///
  /// In pt, this message translates to:
  /// **'English'**
  String get settingsLangEn;

  /// Título da seção notificações
  ///
  /// In pt, this message translates to:
  /// **'NOTIFICAÇÕES'**
  String get settingsNotifications;

  /// Opção notificação lista abriu
  ///
  /// In pt, this message translates to:
  /// **'Lista da turma abriu'**
  String get settingsNotifTurmaOpened;

  /// Opção notificação saída da espera
  ///
  /// In pt, this message translates to:
  /// **'Você saiu da lista de espera'**
  String get settingsNotifWaitlistLeft;

  /// Opção notificação lembrete de jogo
  ///
  /// In pt, this message translates to:
  /// **'Lembrete 2 h antes do jogo'**
  String get settingsNotifGameReminder;

  /// Opção notificação resposta de feedback
  ///
  /// In pt, this message translates to:
  /// **'Resposta do seu feedback'**
  String get settingsNotifFeedbackReply;

  /// Título da seção regras padrão da turma
  ///
  /// In pt, this message translates to:
  /// **'REGRAS PADRÃO DA TURMA · ADMIN'**
  String get settingsDefaultTurmaRules;

  /// Rótulo pontos por set
  ///
  /// In pt, this message translates to:
  /// **'Pontos por set'**
  String get settingsPointsPerSet;

  /// Dica pontos por set
  ///
  /// In pt, this message translates to:
  /// **'5º set sempre a 15'**
  String get settingsPointsPerSetHint;

  /// Rótulo vitórias para descansar
  ///
  /// In pt, this message translates to:
  /// **'Vitórias para descansar'**
  String get settingsWinsToRest;

  /// Dica vitórias para descansar
  ///
  /// In pt, this message translates to:
  /// **'regra da fila · 0 = desligada'**
  String get settingsWinsToRestHint;

  /// Rótulo vagas por data
  ///
  /// In pt, this message translates to:
  /// **'Vagas por data'**
  String get settingsSpotsPerDate;

  /// Dica vagas por data
  ///
  /// In pt, this message translates to:
  /// **'o resto vai para a espera'**
  String get settingsSpotsPerDateHint;

  /// Rótulo lista abre antes
  ///
  /// In pt, this message translates to:
  /// **'Lista abre antes'**
  String get settingsListOpensBefore;

  /// Dica lista abre antes
  ///
  /// In pt, this message translates to:
  /// **'horas antes do jogo'**
  String get settingsListOpensBeforeHint;

  /// Indicação de recurso desligado
  ///
  /// In pt, this message translates to:
  /// **'off'**
  String get settingsOff;

  /// Formato de horas
  ///
  /// In pt, this message translates to:
  /// **'{hours}h'**
  String settingsHoursFormat(int hours);

  /// Acessibilidade para diminuir valor
  ///
  /// In pt, this message translates to:
  /// **'Diminuir {label}'**
  String settingsDecreaseLabel(String label);

  /// Acessibilidade para aumentar valor
  ///
  /// In pt, this message translates to:
  /// **'Aumentar {label}'**
  String settingsIncreaseLabel(String label);

  /// Título da seção privacidade
  ///
  /// In pt, this message translates to:
  /// **'PRIVACIDADE'**
  String get settingsPrivacy;

  /// Rótulo visibilidade das notas
  ///
  /// In pt, this message translates to:
  /// **'Quem vê as notas dos jogadores'**
  String get settingsWhoSeesPlayerNotes;

  /// Opção notas só para admins
  ///
  /// In pt, this message translates to:
  /// **'Só admins'**
  String get settingsNoteVisAdmins;

  /// Descrição notas só para admins
  ///
  /// In pt, this message translates to:
  /// **'Nem o próprio jogador vê a nota'**
  String get settingsNoteVisAdminsDesc;

  /// Opção notas para admins e o próprio
  ///
  /// In pt, this message translates to:
  /// **'Admins e o próprio'**
  String get settingsNoteVisSelf;

  /// Descrição notas para admins e o próprio
  ///
  /// In pt, this message translates to:
  /// **'Cada um vê só a própria (padrão)'**
  String get settingsNoteVisSelfDesc;

  /// Opção notas para todos da turma
  ///
  /// In pt, this message translates to:
  /// **'Todos da turma'**
  String get settingsNoteVisAll;

  /// Descrição notas para todos da turma
  ///
  /// In pt, this message translates to:
  /// **'Transparência total — pode gerar atrito'**
  String get settingsNoteVisAllDesc;

  /// Rótulo visibilidade de Elo e ranking
  ///
  /// In pt, this message translates to:
  /// **'Elo, ranking e confrontos'**
  String get settingsEloRankingMatches;

  /// Opção todos veem Elo
  ///
  /// In pt, this message translates to:
  /// **'Todos veem'**
  String get settingsEloAll;

  /// Opção só o próprio vê Elo
  ///
  /// In pt, this message translates to:
  /// **'Só o próprio'**
  String get settingsEloSelf;

  /// Título da seção seus dados
  ///
  /// In pt, this message translates to:
  /// **'SEUS DADOS (LGPD)'**
  String get settingsYourDataLgpd;

  /// Botão exportar dados
  ///
  /// In pt, this message translates to:
  /// **'Exportar meus dados'**
  String get settingsExportData;

  /// Mensagem de arquivo exportado pronto
  ///
  /// In pt, this message translates to:
  /// **'Arquivo pronto ✓ (salvo em Downloads)'**
  String get settingsExportDataReady;

  /// Formatos de exportação de dados
  ///
  /// In pt, this message translates to:
  /// **'JSON + CSV'**
  String get settingsExportFormats;

  /// Botão apagar conta
  ///
  /// In pt, this message translates to:
  /// **'Apagar minha conta e meus dados'**
  String get settingsDeleteAccount;

  /// Texto de confirmação para apagar conta
  ///
  /// In pt, this message translates to:
  /// **'Isso apaga seu perfil, notas e histórico pessoal. Os placares das partidas continuam para a turma, com seu nome trocado por “Ex-membro”.'**
  String get settingsDeleteConfirmationText;

  /// Botão cancelar
  ///
  /// In pt, this message translates to:
  /// **'Cancelar'**
  String get settingsCancel;

  /// Botão apagar de vez
  ///
  /// In pt, this message translates to:
  /// **'Apagar de vez'**
  String get settingsDeleteForGood;

  /// Título da seção ajuda
  ///
  /// In pt, this message translates to:
  /// **'AJUDA'**
  String get settingsHelp;

  /// Opção feedback, bugs e sugestões
  ///
  /// In pt, this message translates to:
  /// **'Feedback, bugs e sugestões'**
  String get settingsFeedbackBugsSuggestions;

  /// Opção regras do vôlei
  ///
  /// In pt, this message translates to:
  /// **'Regras do vôlei'**
  String get settingsVolleyballRules;

  /// Opção ver apresentação de novo
  ///
  /// In pt, this message translates to:
  /// **'Ver a apresentação de novo'**
  String get settingsReplayOnboarding;

  /// Rodapé da versão do aplicativo
  ///
  /// In pt, this message translates to:
  /// **'Vôlei v0.4.0 · sem anúncios · sem pagamentos'**
  String get settingsFooterVersion;

  /// Subtítulo do cabeçalho da administração da partida
  ///
  /// In pt, this message translates to:
  /// **'LARANJA × AZUL · SET 3'**
  String get matchAdminKicker;

  /// Título da tela gerenciar partida
  ///
  /// In pt, this message translates to:
  /// **'GERENCIAR PARTIDA'**
  String get matchAdminTitle;

  /// Acessibilidade para voltar ao placar
  ///
  /// In pt, this message translates to:
  /// **'Voltar ao placar'**
  String get matchAdminBackLabel;

  /// Status partida ao vivo
  ///
  /// In pt, this message translates to:
  /// **'AO VIVO'**
  String get matchAdminStatusLive;

  /// Status partida pausada
  ///
  /// In pt, this message translates to:
  /// **'PAUSADA'**
  String get matchAdminStatusPaused;

  /// Status partida finalizada
  ///
  /// In pt, this message translates to:
  /// **'FINALIZADA'**
  String get matchAdminStatusEnded;

  /// Status partida salva
  ///
  /// In pt, this message translates to:
  /// **'SALVA'**
  String get matchAdminStatusSaved;

  /// Status partida anulada
  ///
  /// In pt, this message translates to:
  /// **'ANULADA'**
  String get matchAdminStatusVoid;

  /// Nome em maiúsculas do time mandante
  ///
  /// In pt, this message translates to:
  /// **'LARANJA'**
  String get matchAdminTeamHome;

  /// Nome em maiúsculas do time visitante
  ///
  /// In pt, this message translates to:
  /// **'AZUL'**
  String get matchAdminTeamAway;

  /// Sigla do time mandante
  ///
  /// In pt, this message translates to:
  /// **'LAR'**
  String get matchAdminTeamHomeShort;

  /// Sigla do time visitante
  ///
  /// In pt, this message translates to:
  /// **'AZU'**
  String get matchAdminTeamAwayShort;

  /// Indicação de nenhum ajuste de placar
  ///
  /// In pt, this message translates to:
  /// **'sem ajustes'**
  String get matchAdminNoAdjustments;

  /// Contagem de ajustes manuais
  ///
  /// In pt, this message translates to:
  /// **'{count} ajuste(s)'**
  String matchAdminAdjustmentsCount(int count);

  /// Ação pausar partida
  ///
  /// In pt, this message translates to:
  /// **'Pausar'**
  String get matchAdminPause;

  /// Ação retomar partida
  ///
  /// In pt, this message translates to:
  /// **'Retomar'**
  String get matchAdminResume;

  /// Ação substituir jogador
  ///
  /// In pt, this message translates to:
  /// **'Substituir'**
  String get matchAdminSubstitute;

  /// Ação ajustar placar
  ///
  /// In pt, this message translates to:
  /// **'Ajustar'**
  String get matchAdminAdjust;

  /// Ação encerrar partida
  ///
  /// In pt, this message translates to:
  /// **'Encerrar'**
  String get matchAdminEnd;

  /// Explicação do ajuste manual do placar
  ///
  /// In pt, this message translates to:
  /// **'Ajuste manual do placar — fica registrado no histórico e '**
  String get matchAdminAdjustExplanation;

  /// Destaque da explicação do ajuste manual
  ///
  /// In pt, this message translates to:
  /// **'não gera estatística'**
  String get matchAdminAdjustExplanationHighlight;

  /// Ação tirar ponto do mandante
  ///
  /// In pt, this message translates to:
  /// **'Tirar ponto do Laranja'**
  String get matchAdminAdjustMinusHome;

  /// Ação dar ponto ao mandante
  ///
  /// In pt, this message translates to:
  /// **'Dar ponto ao Laranja'**
  String get matchAdminAdjustPlusHome;

  /// Ação tirar ponto do visitante
  ///
  /// In pt, this message translates to:
  /// **'Tirar ponto do Azul'**
  String get matchAdminAdjustMinusAway;

  /// Ação dar ponto ao visitante
  ///
  /// In pt, this message translates to:
  /// **'Dar ponto ao Azul'**
  String get matchAdminAdjustPlusAway;

  /// Título da coluna sai na substituição
  ///
  /// In pt, this message translates to:
  /// **'SAI (EM QUADRA)'**
  String get matchAdminSubOutTitle;

  /// Título da coluna entra na substituição
  ///
  /// In pt, this message translates to:
  /// **'ENTRA (BANCO)'**
  String get matchAdminSubInTitle;

  /// Confirmar substituição
  ///
  /// In pt, this message translates to:
  /// **'Confirmar'**
  String get matchAdminConfirmSub;

  /// Texto indicando substituições restantes
  ///
  /// In pt, this message translates to:
  /// **'{left} substituições restantes no set · stats e Elo contam só os ralis jogados'**
  String matchAdminSubsRemaining(int left);

  /// Entrada de log de substituição
  ///
  /// In pt, this message translates to:
  /// **'Substituição: sai {outPlayer}, entra {inPlayer}'**
  String matchAdminSubLog(String outPlayer, String inPlayer);

  /// Opção 1 de encerramento de partida
  ///
  /// In pt, this message translates to:
  /// **'Finalizar com o placar atual'**
  String get matchAdminEndOption1Title;

  /// Descrição da opção 1 de encerramento
  ///
  /// In pt, this message translates to:
  /// **'Conta para resultado, estatísticas e Elo'**
  String get matchAdminEndOption1Desc;

  /// Opção 2 de encerramento de partida
  ///
  /// In pt, this message translates to:
  /// **'Salvar e continuar depois'**
  String get matchAdminEndOption2Title;

  /// Descrição da opção 2 de encerramento
  ///
  /// In pt, this message translates to:
  /// **'A partida fica pausada no Início, pronta para retomar'**
  String get matchAdminEndOption2Desc;

  /// Opção 3 de encerramento de partida
  ///
  /// In pt, this message translates to:
  /// **'Anular partida'**
  String get matchAdminEndOption3Title;

  /// Descrição da opção 3 de encerramento
  ///
  /// In pt, this message translates to:
  /// **'Não conta para Elo nem estatísticas (fica no histórico como anulada)'**
  String get matchAdminEndOption3Desc;

  /// Título do histórico do set
  ///
  /// In pt, this message translates to:
  /// **'HISTÓRICO DO SET · TOQUE PARA CORRIGIR'**
  String get matchAdminHistoryTitle;

  /// Botão desfazer no histórico
  ///
  /// In pt, this message translates to:
  /// **'DESFAZER'**
  String get matchAdminUndo;

  /// Opção de corrigir vencedor do rali
  ///
  /// In pt, this message translates to:
  /// **'Ponto foi do {otherTeam}'**
  String matchAdminPointWas(String otherTeam);

  /// Opção de remover rali
  ///
  /// In pt, this message translates to:
  /// **'Remover rali'**
  String get matchAdminRemoveRally;

  /// Nota de log partida pausada
  ///
  /// In pt, this message translates to:
  /// **'Partida pausada'**
  String get matchAdminMatchPausedNote;

  /// Nota de log partida retomada
  ///
  /// In pt, this message translates to:
  /// **'Partida retomada'**
  String get matchAdminMatchResumedNote;

  /// Entrada de log de ajuste manual
  ///
  /// In pt, this message translates to:
  /// **'Ajuste: {signedDelta} {teamName}'**
  String matchAdminAdjustLog(String signedDelta, String teamName);

  /// Título da tela de notificações
  ///
  /// In pt, this message translates to:
  /// **'NOTIFICAÇÕES'**
  String get notificationsTitle;

  /// Botão voltar na tela de notificações
  ///
  /// In pt, this message translates to:
  /// **'Voltar'**
  String get notificationsBack;

  /// Botão marcar todas notificações como lidas
  ///
  /// In pt, this message translates to:
  /// **'Marcar lidas'**
  String get notificationsMarkAllAsRead;

  /// Acessibilidade do ponto indicador de notificação não lida
  ///
  /// In pt, this message translates to:
  /// **'não lida'**
  String get notificationsUnreadDotLabel;

  /// Mensagem de filtro vazio de notificações
  ///
  /// In pt, this message translates to:
  /// **'Nada por aqui nesse filtro.'**
  String get notificationsEmptyFilter;

  /// Link para configurações de notificações
  ///
  /// In pt, this message translates to:
  /// **'Escolher o que notificar →'**
  String get notificationsSettingsLink;

  /// Contador de notificações não lidas
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =0{TUDO LIDO} other{{count} NÃO LIDAS}}'**
  String notificationsUnreadCount(int count);

  /// Filtro todas notificações
  ///
  /// In pt, this message translates to:
  /// **'Todas'**
  String get notificationsFilterAll;

  /// Filtro notificações de turma
  ///
  /// In pt, this message translates to:
  /// **'Turma'**
  String get notificationsFilterTurma;

  /// Filtro notificações de jogos
  ///
  /// In pt, this message translates to:
  /// **'Jogos'**
  String get notificationsFilterJogos;

  /// Filtro notificações de sistema
  ///
  /// In pt, this message translates to:
  /// **'Sistema'**
  String get notificationsFilterSistema;

  /// Agrupador hoje de notificações
  ///
  /// In pt, this message translates to:
  /// **'HOJE'**
  String get notificationsGroupToday;

  /// Agrupador ontem de notificações
  ///
  /// In pt, this message translates to:
  /// **'ONTEM'**
  String get notificationsGroupYesterday;

  /// Agrupador esta semana de notificações
  ///
  /// In pt, this message translates to:
  /// **'ESTA SEMANA'**
  String get notificationsGroupThisWeek;

  /// Acessibilidade para encerrar treino
  ///
  /// In pt, this message translates to:
  /// **'Encerrar treino'**
  String get drillPlayerCloseTraining;

  /// Progresso do bloco de treino
  ///
  /// In pt, this message translates to:
  /// **'BLOCO 2/4 · FUNDAMENTOS · 41 MIN RESTANTES'**
  String get drillPlayerBlockProgress;

  /// Contador de exercícios do bloco
  ///
  /// In pt, this message translates to:
  /// **'EXERCÍCIO 2 DE 3'**
  String get drillPlayerExerciseCounter;

  /// Título do exercício de treino
  ///
  /// In pt, this message translates to:
  /// **'Recepção + ataque de entrada'**
  String get drillPlayerDrillTitle;

  /// Acessibilidade da animação da quadra
  ///
  /// In pt, this message translates to:
  /// **'Animação do exercício'**
  String get drillPlayerCourtAnimationSemantics;

  /// Acessibilidade do botão contar repetição
  ///
  /// In pt, this message translates to:
  /// **'Contar repetição'**
  String get drillPlayerCountRepSemantics;

  /// Botão contar repetição
  ///
  /// In pt, this message translates to:
  /// **'+1'**
  String get drillPlayerCountRepButton;

  /// Botão pausar exercício
  ///
  /// In pt, this message translates to:
  /// **'Pausar'**
  String get drillPlayerPause;

  /// Botão continuar exercício
  ///
  /// In pt, this message translates to:
  /// **'Continuar'**
  String get drillPlayerContinuePlay;

  /// Acessibilidade de avançar para próximo exercício
  ///
  /// In pt, this message translates to:
  /// **'Próximo exercício'**
  String get drillPlayerNextExerciseSemantics;

  /// Rótulo a seguir no player de treino
  ///
  /// In pt, this message translates to:
  /// **'A SEGUIR'**
  String get drillPlayerNextUpLabel;

  /// Título do próximo exercício a seguir
  ///
  /// In pt, this message translates to:
  /// **'Manchete em W'**
  String get drillPlayerNextDrillTitle;

  /// Duração do próximo exercício
  ///
  /// In pt, this message translates to:
  /// **'8\''**
  String get drillPlayerNextDrillDuration;

  /// Contador de série e repetição do exercício
  ///
  /// In pt, this message translates to:
  /// **'Série {set}/{maxSets} · Rep {rep}/{maxReps}'**
  String drillPlayerSetAndRep(int set, int maxSets, int rep, int maxReps);

  /// Subtítulo do cabeçalho da rotação
  ///
  /// In pt, this message translates to:
  /// **'TIME LARANJA · 6x6 + LÍBERO'**
  String get rotationHeaderKicker;

  /// Título da rotação com número
  ///
  /// In pt, this message translates to:
  /// **'ROTAÇÃO R{rot}'**
  String rotationTitle(int rot);

  /// Indicador de nenhuma sobreposição de rotação
  ///
  /// In pt, this message translates to:
  /// **'✓ sem sobreposição'**
  String get rotationSemSobreposicao;

  /// Indicador de erro de sobreposição de rotação
  ///
  /// In pt, this message translates to:
  /// **'! sobreposição'**
  String get rotationSobreposicao;

  /// Botão voltar na tela de rotação
  ///
  /// In pt, this message translates to:
  /// **'Voltar'**
  String get rotationVoltar;

  /// Acessibilidade do seletor de sistema
  ///
  /// In pt, this message translates to:
  /// **'Sistema'**
  String get rotationSistema;

  /// Acessibilidade do seletor de fase
  ///
  /// In pt, this message translates to:
  /// **'Fase'**
  String get rotationFase;

  /// Opção fase de saque
  ///
  /// In pt, this message translates to:
  /// **'Saque'**
  String get rotationFaseSaque;

  /// Opção fase de recepção
  ///
  /// In pt, this message translates to:
  /// **'Recepção'**
  String get rotationFaseRecepcao;

  /// Acessibilidade da quadra de rotação
  ///
  /// In pt, this message translates to:
  /// **'Quadra'**
  String get rotationQuadra;

  /// Acessibilidade do seletor de rotações
  ///
  /// In pt, this message translates to:
  /// **'Rotações'**
  String get rotationRotacoes;

  /// Acessibilidade de cada botão de rotação
  ///
  /// In pt, this message translates to:
  /// **'Rotação {n}, side-out {pct}%'**
  String rotationRotAria(int n, int pct);

  /// Título de insight para rotação fraca
  ///
  /// In pt, this message translates to:
  /// **'R{rot} · ROTAÇÃO MAIS FRACA · {pct}% SIDE-OUT'**
  String rotationInsightWeakTitle(int rot, int pct);

  /// Texto explicativo do insight para rotação fraca
  ///
  /// In pt, this message translates to:
  /// **'Levantador no fundo e só 2 atacantes na rede. Teste recepção em 3 (líbero + 2 ponteiros) e bola rápida no central.'**
  String get rotationInsightWeakText;

  /// Título de insight para rotação normal
  ///
  /// In pt, this message translates to:
  /// **'R{rot} · {pct}% SIDE-OUT'**
  String rotationInsightNormalTitle(int rot, int pct);

  /// Texto explicativo do insight para rotação normal
  ///
  /// In pt, this message translates to:
  /// **'Rotação saudável. As linhas tracejadas mostram o deslocamento do saque para a recepção.'**
  String get rotationInsightNormalText;

  /// Kicker da etapa 1 de setup de turma
  ///
  /// In pt, this message translates to:
  /// **'PASSO 1 DE 2 · TURMA'**
  String get turmaSetupStep1Kicker;

  /// Título da etapa 1 de setup de turma
  ///
  /// In pt, this message translates to:
  /// **'Criar turma'**
  String get turmaSetupStep1Title;

  /// Rótulo do campo nome da turma
  ///
  /// In pt, this message translates to:
  /// **'Nome da turma'**
  String get turmaSetupNomeLabel;

  /// Dica do campo nome da turma
  ///
  /// In pt, this message translates to:
  /// **'ex. Pelada de Terça'**
  String get turmaSetupNomeHint;

  /// Erro quando o nome da turma está vazio
  ///
  /// In pt, this message translates to:
  /// **'Informe o nome da turma'**
  String get turmaSetupNomeError;

  /// Rótulo do campo local da pelada
  ///
  /// In pt, this message translates to:
  /// **'Local (opcional)'**
  String get turmaSetupLocalLabel;

  /// Dica do campo local da pelada
  ///
  /// In pt, this message translates to:
  /// **'ex. Quadra do Parque'**
  String get turmaSetupLocalHint;

  /// Rótulo do seletor de dia da semana
  ///
  /// In pt, this message translates to:
  /// **'Dia da semana'**
  String get turmaSetupWeekdayLabel;

  /// Rótulo do horário da pelada
  ///
  /// In pt, this message translates to:
  /// **'Horário'**
  String get turmaSetupHourLabel;

  /// Rótulo do campo vagas
  ///
  /// In pt, this message translates to:
  /// **'Vagas'**
  String get turmaSetupCapacityLabel;

  /// Botão para avançar ao passo 2
  ///
  /// In pt, this message translates to:
  /// **'Avançar para jogadores'**
  String get turmaSetupBtnAdvance;

  /// Kicker da etapa 2 de cadastro de jogadores
  ///
  /// In pt, this message translates to:
  /// **'PASSO 2 DE 2 · JOGADORES'**
  String get turmaSetupStep2Kicker;

  /// Título da etapa 2 de cadastro de jogadores
  ///
  /// In pt, this message translates to:
  /// **'Cadastrar jogadores'**
  String get turmaSetupStep2Title;

  /// Rótulo do campo nome do jogador
  ///
  /// In pt, this message translates to:
  /// **'Nome do jogador'**
  String get turmaSetupPlayerNomeLabel;

  /// Dica do campo nome do jogador
  ///
  /// In pt, this message translates to:
  /// **'ex. Carlos Silva'**
  String get turmaSetupPlayerNomeHint;

  /// Erro quando o nome do jogador está vazio
  ///
  /// In pt, this message translates to:
  /// **'Informe o nome do jogador'**
  String get turmaSetupPlayerNomeError;

  /// Rótulo do campo apelido do jogador
  ///
  /// In pt, this message translates to:
  /// **'Apelido (opcional)'**
  String get turmaSetupPlayerApelidoLabel;

  /// Dica do campo apelido do jogador
  ///
  /// In pt, this message translates to:
  /// **'ex. Carlão'**
  String get turmaSetupPlayerApelidoHint;

  /// Rótulo do seletor de posição
  ///
  /// In pt, this message translates to:
  /// **'Posição'**
  String get turmaSetupPlayerPosLabel;

  /// Rótulo do seletor de mão dominante
  ///
  /// In pt, this message translates to:
  /// **'Mão dominante'**
  String get turmaSetupPlayerHandLabel;

  /// Botão para adicionar jogador à lista
  ///
  /// In pt, this message translates to:
  /// **'Adicionar jogador'**
  String get turmaSetupBtnAddPlayer;

  /// Título da lista de jogadores adicionados
  ///
  /// In pt, this message translates to:
  /// **'Jogadores adicionados ({count})'**
  String turmaSetupAddedPlayersLabel(int count);

  /// Aviso quando não há jogadores adicionados
  ///
  /// In pt, this message translates to:
  /// **'Nenhum jogador adicionado ainda'**
  String get turmaSetupNoPlayersYet;

  /// Botão para concluir setup da turma
  ///
  /// In pt, this message translates to:
  /// **'Concluir'**
  String get turmaSetupBtnFinish;

  /// Botão para remover jogador da lista
  ///
  /// In pt, this message translates to:
  /// **'Remover'**
  String get turmaSetupBtnRemove;

  /// Posição levantador
  ///
  /// In pt, this message translates to:
  /// **'Levantador'**
  String get turmaSetupPosSetter;

  /// Posição ponteiro
  ///
  /// In pt, this message translates to:
  /// **'Ponteiro'**
  String get turmaSetupPosOutside;

  /// Posição oposto
  ///
  /// In pt, this message translates to:
  /// **'Oposto'**
  String get turmaSetupPosOpposite;

  /// Posição central
  ///
  /// In pt, this message translates to:
  /// **'Central'**
  String get turmaSetupPosMiddle;

  /// Posição líbero
  ///
  /// In pt, this message translates to:
  /// **'Líbero'**
  String get turmaSetupPosLibero;

  /// Posição qualquer
  ///
  /// In pt, this message translates to:
  /// **'Qualquer'**
  String get turmaSetupPosAny;

  /// Mão destra
  ///
  /// In pt, this message translates to:
  /// **'Destro'**
  String get turmaSetupHandRight;

  /// Mão canhota
  ///
  /// In pt, this message translates to:
  /// **'Canhoto'**
  String get turmaSetupHandLeft;

  /// Kicker da tela inicial
  ///
  /// In pt, this message translates to:
  /// **'INÍCIO'**
  String get homeKicker;

  /// Título da tela inicial sem turma cadastrada
  ///
  /// In pt, this message translates to:
  /// **'Quadra vazia por enquanto'**
  String get homeEmptyTitle;

  /// Mensagem da tela inicial sem turma cadastrada
  ///
  /// In pt, this message translates to:
  /// **'Crie a turma da sua pelada ou entre numa com o convite que te mandaram.'**
  String get homeEmptyMessage;

  /// Botão para criar turma na tela inicial
  ///
  /// In pt, this message translates to:
  /// **'Criar turma'**
  String get homeBtnCreateTurma;

  /// Botão para entrar com convite na tela inicial
  ///
  /// In pt, this message translates to:
  /// **'Entrar com convite'**
  String get homeBtnJoinWithInvite;

  /// Botão de atalho para scout na tela inicial
  ///
  /// In pt, this message translates to:
  /// **'Só marcar um placar agora →'**
  String get homeBtnSoloScout;

  /// Aviso de recurso de convite disponível em breve
  ///
  /// In pt, this message translates to:
  /// **'Disponível em breve'**
  String get homeJoinUnavailableSoon;

  /// Título da seção de atalhos rápidos
  ///
  /// In pt, this message translates to:
  /// **'ATALHOS'**
  String get homeQuickLinksTitle;

  /// Atalho para configurações
  ///
  /// In pt, this message translates to:
  /// **'Configurações'**
  String get homeLinkSettings;

  /// Atalho para perfil
  ///
  /// In pt, this message translates to:
  /// **'Perfil'**
  String get homeLinkProfile;

  /// Atalho para notificações
  ///
  /// In pt, this message translates to:
  /// **'Notificações'**
  String get homeLinkNotifications;

  /// Atalho para feedback
  ///
  /// In pt, this message translates to:
  /// **'Feedback'**
  String get homeLinkFeedback;

  /// Atalho para onboarding
  ///
  /// In pt, this message translates to:
  /// **'Primeiro uso'**
  String get homeLinkOnboarding;

  /// Título do estado vazio da turma
  ///
  /// In pt, this message translates to:
  /// **'Quadra vazia por enquanto'**
  String get turmaEmptyTitle;

  /// Mensagem do estado vazio da turma
  ///
  /// In pt, this message translates to:
  /// **'Crie a turma da sua pelada ou entre numa com o convite que te mandaram.'**
  String get turmaEmptyMessage;

  /// Botão de criar turma no estado vazio
  ///
  /// In pt, this message translates to:
  /// **'Criar turma'**
  String get turmaEmptyCreateLink;

  /// Título do estado vazio de sorteio
  ///
  /// In pt, this message translates to:
  /// **'Poucos jogadores'**
  String get drawEmptyTitle;

  /// Mensagem do estado vazio de sorteio
  ///
  /// In pt, this message translates to:
  /// **'Cadastre ou confirme pelo menos 4 jogadores na turma para montar os times.'**
  String get drawEmptyMessage;

  /// Botão de configurar turma no estado vazio de sorteio
  ///
  /// In pt, this message translates to:
  /// **'Configurar turma'**
  String get drawEmptyCreateLink;

  /// Título do estado vazio da tela de estatísticas
  ///
  /// In pt, this message translates to:
  /// **'Ainda sem partidas'**
  String get statsEmptyTitle;

  /// Mensagem do estado vazio da tela de estatísticas
  ///
  /// In pt, this message translates to:
  /// **'Depois do primeiro jogo aparecem aqui: evolução, ranking da temporada e confrontos. Com scout, também o radar por fundamento.'**
  String get statsEmptyMessage;

  /// Ação principal no estado vazio de estatísticas
  ///
  /// In pt, this message translates to:
  /// **'Montar times e começar'**
  String get statsEmptyAction;

  /// Título do estado vazio de confrontos
  ///
  /// In pt, this message translates to:
  /// **'Ainda sem confrontos'**
  String get confrontosEmptyTitle;

  /// Mensagem do estado vazio de confrontos
  ///
  /// In pt, this message translates to:
  /// **'Depois dos primeiros jogos, veja aqui o retrospecto entre times e a química entre parceiros e rivais.'**
  String get confrontosEmptyMessage;

  /// Ação principal no estado vazio de confrontos
  ///
  /// In pt, this message translates to:
  /// **'Montar times e começar'**
  String get confrontosEmptyAction;

  /// Título do estado vazio de perfil do jogador
  ///
  /// In pt, this message translates to:
  /// **'Nenhum jogador cadastrado'**
  String get playerEmptyTitle;

  /// Mensagem do estado vazio de perfil do jogador
  ///
  /// In pt, this message translates to:
  /// **'Cadastre os jogadores da turma para ver e gerenciar perfis, notas e posições.'**
  String get playerEmptyMessage;

  /// Ação principal no estado vazio de jogador
  ///
  /// In pt, this message translates to:
  /// **'Cadastrar jogadores'**
  String get playerEmptyAction;

  /// Título do estado vazio da lista de envios de feedback
  ///
  /// In pt, this message translates to:
  /// **'NENHUM ENVIO AINDA'**
  String get feedbackEmptyTitle;

  /// Mensagem do estado vazio da lista de envios de feedback
  ///
  /// In pt, this message translates to:
  /// **'Bugs, ideias e mensagens enviadas aparecerão aqui com status de atendimento.'**
  String get feedbackEmptyMessage;

  /// Ação de apagar todas as tabelas e dados salvos no aparelho
  ///
  /// In pt, this message translates to:
  /// **'Apagar todos os dados do aparelho'**
  String get settingsClearAllData;

  /// Confirmação em segundo toque para apagar todos os dados
  ///
  /// In pt, this message translates to:
  /// **'Toque de novo para confirmar'**
  String get settingsClearAllDataConfirm;

  /// Título do estado vazio da tela de administração de partida
  ///
  /// In pt, this message translates to:
  /// **'SEM PARTIDA EM ANDAMENTO'**
  String get matchAdminEmptyTitle;

  /// Mensagem do estado vazio da tela de administração de partida
  ///
  /// In pt, this message translates to:
  /// **'Inicie uma partida no Scout ao vivo para acompanhar e gerenciar o placar.'**
  String get matchAdminEmptyMessage;

  /// Atalho para abrir o scout a partir do estado vazio da partida
  ///
  /// In pt, this message translates to:
  /// **'Ir para o Scout ao vivo'**
  String get matchAdminEmptyGoToScout;

  /// Atalho para voltar à tela principal de jogo
  ///
  /// In pt, this message translates to:
  /// **'Voltar para o Jogo'**
  String get matchAdminEmptyBackToGame;

  /// Título da seção de exercícios personalizados criados pelo usuário
  ///
  /// In pt, this message translates to:
  /// **'MEUS EXERCÍCIOS'**
  String get trainingMyDrillsSection;

  /// Título da seção de exercícios do catálogo padrão
  ///
  /// In pt, this message translates to:
  /// **'CATÁLOGO'**
  String get trainingCatalogSection;

  /// Título do estado vazio de exercícios personalizados
  ///
  /// In pt, this message translates to:
  /// **'Nenhum exercício criado'**
  String get trainingMyDrillsEmptyTitle;

  /// Mensagem do estado vazio de exercícios personalizados
  ///
  /// In pt, this message translates to:
  /// **'Crie suas próprias pranchetas táticas no editor de exercícios.'**
  String get trainingMyDrillsEmptyMessage;

  /// Ação para criar um novo exercício no editor
  ///
  /// In pt, this message translates to:
  /// **'+ Criar exercício'**
  String get trainingMyDrillsEmptyAction;

  /// Título do aviso quando não há turma cadastrada
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma turma ativa'**
  String get trainingNoTurmaNoticeTitle;

  /// Mensagem do aviso quando não há turma cadastrada
  ///
  /// In pt, this message translates to:
  /// **'Crie uma turma para gerenciar a chamada de presença nos treinos.'**
  String get trainingNoTurmaNoticeMessage;

  /// Botão para abrir configuração de nova turma
  ///
  /// In pt, this message translates to:
  /// **'Configurar turma'**
  String get trainingNoTurmaNoticeAction;

  /// Título do aviso quando a turma não tem jogadores
  ///
  /// In pt, this message translates to:
  /// **'Nenhum jogador cadastrado'**
  String get trainingNoPlayersNoticeTitle;

  /// Mensagem do aviso quando a turma não tem jogadores
  ///
  /// In pt, this message translates to:
  /// **'Cadastre jogadores na turma para realizar a chamada de presença.'**
  String get trainingNoPlayersNoticeMessage;

  /// Feedback de sucesso ao salvar exercício no editor
  ///
  /// In pt, this message translates to:
  /// **'Exercício salvo com sucesso'**
  String get drillEditorSavedSuccess;

  /// Mensagem exibida quando nenhum exercício corresponde ao filtro selecionado
  ///
  /// In pt, this message translates to:
  /// **'Nenhum exercício encontrado com o filtro selecionado.'**
  String get trainingFilterEmpty;

  /// Rótulo de acessibilidade para pessoa presente na chamada
  ///
  /// In pt, this message translates to:
  /// **'{name}, presença: presente'**
  String trainingAttendanceSemanticsPresent(String name);

  /// Rótulo de acessibilidade para pessoa ausente na chamada
  ///
  /// In pt, this message translates to:
  /// **'{name}, presença: ausente'**
  String trainingAttendanceSemanticsAbsent(String name);

  /// Duração do exercício em minutos
  ///
  /// In pt, this message translates to:
  /// **'{min} min'**
  String trainingDrillMinutes(int min);

  /// Tipo de item cone no editor de exercício
  ///
  /// In pt, this message translates to:
  /// **'Cone'**
  String get drillEditorItemTypeCone;

  /// Tipo de item barreira no editor de exercício
  ///
  /// In pt, this message translates to:
  /// **'Barreira'**
  String get drillEditorItemTypeBarrier;

  /// Tipo de item escada no editor de exercício
  ///
  /// In pt, this message translates to:
  /// **'Escada'**
  String get drillEditorItemTypeLadder;

  /// Tipo de item alvo no editor de exercício
  ///
  /// In pt, this message translates to:
  /// **'Alvo'**
  String get drillEditorItemTypeTarget;

  /// Tipo de item bola no editor de exercício
  ///
  /// In pt, this message translates to:
  /// **'Bola'**
  String get drillEditorItemTypeBall;

  /// Tipo de item carrinho no editor de exercício
  ///
  /// In pt, this message translates to:
  /// **'Carrinho'**
  String get drillEditorItemTypeCart;

  /// Tipo de item atleta A no editor de exercício
  ///
  /// In pt, this message translates to:
  /// **'Atleta A'**
  String get drillEditorItemTypeAthleteA;

  /// Tipo de item atleta B no editor de exercício
  ///
  /// In pt, this message translates to:
  /// **'Atleta B'**
  String get drillEditorItemTypeAthleteB;

  /// Tipo de item técnico no editor de exercício
  ///
  /// In pt, this message translates to:
  /// **'Técnico'**
  String get drillEditorItemTypeCoach;

  /// Rótulo de acessibilidade do passo
  ///
  /// In pt, this message translates to:
  /// **'Passo {index}: {name}'**
  String drillEditorStepLabel(int index, String name);

  /// Rótulo do anexo de texto do feedback
  ///
  /// In pt, this message translates to:
  /// **'texto'**
  String get feedbackAttachmentText;

  /// Rótulo quando há 1 imagem anexada
  ///
  /// In pt, this message translates to:
  /// **'1 imagem'**
  String get feedbackAttachmentImageSingle;

  /// Rótulo quando há múltiplas imagens anexadas
  ///
  /// In pt, this message translates to:
  /// **'{count} imagens'**
  String feedbackAttachmentImageMultiple(int count);

  /// Rótulo de áudio com duração no feedback
  ///
  /// In pt, this message translates to:
  /// **'áudio {time}'**
  String feedbackAttachmentAudioWithDuration(String time);

  /// Rótulo genérico de áudio anexado no histórico
  ///
  /// In pt, this message translates to:
  /// **'áudio'**
  String get feedbackAttachmentAudio;

  /// Rótulo padrão do botão de envio quando o formulário está vazio
  ///
  /// In pt, this message translates to:
  /// **'Escreva, anexe uma imagem ou grave um áudio'**
  String get feedbackSendDefaultLabel;

  /// Mensagem de erro ao carregar histórico de envios
  ///
  /// In pt, this message translates to:
  /// **'Erro ao carregar envios: {error}'**
  String feedbackErrorLoadingHistory(String error);

  /// Título padrão quando feedback contém áudio sem texto
  ///
  /// In pt, this message translates to:
  /// **'Áudio de {time}'**
  String feedbackAudioTitle(String time);

  /// Título padrão quando feedback contém imagem sem texto
  ///
  /// In pt, this message translates to:
  /// **'Imagem anexada'**
  String get feedbackImageAttached;

  /// Texto de tempo relativo recém enviado
  ///
  /// In pt, this message translates to:
  /// **'agora'**
  String get feedbackWhenNow;

  /// Mensagem de erro ao carregar dados do jogador
  ///
  /// In pt, this message translates to:
  /// **'Erro ao carregar dados: {error}'**
  String playerErrorLoading(String error);

  /// Rótulo de acessibilidade da posição do jogador na quadra de rotação
  ///
  /// In pt, this message translates to:
  /// **'{name}, {role}, Zona {zone}'**
  String rotationPlayerZoneSemantics(String name, String role, int zone);

  /// Rótulo de acessibilidade para o seletor de tema
  ///
  /// In pt, this message translates to:
  /// **'Tema'**
  String get settingsThemeLabel;

  /// Rótulo de acessibilidade para o seletor de idioma
  ///
  /// In pt, this message translates to:
  /// **'Idioma'**
  String get settingsLanguageLabel;

  /// Rótulo de acessibilidade para visibilidade do Elo
  ///
  /// In pt, this message translates to:
  /// **'Visibilidade do Elo'**
  String get settingsEloVisibilityLabel;

  /// Subtítulo do perfil do jogador na tela de estatísticas
  ///
  /// In pt, this message translates to:
  /// **'{position} · {matches} jogos · {winRate}% vitórias'**
  String statsPlayerSubtitle(String position, int matches, int winRate);

  /// Aviso de confirmação de presença de convidado
  ///
  /// In pt, this message translates to:
  /// **'{guestName} confirmado na pelada'**
  String turmaNoteGuestConfirmed(String guestName);

  /// Aviso de convidado inserido na lista de espera
  ///
  /// In pt, this message translates to:
  /// **'Lista cheia: {guestName} entrou na espera'**
  String turmaNoteGuestEnteredWaiting(String guestName);

  /// Mensagem de erro ao carregar os dados da turma
  ///
  /// In pt, this message translates to:
  /// **'Erro: {error}'**
  String turmaErrorLoading(String error);

  /// Mensagem de erro ao carregar dados na tela inicial
  ///
  /// In pt, this message translates to:
  /// **'Erro ao carregar dados: {error}'**
  String homeErrorLoadingData(String error);

  /// Texto de acessibilidade para a ilustração principal de boas-vindas
  ///
  /// In pt, this message translates to:
  /// **'Ilustração da quadra de vôlei'**
  String get onboardingHeroAriaLabel;

  /// Nome genérico para jogador não cadastrado no scout
  ///
  /// In pt, this message translates to:
  /// **'Jogador {number}'**
  String scoutPlayerGeneric(String number);

  /// Rótulo de qualidade ponto/perfeito
  ///
  /// In pt, this message translates to:
  /// **'ponto/perf.'**
  String get scoutQualityPoint;

  /// Rótulo de qualidade bom
  ///
  /// In pt, this message translates to:
  /// **'bom'**
  String get scoutQualityGood;

  /// Rótulo de qualidade regular
  ///
  /// In pt, this message translates to:
  /// **'regular'**
  String get scoutQualityRegular;

  /// Rótulo de qualidade ruim
  ///
  /// In pt, this message translates to:
  /// **'ruim'**
  String get scoutQualityBad;

  /// Rótulo de qualidade erro
  ///
  /// In pt, this message translates to:
  /// **'erro'**
  String get scoutQualityError;

  /// Rótulo de acessibilidade para registrar qualidade
  ///
  /// In pt, this message translates to:
  /// **'Registrar {label}'**
  String scoutQualityAria(String label);

  /// Kicker do cabeçalho da aba Jogo
  ///
  /// In pt, this message translates to:
  /// **'JOGO'**
  String get gameHubKicker;

  /// Ação de marcar placar ou iniciar scout no hub do jogo
  ///
  /// In pt, this message translates to:
  /// **'Marcar placar'**
  String get gameHubMarkScore;

  /// Ação de continuar partida em andamento no hub do jogo
  ///
  /// In pt, this message translates to:
  /// **'Continuar'**
  String get gameHubContinue;

  /// Atalho para tela de gerenciamento da partida
  ///
  /// In pt, this message translates to:
  /// **'Gerenciar partida'**
  String get gameHubManageMatch;

  /// Atalho para tela de fila de times
  ///
  /// In pt, this message translates to:
  /// **'Fila'**
  String get gameHubQueue;

  /// Atalho para tela de rotação tática
  ///
  /// In pt, this message translates to:
  /// **'Rotação'**
  String get gameHubRotation;

  /// Rótulo de partida em andamento no hub
  ///
  /// In pt, this message translates to:
  /// **'Partida em andamento'**
  String get gameHubActiveMatch;

  /// Título da seção de atalhos do hub do jogo
  ///
  /// In pt, this message translates to:
  /// **'AÇÕES RÁPIDAS'**
  String get gameHubQuickLinksTitle;

  /// Erro exibido ao tentar iniciar partida com outra já ativa
  ///
  /// In pt, this message translates to:
  /// **'Já existe uma partida em andamento'**
  String get drawStartActiveMatchError;

  /// Preset oficial 6x6
  ///
  /// In pt, this message translates to:
  /// **'Oficial 6x6'**
  String get matchPresetOfficial6x6;

  /// Preset pelada 25
  ///
  /// In pt, this message translates to:
  /// **'Pelada 25'**
  String get matchPresetPelada25;

  /// Preset pelada 21
  ///
  /// In pt, this message translates to:
  /// **'Pelada 21'**
  String get matchPresetPelada21;

  /// Preset pelada 15
  ///
  /// In pt, this message translates to:
  /// **'Pelada 15'**
  String get matchPresetPelada15;

  /// Preset quarteto 4x4
  ///
  /// In pt, this message translates to:
  /// **'Quarteto 4x4'**
  String get matchPresetQuarteto4x4;

  /// Preset dupla 2x2
  ///
  /// In pt, this message translates to:
  /// **'Dupla 2x2'**
  String get matchPresetDupla2x2;

  /// Resumo das regras do preset
  ///
  /// In pt, this message translates to:
  /// **'{sets, plural, =1{1 set · {points} pts} other{{sets} sets · {points} pts}}'**
  String matchPresetSummary(int sets, int points);

  /// Selo de time incompleto
  ///
  /// In pt, this message translates to:
  /// **'incompleto'**
  String get drawNIncomplete;

  /// Diferença maior-menor entre times completos
  ///
  /// In pt, this message translates to:
  /// **'Diferença entre times completos: {diff}'**
  String drawNSpread(String diff);

  /// Rótulo do seletor de jogadores por lado
  ///
  /// In pt, this message translates to:
  /// **'POR LADO'**
  String get drawNPlayersPerSide;

  /// Rótulo de acessibilidade do botão de compartilhar lista de presença
  ///
  /// In pt, this message translates to:
  /// **'Compartilhar presença'**
  String get shareAttendance;

  /// Rótulo de acessibilidade do botão de compartilhar times sorteados
  ///
  /// In pt, this message translates to:
  /// **'Compartilhar times'**
  String get shareTeams;

  /// Título do estado vazio da fila quando não há sessão ativa
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma pelada em andamento'**
  String get queueSessionEmptyTitle;

  /// Mensagem do estado vazio da fila
  ///
  /// In pt, this message translates to:
  /// **'Sorteie os times para iniciar a pelada e acompanhar a fila em tempo real.'**
  String get queueSessionEmptyMessage;

  /// Botão para navegar até o sorteio de times
  ///
  /// In pt, this message translates to:
  /// **'Sortear times'**
  String get queueSessionDrawTeams;

  /// Botão para abrir o scout da partida ativa
  ///
  /// In pt, this message translates to:
  /// **'Abrir placar'**
  String get queueSessionOpenScoreboard;

  /// Botão para iniciar a próxima partida da fila
  ///
  /// In pt, this message translates to:
  /// **'Começar próximo jogo'**
  String get queueSessionStartNextMatch;

  /// Botão para encerrar a sessão ativa da pelada
  ///
  /// In pt, this message translates to:
  /// **'Encerrar pelada'**
  String get queueSessionEnd;

  /// Título da confirmação de encerramento da pelada
  ///
  /// In pt, this message translates to:
  /// **'Encerrar pelada?'**
  String get queueSessionEndConfirmTitle;

  /// Mensagem da confirmação de encerramento da pelada
  ///
  /// In pt, this message translates to:
  /// **'A sessão atual será finalizada e a fila será reiniciada.'**
  String get queueSessionEndConfirmMessage;

  /// Ação de confirmação para encerrar a pelada
  ///
  /// In pt, this message translates to:
  /// **'Encerrar'**
  String get queueSessionEndConfirmAction;

  /// Ação para cancelar o diálogo
  ///
  /// In pt, this message translates to:
  /// **'Cancelar'**
  String get queueSessionCancel;

  /// Card principal do hub com os times da próxima partida
  ///
  /// In pt, this message translates to:
  /// **'Próximo jogo: {teamA} × {teamB}'**
  String gameHubNextMatch(String teamA, String teamB);

  /// Botão do hub para iniciar o próximo jogo
  ///
  /// In pt, this message translates to:
  /// **'Começar próximo jogo'**
  String get gameHubNextStart;

  /// Botão de compartilhar a fila da pelada
  ///
  /// In pt, this message translates to:
  /// **'Compartilhar fila'**
  String get shareQueue;

  /// Nome do time pela cor (ordem do sorteio: laranja, azul, verde, roxo, amarelo, vermelho)
  ///
  /// In pt, this message translates to:
  /// **'{color, select, orange{Laranja} blue{Azul} green{Verde} purple{Roxo} yellow{Amarelo} other{Vermelho}}'**
  String teamColorName(String color);

  /// Título principal do cabeçalho na tela Início v2
  ///
  /// In pt, this message translates to:
  /// **'Bora pro jogo'**
  String get homeV2Title;

  /// Dica do botão de regras no cabeçalho da tela Início v2
  ///
  /// In pt, this message translates to:
  /// **'Regras do vôlei'**
  String get homeV2RulesTooltip;

  /// Dica do botão de menu/atalhos no cabeçalho da tela Início v2
  ///
  /// In pt, this message translates to:
  /// **'Menu e atalhos'**
  String get homeV2MenuTooltip;

  /// Kicker do card da próxima pelada na tela Início v2
  ///
  /// In pt, this message translates to:
  /// **'PRÓXIMA PELADA · {format}'**
  String homeV2NextPeladaKicker(String format);

  /// Subtítulo da contagem regressiva da próxima pelada
  ///
  /// In pt, this message translates to:
  /// **'FALTAM'**
  String get homeV2CountdownRemaining;

  /// Texto exibido na contagem regressiva quando o horário já chegou
  ///
  /// In pt, this message translates to:
  /// **'AGORA'**
  String get homeV2CountdownNow;

  /// Contagem de jogadores confirmados na próxima pelada
  ///
  /// In pt, this message translates to:
  /// **'{count}/{capacity} confirmados'**
  String homeV2ConfirmedCount(int count, int capacity);

  /// Botão para confirmar presença no card da próxima pelada
  ///
  /// In pt, this message translates to:
  /// **'Confirmar presença'**
  String get homeV2BtnConfirmPresence;

  /// Botão indicando que a presença já está confirmada
  ///
  /// In pt, this message translates to:
  /// **'Presença confirmada ✓'**
  String get homeV2BtnPresenceConfirmed;

  /// Botão para ir ao sorteio/montagem de times
  ///
  /// In pt, this message translates to:
  /// **'Sortear'**
  String get homeV2BtnDraw;

  /// Kicker do alerta de sequência de vitórias na pelada ativa
  ///
  /// In pt, this message translates to:
  /// **'ALERTA DE HEGEMONIA'**
  String get homeV2HegemonyKicker;

  /// Título do alerta de hegemonia com nome do time e vitórias seguidas
  ///
  /// In pt, this message translates to:
  /// **'{team} venceu {streak} seguidas'**
  String homeV2HegemonyTitle(String team, int streak);

  /// Subtítulo do alerta de hegemonia na tela Início v2
  ///
  /// In pt, this message translates to:
  /// **'1 troca deixa o próximo jogo em 50/50'**
  String get homeV2HegemonySubtitle;

  /// Rótulo do card de métrica Elo na tela Início v2
  ///
  /// In pt, this message translates to:
  /// **'SEU ELO'**
  String get homeV2MetricElo;

  /// Rótulo do card de métrica Ataque na tela Início v2
  ///
  /// In pt, this message translates to:
  /// **'ATAQUE'**
  String get homeV2MetricAttack;

  /// Rótulo do card de métrica Treinos na tela Início v2
  ///
  /// In pt, this message translates to:
  /// **'TREINOS'**
  String get homeV2MetricWorkouts;

  /// Marcador exibido quando uma métrica não possui dados reais
  ///
  /// In pt, this message translates to:
  /// **'—'**
  String get homeV2MetricNoData;

  /// Kicker do card de último jogo sem data
  ///
  /// In pt, this message translates to:
  /// **'ÚLTIMO JOGO'**
  String get homeV2LastMatchKicker;

  /// Linha do MVP eleito pelo scout no card de último jogo
  ///
  /// In pt, this message translates to:
  /// **'MVP · {name} · {points, plural, =1{1 ponto} other{{points} pontos}}'**
  String homeV2LastMatchMvp(String name, int points);

  /// Kicker do card de último jogo com data
  ///
  /// In pt, this message translates to:
  /// **'ÚLTIMO JOGO · {date}'**
  String homeV2LastMatchWithDate(String date);

  /// Status curto no chip de próxima data indicando o dia em que a lista abre
  ///
  /// In pt, this message translates to:
  /// **'abre {day}'**
  String turmaV2StatusOpensOn(String day);

  /// Kicker da fila com nome da turma, quantidade de times e jogadores por lado
  ///
  /// In pt, this message translates to:
  /// **'{groupName} · {teamCount} TIMES DE {playersPerSide}'**
  String queueV2KickerWithGroup(
    String groupName,
    int teamCount,
    int playersPerSide,
  );

  /// Kicker da fila sem turma cadastrada
  ///
  /// In pt, this message translates to:
  /// **'PELADA · {teamCount} TIMES DE {playersPerSide}'**
  String queueV2KickerNoGroup(int teamCount, int playersPerSide);

  /// Chip de regra quando 1 vitória seguida aciona descanso
  ///
  /// In pt, this message translates to:
  /// **'1 VITÓRIA SEGUIDA → DESCANSA'**
  String get queueV2RuleOneWinRest;

  /// Chip de regra quando N vitórias seguidas acionam descanso
  ///
  /// In pt, this message translates to:
  /// **'{n} VITÓRIAS SEGUIDAS → DESCANSA'**
  String queueV2RuleNWinsRest(int n);

  /// Chip de regra para partida de set único até N pontos
  ///
  /// In pt, this message translates to:
  /// **'JOGO ATÉ {points}'**
  String queueV2RuleGameToPoints(int points);

  /// Chip de regra para partida de múltiplos sets até N pontos
  ///
  /// In pt, this message translates to:
  /// **'{sets} SETS ATÉ {points}'**
  String queueV2RuleSetsToPoints(int sets, int points);

  /// Texto exibido na seção Fila quando todos os times estão em quadra ou descansando
  ///
  /// In pt, this message translates to:
  /// **'Nenhum time aguardando na fila'**
  String get queueV2WaitingEmpty;

  /// Mensagem do histórico vazio quando a pelada ainda não tem partidas finalizadas
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma partida encerrada nesta pelada'**
  String get queueV2EmptyHistory;

  /// Linha do histórico quando um time atinge N vitórias seguidas
  ///
  /// In pt, this message translates to:
  /// **'{winner} venceu {loser} ({n}ª seguida)'**
  String queueV2MatchLogNConsecutive(String winner, String loser, int n);

  /// No description provided for @playerRosterButton.
  ///
  /// In pt, this message translates to:
  /// **'Elenco ({count})'**
  String playerRosterButton(int count);

  /// No description provided for @playerRosterTitle.
  ///
  /// In pt, this message translates to:
  /// **'Elenco da turma'**
  String get playerRosterTitle;

  /// No description provided for @playerRosterSearchHint.
  ///
  /// In pt, this message translates to:
  /// **'Buscar por nome ou apelido...'**
  String get playerRosterSearchHint;

  /// No description provided for @playerFilterAll.
  ///
  /// In pt, this message translates to:
  /// **'Todos'**
  String get playerFilterAll;

  /// No description provided for @playerFilterMembers.
  ///
  /// In pt, this message translates to:
  /// **'Membros'**
  String get playerFilterMembers;

  /// No description provided for @playerFilterGuests.
  ///
  /// In pt, this message translates to:
  /// **'Convidados'**
  String get playerFilterGuests;

  /// No description provided for @playerAddToggle.
  ///
  /// In pt, this message translates to:
  /// **'+ Novo atleta'**
  String get playerAddToggle;

  /// No description provided for @playerAddNameHint.
  ///
  /// In pt, this message translates to:
  /// **'Nome do atleta'**
  String get playerAddNameHint;

  /// No description provided for @playerAddSubmit.
  ///
  /// In pt, this message translates to:
  /// **'Cadastrar'**
  String get playerAddSubmit;

  /// No description provided for @playerDeleteButton.
  ///
  /// In pt, this message translates to:
  /// **'Excluir'**
  String get playerDeleteButton;

  /// No description provided for @playerDeleteConfirm.
  ///
  /// In pt, this message translates to:
  /// **'Confirmar exclusão'**
  String get playerDeleteConfirm;

  /// No description provided for @playerRosterEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum atleta encontrado.'**
  String get playerRosterEmpty;

  /// No description provided for @statsSelectPlayerLabel.
  ///
  /// In pt, this message translates to:
  /// **'Atleta'**
  String get statsSelectPlayerLabel;

  /// No description provided for @drillEditorExportPng.
  ///
  /// In pt, this message translates to:
  /// **'Exportar PNG'**
  String get drillEditorExportPng;

  /// No description provided for @drillEditorExportSuccess.
  ///
  /// In pt, this message translates to:
  /// **'Imagem PNG pronta para compartilhar'**
  String get drillEditorExportSuccess;

  /// No description provided for @settingsCourtSounds.
  ///
  /// In pt, this message translates to:
  /// **'Sons e vibração em quadra'**
  String get settingsCourtSounds;

  /// Tela Temporada (ranking e conquistas)
  ///
  /// In pt, this message translates to:
  /// **'Temporada · ranking e conquistas'**
  String get statsSeasonBanner;

  /// Tela Temporada (ranking e conquistas)
  ///
  /// In pt, this message translates to:
  /// **'TEMPORADA {year}'**
  String seasonKicker(int year);

  /// Tela Temporada (ranking e conquistas)
  ///
  /// In pt, this message translates to:
  /// **'Ranking'**
  String get seasonTitle;

  /// Tela Temporada (ranking e conquistas)
  ///
  /// In pt, this message translates to:
  /// **'Voltar'**
  String get seasonBack;

  /// Tela Temporada (ranking e conquistas)
  ///
  /// In pt, this message translates to:
  /// **'Seções da temporada'**
  String get seasonTabGroupLabel;

  /// Tela Temporada (ranking e conquistas)
  ///
  /// In pt, this message translates to:
  /// **'Ranking'**
  String get seasonTabRanking;

  /// Tela Temporada (ranking e conquistas)
  ///
  /// In pt, this message translates to:
  /// **'Conquistas'**
  String get seasonTabAchievements;

  /// Tela Temporada (ranking e conquistas)
  ///
  /// In pt, this message translates to:
  /// **'Temporada sem jogos'**
  String get seasonEmptyTitle;

  /// Tela Temporada (ranking e conquistas)
  ///
  /// In pt, this message translates to:
  /// **'Finalize uma partida com placar para abrir o ranking e as conquistas.'**
  String get seasonEmptyMessage;

  /// Tela Temporada (ranking e conquistas)
  ///
  /// In pt, this message translates to:
  /// **'Marcar placar'**
  String get seasonEmptyAction;

  /// Tela Temporada (ranking e conquistas)
  ///
  /// In pt, this message translates to:
  /// **'{wins}V · {games}J · {rate}%'**
  String seasonRowRecord(int wins, int games, int rate);

  /// Tela Temporada (ranking e conquistas)
  ///
  /// In pt, this message translates to:
  /// **'{count}× MVP'**
  String seasonRowMvps(int count);

  /// Tela Temporada (ranking e conquistas)
  ///
  /// In pt, this message translates to:
  /// **'ELO'**
  String get seasonEloLabel;

  /// Tela Temporada (ranking e conquistas)
  ///
  /// In pt, this message translates to:
  /// **'Ver conquistas de'**
  String get seasonSelectPlayerLabel;

  /// Tela Temporada (ranking e conquistas)
  ///
  /// In pt, this message translates to:
  /// **'{unlocked} de {total} desbloqueadas'**
  String seasonUnlockedCount(int unlocked, int total);

  /// Tela Temporada (ranking e conquistas)
  ///
  /// In pt, this message translates to:
  /// **'{progress}/{target}'**
  String seasonAchievementProgress(int progress, int target);

  /// Tela Temporada (ranking e conquistas)
  ///
  /// In pt, this message translates to:
  /// **'{id, select, first_game{Estreia} mvp{MVP} streak{Sequência de fogo} ace{Ás do saque} wall{Muralha} golden_libero{Líbero de ouro} dream_duo{Dupla imbatível} attendance{Presença em dia} other{Conquista}}'**
  String seasonAchievementTitle(String id);

  /// Tela Temporada (ranking e conquistas)
  ///
  /// In pt, this message translates to:
  /// **'{id, select, first_game{Jogue a primeira partida} mvp{Seja MVP de uma partida} streak{Vença 3 partidas seguidas} ace{Faça 5 aces} wall{Faça 5 pontos de bloqueio} golden_libero{20 recepções ou defesas perfeitas} dream_duo{Vença 5 vezes com o mesmo parceiro} attendance{Confirme presença em 10 peladas} other{—}}'**
  String seasonAchievementGoal(String id);

  /// Feed de notificações / lembretes da pelada
  ///
  /// In pt, this message translates to:
  /// **'ANTES'**
  String get notificationsGroupEarlier;

  /// Feed de notificações / lembretes da pelada
  ///
  /// In pt, this message translates to:
  /// **'Lista de {date} abriu'**
  String notifListOpenedTitle(String date);

  /// Feed de notificações / lembretes da pelada
  ///
  /// In pt, this message translates to:
  /// **'{turma} · confirme presença na aba Turma.'**
  String notifListOpenedBody(String turma);

  /// Feed de notificações / lembretes da pelada
  ///
  /// In pt, this message translates to:
  /// **'Pelada hoje às {time}'**
  String notifGameReminderTitle(String time);

  /// Feed de notificações / lembretes da pelada
  ///
  /// In pt, this message translates to:
  /// **'{turma} · bora pra quadra!'**
  String notifGameReminderBody(String turma);

  /// Feed de notificações / lembretes da pelada
  ///
  /// In pt, this message translates to:
  /// **'{name} saiu da espera'**
  String notifWaitlistPromotedTitle(String name);

  /// Feed de notificações / lembretes da pelada
  ///
  /// In pt, this message translates to:
  /// **'Vaga confirmada para {date}.'**
  String notifWaitlistPromotedBody(String date);

  /// Feed de notificações / lembretes da pelada
  ///
  /// In pt, this message translates to:
  /// **'{home} {score} {away}'**
  String notifMatchFinishedTitle(String home, String score, String away);

  /// Feed de notificações / lembretes da pelada
  ///
  /// In pt, this message translates to:
  /// **'Partida encerrada · Elo atualizado.'**
  String get notifMatchFinishedBody;

  /// Feed de notificações / lembretes da pelada
  ///
  /// In pt, this message translates to:
  /// **'Partida encerrada · MVP: {name}.'**
  String notifMatchFinishedMvp(String name);

  /// Estado vazio da aba Times em Confrontos
  ///
  /// In pt, this message translates to:
  /// **'Sem confrontos entre times registrados ainda.'**
  String get confrontosTeamsEmpty;

  /// Estado vazio da aba Com e contra em Confrontos
  ///
  /// In pt, this message translates to:
  /// **'Sem jogos com atletas identificados ainda.'**
  String get confrontosPlayersEmpty;

  /// Estado vazio da lista de parceiros em Confrontos
  ///
  /// In pt, this message translates to:
  /// **'Sem jogos em dupla registrados ainda.'**
  String get confrontosNoPartnersYet;

  /// Estado vazio da lista de rivais em Confrontos
  ///
  /// In pt, this message translates to:
  /// **'Sem jogos contra rivais registrados ainda.'**
  String get confrontosNoRivalsYet;

  /// Rótulo de acessibilidade para diminuir jogadores por lado
  ///
  /// In pt, this message translates to:
  /// **'Menos jogadores'**
  String get drawLessPlayers;

  /// Rótulo de acessibilidade para aumentar jogadores por lado
  ///
  /// In pt, this message translates to:
  /// **'Mais jogadores'**
  String get drawMorePlayers;

  /// Rótulo de acessibilidade para aplicar configuração de hegemonia
  ///
  /// In pt, this message translates to:
  /// **'Aplicar'**
  String get drawApply;

  /// Rótulo do KPI de vitórias nas estatísticas
  ///
  /// In pt, this message translates to:
  /// **'VITÓRIAS'**
  String get statsKpiWins;

  /// Título da seção de dados de demonstração nas configurações
  ///
  /// In pt, this message translates to:
  /// **'Dados de demonstração'**
  String get demoSectionTitle;

  /// Descrição da seção de dados de demonstração nas configurações
  ///
  /// In pt, this message translates to:
  /// **'Popula turma, jogadores, partidas, scout e fila para testar todas as telas.'**
  String get demoSectionSubtitle;

  /// Botão no estado vazio da tela inicial para carregar dados de demonstração
  ///
  /// In pt, this message translates to:
  /// **'Carregar dados de demonstração'**
  String get demoLoadEmptyButton;

  /// Botão nas configurações para carregar dados de demonstração
  ///
  /// In pt, this message translates to:
  /// **'Carregar dados demo'**
  String get demoLoadButton;

  /// Botão nas configurações para limpar dados locais
  ///
  /// In pt, this message translates to:
  /// **'Limpar dados'**
  String get demoClearButton;

  /// Mensagem exibida após carregar dados de demonstração
  ///
  /// In pt, this message translates to:
  /// **'Dados de demonstração carregados!'**
  String get demoLoadedMessage;

  /// Mensagem exibida após remover dados locais
  ///
  /// In pt, this message translates to:
  /// **'Dados removidos!'**
  String get demoClearedMessage;

  /// Título do diálogo de confirmação para limpar dados locais
  ///
  /// In pt, this message translates to:
  /// **'Limpar dados'**
  String get demoClearDialogTitle;

  /// Corpo do diálogo de confirmação para limpar dados locais
  ///
  /// In pt, this message translates to:
  /// **'Remover turma, jogadores, partidas, fila e notificações?'**
  String get demoClearDialogBody;

  /// Botão de confirmação para limpar dados locais
  ///
  /// In pt, this message translates to:
  /// **'Limpar'**
  String get demoClearDialogConfirm;

  /// Botão e título do diálogo para registrar o resultado do jogo em quadra
  ///
  /// In pt, this message translates to:
  /// **'Registrar resultado'**
  String get queueRecordResult;

  /// Selo do time desafiante sem sequência de vitórias
  ///
  /// In pt, this message translates to:
  /// **'Desafiante'**
  String get queueChallengerBadge;

  /// Selo da sequência de vitórias do time em quadra
  ///
  /// In pt, this message translates to:
  /// **'{streak}V · {label}'**
  String queueStreakBadge(int streak, String label);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'pt'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'pt':
      return AppLocalizationsPt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
