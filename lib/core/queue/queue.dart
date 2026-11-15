/// Fila da pelada: "quem ganha fica" + regra das N vitórias seguidas.
///
/// Regras (docs/PLANO.md, seção "Regras da pelada"):
/// - Vencedor fica; perdedor vai para o fim da fila; entra o primeiro da fila.
/// - Ao completar [QueueState.winsToRest] vitórias seguidas, o campeão
///   **descansa**: o perdedor vai para o fim da fila e os 2 primeiros da fila
///   jogam entre si; o vencedor desse jogo enfrenta o campeão.
/// - A sequência do campeão **zera** quando ele descansa.
/// - A regra só vale se houver pelo menos 2 times na fila **antes** de o
///   perdedor entrar nela; caso contrário vale só "quem ganha fica".
/// - `winsToRest == 0` desliga a regra.
///
/// Domínio puro: sem dependência de Flutter.
library;

/// Estado imutável da fila.
class QueueState {
  const QueueState({
    required this.playing,
    required this.waiting,
    this.resting,
    this.streak = const {},
    this.winsToRest = 2,
  });

  /// Os dois times em quadra, na ordem `[quem fica/primeiro, quem entrou]`.
  final List<String> playing;

  /// Times aguardando, do primeiro ao último.
  final List<String> waiting;

  /// Campeão descansando (enfrenta o vencedor do jogo atual), ou `null`.
  final String? resting;

  /// Vitórias seguidas por time (ausente = 0).
  final Map<String, int> streak;

  /// Vitórias seguidas para descansar; 0 = regra desligada.
  final int winsToRest;

  /// Vitórias seguidas de [team] (0 se não houver registro).
  int streakOf(String team) => streak[team] ?? 0;
}

/// Inicia a fila: os dois primeiros de [teams] jogam, o resto aguarda.
///
/// Lança [ArgumentError] se houver menos de 2 times, times repetidos
/// ou `winsToRest < 0`.
QueueState startQueue(List<String> teams, {int winsToRest = 2}) {
  throw UnimplementedError();
}

/// Registra a vitória de [winner] no jogo atual e devolve o novo estado.
///
/// Não altera [state]. Lança [ArgumentError] se [winner] não estiver em quadra.
QueueState recordWin(QueueState state, String winner) {
  throw UnimplementedError();
}
