import 'package:flutter/foundation.dart';

import 'strings.dart';

/// Local de treino sozinho.
@immutable
class SoloPlace {
  const SoloPlace({required this.id, required this.label});

  final String id;
  final String label;
}

const defaultSoloPlaces = <SoloPlace>[
  SoloPlace(id: 'casa', label: SoloStrings.placeHome),
  SoloPlace(id: 'parede', label: SoloStrings.placeWall),
  SoloPlace(id: 'praca', label: SoloStrings.placeSquare),
  SoloPlace(id: 'quadra', label: SoloStrings.placeCourt),
];

/// Equipamento disponível para o treino.
@immutable
class SoloGearItem {
  const SoloGearItem({required this.id, required this.label});

  final String id;
  final String label;
}

const defaultSoloGear = <SoloGearItem>[
  SoloGearItem(id: 'bola', label: SoloStrings.gearBall),
  SoloGearItem(id: 'parede', label: SoloStrings.gearWall),
  SoloGearItem(id: 'elastico', label: SoloStrings.gearElastic),
  SoloGearItem(id: 'corda', label: SoloStrings.gearRope),
  SoloGearItem(id: 'cadeira', label: SoloStrings.gearChair),
  SoloGearItem(id: 'nada', label: SoloStrings.gearNone),
];

/// Objetivo do treino solo.
@immutable
class SoloGoalItem {
  const SoloGoalItem({
    required this.id,
    required this.label,
    required this.title,
  });

  final String id;
  final String label;
  final String title;
}

const defaultSoloGoals = <SoloGoalItem>[
  SoloGoalItem(
    id: 'fund',
    label: SoloStrings.goalFundamentals,
    title: SoloStrings.sessionTitleFundamentals,
  ),
  SoloGoalItem(
    id: 'salto',
    label: SoloStrings.goalJump,
    title: SoloStrings.sessionTitleJump,
  ),
  SoloGoalItem(
    id: 'fis',
    label: SoloStrings.goalPhysical,
    title: SoloStrings.sessionTitlePhysical,
  ),
  SoloGoalItem(
    id: 'prev',
    label: SoloStrings.goalPrevention,
    title: SoloStrings.sessionTitlePrevention,
  ),
];

/// Opções de tempo de treino em minutos.
const defaultSoloTimes = <int>[10, 20, 30];

/// Exercício (drill) individual do catálogo de treino solo.
@immutable
class SoloDrill {
  const SoloDrill({
    required this.name,
    required this.how,
    required this.minutes,
    required this.needs,
    required this.goal,
    required this.impact,
  });

  final String name;
  final String how;
  final int minutes;

  /// Requisito de equipamento ('bola', 'bola+parede', 'corda', 'elastico', 'cadeira', ou null para nenhum).
  final String? needs;

  /// Categoria ou objetivo principal ('all', 'fund', 'salto', 'fis', 'prev').
  final String goal;

  /// Indica se o exercício gera impacto sonoro ou salto (filtrado no Modo Apartamento).
  final bool impact;

  /// Rótulo legível do equipamento necessário.
  String get needsLabel {
    return switch (needs) {
      'bola' => SoloStrings.needsBall,
      'bola+parede' => SoloStrings.needsBallWall,
      'corda' => SoloStrings.needsRope,
      'elastico' => SoloStrings.needsElastic,
      'cadeira' => SoloStrings.needsChair,
      _ => SoloStrings.needsNone,
    };
  }
}

/// Catálogo dos 13 exercícios do protótipo Solo-v2.dc.html.
const defaultSoloDrills = <SoloDrill>[
  SoloDrill(
    name: 'Mobilidade de ombro e quadril',
    how: 'círculos, rotação de tronco, abertura de quadril',
    minutes: 4,
    needs: null,
    goal: 'all',
    impact: false,
  ),
  SoloDrill(
    name: 'Manchete na parede',
    how: 'a 2 m da parede, plataforma firme, 3 × 40 toques',
    minutes: 5,
    needs: 'bola+parede',
    goal: 'fund',
    impact: true,
  ),
  SoloDrill(
    name: 'Toque na parede',
    how: 'mãos em triângulo acima da testa, 3 × 30',
    minutes: 5,
    needs: 'bola+parede',
    goal: 'fund',
    impact: true,
  ),
  SoloDrill(
    name: 'Autopasse alternado',
    how: 'toque, manchete, toque… sem deixar cair',
    minutes: 4,
    needs: 'bola',
    goal: 'fund',
    impact: true,
  ),
  SoloDrill(
    name: 'Controle de bola sentado',
    how: 'toques curtos deitado/sentado, sem barulho',
    minutes: 4,
    needs: 'bola',
    goal: 'fund',
    impact: false,
  ),
  SoloDrill(
    name: 'Passada de ataque sem bola',
    how: '3 passos + braços, 4 × 6 (sem saltar no modo apartamento)',
    minutes: 4,
    needs: null,
    goal: 'salto',
    impact: true,
  ),
  SoloDrill(
    name: 'Agachamento com salto',
    how: '4 × 8, aterrissagem macia',
    minutes: 4,
    needs: null,
    goal: 'salto',
    impact: true,
  ),
  SoloDrill(
    name: 'Pular corda',
    how: '6 × 40 s, ritmo de jogo',
    minutes: 5,
    needs: 'corda',
    goal: 'salto',
    impact: true,
  ),
  SoloDrill(
    name: 'Deslocamento lateral de defesa',
    how: 'base baixa, 6 × 20 s entre 2 marcas',
    minutes: 4,
    needs: null,
    goal: 'fis',
    impact: false,
  ),
  SoloDrill(
    name: 'Prancha + prancha lateral',
    how: '3 × 30 s cada lado',
    minutes: 4,
    needs: null,
    goal: 'fis',
    impact: false,
  ),
  SoloDrill(
    name: 'Rotação externa com elástico',
    how: 'prevenção de ombro, 3 × 15 cada braço',
    minutes: 4,
    needs: 'elastico',
    goal: 'prev',
    impact: false,
  ),
  SoloDrill(
    name: 'Agachamento búlgaro na cadeira',
    how: 'força unilateral, 3 × 8 cada perna',
    minutes: 4,
    needs: 'cadeira',
    goal: 'prev',
    impact: false,
  ),
  SoloDrill(
    name: 'Alongamento final',
    how: 'posterior, quadríceps, ombros, punhos',
    minutes: 3,
    needs: null,
    goal: 'all',
    impact: false,
  ),
];
