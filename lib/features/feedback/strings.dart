/// Textos em pt-BR da feature de feedback e ajuda.
abstract final class FeedbackStrings {
  static const kicker = 'AJUDA E FEEDBACK · OU SACUDA O CELULAR';
  static const title = 'FALE COM A GENTE';
  static const back = 'Voltar';

  // Tipos de feedback
  static const kindBug = 'Bug';
  static const kindBugPrompt = 'O QUE ACONTECEU?';
  static const kindBugPlaceholder =
      'Ex.: marquei ponto e o placar não mudou. O que você esperava que acontecesse?';

  static const kindIdea = 'Ideia';
  static const kindIdeaPrompt = 'QUAL A SUA IDEIA?';
  static const kindIdeaPlaceholder = 'Ex.: poder escolher a cor dos times';

  static const kindPraise = 'Elogio';
  static const kindPraisePrompt = 'O QUE VOCÊ CURTIU?';
  static const kindPraisePlaceholder = 'Conta pra gente!';

  static const kindOther = 'Outro';
  static const kindOtherPrompt = 'MENSAGEM';
  static const kindOtherPlaceholder = 'Escreva aqui';

  // Anexos
  static const attachmentsTitle = 'ANEXOS (OPCIONAL)';
  static const addImageLabel = 'Adicionar imagem';
  static const addImageText = 'Imagem';
  static const removeImageLabel = 'Remover imagem';

  // Áudio
  static const recordAudio = 'Gravar áudio';
  static const stopRecording = 'Parar gravação';
  static const playAudio = 'Ouvir áudio';
  static const pauseAudio = 'Pausar áudio';
  static const discardAudio = 'Apagar áudio';

  static String recordingStatus(String time) =>
      'GRAVANDO $time · toque p/ parar';

  static String audioTimeLabel(String time) => 'Áudio · $time';

  // Contexto do aparelho
  static const includeDeviceInfo = 'Incluir informações do aparelho';
  static const deviceInfoSubtitle =
      'v0.4.0 · Android 15 · tela: Scout ao vivo · sem dados pessoais';

  // Botão de envio
  static const cantSendHelp = 'Escreva, anexe uma imagem ou grave um áudio';
  static const sendPrefix = 'ENVIAR · ';

  // Confirmação
  static const successTitle = 'VALEU! RECEBEMOS.';
  static String successProtocol(int id) =>
      'Protocolo #$id. Sem internet? Fica guardado e sobe sozinho quando conectar. Você acompanha o status abaixo.';
  static const sendAnother = 'Enviar outro';

  // Meus envios
  static const mySubmissions = 'MEUS ENVIOS';
  static const statusResolved = 'resolvido';
  static const statusInAnalysis = 'em análise';
  static const statusSent = 'enviado';
}
