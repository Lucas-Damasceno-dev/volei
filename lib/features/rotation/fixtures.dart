import '../../core/rotation/rotation.dart';
import 'models.dart';

/// Elencos de exemplo para cada sistema tático (protótipo docs/design/v2/Rotacao-v2.dc.html).
const rosterFixtures = <RotationSystem, List<PlayerFixture>>{
  RotationSystem.v5_1: [
    PlayerFixture(role: 'P', name: 'Bruno'),
    PlayerFixture(role: 'Pt', name: 'Diego'),
    PlayerFixture(role: 'C', name: 'Caio'),
    PlayerFixture(role: 'O', name: 'Rafael'),
    PlayerFixture(role: 'Pt', name: 'Edu'),
    PlayerFixture(role: 'C', name: 'Marcos'),
  ],
  RotationSystem.v6_2: [
    PlayerFixture(role: 'P', name: 'Bruno'),
    PlayerFixture(role: 'Pt', name: 'Diego'),
    PlayerFixture(role: 'C', name: 'Caio'),
    PlayerFixture(role: 'P', name: 'Gui'),
    PlayerFixture(role: 'Pt', name: 'Edu'),
    PlayerFixture(role: 'C', name: 'Marcos'),
  ],
  RotationSystem.v4_2: [
    PlayerFixture(role: 'P', name: 'Bruno'),
    PlayerFixture(role: 'Pt', name: 'Diego'),
    PlayerFixture(role: 'C', name: 'Caio'),
    PlayerFixture(role: 'P', name: 'Gui'),
    PlayerFixture(role: 'Pt', name: 'Edu'),
    PlayerFixture(role: 'C', name: 'Marcos'),
  ],
};

/// Nome do líbero na fixture.
const liberoName = 'Fábio';

/// Nomes dos centrais na fixture.
const middleNames = {'Caio', 'Marcos'};

/// Porcentagens de side-out para R1 a R6 (protótipo).
const defaultSideOutPercentages = [62, 58, 55, 41, 57, 60];

/// Posições de base (saque) por zona (1..6) na quadra de 358×358 px.
const basePositions = <int, CourtPos>{
  1: CourtPos(290, 262),
  2: CourtPos(290, 70),
  3: CourtPos(179, 70),
  4: CourtPos(68, 70),
  5: CourtPos(68, 262),
  6: CourtPos(179, 262),
};

/// Posições de recepção por zona (1..6) na quadra de 358×358 px.
const receivePositions = <int, CourtPos>{
  1: CourtPos(305, 128),
  2: CourtPos(300, 62),
  3: CourtPos(190, 64),
  4: CourtPos(58, 160),
  5: CourtPos(82, 252),
  6: CourtPos(186, 238),
};
