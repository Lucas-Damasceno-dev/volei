/// Rotação de quadra (6x6), líbero e sobreposição (FIVB, regra 7).
///
/// Convenções:
/// - Listas "por zona" têm 6 itens: índice 0 = zona 1, …, índice 5 = zona 6.
///   Zonas de rede: 4 (esquerda), 3 (meio), 2 (direita).
///   Zonas de fundo: 5 (esquerda), 6 (meio), 1 (direita).
/// - [CourtPos]: `x` cresce da esquerda para a direita (olhando para a rede);
///   `y` é a distância até a rede (maior = mais longe).
///
/// Domínio puro: sem dependência de Flutter.
library;

/// Fase do rali para o time: sacando ou recebendo.
enum Phase { serve, receive }

/// Posição de um jogador na própria meia-quadra.
class CourtPos {
  const CourtPos(this.x, this.y);
  final double x;
  final double y;
}

/// Falta de posição entre as zonas [a] e [b].
///
/// Ordem dos pares: frente/fundo `(4,5)`, `(3,6)`, `(2,1)`;
/// laterais `(4,3)`, `(3,2)`, `(5,6)`, `(6,1)`.
class OverlapFault {
  const OverlapFault(this.a, this.b);
  final int a;
  final int b;

  @override
  bool operator ==(Object other) =>
      other is OverlapFault && other.a == a && other.b == b;

  @override
  int get hashCode => Object.hash(a, b);

  @override
  String toString() => 'OverlapFault($a, $b)';
}

/// Gira o time no sentido horário (side-out): quem estava na zona 2 vai
/// para a zona 1 (saque), quem estava na 1 vai para a 6, e assim por diante.
///
/// Lança [ArgumentError] se [byZone] não tiver 6 itens.
List<T> rotateClockwise<T>(List<T> byZone) {
  throw UnimplementedError();
}

/// Faltas de posição no momento do saque (regra 7.4).
///
/// Compara SOMENTE pares exigidos pela regra, com desigualdade estrita:
/// - cada jogador de rede mais perto da rede que o seu par do fundo:
///   `y4 < y5`, `y3 < y6`, `y2 < y1`;
/// - vizinhos laterais na mesma linha: `x4 < x3`, `x3 < x2`, `x5 < x6`, `x6 < x1`.
/// Devolve as faltas na ordem documentada em [OverlapFault] (vazio = legal).
///
/// Lança [ArgumentError] se faltar alguma das zonas 1..6.
List<OverlapFault> overlapFaults(Map<int, CourtPos> byZone) {
  throw UnimplementedError();
}

/// Aplica o líbero: substitui o central ([middles]) que estiver no fundo.
///
/// - Zonas 5 e 6: sempre substitui.
/// - Zona 1: só quando [phase] é [Phase.receive] (o líbero não saca;
///   quando o time saca, o central da zona 1 saca).
/// - Centrais na rede (zonas 2, 3, 4) nunca são substituídos.
/// Devolve uma nova lista por zona; não altera [byZone].
///
/// Lança [ArgumentError] se [byZone] não tiver 6 itens.
List<String> applyLibero(
  List<String> byZone, {
  required Set<String> middles,
  required String libero,
  required Phase phase,
}) {
  throw UnimplementedError();
}
