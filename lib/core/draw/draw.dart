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
    throw UnimplementedError();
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
  throw UnimplementedError();
}

/// Código legível do sorteio: 8 dígitos hex maiúsculos `XXXX-XXXX`.
/// Ex.: `0x4F2A91C3` → `'4F2A-91C3'`.
String seedCode(int seed) {
  throw UnimplementedError();
}

/// Inverso de [seedCode]; aceita minúsculas e com ou sem hífen.
/// Lança [FormatException] se inválido.
int parseSeedCode(String code) {
  throw UnimplementedError();
}

/// Ordem em cobra das escolhas dos capitães entre 2 times:
/// `['A', 'B', 'B', 'A', 'A', 'B', …]` com [picks] itens,
/// começando por [first] (`'A'` ou `'B'`).
List<String> snakeOrder(int picks, {String first = 'A'}) {
  throw UnimplementedError();
}
