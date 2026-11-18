import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers.dart';
import '../../ui/court_cues.dart';
import '../drill_editor/drill_editor.dart';
import '../settings/settings.dart';
import 'drill_player_state.dart';
import 'fixtures.dart';

/// Provider que controla se os timers automáticos (animação e relógio) devem rodar.
/// Em testes de widget, sobreponha para false para controle determinístico.
final drillPlayerAutoTimersProvider = Provider<bool>((ref) => true);

/// Gerenciador de estado em memória para a reprodução do exercício.
class DrillPlayerNotifier extends Notifier<DrillPlayerState> {
  Timer? _animTimer;
  Timer? _clockTimer;

  @override
  DrillPlayerState build() {
    ref.onDispose(_cancelTimers);

    final autoTimers = ref.watch(drillPlayerAutoTimersProvider);
    if (autoTimers) {
      _startTimers();
    }

    return DrillPlayerState.initial();
  }

  void _cancelTimers() {
    _animTimer?.cancel();
    _animTimer = null;
    _clockTimer?.cancel();
    _clockTimer = null;
  }

  void _startTimers() {
    _cancelTimers();
    _animTimer = Timer.periodic(
      const Duration(milliseconds: 1300),
      (_) => stepAnimation(),
    );
    _clockTimer = Timer.periodic(
      const Duration(seconds: 1),
      (_) => tickClock(),
    );
  }

  /// Alterna entre execução (running) e pausa (paused).
  void togglePlayPause() {
    state = state.copyWith(running: !state.running);
  }

  /// Incrementa a contagem de repetições conforme o protótipo:
  /// Se rep >= 10, vira 1 e avança a série até 3; senão rep++.
  void addRep() {
    if (state.rep >= state.maxReps) {
      state = state.copyWith(
        rep: 1,
        set: math.min(state.maxSets, state.set + 1),
      );
      if (ref.read(settingsProvider).courtSoundsEnabled) {
        ref.read(courtCuesProvider).playSetAdvance();
      }
    } else {
      state = state.copyWith(rep: state.rep + 1);
    }
  }

  /// Avança um passo na animação dos atletas e bola na quadra.
  void stepAnimation() {
    if (!state.running) return;
    final totalSteps = math.max(1, state.drill.steps.length);
    state = state.copyWith(currentStep: (state.currentStep + 1) % totalSteps);
  }

  /// Decrementa 1 segundo do cronômetro quando em execução.
  void tickClock() {
    if (!state.running || state.secondsLeft <= 0) return;
    final nextSeconds = state.secondsLeft - 1;
    state = state.copyWith(secondsLeft: nextSeconds);
    if (nextSeconds == 0 && ref.read(settingsProvider).courtSoundsEnabled) {
      ref.read(courtCuesProvider).playTimerDone();
    }
  }

  /// Seleciona diretamente um passo específico do exercício.
  void selectStep(int stepIndex) {
    final clamped = stepIndex
        .clamp(0, math.max(0, state.drill.steps.length - 1))
        .toInt();
    state = state.copyWith(currentStep: clamped);
  }

  /// Carrega um exercício do banco de dados drift ou das fixtures padrão.
  Future<void> loadDrill(String drillId) async {
    final repo = ref.read(drillRepositoryProvider);
    final dbDrill = await repo.getDrill(drillId);
    if (dbDrill != null) {
      setDrill(dbDrill);
      return;
    }
    if (drillId == defaultPlayerDrill.id || drillId == defaultDrill.id) {
      setDrill(defaultPlayerDrill);
    }
  }

  /// Configura um novo exercício e reinicia para o passo inicial.
  void setDrill(Drill drill) {
    state = state.copyWith(drill: drill, currentStep: 0);
  }

  /// Reinicia o player para o estado inicial padrão.
  void reset() {
    state = DrillPlayerState.initial();
  }
}

final drillPlayerControllerProvider =
    NotifierProvider<DrillPlayerNotifier, DrillPlayerState>(
      DrillPlayerNotifier.new,
    );
