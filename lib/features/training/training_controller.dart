import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'fixtures.dart';
import 'training_state.dart';

/// Notifier que gerencia as interações e o estado da tela de treinos.
class TrainingNotifier extends Notifier<TrainingState> {
  @override
  TrainingState build() {
    return const TrainingState(
      currentTab: TrainingTab.session,
      activeFilter: 'Todos',
      blocks: defaultTrainingBlocks,
      people: defaultAttendancePeople,
      suggestionAdded: false,
    );
  }

  /// Altera a aba ativa (Sessões / Biblioteca / Presença).
  void selectTab(TrainingTab tab) {
    if (state.currentTab != tab) {
      state = state.copyWith(currentTab: tab);
    }
  }

  /// Aplica o filtro de categoria na biblioteca de treinos.
  void setFilter(String filter) {
    if (state.activeFilter != filter) {
      state = state.copyWith(activeFilter: filter);
    }
  }

  /// Alterna a presença de uma pessoa na lista de chamada.
  void toggleAttendance(int index) {
    if (index < 0 || index >= state.people.length) return;
    final updated = List<AttendancePerson>.from(state.people);
    final target = updated[index];
    updated[index] = target.copyWith(isPresent: !target.isPresent);
    state = state.copyWith(people: updated);
  }

  /// Adiciona o bloco sugerido pelo scout à sessão atual.
  void addScoutSuggestion() {
    if (state.suggestionAdded) return;
    state = state.copyWith(
      suggestionAdded: true,
      blocks: [...state.blocks, scoutSuggestedBlock],
    );
  }

  /// Reinicia o estado para os dados iniciais.
  void reset() {
    state = const TrainingState(
      currentTab: TrainingTab.session,
      activeFilter: 'Todos',
      blocks: defaultTrainingBlocks,
      people: defaultAttendancePeople,
      suggestionAdded: false,
    );
  }
}

final trainingControllerProvider =
    NotifierProvider<TrainingNotifier, TrainingState>(TrainingNotifier.new);
