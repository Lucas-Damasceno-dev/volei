import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'confrontos_state.dart';
import 'fixtures.dart';

/// Gerenciador de estado em memória para a tela de confrontos.
class ConfrontosNotifier extends Notifier<ConfrontosState> {
  @override
  ConfrontosState build() {
    return const ConfrontosState(
      selectedTab: ConfrontosTab.players,
      selectedPlayer: 'Rafael',
      featuredMatchup: defaultFeaturedMatchup,
      matchups: defaultMatchups,
      profiles: defaultProfiles,
    );
  }

  /// Altera a aba ativa entre Times e Com e contra.
  void selectTab(ConfrontosTab tab) {
    if (state.selectedTab == tab) return;
    state = state.copyWith(selectedTab: tab);
  }

  /// Altera o jogador ativo para visualização de parceiros e rivais.
  void selectPlayer(String playerName) {
    if (state.selectedPlayer == playerName) return;
    state = state.copyWith(selectedPlayer: playerName);
  }
}

final confrontosProvider =
    NotifierProvider<ConfrontosNotifier, ConfrontosState>(
      ConfrontosNotifier.new,
    );
