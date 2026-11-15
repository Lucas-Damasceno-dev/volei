import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/rotation/rotation.dart';
import 'fixtures.dart';
import 'models.dart';

/// Notifier que controla o estado da rotação de quadra.
class RotationNotifier extends Notifier<RotationState> {
  @override
  RotationState build() {
    return _computeState(
      rotation: 4,
      system: RotationSystem.v5_1,
      phase: Phase.receive,
      sideOutPercentages: defaultSideOutPercentages,
    );
  }

  void setRotation(int rot) {
    if (rot < 1 || rot > 6 || rot == state.rotation) return;
    state = _computeState(
      rotation: rot,
      system: state.system,
      phase: state.phase,
      sideOutPercentages: state.sideOutPercentages,
    );
  }

  void setSystem(RotationSystem system) {
    if (system == state.system) return;
    state = _computeState(
      rotation: state.rotation,
      system: system,
      phase: state.phase,
      sideOutPercentages: state.sideOutPercentages,
    );
  }

  void setPhase(Phase phase) {
    if (phase == state.phase) return;
    state = _computeState(
      rotation: state.rotation,
      system: state.system,
      phase: phase,
      sideOutPercentages: state.sideOutPercentages,
    );
  }

  void rotate() {
    final nextRot = (state.rotation % 6) + 1;
    setRotation(nextRot);
  }

  static RotationState _computeState({
    required int rotation,
    required RotationSystem system,
    required Phase phase,
    required List<int> sideOutPercentages,
  }) {
    final roster = rosterFixtures[system]!;

    // Gira o time no sentido horário (rot - 1) vezes a partir de R1
    var byZone = List<PlayerFixture>.of(roster);
    for (var r = 1; r < rotation; r++) {
      byZone = rotateClockwise(byZone);
    }

    // Aplica regra de líbero do core/rotation
    final zoneNames = byZone.map((p) => p.name).toList();
    final withLibero = applyLibero(
      zoneNames,
      middles: middleNames,
      libero: liberoName,
      phase: phase,
    );

    // Mapeamento de posições para zonas 1..6
    final zonePositions = <int, CourtPos>{};
    for (var z = 1; z <= 6; z++) {
      zonePositions[z] = phase == Phase.serve
          ? basePositions[z]!
          : receivePositions[z]!;
    }

    // Verificação de sobreposição usando regra 7.4 do core/rotation
    final faults = overlapFaults(zonePositions);

    // Mapeia cada jogador original pelo seu índice no elenco base
    final players = <PlayerOnCourt>[];
    for (var i = 0; i < roster.length; i++) {
      final playerFixture = roster[i];
      final zoneIndex = byZone.indexWhere((p) => p.name == playerFixture.name);
      final zone = zoneIndex + 1;
      final isLibero = withLibero[zoneIndex] == liberoName;
      final name = isLibero ? liberoName : playerFixture.name;
      final role = isLibero ? 'L' : playerFixture.role;

      players.add(
        PlayerOnCourt(
          id: i,
          name: name,
          role: role,
          zone: zone,
          position: zonePositions[zone]!,
          isLibero: isLibero,
        ),
      );
    }

    // Trilhas de deslocamento (apenas na fase de recepção)
    final trails = <Trail>[];
    if (phase == Phase.receive) {
      for (var z = 1; z <= 6; z++) {
        final start = basePositions[z]!;
        final end = receivePositions[z]!;
        if (start.x != end.x || start.y != end.y) {
          trails.add(Trail(start: start, end: end));
        }
      }
    }

    return RotationState(
      rotation: rotation,
      system: system,
      phase: phase,
      players: players,
      trails: trails,
      overlapFaults: faults,
      sideOutPercentages: sideOutPercentages,
    );
  }
}

/// Provider global de estado da tela de rotação.
final rotationProvider = NotifierProvider<RotationNotifier, RotationState>(
  RotationNotifier.new,
);
