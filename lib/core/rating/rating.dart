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
  throw UnimplementedError();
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
  throw UnimplementedError();
}

/// Chance (0..1) de um time com Elo médio [a] vencer um com Elo médio [b]:
/// `1 / (1 + 10^((b − a) / 400))`.
double expectedScore(double a, double b) {
  throw UnimplementedError();
}

/// Chance de vitória do time [a] contra o time [b] (médias dos Elos).
/// Lança [ArgumentError] se algum time estiver vazio.
double winProbability(List<double> a, List<double> b) {
  throw UnimplementedError();
}

/// K do jogador: 40 com menos de 10 jogos, 24 a partir disso.
int kFactor(int gamesPlayed) {
  throw UnimplementedError();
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
  throw UnimplementedError();
}
