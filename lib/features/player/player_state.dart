import 'package:flutter/foundation.dart';

import '../../core/rating/rating.dart';
import 'fixtures.dart';

/// Estado imutável da tela de perfil de jogador.
@immutable
class PlayerState {
  const PlayerState({
    required this.name,
    required this.nickname,
    required this.type,
    required this.position,
    required this.dominantHand,
    required this.ratings,
    this.isSaved = false,
  });

  /// Estado padrão correspondente ao protótipo `Jogador-v2.dc.html`.
  factory PlayerState.initial() {
    return PlayerState(
      name: 'Eduardo',
      nickname: 'Edu',
      type: PlayerType.guest,
      position: PlayerPosition.outsideHitter,
      dominantHand: DominantHand.right,
      ratings: defaultPlayerRatings,
      isSaved: false,
    );
  }

  final String name;
  final String nickname;
  final PlayerType type;
  final PlayerPosition position;
  final DominantHand dominantHand;
  final Map<Skill, int> ratings;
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
    String? name,
    String? nickname,
    PlayerType? type,
    PlayerPosition? position,
    DominantHand? dominantHand,
    Map<Skill, int>? ratings,
    bool? isSaved,
  }) {
    return PlayerState(
      name: name ?? this.name,
      nickname: nickname ?? this.nickname,
      type: type ?? this.type,
      position: position ?? this.position,
      dominantHand: dominantHand ?? this.dominantHand,
      ratings: ratings ?? this.ratings,
      isSaved: isSaved ?? this.isSaved,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is PlayerState &&
        other.name == name &&
        other.nickname == nickname &&
        other.type == type &&
        other.position == position &&
        other.dominantHand == dominantHand &&
        mapEquals(other.ratings, ratings) &&
        other.isSaved == isSaved;
  }

  @override
  int get hashCode => Object.hash(
    name,
    nickname,
    type,
    position,
    dominantHand,
    Object.hashAll(ratings.entries.map((e) => Object.hash(e.key, e.value))),
    isSaved,
  );
}
