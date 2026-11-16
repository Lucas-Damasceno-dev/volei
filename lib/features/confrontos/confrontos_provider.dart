import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/session.dart';
import '../stats/stats_provider.dart';
import 'confrontos_state.dart';
import 'fixtures.dart';

/// Gerenciador de estado para a tela de confrontos.
class ConfrontosNotifier extends Notifier<ConfrontosState> {
  ConfrontosTab _selectedTab = ConfrontosTab.players;
  String _selectedPlayer = 'Rafael';

  @override
  ConfrontosState build() {
    final players = ref.watch(playersProvider).value ?? const [];
    ref.watch(endedMatchesProvider);

    final profiles = Map<String, PlayerChemistryProfile>.from(defaultProfiles);
    if (players.isNotEmpty) {
      for (final p in players) {
        final displayName = p.apelido.isNotEmpty ? p.apelido : p.nome;
        if (!profiles.containsKey(displayName)) {
          profiles[displayName] = PlayerChemistryProfile(
            name: displayName,
            curiosityFact:
                '$displayName tem ${p.jogos} jogos e Elo ${p.elo.round()}.',
            partners: const [],
            rivals: const [],
          );
        }
      }
    }

    final effectivePlayer = profiles.containsKey(_selectedPlayer)
        ? _selectedPlayer
        : (players.isNotEmpty
              ? (players.first.apelido.isNotEmpty
                    ? players.first.apelido
                    : players.first.nome)
              : (profiles.keys.firstOrNull ?? 'Rafael'));

    return ConfrontosState(
      selectedTab: _selectedTab,
      selectedPlayer: effectivePlayer,
      featuredMatchup: defaultFeaturedMatchup,
      matchups: defaultMatchups,
      profiles: profiles,
    );
  }

  /// Altera a aba ativa entre Times e Com e contra.
  void selectTab(ConfrontosTab tab) {
    if (_selectedTab == tab) return;
    _selectedTab = tab;
    state = state.copyWith(selectedTab: tab);
  }

  /// Altera o jogador ativo para visualização de parceiros e rivais.
  void selectPlayer(String playerName) {
    if (_selectedPlayer == playerName) return;
    _selectedPlayer = playerName;
    state = state.copyWith(selectedPlayer: playerName);
  }
}

final confrontosProvider =
    NotifierProvider<ConfrontosNotifier, ConfrontosState>(
      ConfrontosNotifier.new,
    );
