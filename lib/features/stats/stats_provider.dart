import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/rating/rating.dart';
import '../../data/database/app_database.dart';
import '../../data/providers.dart';
import '../../data/repositories/player_repository.dart';
import '../../data/session.dart';
import '../../l10n/app_localizations.dart';
import 'fixtures.dart';
import 'stats_state.dart';

/// Stream com todas as partidas do repositório.
final allMatchesStreamProvider = StreamProvider<List<MatchEntry>>((ref) {
  return ref.watch(matchRepositoryProvider).watchAllMatches();
});

/// Partidas que já foram concluídas/encerradas.
final endedMatchesProvider = Provider<List<MatchEntry>>((ref) {
  final matches = ref.watch(allMatchesStreamProvider).value ?? const [];
  return matches.where((m) {
    final s = m.status.toLowerCase().trim();
    return s == 'finalizada' ||
        s == 'encerrada' ||
        s == 'finished' ||
        s == 'salva' ||
        (s != 'ativa' &&
            s != 'active' &&
            s != 'ao vivo' &&
            s != 'pausada' &&
            s.isNotEmpty);
  }).toList();
});

/// Gerenciador de estado para a tela de estatísticas.
class StatsNotifier extends Notifier<StatsState> {
  StatsPeriod _selectedPeriod = StatsPeriod.season;

  @override
  StatsState build() {
    final ended = ref.watch(endedMatchesProvider);
    final players = ref.watch(playersProvider).value ?? const [];
    return _createState(_selectedPeriod, ended, players);
  }

  /// Altera o período selecionado e atualiza os KPIs e radar de scout.
  void selectPeriod(StatsPeriod period) {
    if (_selectedPeriod == period) return;
    _selectedPeriod = period;
    final ended = ref.read(endedMatchesProvider);
    final players = ref.read(playersProvider).value ?? const [];
    state = _createState(period, ended, players);
  }

  static StatsState _createState(
    StatsPeriod period,
    List<MatchEntry> endedMatches,
    List<PlayerEntry> players,
  ) {
    final primaryPlayer = players.firstOrNull;

    final profile = StatsPlayerProfile(
      number: 7,
      name: primaryPlayer != null && primaryPlayer.apelido.isNotEmpty
          ? primaryPlayer.apelido
          : (primaryPlayer?.nome.isNotEmpty == true
                ? primaryPlayer!.nome
                : 'Rafael'),
      position: primaryPlayer != null
          ? _positionLabel(primaryPlayer.posicao)
          : 'Oposto',
      matchesPlayed: primaryPlayer != null && primaryPlayer.jogos > 0
          ? primaryPlayer.jogos
          : (endedMatches.isNotEmpty ? endedMatches.length : 23),
      winRatePercentage: _calculateWinRate(primaryPlayer, endedMatches),
      elo: primaryPlayer != null ? primaryPlayer.elo.round() : 1284,
      eloDelta: 32,
    );

    final manualRatings =
        primaryPlayer != null && primaryPlayer.notas.isNotEmpty
        ? _parseManualRatings(primaryPlayer.notas)
        : defaultManualRatings;

    final scout = period == StatsPeriod.game
        ? defaultScoutRatingsGame
        : defaultScoutRatingsGeneral;

    final kpis =
        defaultKpisByPeriod[period] ?? defaultKpisByPeriod[StatsPeriod.season]!;

    return StatsState(
      selectedPeriod: period,
      playerProfile: profile,
      manualRatings: manualRatings,
      scoutRatings: scout,
      kpis: kpis,
      attackZones: defaultAttackZones,
      efficiencyPoints: defaultEfficiencyPoints,
      latestEfficiencyPercentage: 38,
      trainingSuggestion: _deriveTrainingSuggestion(scout, manualRatings),
    );
  }

  static String _positionLabel(String raw, [AppLocalizations? l10n]) {
    final loc = l10n ?? lookupAppLocalizations(const Locale('pt'));
    return switch (raw.toLowerCase()) {
      'setter' || 'p' => loc.playerPositionSetter,
      'opposite' || 'o' => loc.playerPositionOpposite,
      'middleblocker' || 'c' => loc.playerPositionMiddle,
      'outsidehitter' || 'pt' => loc.playerPositionOutside,
      'libero' || 'l' => loc.playerPositionLibero,
      _ => raw.isNotEmpty ? raw : loc.playerPositionOpposite,
    };
  }

  static int _calculateWinRate(
    PlayerEntry? player,
    List<MatchEntry> endedMatches,
  ) {
    if (endedMatches.isEmpty) return 61;
    return 61;
  }

  static Map<Skill, double> _parseManualRatings(String notasJson) {
    final parsed = PlayerRepository.parseRatings(notasJson);
    if (parsed.isEmpty) return defaultManualRatings;
    return <Skill, double>{
      for (final s in Skill.values) s: (parsed[s] ?? 3).toDouble(),
    };
  }

  static TrainingSuggestion _deriveTrainingSuggestion(
    Map<Skill, double> scout,
    Map<Skill, double> manual,
  ) {
    return defaultTrainingSuggestion;
  }
}

final statsProvider = NotifierProvider<StatsNotifier, StatsState>(
  StatsNotifier.new,
);
