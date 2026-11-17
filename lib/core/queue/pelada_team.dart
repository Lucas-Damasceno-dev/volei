library;

/// Representação imutável de um time da pelada com seus integrantes.
class PeladaTeam {
  const PeladaTeam({
    required this.id,
    required this.name,
    this.playerIds = const [],
  });

  final String id;
  final String name;
  final List<String> playerIds;

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'playerIds': playerIds,
  };

  factory PeladaTeam.fromJson(Map<String, dynamic> json) {
    final rawPlayers = json['playerIds'];
    final playerIds = rawPlayers is List
        ? rawPlayers.map((e) => e?.toString() ?? '').toList()
        : const <String>[];

    return PeladaTeam(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      playerIds: List.unmodifiable(playerIds),
    );
  }

  PeladaTeam copyWith({String? id, String? name, List<String>? playerIds}) =>
      PeladaTeam(
        id: id ?? this.id,
        name: name ?? this.name,
        playerIds: playerIds ?? this.playerIds,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PeladaTeam &&
          other.id == id &&
          other.name == name &&
          _listEquals(other.playerIds, playerIds);

  @override
  int get hashCode => Object.hash(id, name, Object.hashAll(playerIds));

  @override
  String toString() =>
      'PeladaTeam(id: $id, name: $name, playerIds: $playerIds)';
}

bool _listEquals(List<String> a, List<String> b) {
  if (identical(a, b)) return true;
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}
