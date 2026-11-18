/// Montagem de times: sorteio equilibrado e verificável + ordem dos capitães.
///
/// Sorteio (docs/PLANO.md, "Sorteio transparente"):
/// - Determinístico: mesma lista + mesmo `seed` ⇒ mesmo resultado, sempre.
///   O `seed` é mostrado como código (`seedCode`) para qualquer um conferir.
/// - Levantadores primeiro: se houver pelo menos 1 por time, cada time recebe
///   um antes dos demais (distribuição a mais equilibrada possível).
/// - Tamanhos dos times diferem em no máximo 1.
/// - Depois da distribuição inicial, aplica trocas 1×1 entre times enquanto
///   alguma troca reduzir a soma dos quadrados dos desvios de força
///   (força = soma das notas), sem tirar o único levantador de um time.
/// - Única fonte de aleatoriedade: um PRNG próprio inicializado com `seed`
///   (não use `dart:math` Random — o resultado precisa ser idêntico em
///   qualquer plataforma/versão). Use LCG 32 bits:
///   `x = (x * 1664525 + 1013904223) mod 2^32`.
///
/// Domínio puro: sem dependência de Flutter.
library;

class DrawPlayer {
  const DrawPlayer(this.id, this.rating, {this.isSetter = false});
  final String id;
  final double rating;
  final bool isSetter;
}

class DrawResult {
  const DrawResult({
    required this.seed,
    required this.teams,
    required this.strengths,
  });
  final int seed;

  /// Ids por time, na ordem em que foram sorteados.
  final List<List<String>> teams;

  /// Soma das notas de cada time (mesma ordem de [teams]).
  final List<double> strengths;

  /// Maior força − menor força.
  double get spread {
    if (strengths.isEmpty) return 0.0;
    var minS = strengths[0];
    var maxS = strengths[0];
    for (var i = 1; i < strengths.length; i++) {
      final s = strengths[i];
      if (s < minS) minS = s;
      if (s > maxS) maxS = s;
    }
    return maxS - minS;
  }
}

/// PRNG linear congruencial (LCG) de 32 bits para sorteios determinísticos.
class _Lcg {
  _Lcg(int seed) : _state = seed & 0xFFFFFFFF;

  int _state;

  int nextUint32() {
    // Multiplicação partida em 16 bits para manter exatidão ≤ 53 bits no JS/Web.
    final lo = _state & 0xFFFF;
    final hi = (_state >>> 16) & 0xFFFF;
    final prodLo = lo * 1664525;
    final prodHi = ((hi * 1664525) & 0xFFFF) * 0x10000;
    _state = (prodLo + prodHi + 1013904223) & 0xFFFFFFFF;
    return _state;
  }

  int nextInt(int max) {
    if (max <= 0) {
      throw ArgumentError.value(max, 'max', 'max deve ser > 0');
    }
    return nextUint32() % max;
  }
}

