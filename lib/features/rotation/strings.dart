/// Textos em pt-BR da feature de Rotação.
abstract final class RotationStrings {
  static const headerKicker = 'TIME LARANJA · 6x6 + LÍBERO';
  static String rotationTitle(int rot) => 'ROTAÇÃO R$rot';
  static const semSobreposicao = '✓ sem sobreposição';
  static const sobreposicao = '! sobreposição';
  static const voltar = 'Voltar';

  static const sistema = 'Sistema';
  static const fase = 'Fase';
  static const faseSaque = 'Saque';
  static const faseRecepcao = 'Recepção';

  static const quadra = 'Quadra';
  static const rotacoes = 'Rotações';

  static String rotAria(int n, int pct) => 'Rotação $n, side-out $pct%';

  static String insightWeakTitle(int rot, int pct) =>
      'R$rot · ROTAÇÃO MAIS FRACA · $pct% SIDE-OUT';
  static const insightWeakText =
      'Levantador no fundo e só 2 atacantes na rede. Teste recepção em 3 '
      '(líbero + 2 ponteiros) e bola rápida no central.';

  static String insightNormalTitle(int rot, int pct) =>
      'R$rot · $pct% SIDE-OUT';
  static const insightNormalText =
      'Rotação saudável. As linhas tracejadas mostram o deslocamento do '
      'saque para a recepção.';
}
