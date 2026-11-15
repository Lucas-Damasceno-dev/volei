import 'package:flutter/foundation.dart';

import '../../core/rotation/rotation.dart';

/// Sistemas táticos de jogo suportados no app.
enum RotationSystem {
  v5_1('5-1'),
  v6_2('6-2'),
  v4_2('4-2');

  const RotationSystem(this.label);
  final String label;
}

/// Definição de jogador num elenco tático inicial.
@immutable
class PlayerFixture {
  const PlayerFixture({required this.role, required this.name});

  final String role;
  final String name;
}

/// Estado calculado de um jogador na quadra para a rotação ativa.
@immutable
class PlayerOnCourt {
  const PlayerOnCourt({
    required this.id,
    required this.name,
    required this.role,
    required this.zone,
    required this.position,
    required this.isLibero,
  });

  final int id;
  final String name;
  final String role;
  final int zone;
  final CourtPos position;
  final bool isLibero;
}

/// Trilha de deslocamento da posição-base (saque) para a de recepção.
@immutable
class Trail {
  const Trail({required this.start, required this.end});

  final CourtPos start;
  final CourtPos end;

  @override
  bool operator ==(Object other) =>
      other is Trail &&
      other.start.x == start.x &&
      other.start.y == start.y &&
      other.end.x == end.x &&
      other.end.y == end.y;

  @override
  int get hashCode => Object.hash(start.x, start.y, end.x, end.y);
}

/// Estado completo da tela de Rotação.
@immutable
class RotationState {
  const RotationState({
    required this.rotation,
    required this.system,
    required this.phase,
    required this.players,
    required this.trails,
    required this.overlapFaults,
    required this.sideOutPercentages,
  });

  final int rotation;
  final RotationSystem system;
  final Phase phase;
  final List<PlayerOnCourt> players;
  final List<Trail> trails;
  final List<OverlapFault> overlapFaults;
  final List<int> sideOutPercentages;

  bool get isLegal => overlapFaults.isEmpty;
  int get currentSideOut => sideOutPercentages[rotation - 1];
  bool get isWeak => currentSideOut < 50;

  RotationState copyWith({
    int? rotation,
    RotationSystem? system,
    Phase? phase,
    List<PlayerOnCourt>? players,
    List<Trail>? trails,
    List<OverlapFault>? overlapFaults,
    List<int>? sideOutPercentages,
  }) {
    return RotationState(
      rotation: rotation ?? this.rotation,
      system: system ?? this.system,
      phase: phase ?? this.phase,
      players: players ?? this.players,
      trails: trails ?? this.trails,
      overlapFaults: overlapFaults ?? this.overlapFaults,
      sideOutPercentages: sideOutPercentages ?? this.sideOutPercentages,
    );
  }
}
