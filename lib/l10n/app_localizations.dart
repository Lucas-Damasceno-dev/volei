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

  /// Rótulo de acessibilidade para adicionar imagem
  ///
  /// In pt, this message translates to:
  /// **'Adicionar imagem'**
  String get feedbackAddImageLabel;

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

  /// Ação de parar gravação de áudio
  ///
  /// In pt, this message translates to:
  /// **'Parar gravação'**
  String get feedbackStopRecording;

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

  /// Insight descritivo sobre as zonas de ataque
  ///
  /// In pt, this message translates to:
  /// **'Diagonal (z5) é a bola que mais pontua: 52% de acerto.'**
  String get statsAttackZoneInsight;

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

  /// Glifo da opção de criar turma
  ///
  /// In pt, this message translates to:
  /// **'+'**
  String get onboardingUseCreateGlyph;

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

  /// Glifo da opção de entrar com convite
  ///
  /// In pt, this message translates to:
  /// **'→'**
  String get onboardingUseJoinGlyph;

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

  /// Glifo da opção de uso individual
  ///
  /// In pt, this message translates to:
  /// **'#'**
  String get onboardingUseSoloGlyph;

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

  /// Glifo da permissão de notificações
  ///
  /// In pt, this message translates to:
  /// **'!'**
  String get onboardingPermNotifGlyph;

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

  /// Glifo da permissão de microfone
  ///
  /// In pt, this message translates to:
  /// **'◉'**
  String get onboardingPermMicGlyph;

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

  /// Iniciais do avatar da turma
  ///
  /// In pt, this message translates to:
  /// **'VQ'**
  String get turmaAvatarInitials;

  /// Subtítulo do cabeçalho da turma
  ///
  /// In pt, this message translates to:
  /// **'22 membros · 9 fixos · você é admin'**
  String get turmaHeaderSubtitle;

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
  /// **'Toda quinta · 19:30–21:30'**
  String get turmaInfoQuandoVal;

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
  /// **'48 h antes (ter 19:30)'**
  String get turmaInfoListaAbreVal;

  /// Rótulo da informação Vagas
  ///
  /// In pt, this message translates to:
  /// **'VAGAS'**
  String get turmaInfoVagasLabel;

  /// Valor da informação Vagas
  ///
  /// In pt, this message translates to:
  /// **'18 + espera automática'**
  String get turmaInfoVagasVal;

  /// Nota explicativa sobre prioridade de membros fixos
  ///
  /// In pt, this message translates to:
  /// **'Membros fixos têm vaga garantida até 24 h antes; depois disso a vaga vai para a espera.'**
  String get turmaInfoFixedPriorityNote;

  /// Status da lista de presença quando aberta
  ///
  /// In pt, this message translates to:
  /// **'LISTA ABERTA'**
  String get turmaStatusOpen;

  /// Data padrão exibida no cabeçalho da sessão
  ///
  /// In pt, this message translates to:
  /// **'QUI 19 NOV'**
  String get turmaDefaultDateHeader;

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

  /// Status indicando abertura na terça
  ///
  /// In pt, this message translates to:
  /// **'abre ter'**
  String get turmaStatusOpensTuesday;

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

  /// Rótulo de vitórias
  ///
  /// In pt, this message translates to:
  /// **'VITÓRIAS'**
  String get confrontosLabelVictories;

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

  /// Filtro para exibir todos os exercícios
  ///
  /// In pt, this message translates to:
  /// **'Todos'**
  String get trainingFilterAll;

  /// Instrução para a lista de presença da sessão de treino
  ///
  /// In pt, this message translates to:
  /// **'Chamada · terça 17 · toque para marcar'**
  String get trainingAttendanceKicker;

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

  /// Título da seção de mão dominante
  ///
  /// In pt, this message translates to:
  /// **'MÃO DOMINANTE'**
  String get playerDominantHandSection;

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

  /// Acessibilidade: nota de um fundamento
  ///
  /// In pt, this message translates to:
  /// **'Nota de {skillName}'**
  String playerSkillRatingAria(String skillName);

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

  /// Título padrão do exercício
  ///
  /// In pt, this message translates to:
  /// **'Recepção + ataque de entrada'**
  String get drillEditorDefaultTitle;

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

  /// Duração padrão do exercício
  ///
  /// In pt, this message translates to:
  /// **'8 min'**
  String get drillEditorDuration;

  /// Repetições padrão do exercício
  ///
  /// In pt, this message translates to:
  /// **'3 × 10 rep.'**
  String get drillEditorReps;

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

  /// Subtítulo da tela de sorteio de times
  ///
  /// In pt, this message translates to:
  /// **'QUI 19 NOV · 12 PRESENTES · 6x6'**
  String get drawAppSubtitle;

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

  /// Ação de reiniciar fila
  ///
  /// In pt, this message translates to:
  /// **'Reiniciar'**
  String get queueReset;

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

  /// Regra jogo até 15 pontos
  ///
  /// In pt, this message translates to:
  /// **'JOGO ATÉ 15'**
  String get queueRuleGameTo15;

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

  /// Botão indicando vitória de um time
  ///
  /// In pt, this message translates to:
  /// **'{teamName} venceu'**
  String queueTeamWon(String teamName);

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

  /// Mensagem de histórico vazio instruindo como avançar
  ///
  /// In pt, this message translates to:
  /// **'Toque em quem venceu para avançar a fila'**
  String get queueEmptyHistoryMessage;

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