/// Sorteia [players] em [teamCount] times a partir de [seed].
///
/// Lança [ArgumentError] se `teamCount < 2`, se houver menos jogadores que
/// times, ids repetidos, ou `seed` fora de `0..0xFFFFFFFF`.
DrawResult drawTeams(
  List<DrawPlayer> players, {
  required int seed,
  int teamCount = 2,
}) {
  if (teamCount < 2) {
    throw ArgumentError.value(
      teamCount,
      'teamCount',
      'teamCount deve ser >= 2',
    );
  }
  if (players.length < teamCount) {
    throw ArgumentError.value(
      players.length,
      'players',
      'Número de jogadores (${players.length}) deve ser >= teamCount ($teamCount)',
    );
  }
  if (seed < 0 || seed > 0xFFFFFFFF) {
    throw ArgumentError.value(
      seed,
      'seed',
      'seed deve estar entre 0 e 0xFFFFFFFF',
    );
  }

  final seenIds = <String>{};
  for (final p in players) {
    if (!seenIds.add(p.id)) {
      throw ArgumentError.value(
        p.id,
        'players',
        'Jogadores com id repetido: "${p.id}"',
      );
    }
  }

  final rng = _Lcg(seed);

  // 1. Embaralha determinísticamente com Fisher–Yates
  final shuffled = List<DrawPlayer>.of(players);
  for (var i = shuffled.length - 1; i > 0; i--) {
    final j = rng.nextInt(i + 1);
    final temp = shuffled[i];
    shuffled[i] = shuffled[j];
    shuffled[j] = temp;
  }

  // 2. Ordena de forma estável por nota decrescente
  final indexed = [
    for (var i = 0; i < shuffled.length; i++) (player: shuffled[i], index: i),
  ];
  indexed.sort((a, b) {
    final ratingCmp = b.player.rating.compareTo(a.player.rating);
    if (ratingCmp != 0) return ratingCmp;
    return a.index.compareTo(b.index);
  });
  final sortedPlayers = indexed.map((e) => e.player).toList();

  final setters = sortedPlayers.where((p) => p.isSetter).toList();
  final teams = List.generate(teamCount, (_) => <DrawPlayer>[]);

  // 3. Distribuição inicial: levantadores primeiro se houver >= teamCount
  if (setters.length >= teamCount) {
    for (var t = 0; t < teamCount; t++) {
      teams[t].add(setters[t]);
    }
    final allocated = setters.take(teamCount).toSet();
    final remaining = sortedPlayers
        .where((p) => !allocated.contains(p))
        .toList();

    var currentTeam = teamCount - 1;
    var direction = -1;
    for (final player in remaining) {
      teams[currentTeam].add(player);
      if (direction == -1) {
        if (currentTeam == 0) {
          direction = 1;
        } else {
          currentTeam--;
        }
      } else {
        if (currentTeam == teamCount - 1) {
          direction = -1;
        } else {
          currentTeam++;
        }
      }
    }
  } else {
    var currentTeam = 0;
    var direction = 1;
    for (final player in sortedPlayers) {
      teams[currentTeam].add(player);
      if (direction == 1) {
        if (currentTeam == teamCount - 1) {
          direction = -1;
        } else {
          currentTeam++;
        }
      } else {
        if (currentTeam == 0) {
          direction = 1;
        } else {
          currentTeam--;
        }
      }
    }
  }

  // 4. Busca local: trocas 1×1 para minimizar a soma dos quadrados dos desvios
  final totalStrength = players.fold<double>(0.0, (acc, p) => acc + p.rating);
  final meanStrength = totalStrength / teamCount;

  final setterCounts = [
    for (final team in teams) team.where((p) => p.isSetter).length,
  ];
  final teamStrengths = [
    for (final team in teams)
      team.fold<double>(0.0, (acc, p) => acc + p.rating),
  ];

  while (true) {
    double bestReduction = 0.0;
    int? bestT1;
    int? bestT2;
    int? bestI;
    int? bestJ;

    for (var t1 = 0; t1 < teamCount; t1++) {
      for (var t2 = t1 + 1; t2 < teamCount; t2++) {
        for (var i = 0; i < teams[t1].length; i++) {
          final p1 = teams[t1][i];
          for (var j = 0; j < teams[t2].length; j++) {
            final p2 = teams[t2][j];

            final newS1 =
                setterCounts[t1] -
                (p1.isSetter ? 1 : 0) +
                (p2.isSetter ? 1 : 0);
            final newS2 =
                setterCounts[t2] -
                (p2.isSetter ? 1 : 0) +
                (p1.isSetter ? 1 : 0);
            if (setterCounts[t1] > 0 && newS1 == 0) continue;
            if (setterCounts[t2] > 0 && newS2 == 0) continue;

            final st1Old = teamStrengths[t1];
            final st2Old = teamStrengths[t2];
            final st1New = st1Old - p1.rating + p2.rating;
            final st2New = st2Old - p2.rating + p1.rating;

            final oldDev =
                (st1Old - meanStrength) * (st1Old - meanStrength) +
                (st2Old - meanStrength) * (st2Old - meanStrength);
            final newDev =
                (st1New - meanStrength) * (st1New - meanStrength) +
                (st2New - meanStrength) * (st2New - meanStrength);

            final reduction = oldDev - newDev;
            if (reduction > 1e-9 && reduction > bestReduction + 1e-9) {
              bestReduction = reduction;
              bestT1 = t1;
              bestT2 = t2;
              bestI = i;
              bestJ = j;
            }
          }
        }
      }
    }

    if (bestT1 != null && bestT2 != null && bestI != null && bestJ != null) {
      final p1 = teams[bestT1][bestI];
      final p2 = teams[bestT2][bestJ];

      teams[bestT1][bestI] = p2;
      teams[bestT2][bestJ] = p1;

      setterCounts[bestT1] =
          setterCounts[bestT1] - (p1.isSetter ? 1 : 0) + (p2.isSetter ? 1 : 0);
      setterCounts[bestT2] =
          setterCounts[bestT2] - (p2.isSetter ? 1 : 0) + (p1.isSetter ? 1 : 0);

      teamStrengths[bestT1] = teamStrengths[bestT1] - p1.rating + p2.rating;
      teamStrengths[bestT2] = teamStrengths[bestT2] - p2.rating + p1.rating;
    } else {
      break;
    }
  }

  final finalTeams = List<List<String>>.unmodifiable(
    teams.map((t) => List<String>.unmodifiable(t.map((p) => p.id))),
  );
  final finalStrengths = List<double>.unmodifiable(
    teams.map((t) => t.fold<double>(0.0, (acc, p) => acc + p.rating)),
  );

  return DrawResult(seed: seed, teams: finalTeams, strengths: finalStrengths);
}

