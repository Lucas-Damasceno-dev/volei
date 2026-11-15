import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'fixtures.dart';
import 'stats_state.dart';

/// Gerenciador de estado em memória para a tela de estatísticas.
class StatsNotifier extends Notifier<StatsState> {
  @override
  StatsState build() {
    return _createState(StatsPeriod.season);
  }

  /// Altera o período selecionado e atualiza os KPIs e radar de scout.
  void selectPeriod(StatsPeriod period) {
    if (state.selectedPeriod == period) return;
    state = _createState(period);
  }

  static StatsState _createState(StatsPeriod period) {
    final scout = period == StatsPeriod.game
        ? defaultScoutRatingsGame
        : defaultScoutRatingsGeneral;
    final kpis =
        defaultKpisByPeriod[period] ?? defaultKpisByPeriod[StatsPeriod.season]!;

    return StatsState(
      selectedPeriod: period,
      playerProfile: defaultPlayerProfile,
      manualRatings: defaultManualRatings,
      scoutRatings: scout,
      kpis: kpis,
      attackZones: defaultAttackZones,
      efficiencyPoints: defaultEfficiencyPoints,
      latestEfficiencyPercentage: 38,
      trainingSuggestion: defaultTrainingSuggestion,
    );
  }
}

final statsProvider = NotifierProvider<StatsNotifier, StatsState>(
  StatsNotifier.new,
);
