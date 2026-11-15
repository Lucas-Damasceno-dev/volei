abstract final class DrillPlayerStrings {
  static const closeTraining = 'Encerrar treino';
  static const blockProgress = 'BLOCO 2/4 · FUNDAMENTOS · 41 MIN RESTANTES';
  static const exerciseCounter = 'EXERCÍCIO 2 DE 3';
  static const drillTitle = 'Recepção + ataque de entrada';
  static const courtAnimationSemantics = 'Animação do exercício';

  static const countRepSemantics = 'Contar repetição';
  static const countRepButton = '+1';
  static const pause = 'Pausar';
  static const continuePlay = 'Continuar';
  static const nextExerciseSemantics = 'Próximo exercício';

  static const nextUpLabel = 'A SEGUIR';
  static const nextDrillTitle = 'Manchete em W';
  static const nextDrillDuration = "8'";

  static String setAndRep(int set, int maxSets, int rep, int maxReps) =>
      'Série $set/$maxSets · Rep $rep/$maxReps';

  static String stepCounter(int current, int total) => '$current/$total';

  static String formatClock(int totalSeconds) {
    final m = (totalSeconds ~/ 60).toString().padLeft(2, '0');
    final s = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }
}
