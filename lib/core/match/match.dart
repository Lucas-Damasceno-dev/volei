/// Placar como projeção de um log de eventos (event sourcing).
///
/// O log é a fonte da verdade; placar, saque e rotação são recalculados do
/// zero a cada chamada de [projectMatch]. Isso permite desfazer, remover e
/// corrigir qualquer rali (docs/PLANO.md, "Placar — correções e interrupções").
///
/// Regras de projeção:
/// - Set termina quando um time atinge os pontos do set com vantagem mínima
///   ([MatchRules.minLead]); o set decisivo (número `setsToWin * 2 - 1`) usa
///   [MatchRules.tieBreakPoints].
/// - Quem vence o rali saca o próximo. Quem vence o rali **recebendo**
///   (side-out) avança a própria rotação (1→2…6→1).
/// - Cada set novo zera o placar do set e as rotações (volta a 1); o primeiro
///   saque alterna a cada set, começando por `firstServer` no set 1.
/// - [ScoreAdjusted] muda só pontos do set atual (nunca abaixo de 0) e pode
///   encerrar o set; não muda saque nem rotação.
/// - [RallyRemoved]/[RallyCorrected] apontam um [RallyWon] por `seq`; alvo
///   inexistente ou de outro tipo é ignorado.
/// - [UndoLast] anula o evento mais recente ainda não anulado (de qualquer
///   tipo, exceto outro [UndoLast]); vários seguidos anulam vários.
/// - Eventos depois do fim da partida são ignorados.
///
/// Domínio puro: sem dependência de Flutter.
library;

enum Side { home, away }

class MatchRules {
  const MatchRules({
    this.setsToWin = 3,
    this.pointsPerSet = 25,
    this.tieBreakPoints = 15,
    this.minLead = 2,
  });

  final int setsToWin;
  final int pointsPerSet;
  final int tieBreakPoints;
  final int minLead;
}

/// Evento do log. `seq` é único e crescente dentro da partida.
sealed class MatchEvent {
  const MatchEvent(this.seq);
  final int seq;
}

final class RallyWon extends MatchEvent {
  const RallyWon(super.seq, this.winner);
  final Side winner;
}

final class RallyCorrected extends MatchEvent {
  const RallyCorrected(
    super.seq, {
    required this.targetSeq,
    required this.winner,
  });
  final int targetSeq;
  final Side winner;
}

final class RallyRemoved extends MatchEvent {
  const RallyRemoved(super.seq, {required this.targetSeq});
  final int targetSeq;
}

final class ScoreAdjusted extends MatchEvent {
  const ScoreAdjusted(super.seq, {required this.side, required this.delta});
  final Side side;
  final int delta;
}

final class UndoLast extends MatchEvent {
  const UndoLast(super.seq);
}

class SetScore {
  const SetScore(this.home, this.away);
  final int home;
  final int away;

  @override
  bool operator ==(Object other) =>
      other is SetScore && other.home == home && other.away == away;

  @override
  int get hashCode => Object.hash(home, away);

  @override
  String toString() => '$home-$away';
}

class MatchScore {
  const MatchScore({
    required this.sets,
    required this.home,
    required this.away,
    required this.serving,
    required this.rotationHome,
    required this.rotationAway,
    this.winner,
  });

  /// Sets encerrados, em ordem.
  final List<SetScore> sets;

  /// Pontos do set atual.
  final int home;
  final int away;

  /// Quem saca o próximo rali.
  final Side serving;

  /// Rotação atual de cada time (1..6).
  final int rotationHome;
  final int rotationAway;

  /// Vencedor da partida, ou `null` se em andamento.
  final Side? winner;

  bool get finished => winner != null;
  int get setsHome => sets.where((s) => s.home > s.away).length;
  int get setsAway => sets.where((s) => s.away > s.home).length;
}

/// Projeta o placar a partir do [log].
MatchScore projectMatch(
  List<MatchEvent> log, {
  MatchRules rules = const MatchRules(),
  Side firstServer = Side.home,
}) {
  throw UnimplementedError();
}
