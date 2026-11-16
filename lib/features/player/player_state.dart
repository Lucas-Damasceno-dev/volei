import 'package:flutter/foundation.dart';

import '../../core/rating/rating.dart';
import '../../data/database/app_database.dart';
import '../../data/repositories/player_repository.dart';
import 'fixtures.dart';

/// Estado imutável da tela de perfil de jogador.
@immutable
class PlayerState {
  const PlayerState({
    this.id = '',
    required this.name,
    required this.nickname,
    required this.type,
    required this.position,
    required this.dominantHand,
    required this.ratings,
    this.elo = 1200.0,
    this.jogos = 0,
    this.isSaved = false,
  });

  /// Estado a partir de um [PlayerEntry] do Drift.
  factory PlayerState.fromEntry(PlayerEntry entry) {
    final parsed = PlayerRepository.parseRatings(entry.notas);
    final ratings = <Skill, int>{
      for (final s in Skill.values) s: parsed[s] ?? 3,
    };
    return PlayerState(
      id: entry.id,
      name: entry.nome,
      nickname: entry.apelido,
      type: entry.convidado ? PlayerType.guest : PlayerType.app,
      position: PlayerPosition.fromCode(entry.posicao),
      dominantHand: DominantHand.fromCode(entry.mao),
      ratings: ratings,
      elo: entry.elo,
      jogos: entry.jogos,
      isSaved: false,
    );
  }

  /// Estado vazio quando não há jogador.
  factory PlayerState.empty() {
    return const PlayerState(
      id: '',
      name: '',
      nickname: '',
      type: PlayerType.guest,
      position: PlayerPosition.outsideHitter,
      dominantHand: DominantHand.right,
      ratings: {},
      elo: 1200.0,
      jogos: 0,
      isSaved: false,
    );
  }

  /// Estado padrão correspondente ao protótipo `Jogador-v2.dc.html`.
  factory PlayerState.initial() {
    return PlayerState(
      id: '',
      name: 'Eduardo',
      nickname: 'Edu',
      type: PlayerType.guest,
      position: PlayerPosition.outsideHitter,
      dominantHand: DominantHand.right,
      ratings: defaultPlayerRatings,
      isSaved: false,
    );
  }

  final String id;
  final String name;
  final String nickname;
  final PlayerType type;
  final PlayerPosition position;
  final DominantHand dominantHand;
  final Map<Skill, int> ratings;
  final double elo;
  final int jogos;
  final bool isSaved;

  bool get isGuest => type == PlayerType.guest;

  /// Título principal do cabeçalho da tela (ex.: "Edu").
  String get heading {
    final nick = nickname.trim();
    if (nick.isNotEmpty) return nick;
    final n = name.trim();
    if (n.isNotEmpty) return n;
    return 'JOGADOR';
  }

  /// Iniciais do avatar (ex.: "ED").
  String get initials {
    final base = (nickname.trim().isNotEmpty ? nickname : name).trim();
    if (base.isEmpty) return '??';
    final clean = base.replaceAll(RegExp(r'[^a-zA-ZÀ-ÿ]'), '');
    if (clean.length >= 2) {
      return clean.substring(0, 2).toUpperCase();
    }
    return clean.toUpperCase();
  }

  PlayerState copyWith({
    String? id,
    String? name,
    String? nickname,
    PlayerType? type,
    PlayerPosition? position,
    DominantHand? dominantHand,
    Map<Skill, int>? ratings,
    double? elo,
    int? jogos,
    bool? isSaved,
  }) {
    return PlayerState(
      id: id ?? this.id,
      name: name ?? this.name,
      nickname: nickname ?? this.nickname,
      type: type ?? this.type,
      position: position ?? this.position,
      dominantHand: dominantHand ?? this.dominantHand,
      ratings: ratings ?? this.ratings,
      elo: elo ?? this.elo,
      jogos: jogos ?? this.jogos,
      isSaved: isSaved ?? this.isSaved,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is PlayerState &&
        other.id == id &&
        other.name == name &&
        other.nickname == nickname &&
        other.type == type &&
        other.position == position &&
        other.dominantHand == dominantHand &&
        other.elo == elo &&
        other.jogos == jogos &&
        mapEquals(other.ratings, ratings) &&
        other.isSaved == isSaved;
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    nickname,
    type,
    position,
    dominantHand,
    elo,
    jogos,
    Object.hashAll(ratings.entries.map((e) => Object.hash(e.key, e.value))),
    isSaved,
  );
}