/// Sorteia [playersInArrivalOrder] em times de [playersPerSide] jogadores,
/// mantendo os últimos excedentes como um time incompleto na fila.
///
/// Regras:
/// - Lança [ArgumentError] se [playersPerSide] < 1 ou se houver menos de 2 jogadores.
/// - Se `n < 2 * playersPerSide`: recorre a [drawTeams] com `teamCount: 2`.
/// - Se `n >= 2 * playersPerSide`:
///   - `full = n ~/ playersPerSide`, `rest = n % playersPerSide`.
///   - Se `rest == 0`: [drawTeams] com `teamCount: full`.
///   - Se `rest > 0`: os últimos `rest` da ordem de chegada formam o time incompleto;
///     [drawTeams] nos primeiros `full * playersPerSide` com `teamCount: full`;
///     o resultado é composto pelos times completos seguidos pelo time incompleto,
///     com suas respectivas forças calculadas.
DrawResult drawPeladaTeams(
  List<DrawPlayer> playersInArrivalOrder, {
  required int seed,
  int playersPerSide = 6,
}) {
  if (playersPerSide < 1) {
    throw ArgumentError.value(
      playersPerSide,
      'playersPerSide',
      'playersPerSide deve ser >= 1',
    );
  }
  if (playersInArrivalOrder.length < 2) {
    throw ArgumentError.value(
      playersInArrivalOrder.length,
      'playersInArrivalOrder',
      'Número de jogadores (${playersInArrivalOrder.length}) deve ser >= 2',
    );
  }
  if (seed < 0 || seed > 0xFFFFFFFF) {
    throw ArgumentError.value(
      seed,
      'seed',
      'seed deve estar entre 0 e 0xFFFFFFFF',
    );
  }

  final seenIds = <String>{};
  for (final p in playersInArrivalOrder) {
    if (!seenIds.add(p.id)) {
      throw ArgumentError.value(
        p.id,
        'playersInArrivalOrder',
        'Jogadores com id repetido: "${p.id}"',
      );
    }
  }

  final n = playersInArrivalOrder.length;
  if (n < 2 * playersPerSide) {
    return drawTeams(playersInArrivalOrder, seed: seed, teamCount: 2);
  }

  final full = n ~/ playersPerSide;
  final rest = n % playersPerSide;

  if (rest == 0) {
    return drawTeams(playersInArrivalOrder, seed: seed, teamCount: full);
  }

  final fullCount = full * playersPerSide;
  final fullPlayers = playersInArrivalOrder.sublist(0, fullCount);
  final incompletePlayers = playersInArrivalOrder.sublist(fullCount);

  final fullResult = drawTeams(fullPlayers, seed: seed, teamCount: full);
  final incompleteIds = List<String>.unmodifiable(
    incompletePlayers.map((p) => p.id),
  );
  final incompleteStrength = incompletePlayers.fold<double>(
    0.0,
    (acc, p) => acc + p.rating,
  );

  return DrawResult(
    seed: seed,
    teams: List<List<String>>.unmodifiable([
      ...fullResult.teams,
      incompleteIds,
    ]),
    strengths: List<double>.unmodifiable([
      ...fullResult.strengths,
      incompleteStrength,
    ]),
  );
}

/// Código legível do sorteio: 8 dígitos hex maiúsculos `XXXX-XXXX`.
/// Ex.: `0x4F2A91C3` → `'4F2A-91C3'`.
String seedCode(int seed) {
  if (seed < 0 || seed > 0xFFFFFFFF) {
    throw ArgumentError.value(
      seed,
      'seed',
      'seed deve estar entre 0 e 0xFFFFFFFF',
    );
  }
  final hex = seed.toRadixString(16).toUpperCase().padLeft(8, '0');
  return '${hex.substring(0, 4)}-${hex.substring(4)}';
}

/// Inverso de [seedCode]; aceita minúsculas e com ou sem hífen.
/// Lança [FormatException] se inválido.
int parseSeedCode(String code) {
  final clean = code.trim();
  if (!RegExp(r'^[0-9a-fA-F]{4}-?[0-9a-fA-F]{4}$').hasMatch(clean)) {
    throw FormatException('Código de sorteio inválido: $code');
  }
  return int.parse(clean.replaceAll('-', ''), radix: 16);
}

/// Ordem em cobra das escolhas dos capitães entre 2 times:
/// `['A', 'B', 'B', 'A', 'A', 'B', …]` com [picks] itens,
/// começando por [first] (`'A'` ou `'B'`).
List<String> snakeOrder(int picks, {String first = 'A'}) {
  if (picks < 0) {
    throw ArgumentError.value(picks, 'picks', 'picks deve ser >= 0');
  }
  if (first != 'A' && first != 'B') {
    throw ArgumentError.value(first, 'first', 'first deve ser "A" ou "B"');
  }
  if (picks == 0) return const [];
  final second = first == 'A' ? 'B' : 'A';
  final result = List<String>.generate(picks, (i) {
    final rem = i % 4;
    return (rem == 0 || rem == 3) ? first : second;
  });
  return List.unmodifiable(result);
}
