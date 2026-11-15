/// Textos em pt-BR da feature de editor de exercícios de vôlei.
abstract final class DrillEditorStrings {
  static const screenKicker = 'EDITOR DE EXERCÍCIO';
  static const defaultTitle = 'Recepção + ataque de entrada';
  static const back = 'Voltar';
  static const save = 'Salvar';

  // Quadra
  static const opponentSide = 'LADO ADVERSÁRIO';
  static const freeZoneStations = 'ZONA LIVRE · ESTAÇÕES';
  static const courtSemantics =
      'Quadra: toque para posicionar itens e definir movimentos';

  // Ferramentas
  static const toolItem = 'Item';
  static const toolMove = 'Mover';
  static const toolRun = 'Corrida';
  static const toolBall = 'Bola';
  static const toolErase = 'Apagar';

  // Controles
  static const snap = 'Ímã';
  static const play = 'Reproduzir animação';
  static const pause = 'Pausar animação';
  static const addStep = 'Adicionar passo';

  // Metadados do card inferior
  static const duration = '8 min';
  static const reps = '3 × 10 rep.';
  static const level = 'Intermediário';
  static const focus = 'Recepção · Ataque';

  // Dicas interativas dinâmicas
  static String hintAdd(String label) => 'Toque na quadra para colocar: $label';

  static String hintMoveSelected(String name) =>
      'Toque na quadra para mover $name (posição inicial)';
  static const hintMoveNone = 'Toque num item para selecionar';

  static String hintRunSelected(int step, String name) =>
      'Passo $step: toque no destino da corrida de $name';
  static const hintRunNone = 'Toque num atleta para definir a corrida';

  static String hintBall(int step) =>
      'Passo $step: toque onde a bola deve chegar';

  static const hintErase = 'Toque num item para apagar (e seus movimentos)';

  static const defaultStepNote =
      'Toque na quadra para definir movimentos deste passo.';
}
