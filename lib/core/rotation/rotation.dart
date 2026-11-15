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
  if (byZone.length != 6) {
    throw ArgumentError.value(
      byZone.length,
      'byZone',
      'Deve conter exatamente 6 posições.',
    );
  }
  return List<T>.unmodifiable([
    byZone[1],
    byZone[2],
    byZone[3],
    byZone[4],
    byZone[5],
    byZone[0],
  ]);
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
  for (var zone = 1; zone <= 6; zone++) {
    if (!byZone.containsKey(zone)) {
      throw ArgumentError.value(
        zone,
        'byZone',
        'Falta a posição da zona $zone.',
      );
    }
  }

  final p1 = byZone[1]!;
  final p2 = byZone[2]!;
  final p3 = byZone[3]!;
  final p4 = byZone[4]!;
  final p5 = byZone[5]!;
  final p6 = byZone[6]!;

  final faults = <OverlapFault>[];

  // Frente/fundo: cada jogador de rede mais perto da rede (menor y) que o seu par do fundo
  // Ordem: (4,5), (3,6), (2,1)
  if (p4.y >= p5.y) faults.add(const OverlapFault(4, 5));
  if (p3.y >= p6.y) faults.add(const OverlapFault(3, 6));
  if (p2.y >= p1.y) faults.add(const OverlapFault(2, 1));

  // Laterais: x cresce da esquerda para a direita (menor x = mais à esquerda)
  // Ordem: (4,3), (3,2), (5,6), (6,1)
  if (p4.x >= p3.x) faults.add(const OverlapFault(4, 3));
  if (p3.x >= p2.x) faults.add(const OverlapFault(3, 2));
  if (p5.x >= p6.x) faults.add(const OverlapFault(5, 6));
  if (p6.x >= p1.x) faults.add(const OverlapFault(6, 1));

  return List<OverlapFault>.unmodifiable(faults);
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
  if (byZone.length != 6) {
    throw ArgumentError.value(
      byZone.length,
      'byZone',
      'Deve conter exatamente 6 posições.',
    );
  }

  final result = List<String>.of(byZone);

  // Zona 1 (índice 0): só substitui em Phase.receive
  if (phase == Phase.receive && middles.contains(result[0])) {
    result[0] = libero;
  }

  // Zonas 5 e 6 (índices 4 e 5): sempre substitui se for central
  if (middles.contains(result[4])) {
    result[4] = libero;
  }
  if (middles.contains(result[5])) {
    result[5] = libero;
  }

  return List<String>.unmodifiable(result);
}
