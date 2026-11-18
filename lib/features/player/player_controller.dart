import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/rating/rating.dart';
import '../../data/database/app_database.dart';
import '../../data/providers.dart';
import '../../data/repositories/player_repository.dart';
import 'fixtures.dart';
import 'player_state.dart';

/// Notifier do ID do jogador ativo na tela (ou null para primeiro jogador).
class ActivePlayerIdNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void set(String? id) => state = id;
}

final activePlayerIdProvider =
    NotifierProvider<ActivePlayerIdNotifier, String?>(
      ActivePlayerIdNotifier.new,
    );

/// Stream do jogador ativo carregado do banco.
final activePlayerStreamProvider = StreamProvider.family<PlayerEntry?, String?>(
  (ref, playerId) {
    final repo = ref.watch(playerRepositoryProvider);
    if (playerId != null && playerId.isNotEmpty) {
      return repo.watchPlayer(playerId);
    }
    return repo.watchAllPlayers().map((list) => list.firstOrNull);
  },
);

/// Gerenciador de estado em memória para a tela de perfil do jogador.
class PlayerNotifier extends Notifier<PlayerState> {
  @override
  PlayerState build() {
    final activeId = ref.watch(activePlayerIdProvider);
    final entry = ref.watch(activePlayerStreamProvider(activeId)).value;
    if (entry != null) {
      return PlayerState.fromEntry(entry);
    }
    return PlayerState.initial();
  }

  void loadFromEntry(PlayerEntry entry) {
    state = PlayerState.fromEntry(entry);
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
    _persist();
  }

  /// Atualiza a posição preferida do jogador.
  void setPosition(PlayerPosition position) {
    if (state.position == position) return;
    state = state.copyWith(position: position, isSaved: false);
    _persist();
  }

  /// Atualiza a mão dominante do jogador.
  void setDominantHand(DominantHand hand) {
    if (state.dominantHand == hand) return;
    state = state.copyWith(dominantHand: hand, isSaved: false);
    _persist();
  }

  /// Atualiza a nota manual (1–5) de um fundamento específico.
  void setSkillRating(Skill skill, int rating) {
    final clamped = rating.clamp(1, 5);
    if (state.ratings[skill] == clamped) return;

    final nextRatings = Map<Skill, int>.from(state.ratings);
    nextRatings[skill] = clamped;
    state = state.copyWith(ratings: nextRatings, isSaved: false);
    _persist();
  }

  /// Marca o perfil como salvo ('Salvo ✓') e persiste dados no banco.
  Future<void> save() async {
    state = state.copyWith(isSaved: true);
    await _persist();
  }

  /// Cria um novo atleta no banco e o seleciona como ativo.
  Future<String> createNewPlayer({
    required String name,
    PlayerPosition position = PlayerPosition.outsideHitter,
    bool isGuest = false,
  }) async {
    final trimmed = name.trim();
    final safeName = trimmed.isEmpty ? 'Atleta' : trimmed;
    final id = 'p-${DateTime.now().microsecondsSinceEpoch}';
    final defaultRatings = <Skill, int>{for (final s in Skill.values) s: 3};
    await ref
        .read(playerRepositoryProvider)
        .createPlayer(
          PlayersCompanion.insert(
            id: id,
            nome: safeName,
            apelido: Value(safeName),
            posicao: position.name,
            mao: DominantHand.right.name,
            convidado: Value(isGuest),
            notas: Value(PlayerRepository.encodeRatings(defaultRatings)),
            elo: const Value(1200.0),
            jogos: const Value(0),
          ),
        );
    ref.read(activePlayerIdProvider.notifier).set(id);
    return id;
  }

  /// Exclui um atleta pelo ID (limpando presenças em transação) e reajusta o ativo.
  Future<void> deletePlayerById(String id) async {
    final repo = ref.read(playerRepositoryProvider);
    await repo.deletePlayer(id);
    final currentActive = ref.read(activePlayerIdProvider);
    if (currentActive == id || state.id == id) {
      final remaining = await repo.getAllPlayers();
      ref.read(activePlayerIdProvider.notifier).set(remaining.firstOrNull?.id);
    }
  }

  /// Reinicia o estado a partir do banco.
  void reset() {
    final activeId = ref.read(activePlayerIdProvider);
    final entry = ref.read(activePlayerStreamProvider(activeId)).value;
    if (entry != null) {
      state = PlayerState.fromEntry(entry);
    } else {
      state = PlayerState.empty();
    }
  }

  Future<void> _persist() async {
    if (state.id.isEmpty) return;
    final repo = ref.read(playerRepositoryProvider);
    final companion = PlayersCompanion(
      id: Value(state.id),
      nome: Value(state.name),
      apelido: Value(state.nickname),
      posicao: Value(state.position.name),
      mao: Value(state.dominantHand.name),
      convidado: Value(state.isGuest),
      notas: Value(PlayerRepository.encodeRatings(state.ratings)),
      elo: Value(state.elo),
      jogos: Value(state.jogos),
    );
    await repo.updatePlayer(companion);
  }
}

/// Provider global da tela de perfil de jogador.
final playerControllerProvider = NotifierProvider<PlayerNotifier, PlayerState>(
  PlayerNotifier.new,
);
