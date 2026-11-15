/// Textos em pt-BR da feature de onboarding (primeiro uso).
///
/// Fiel ao protótipo `docs/design/v2/Onboarding-v2.dc.html`.
abstract final class OnboardingStrings {
  // Navegação e cabeçalho
  static const back = 'Voltar';
  static String progressAria(int step, int total) => 'Passo $step de $total';

  // Passo 0: Apresentação
  static const heroTitle = 'O VÔLEI DA SUA TURMA, ORGANIZADO.';
  static const feature1Num = '01';
  static const feature1Text =
      'Lista de presença e times equilibrados em segundos';
  static const feature2Num = '02';
  static const feature2Text = 'Placar, fila e scout direto no celular';
  static const feature3Num = '03';
  static const feature3Text = 'Treinos com exercícios animados e regras na mão';
  static const btnStart = 'COMEÇAR';
  static const disclaimer =
      'Funciona sem internet. Sem anúncios, sem pagamentos.';

  // Passo 1: Como você vai usar?
  static const useTitle = 'COMO VOCÊ VAI USAR?';
  static const useSubtitle = 'Dá para mudar depois.';

  static const useCreateTitle = 'Criar uma turma';
  static const useCreateDesc = 'Sou quem organiza a pelada ou o time';
  static const useCreateGlyph = '+';

  static const useJoinTitle = 'Entrar com convite';
  static const useJoinDesc = 'Recebi um link ou código da turma';
  static const useJoinGlyph = '→';

  static const useSoloTitle = 'Só marcar placar';
  static const useSoloDesc = 'Sem turma: placar, scout e regras';
  static const useSoloGlyph = '#';

  static const inviteCodeLabel = 'CÓDIGO OU LINK DO CONVITE';
  static const inviteCodePlaceholder = 'Ex.: VQ-7K2P';
  static const btnContinue = 'CONTINUAR';

  // Passo 2: Permissões
  static const permsTitle = 'DUAS PERMISSÕES';
  static const permsSubtitle =
      'Pedimos só o necessário, e cada uma explica para quê.';

  static const permNotifTitle = 'Notificações';
  static const permNotifWhy =
      'Avisar quando a lista abrir, quando você sair da espera e lembrar do jogo.';
  static const permNotifGlyph = '!';

  static const permMicTitle = 'Microfone';
  static const permMicWhy =
      'Só para mandar feedback em áudio. Nunca grava sem você tocar.';
  static const permMicGlyph = '◉';

  static const btnAllow = 'Permitir';
  static const btnAllowed = 'Permitido ✓';
  static const btnLater = 'Agora não';
  static const btnDone = 'TUDO PRONTO';
}
