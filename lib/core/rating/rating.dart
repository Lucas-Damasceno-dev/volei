/// Notas dos jogadores: nota manual ⊕ scout, e Elo por resultado.
///
/// docs/PLANO.md, "Rating e equilíbrio":
/// - Nota final por fundamento = `manual·(1−w) + scout·w`, com
///   `w = n / (n + k)`, `n` = ações com scout e `k` por fundamento.
/// - Nota do scout vem da **eficiência**: `(# + '+' − '-' − '=') / total`,
///   convertida para 1..5 por `3 + 2·eficiência`.
/// - Elo por jogador, atualizado pelo resultado do time contra a média do
///   time adversário; K maior para quem tem poucos jogos.
///
/// Domínio puro: sem dependência de Flutter.
library;

import 'dart:math' as math;

enum Skill { serve, reception, set, attack, block, dig }

/// `k` por fundamento: fundamentos raros (bloqueio) confiam no scout mais cedo.
const Map<Skill, int> kBySkill = {
  Skill.serve: 30,
  Skill.reception: 60,
  Skill.set: 40,
  Skill.attack: 40,
  Skill.block: 15,
  Skill.dig: 40,
};

/// Contagem de ações por qualidade (`#`, `+`, `!`, `-`, `=`).
class QualityCounts {
  const QualityCounts({
    this.perfect = 0,
    this.good = 0,
    this.fair = 0,
    this.poor = 0,
    this.error = 0,
  });
  final int perfect;
  final int good;
  final int fair;
  final int poor;
  final int error;

  int get total => perfect + good + fair + poor + error;
}

/// Nota 1..5 a partir das ações; `null` se não houver ações.
double? scoutRating(QualityCounts c) {
  if (c.total == 0) return null;
  final efficiency = (c.perfect + c.good - c.poor - c.error) / c.total;
  return (3.0 + 2.0 * efficiency).clamp(1.0, 5.0);
}

/// Mistura nota manual e scout; resultado limitado a 1..5.
///
/// Sem scout (`scout == null` ou `actions == 0`) devolve a manual.
/// Lança [ArgumentError] se `actions < 0` ou `k <= 0`.
double blendRating({
  required double manual,
  required double? scout,
  required int actions,
  required int k,
}) {
  if (actions < 0) {
    throw ArgumentError.value(
      actions,
      'actions',
      'actions não pode ser negativo',
    );
  }
  if (k <= 0) {
    throw ArgumentError.value(k, 'k', 'k deve ser maior que zero');
  }
  if (scout == null || actions == 0) {
    return manual.clamp(1.0, 5.0);
  }
  final w = actions / (actions + k);
  final blended = manual * (1.0 - w) + scout * w;
  return blended.clamp(1.0, 5.0);
}

/// Chance (0..1) de um time com Elo médio [a] vencer um com Elo médio [b]:
/// `1 / (1 + 10^((b − a) / 400))`.
double expectedScore(double a, double b) {
  return 1.0 / (1.0 + math.pow(10.0, (b - a) / 400.0));
}

/// Chance de vitória do time [a] contra o time [b] (médias dos Elos).
/// Lança [ArgumentError] se algum time estiver vazio.
double winProbability(List<double> a, List<double> b) {
  if (a.isEmpty) {
    throw ArgumentError.value(a, 'a', 'Time não pode ser vazio');
  }
  if (b.isEmpty) {
    throw ArgumentError.value(b, 'b', 'Time não pode ser vazio');
  }
  final meanA = a.reduce((sum, elo) => sum + elo) / a.length;
  final meanB = b.reduce((sum, elo) => sum + elo) / b.length;
  return expectedScore(meanA, meanB);
}

/// K do jogador: 40 com menos de 10 jogos, 24 a partir disso.
int kFactor(int gamesPlayed) {
  return gamesPlayed < 10 ? 40 : 24;
}

/// Novos Elos após uma partida.
///
/// Para cada jogador: `elo + K(jogos)·(S − E)`, onde `S` = 1 (venceu) ou 0 e
/// `E` = [expectedScore] da média do próprio time contra a média do outro.
/// Listas de jogos têm o mesmo tamanho dos times.
/// Lança [ArgumentError] em times vazios ou tamanhos incompatíveis.
({List<double> a, List<double> b}) updateElo({
  required List<double> a,
  required List<double> b,
  required bool aWon,
  required List<int> gamesA,
  required List<int> gamesB,
}) {
  if (a.isEmpty || b.isEmpty) {
    throw ArgumentError('Times não podem ser vazios.');
  }
  if (a.length != gamesA.length || b.length != gamesB.length) {
    throw ArgumentError('Tamanho da lista de jogos incompatível com o time.');
  }
  final meanA = a.reduce((sum, elo) => sum + elo) / a.length;
  final meanB = b.reduce((sum, elo) => sum + elo) / b.length;
  final expA = expectedScore(meanA, meanB);
  final expB = expectedScore(meanB, meanA);
  final sA = aWon ? 1.0 : 0.0;
  final sB = aWon ? 0.0 : 1.0;

  final newA = List<double>.generate(
    a.length,
    (i) => a[i] + kFactor(gamesA[i]) * (sA - expA),
  );
  final newB = List<double>.generate(
    b.length,
    (i) => b[i] + kFactor(gamesB[i]) * (sB - expB),
  );

  return (
    a: List<double>.unmodifiable(newA),
    b: List<double>.unmodifiable(newB),
  );
}
