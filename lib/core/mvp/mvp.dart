/// MVP pós-jogo: eleito automaticamente a partir dos toques de scout.
///
/// Pontuação por toque (qualidade DataVolley `#`, `+`, `!`, `-`, `=`):
/// - ataque, saque e bloqueio `#` (ponto direto): +3; `=` (erro): −2;
///   ataque/saque `+`: +0,5;
/// - recepção, defesa e levantamento `#`: +1; `+`: +0,5; `=`: −2.
///
/// Quem joga no time vencedor ganha [winnerBonus]. Desempate: mais pontos
/// diretos, depois menos erros, depois `playerId` (determinístico).
///
/// Domínio puro: sem dependência de Flutter.
library;

import '../match/match.dart';

const double winnerBonus = 2;

const _scoringSkills = {'attack', 'serve', 'block'};

class MvpResult {
  const MvpResult({
    required this.playerId,
    required this.playerName,
    required this.score,
    required this.points,
    required this.errors,
  });

  final String playerId;
  final String playerName;
  final double score;

  /// Pontos diretos: ataques, aces e bloqueios `#`.
  final int points;
  final int errors;
}

class _Tally {
  String name = '';
  double score = 0;
  int points = 0;
  int errors = 0;
}

double _touchValue(RallyTouchRecord t) {
  final scoring = _scoringSkills.contains(t.skill);
  return switch (t.quality) {
    '#' => scoring ? 3 : 1,
    '+' => 0.5,
    '=' => -2,
    _ => 0,
  };
}

/// Elege o MVP da partida. Retorna `null` sem toques atribuídos a jogadores.
///
/// [winnerIds] são os ids dos jogadores do time vencedor (recebem bônus).
MvpResult? electMvp(List<MatchEvent> log, {Set<String> winnerIds = const {}}) {
  final tallies = <String, _Tally>{};
  for (final rally in effectiveRallies(log)) {
    for (final t in rally.touches) {
      if (t.playerId.isEmpty) continue;
      final tally = tallies.putIfAbsent(t.playerId, _Tally.new);
      if (t.playerName.isNotEmpty) tally.name = t.playerName;
      tally.score += _touchValue(t);
      if (t.quality == '#' && _scoringSkills.contains(t.skill)) {
        tally.points++;
      }
      if (t.quality == '=') tally.errors++;
    }
  }
  if (tallies.isEmpty) return null;

  for (final id in winnerIds) {
    tallies[id]?.score += winnerBonus;
  }

  final ranked = tallies.entries.toList()
    ..sort((a, b) {
      final byScore = b.value.score.compareTo(a.value.score);
      if (byScore != 0) return byScore;
      final byPoints = b.value.points.compareTo(a.value.points);
      if (byPoints != 0) return byPoints;
      final byErrors = a.value.errors.compareTo(b.value.errors);
      if (byErrors != 0) return byErrors;
      return a.key.compareTo(b.key);
    });

  final best = ranked.first;
  return MvpResult(
    playerId: best.key,
    playerName: best.value.name,
    score: best.value.score,
    points: best.value.points,
    errors: best.value.errors,
  );
}
