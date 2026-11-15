import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/rating/rating.dart';
import 'fixtures.dart';
import 'player_state.dart';

/// Gerenciador de estado em memória para a tela de perfil do jogador.
class PlayerNotifier extends Notifier<PlayerState> {
  @override
  PlayerState build() {
    return PlayerState.initial();
  }

  /// Atualiza o nome completo do jogador.
  void setName(String name) {
    if (state.name == name) return;
    state = state.copyWith(name: name, isSaved: false);
  }

  /// Atualiza o apelido do jogador no placar.
  void setNickname(String nickname) {
    if (state.nickname == nickname) return;
    state = state.copyWith(nickname: nickname, isSaved: false);
  }

  /// Atualiza o tipo de vínculo (Tem o app / Convidado).
  void setType(PlayerType type) {
    if (state.type == type) return;
    state = state.copyWith(type: type, isSaved: false);
  }

  /// Atualiza a posição preferida do jogador.
  void setPosition(PlayerPosition position) {
    if (state.position == position) return;
    state = state.copyWith(position: position, isSaved: false);
  }

  /// Atualiza a mão dominante do jogador.
  void setDominantHand(DominantHand hand) {
    if (state.dominantHand == hand) return;
    state = state.copyWith(dominantHand: hand, isSaved: false);
  }

  /// Atualiza a nota manual (1–5) de um fundamento específico.
  void setSkillRating(Skill skill, int rating) {
    final clamped = rating.clamp(1, 5);
    if (state.ratings[skill] == clamped) return;

    final nextRatings = Map<Skill, int>.from(state.ratings);
    nextRatings[skill] = clamped;
    state = state.copyWith(ratings: nextRatings, isSaved: false);
  }

  /// Marca o perfil como salvo ('Salvo ✓').
  void save() {
    if (state.isSaved) return;
    state = state.copyWith(isSaved: true);
  }

  /// Reinicia o estado para os valores padrão do protótipo.
  void reset() {
    state = PlayerState.initial();
  }
}

/// Provider global da tela de perfil de jogador.
final playerControllerProvider = NotifierProvider<PlayerNotifier, PlayerState>(
  PlayerNotifier.new,
);
