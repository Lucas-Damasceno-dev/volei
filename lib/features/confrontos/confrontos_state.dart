import 'package:flutter/foundation.dart';

import 'fixtures.dart';

/// Estado imutável da tela de confrontos.
@immutable
class ConfrontosState {
  const ConfrontosState({
    required this.selectedTab,
    required this.selectedPlayer,
    required this.featuredMatchup,
    required this.matchups,
    required this.profiles,
  });

  /// Aba ativa (Times ou Com e contra).
  final ConfrontosTab selectedTab;

  /// Jogador atualmente selecionado na aba Com e contra.
  final String selectedPlayer;

  /// Dados do card de destaque da aba Times (nulo quando não há confrontos).
  final FeaturedTeamMatchup? featuredMatchup;

  /// Lista de confrontos entre os times.
  final List<TeamMatchup> matchups;

  /// Perfis de química dos jogadores.
  final Map<String, PlayerChemistryProfile> profiles;

  /// Perfil ativo do jogador selecionado, ou `null` se não houver jogadores.
  PlayerChemistryProfile? get currentProfile =>
      profiles[selectedPlayer] ?? profiles.values.firstOrNull;

  ConfrontosState copyWith({
    ConfrontosTab? selectedTab,
    String? selectedPlayer,
    FeaturedTeamMatchup? featuredMatchup,
    List<TeamMatchup>? matchups,
    Map<String, PlayerChemistryProfile>? profiles,
  }) {
    return ConfrontosState(
      selectedTab: selectedTab ?? this.selectedTab,
      selectedPlayer: selectedPlayer ?? this.selectedPlayer,
      featuredMatchup: featuredMatchup ?? this.featuredMatchup,
      matchups: matchups ?? this.matchups,
      profiles: profiles ?? this.profiles,
    );
  }
}
