import 'package:flutter/foundation.dart';

import 'fixtures.dart';

/// Abas da tela de treino.
enum TrainingTab { session, library, attendance }

/// Estado imutável da feature de treinos.
@immutable
class TrainingState {
  const TrainingState({
    required this.currentTab,
    required this.activeFilter,
    required this.blocks,
    this.people = const [],
    required this.suggestionAdded,
  });

  final TrainingTab currentTab;
  final String activeFilter;
  final List<TrainingBlock> blocks;
  final List<AttendancePerson> people;
  final bool suggestionAdded;

  /// Drills filtrados pela categoria selecionada.
  List<DrillFixture> get filteredDrills {
    if (activeFilter == 'Todos') {
      return defaultDrills.take(4).toList();
    }
    return defaultDrills.where((d) => d.tag == activeFilter).take(4).toList();
  }

  /// Total de minutos da sessão somando os blocos.
  int get totalMinutes => blocks.fold(0, (acc, b) => acc + b.min);

  TrainingState copyWith({
    TrainingTab? currentTab,
    String? activeFilter,
    List<TrainingBlock>? blocks,
    List<AttendancePerson>? people,
    bool? suggestionAdded,
  }) {
    return TrainingState(
      currentTab: currentTab ?? this.currentTab,
      activeFilter: activeFilter ?? this.activeFilter,
      blocks: blocks ?? this.blocks,
      people: people ?? this.people,
      suggestionAdded: suggestionAdded ?? this.suggestionAdded,
    );
  }
}
