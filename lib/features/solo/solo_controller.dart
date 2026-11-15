import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'solo_state.dart';

/// Notifier que gerencia as interações e o estado da tela de treino solo.
class SoloNotifier extends Notifier<SoloState> {
  @override
  SoloState build() {
    return SoloState.initial();
  }

  /// Altera o local selecionado ('casa', 'parede', 'praca', 'quadra').
  void setPlace(String place) {
    if (state.place != place) {
      state = state.copyWith(place: place);
    }
  }

  /// Alterna o equipamento ('bola', 'parede', etc.) ou zera caso seja 'nada'.
  void toggleGear(String gearId) {
    if (gearId == 'nada') {
      state = state.copyWith(gear: const {});
      return;
    }
    final updated = Map<String, bool>.from(state.gear);
    final current = updated[gearId] ?? false;
    updated[gearId] = !current;
    state = state.copyWith(gear: updated);
  }

  /// Altera o objetivo selecionado ('fund', 'salto', 'fis', 'prev').
  void setGoal(String goal) {
    if (state.goal != goal) {
      state = state.copyWith(goal: goal);
    }
  }

  /// Altera a duração pretendida da sessão (10, 20, 30 min).
  void setTime(int minutes) {
    if (state.time != minutes) {
      state = state.copyWith(time: minutes);
    }
  }

  /// Alterna o Modo Apartamento (sem barulho e sem saltos).
  void toggleQuiet() {
    state = state.copyWith(quiet: !state.quiet);
  }

  /// Restaura o estado para os valores padrão.
  void reset() {
    state = SoloState.initial(drills: state.drills);
  }
}

/// Provider principal do controlador da feature solo.
final soloControllerProvider = NotifierProvider<SoloNotifier, SoloState>(
  SoloNotifier.new,
);

/// Alias conveniente para compatibilidade.
final soloProvider = soloControllerProvider;
