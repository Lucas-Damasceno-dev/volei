import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/database/app_database.dart';
import '../../data/providers.dart';
import '../../data/session.dart';
import '../drill_editor/drill_model.dart';
import 'fixtures.dart';
import 'training_state.dart';

/// Stream reativo com todos os exercícios (Drills) salvos no banco pelo usuário.
final myDrillsProvider = StreamProvider<List<Drill>>((ref) {
  return ref.watch(drillRepositoryProvider).watchAllDrills();
});

/// Stream reativo das presenças registradas na ocorrência mais recente da turma ativa.
final trainingAttendanceProvider =
    StreamProvider.autoDispose<List<AttendanceEntry>>((ref) {
      final turmaAsync = ref.watch(currentTurmaProvider);
      final turma = turmaAsync.value;
      if (turma == null) return Stream.value(const []);

      return ref
          .watch(turmaRepositoryProvider)
          .watchOccurrences(turma.id)
          .asyncExpand((occs) {
            if (occs.isEmpty) return Stream.value(const <AttendanceEntry>[]);
            return ref
                .watch(attendanceRepositoryProvider)
                .watchAttendance(occs.last.id);
          });
    });

/// Stream reativo com a ocorrência mais recente da turma ativa.
final trainingLatestOccurrenceProvider =
    StreamProvider.autoDispose<OccurrenceEntry?>((ref) {
      final turmaAsync = ref.watch(currentTurmaProvider);
      final turma = turmaAsync.value;
      if (turma == null) return Stream.value(null);

      return ref
          .watch(turmaRepositoryProvider)
          .watchOccurrences(turma.id)
          .map((occs) => occs.isEmpty ? null : occs.last);
    });

/// Notifier que gerencia as interações e o estado da tela de treinos.
class TrainingNotifier extends Notifier<TrainingState> {
  @override
  TrainingState build() {
    return const TrainingState(
      currentTab: TrainingTab.session,
      activeFilter: 'Todos',
      blocks: defaultTrainingBlocks,
      people: [],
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

  /// Alterna a presença de uma pessoa na lista de chamada em memória.
  void toggleAttendance(int index) {
    if (index < 0 || index >= state.people.length) return;
    final updated = List<AttendancePerson>.from(state.people);
    final target = updated[index];
    updated[index] = target.copyWith(isPresent: !target.isPresent);
    state = state.copyWith(people: updated);
  }

  /// Alterna a presença de um jogador persistindo no banco drift via repositório.
  Future<void> togglePlayerAttendance({
    required String turmaId,
    required String playerId,
    required bool isPresent,
  }) async {
    final turmaRepo = ref.read(turmaRepositoryProvider);
    final attendanceRepo = ref.read(attendanceRepositoryProvider);

    final occs = await turmaRepo.getOccurrences(turmaId);
    final OccurrenceEntry occurrence;
    if (occs.isNotEmpty) {
      occurrence = occs.last;
    } else {
      final occId = DateTime.now().microsecondsSinceEpoch.toString();
      await turmaRepo.createOccurrence(
        OccurrencesCompanion.insert(
          id: occId,
          turmaId: turmaId,
          data: DateTime.now(),
        ),
      );
      occurrence = (await turmaRepo.getOccurrence(occId))!;
    }

    if (isPresent) {
      await attendanceRepo.removeAttendance(
        occurrenceId: occurrence.id,
        playerId: playerId,
      );
    } else {
      final currentList = await attendanceRepo.getAttendance(occurrence.id);
      await attendanceRepo.setAttendance(
        AttendanceCompanion.insert(
          id: DateTime.now().microsecondsSinceEpoch.toString(),
          occurrenceId: occurrence.id,
          playerId: playerId,
          status: 'confirmed',
          ordem: currentList.length + 1,
        ),
      );
    }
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
      people: [],
      suggestionAdded: false,
    );
  }
}

final trainingControllerProvider =
    NotifierProvider<TrainingNotifier, TrainingState>(TrainingNotifier.new);
