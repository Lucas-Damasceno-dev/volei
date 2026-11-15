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

import 'dart:math' as math;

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
  final sortedLog = List<MatchEvent>.of(log)
    ..sort((a, b) => a.seq.compareTo(b.seq));

  // 1. Resolve UndoLast removendo o evento mais recente ainda ativo.
  final activeEvents = <MatchEvent>[];
  for (final event in sortedLog) {
    if (event is UndoLast) {
      if (activeEvents.isNotEmpty) {
        activeEvents.removeLast();
      }
    } else {
      activeEvents.add(event);
    }
  }

  // 2. Aplica RallyCorrected / RallyRemoved sobre os RallyWon alvo.
  final rallies = <int, RallyWon>{};
  for (final event in activeEvents) {
    if (event is RallyWon) {
      rallies[event.seq] = event;
    }
  }

  for (final event in activeEvents) {
    if (event is RallyCorrected) {
      final target = rallies[event.targetSeq];
      if (target != null) {
        rallies[event.targetSeq] = RallyWon(target.seq, event.winner);
      }
    } else if (event is RallyRemoved) {
      rallies.remove(event.targetSeq);
    }
  }

  final effectiveEvents = <MatchEvent>[];
  for (final event in activeEvents) {
    if (event is RallyWon) {
      final effective = rallies[event.seq];
      if (effective != null) {
        effectiveEvents.add(effective);
      }
    } else if (event is ScoreAdjusted) {
      effectiveEvents.add(event);
    }
  }

  // 3. Replay calculando pontos, sets, saque e rotações.
  final sets = <SetScore>[];
  var home = 0;
  var away = 0;
  var serving = firstServer;
  var rotationHome = 1;
  var rotationAway = 1;
  Side? winner;

  Side nextServerForSet(int setNumber) {
    return (setNumber % 2 == 1) ? firstServer : _other(firstServer);
  }

  int targetPointsForSet(int setNumber) {
    final decisiveSet = rules.setsToWin * 2 - 1;
    return setNumber == decisiveSet ? rules.tieBreakPoints : rules.pointsPerSet;
  }

  bool isSetOver(int h, int a, int target) {
    if (h >= target && (h - a) >= rules.minLead) return true;
    if (a >= target && (a - h) >= rules.minLead) return true;
    return false;
  }

  void checkAndHandleSetOver() {
    final target = targetPointsForSet(sets.length + 1);
    if (!isSetOver(home, away, target)) return;

    sets.add(SetScore(home, away));
    home = 0;
    away = 0;
    rotationHome = 1;
    rotationAway = 1;

    final setsHomeWon = sets.where((s) => s.home > s.away).length;
    final setsAwayWon = sets.where((s) => s.away > s.home).length;

    if (setsHomeWon >= rules.setsToWin) {
      winner = Side.home;
    } else if (setsAwayWon >= rules.setsToWin) {
      winner = Side.away;
    } else {
      serving = nextServerForSet(sets.length + 1);
    }
  }

  for (final event in effectiveEvents) {
    // 4. Ignora eventos após o fim da partida.
    if (winner != null) break;

    if (event is RallyWon) {
      if (event.winner == Side.home) {
        home++;
      } else {
        away++;
      }

      if (event.winner != serving) {
        serving = event.winner;
        if (event.winner == Side.home) {
          rotationHome = _nextRotation(rotationHome);
        } else {
          rotationAway = _nextRotation(rotationAway);
        }
      }

      checkAndHandleSetOver();
    } else if (event is ScoreAdjusted) {
      if (event.side == Side.home) {
        home = math.max(0, home + event.delta);
      } else {
        away = math.max(0, away + event.delta);
      }

      checkAndHandleSetOver();
    }
  }

  return MatchScore(
    sets: List.unmodifiable(sets),
    home: home,
    away: away,
    serving: serving,
    rotationHome: rotationHome,
    rotationAway: rotationAway,
    winner: winner,
  );
}

Side _other(Side side) => side == Side.home ? Side.away : Side.home;

int _nextRotation(int r) => (r % 6) + 1;
