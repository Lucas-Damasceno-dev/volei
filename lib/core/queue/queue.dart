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
  if (teams.length < 2) {
    throw ArgumentError.value(
      teams,
      'teams',
      'É necessário pelo menos 2 times para iniciar a fila.',
    );
  }
  if (teams.toSet().length != teams.length) {
    throw ArgumentError.value(
      teams,
      'teams',
      'Não é permitido times repetidos na fila.',
    );
  }
  if (winsToRest < 0) {
    throw ArgumentError.value(
      winsToRest,
      'winsToRest',
      'winsToRest não pode ser negativo.',
    );
  }

  return QueueState(
    playing: List.unmodifiable(teams.take(2)),
    waiting: List.unmodifiable(teams.skip(2)),
    resting: null,
    streak: const {},
    winsToRest: winsToRest,
  );
}

/// Registra a vitória de [winner] no jogo atual e devolve o novo estado.
///
/// Não altera [state]. Lança [ArgumentError] se [winner] não estiver em quadra.
QueueState recordWin(QueueState state, String winner) {
  if (!state.playing.contains(winner)) {
    throw ArgumentError.value(
      winner,
      'winner',
      'O vencedor deve estar em quadra.',
    );
  }

  final loser = state.playing[0] == winner
      ? state.playing[1]
      : state.playing[0];
  final newWinnerStreak = state.streakOf(winner) + 1;

  final newStreak = Map<String, int>.from(state.streak);
  newStreak[loser] = 0;

  // Se havia campeão descansando, o vencedor desse jogo o enfrenta.
  if (state.resting != null) {
    final champ = state.resting!;
    newStreak[winner] = newWinnerStreak;

    return QueueState(
      playing: List.unmodifiable([champ, winner]),
      waiting: List.unmodifiable([...state.waiting, loser]),
      resting: null,
      streak: Map.unmodifiable(newStreak),
      winsToRest: state.winsToRest,
    );
  }

  // Verifica se a regra de descanso é acionada:
  // Precisa atingir winsToRest (quando ativada > 0) e ter >= 2 na fila antes do perdedor entrar.
  final shouldRest =
      state.winsToRest > 0 &&
      newWinnerStreak >= state.winsToRest &&
      state.waiting.length >= 2;

  if (shouldRest) {
    newStreak[winner] = 0; // Sequência zera ao descansar

    return QueueState(
      playing: List.unmodifiable([state.waiting[0], state.waiting[1]]),
      waiting: List.unmodifiable([...state.waiting.sublist(2), loser]),
      resting: winner,
      streak: Map.unmodifiable(newStreak),
      winsToRest: state.winsToRest,
    );
  }

  // Regra padrão: quem ganha fica, entra o próximo da fila.
  newStreak[winner] = newWinnerStreak;

  final nextPlaying = state.waiting.isNotEmpty
      ? [winner, state.waiting.first]
      : [winner, loser];

  final nextWaiting = state.waiting.isNotEmpty
      ? [...state.waiting.sublist(1), loser]
      : const <String>[];

  return QueueState(
    playing: List.unmodifiable(nextPlaying),
    waiting: List.unmodifiable(nextWaiting),
    resting: null,
    streak: Map.unmodifiable(newStreak),
    winsToRest: state.winsToRest,
  );
}
