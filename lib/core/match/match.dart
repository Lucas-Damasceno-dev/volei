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
    this.id,
    this.setsToWin = 3,
    this.pointsPerSet = 25,
    this.tieBreakPoints = 15,
    this.minLead = 2,
    this.playersPerSide = 6,
    this.libero = true,
    this.rotation = true,
    this.capPoints,
  });

  /// Identificador estável do preset (se derivado de um preset).
  final String? id;

  /// Quantidade de sets necessários para vencer a partida.
  final int setsToWin;

  /// Pontuação alvo para sets regulares.
  final int pointsPerSet;

  /// Pontuação alvo para o set desempate (tie-break).
  final int tieBreakPoints;

  /// Diferença mínima de pontos necessária para vencer o set.
  final int minLead;

  /// Quantidade de jogadores em quadra por lado.
  final int playersPerSide;

  /// Indica se a regra permite uso de líbero.
  final bool libero;

  /// Indica se há rotação de posições a cada side-out.
  final bool rotation;

  /// Teto opcional de pontos (o set encerra ao atingir o cap mesmo sem minLead).
  final int? capPoints;

  /// Rótulo-chave estável para identificação/i18n.
  String? get labelKey => id;

  static const official6x6 = MatchRules(
    id: 'official6x6',
    setsToWin: 3,
    pointsPerSet: 25,
    tieBreakPoints: 15,
    minLead: 2,
    playersPerSide: 6,
    libero: true,
    rotation: true,
  );

  static const pelada25 = MatchRules(
    id: 'pelada25',
    setsToWin: 1,
    pointsPerSet: 25,
    tieBreakPoints: 15,
    minLead: 2,
    playersPerSide: 6,
    libero: true,
    rotation: true,
  );

  static const pelada21 = MatchRules(
    id: 'pelada21',
    setsToWin: 1,
    pointsPerSet: 21,
    tieBreakPoints: 15,
    minLead: 2,
    playersPerSide: 6,
    libero: true,
    rotation: true,
  );

  static const pelada15 = MatchRules(
    id: 'pelada15',
    setsToWin: 1,
    pointsPerSet: 15,
    tieBreakPoints: 15,
    minLead: 2,
    playersPerSide: 6,
    libero: true,
    rotation: true,
    capPoints: 17,
  );

  static const quarteto4x4 = MatchRules(
    id: 'quarteto4x4',
    setsToWin: 1,
    pointsPerSet: 21,
    tieBreakPoints: 15,
    minLead: 2,
    playersPerSide: 4,
    libero: false,
    rotation: true,
  );

  static const dupla2x2 = MatchRules(
    id: 'dupla2x2',
    setsToWin: 2,
    pointsPerSet: 21,
    tieBreakPoints: 15,
    minLead: 2,
    playersPerSide: 2,
    libero: false,
    rotation: false,
  );

  static const List<MatchRules> presets = [
    official6x6,
    pelada25,
    pelada21,
    pelada15,
    quarteto4x4,
    dupla2x2,
  ];

  static MatchRules? byId(String id) {
    for (final preset in presets) {
      if (preset.id == id) return preset;
    }
    return null;
  }

  Map<String, dynamic> toJson() => {
    if (id != null) 'id': id,
    'setsToWin': setsToWin,
    'pointsPerSet': pointsPerSet,
    'tieBreakPoints': tieBreakPoints,
    'minLead': minLead,
    'playersPerSide': playersPerSide,
    'libero': libero,
    'rotation': rotation,
    if (capPoints != null) 'capPoints': capPoints,
  };

  factory MatchRules.fromJson(Map<String, dynamic> json) {
    return MatchRules(
      id: json['id'] as String?,
      setsToWin: (json['setsToWin'] as num?)?.toInt() ?? 3,
      pointsPerSet: (json['pointsPerSet'] as num?)?.toInt() ?? 25,
      tieBreakPoints: (json['tieBreakPoints'] as num?)?.toInt() ?? 15,
      minLead: (json['minLead'] as num?)?.toInt() ?? 2,
      playersPerSide: (json['playersPerSide'] as num?)?.toInt() ?? 6,
      libero: json['libero'] as bool? ?? true,
      rotation: json['rotation'] as bool? ?? true,
      capPoints: (json['capPoints'] as num?)?.toInt(),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MatchRules &&
          other.id == id &&
          other.setsToWin == setsToWin &&
          other.pointsPerSet == pointsPerSet &&
          other.tieBreakPoints == tieBreakPoints &&
          other.minLead == minLead &&
          other.playersPerSide == playersPerSide &&
          other.libero == libero &&
          other.rotation == rotation &&
          other.capPoints == capPoints;

  @override
  int get hashCode => Object.hash(
    id,
    setsToWin,
    pointsPerSet,
    tieBreakPoints,
    minLead,
    playersPerSide,
    libero,
    rotation,
    capPoints,
  );
}

/// Constantes canônicas e predicados centralizados para o ciclo de vida da partida.
abstract final class MatchStatus {
  static const String inProgress = 'em_andamento';
  static const String paused = 'pausada';
  static const String finished = 'finalizada';
  static const String saved = 'salva';
  static const String cancelled = 'anulada';

  /// Indica partida aberta em quadra (em andamento ou pausada), tolerando legado.
  static bool isActive(String status) {
    final s = status.trim().toLowerCase();
    return s == inProgress ||
        s == paused ||
        s == 'ativa' ||
        s == 'active' ||
        s == 'ao vivo';
  }

  /// Indica encerramento válido com resultado esportivo (não anulada/salva/pausada).
  static bool isFinishedWithResult(String status) {
    final s = status.trim().toLowerCase();
    if (s == cancelled ||
        s == 'cancelled' ||
        s == 'void' ||
        s == saved ||
        s == 'saved' ||
        s == paused ||
        s == 'paused') {
      return false;
    }
    return s == finished ||
        s == 'encerrada' ||
        s == 'finished' ||
        s == 'ended' ||
        s == 'concluida' ||
        s == 'concluída';
  }

  /// Indica partida não-ativa que não está mais em curso (finalizada ou salva).
  static bool isEndedOrSaved(String status) {
    final s = status.trim().toLowerCase();
    return isFinishedWithResult(s) || s == saved || s == 'saved';
  }
}

/// Registro imutável de um toque dentro de um rali para analytics e scout.
class RallyTouchRecord {
  const RallyTouchRecord({
    this.playerId = '',
    this.playerName = '',
    required this.skill,
    required this.quality,
    this.zone,
  });

  final String playerId;
  final String playerName;

  /// Código estável do fundamento: `serve`, `reception`, `set`, `attack`, `block`, `dig`.
  final String skill;

  /// Qualidade no padrão DataVolley: `#`, `+`, `!`, `-`, `=`.
  final String quality;

  /// Zona de quadra (1..6), opcional.
  final int? zone;

  Map<String, dynamic> toJson() => {
    if (playerId.isNotEmpty) 'playerId': playerId,
    if (playerName.isNotEmpty) 'playerName': playerName,
    'skill': skill,
    'quality': quality,
    if (zone != null) 'zone': zone,
  };

  factory RallyTouchRecord.fromJson(Map<String, dynamic> json) {
    return RallyTouchRecord(
      playerId: json['playerId']?.toString() ?? '',
      playerName: json['playerName']?.toString() ?? '',
      skill: json['skill']?.toString() ?? '',
      quality: json['quality']?.toString() ?? '',
      zone: (json['zone'] as num?)?.toInt(),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RallyTouchRecord &&
          other.playerId == playerId &&
          other.playerName == playerName &&
          other.skill == skill &&
          other.quality == quality &&
          other.zone == zone;

  @override
  int get hashCode => Object.hash(playerId, playerName, skill, quality, zone);
}

/// Evento do log. `seq` é único e crescente dentro da partida.
sealed class MatchEvent {
  const MatchEvent(this.seq);
  final int seq;
}

final class RallyWon extends MatchEvent {
  const RallyWon(super.seq, this.winner, {this.touches = const []});
  final Side winner;
  final List<RallyTouchRecord> touches;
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

  /// Vencedor; se encerrada antes do fim, quem lidera em sets e depois em
  /// pontos. `null` em empate.
  Side? get leader {
    if (winner != null) return winner;
    if (setsHome != setsAway) {
      return setsHome > setsAway ? Side.home : Side.away;
    }
    if (home != away) return home > away ? Side.home : Side.away;
    return null;
  }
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
    final isDecisiveSet =
        rules.setsToWin > 1 && setNumber == (rules.setsToWin * 2 - 1);
    return isDecisiveSet ? rules.tieBreakPoints : rules.pointsPerSet;
  }

  bool isSetOver(int h, int a, int target) {
    if (rules.capPoints != null) {
      if (h >= rules.capPoints! && h > a) return true;
      if (a >= rules.capPoints! && a > h) return true;
    }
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
        if (rules.rotation) {
          if (event.winner == Side.home) {
            rotationHome = _nextRotation(rotationHome, rules.playersPerSide);
          } else {
            rotationAway = _nextRotation(rotationAway, rules.playersPerSide);
          }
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

/// Ralis efetivos do log, em ordem de `seq`: aplica [UndoLast], descarta
/// [RallyRemoved] e troca o vencedor por [RallyCorrected], preservando os
/// toques de scout de cada rali.
List<RallyWon> effectiveRallies(List<MatchEvent> log) {
  final sorted = List<MatchEvent>.of(log)
    ..sort((a, b) => a.seq.compareTo(b.seq));
  final active = <MatchEvent>[];
  for (final e in sorted) {
    if (e is UndoLast) {
      if (active.isNotEmpty) active.removeLast();
    } else {
      active.add(e);
    }
  }
  final removed = <int>{
    for (final e in active.whereType<RallyRemoved>()) e.targetSeq,
  };
  final corrections = <int, Side>{
    for (final e in active.whereType<RallyCorrected>()) e.targetSeq: e.winner,
  };
  return [
    for (final e in active)
      if (e is RallyWon && !removed.contains(e.seq))
        RallyWon(e.seq, corrections[e.seq] ?? e.winner, touches: e.touches),
  ];
}

Side _other(Side side) => side == Side.home ? Side.away : Side.home;

int _nextRotation(int r, [int max = 6]) =>
    max > 0 ? (r % max) + 1 : (r % 6) + 1;
