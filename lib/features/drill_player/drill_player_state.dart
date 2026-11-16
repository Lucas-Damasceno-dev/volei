import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../drill_editor/drill_model.dart';
import 'fixtures.dart';

/// Estado imutável do reprodutor de exercícios (DrillPlayer).
@immutable
class DrillPlayerState {
  const DrillPlayerState({
    required this.drill,
    required this.currentStep,
    required this.secondsLeft,
    required this.running,
    required this.set,
    required this.maxSets,
    required this.rep,
    required this.maxReps,
    required this.blockKicker,
    required this.blockWeights,
    required this.activeBlockProgress,
    required this.exerciseKicker,
    required this.nextExerciseTitle,
    required this.nextExerciseDuration,
  });

  final Drill drill;
  final int currentStep;
  final int secondsLeft;
  final bool running;
  final int set;
  final int maxSets;
  final int rep;
  final int maxReps;

  final String blockKicker;
  final List<double> blockWeights;
  final double activeBlockProgress;
  final String exerciseKicker;
  final String nextExerciseTitle;
  final String nextExerciseDuration;

  factory DrillPlayerState.initial({Drill? initialDrill}) {
    return DrillPlayerState(
      drill: initialDrill ?? defaultPlayerDrill,
      currentStep: 0,
      secondsLeft: initialSecondsLeft,
      running: true,
      set: initialSet,
      maxSets: defaultMaxSets,
      rep: initialRep,
      maxReps: defaultMaxReps,
      blockKicker: defaultBlockKicker,
      blockWeights: defaultBlockWeights,
      activeBlockProgress: defaultActiveBlockProgress,
      exerciseKicker: defaultExerciseKicker,
      nextExerciseTitle: defaultNextTitle,
      nextExerciseDuration: defaultNextDuration,
    );
  }

  String get formattedClock {
    final m = (secondsLeft ~/ 60).toString().padLeft(2, '0');
    final s = (secondsLeft % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  /// Número do passo a ser exibido no badge (mínimo 1, igual a Math.max(1, s.cur) no protótipo).
  int get stepDisplayNumber => math.max(1, currentStep);

  /// Total de passos ativos de movimento (desconsiderando o estado inicial de repouso).
  int get totalMovementSteps => math.max(1, drill.steps.length - 1);

  String get currentStepName =>
      currentStep < drill.steps.length ? drill.steps[currentStep].name : '';

  String get currentStepNote =>
      currentStep < drill.steps.length ? drill.steps[currentStep].note : '';

  List<DrillMove> get activeMoves => currentStep < drill.steps.length
      ? drill.steps[currentStep].moves
      : const [];

  /// Retorna a coordenada de um item no passo [step].
  DrillPoint posAt(String itemId, int step) {
    DrillItem? it;
    for (final item in drill.items) {
      if (item.id == itemId) {
        it = item;
        break;
      }
    }
    if (it == null) return const DrillPoint(0, 0);

    var p = DrillPoint(it.x, it.y);
    for (var s = 1; s <= step && s < drill.steps.length; s++) {
      for (final m in drill.steps[s].moves) {
        if (m.itemId == itemId) {
          p = m.to;
        }
      }
    }
    return p;
  }

  DrillPlayerState copyWith({
    Drill? drill,
    int? currentStep,
    int? secondsLeft,
    bool? running,
    int? set,
    int? maxSets,
    int? rep,
    int? maxReps,
    String? blockKicker,
    List<double>? blockWeights,
    double? activeBlockProgress,
    String? exerciseKicker,
    String? nextExerciseTitle,
    String? nextExerciseDuration,
  }) {
    return DrillPlayerState(
      drill: drill ?? this.drill,
      currentStep: currentStep ?? this.currentStep,
      secondsLeft: secondsLeft ?? this.secondsLeft,
      running: running ?? this.running,
      set: set ?? this.set,
      maxSets: maxSets ?? this.maxSets,
      rep: rep ?? this.rep,
      maxReps: maxReps ?? this.maxReps,
      blockKicker: blockKicker ?? this.blockKicker,
      blockWeights: blockWeights ?? this.blockWeights,
      activeBlockProgress: activeBlockProgress ?? this.activeBlockProgress,
      exerciseKicker: exerciseKicker ?? this.exerciseKicker,
      nextExerciseTitle: nextExerciseTitle ?? this.nextExerciseTitle,
      nextExerciseDuration: nextExerciseDuration ?? this.nextExerciseDuration,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DrillPlayerState &&
          other.drill == drill &&
          other.currentStep == currentStep &&
          other.secondsLeft == secondsLeft &&
          other.running == running &&
          other.set == set &&
          other.maxSets == maxSets &&
          other.rep == rep &&
          other.maxReps == maxReps &&
          other.blockKicker == blockKicker &&
          listEquals(other.blockWeights, blockWeights) &&
          other.activeBlockProgress == activeBlockProgress &&
          other.exerciseKicker == exerciseKicker &&
          other.nextExerciseTitle == nextExerciseTitle &&
          other.nextExerciseDuration == nextExerciseDuration;

  @override
  int get hashCode => Object.hash(
    drill,
    currentStep,
    secondsLeft,
    running,
    set,
    maxSets,
    rep,
    maxReps,
    blockKicker,
    Object.hashAll(blockWeights),
    activeBlockProgress,
    exerciseKicker,
    nextExerciseTitle,
    nextExerciseDuration,
  );
}
