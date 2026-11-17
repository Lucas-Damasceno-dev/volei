library;

import 'dart:convert';

/// Representação imutável dos times de uma partida, seus nomes e elencos.
class MatchTeams {
  const MatchTeams({
    this.homeName = '',
    this.awayName = '',
    this.homePlayerIds = const [],
    this.awayPlayerIds = const [],
    this.homeTeamId,
    this.awayTeamId,
  });

  final String homeName;
  final String awayName;
  final List<String> homePlayerIds;
  final List<String> awayPlayerIds;
  final String? homeTeamId;
  final String? awayTeamId;

  static const empty = MatchTeams();

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{
      'home': homeName,
      'away': awayName,
      'homePlayers': homePlayerIds,
      'awayPlayers': awayPlayerIds,
    };
    if (homeTeamId != null) map['homeTeamId'] = homeTeamId;
    if (awayTeamId != null) map['awayTeamId'] = awayTeamId;
    return map;
  }

  factory MatchTeams.fromJson(Map<String, dynamic> json) {
    final home = json['home']?.toString() ?? '';
    final away = json['away']?.toString() ?? '';
    final rawHomePlayers = json['homePlayers'];
    final rawAwayPlayers = json['awayPlayers'];
    final homeTeamId = json['homeTeamId']?.toString();
    final awayTeamId = json['awayTeamId']?.toString();

    final homePlayers = rawHomePlayers is List
        ? rawHomePlayers.map((e) => e?.toString() ?? '').toList()
        : const <String>[];
    final awayPlayers = rawAwayPlayers is List
        ? rawAwayPlayers.map((e) => e?.toString() ?? '').toList()
        : const <String>[];

    return MatchTeams(
      homeName: home,
      awayName: away,
      homePlayerIds: List.unmodifiable(homePlayers),
      awayPlayerIds: List.unmodifiable(awayPlayers),
      homeTeamId: homeTeamId,
      awayTeamId: awayTeamId,
    );
  }

  static MatchTeams tryParse(String? raw) {
    if (raw == null || raw.trim().isEmpty) {
      return empty;
    }
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return MatchTeams.fromJson(decoded);
      }
      if (decoded is Map) {
        return MatchTeams.fromJson(decoded.cast<String, dynamic>());
      }
    } catch (_) {}
    return empty;
  }

  MatchTeams copyWith({
    String? homeName,
    String? awayName,
    List<String>? homePlayerIds,
    List<String>? awayPlayerIds,
    String? homeTeamId,
    String? awayTeamId,
  }) => MatchTeams(
    homeName: homeName ?? this.homeName,
    awayName: awayName ?? this.awayName,
    homePlayerIds: homePlayerIds ?? this.homePlayerIds,
    awayPlayerIds: awayPlayerIds ?? this.awayPlayerIds,
    homeTeamId: homeTeamId ?? this.homeTeamId,
    awayTeamId: awayTeamId ?? this.awayTeamId,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MatchTeams &&
          other.homeName == homeName &&
          other.awayName == awayName &&
          other.homeTeamId == homeTeamId &&
          other.awayTeamId == awayTeamId &&
          _listEquals(other.homePlayerIds, homePlayerIds) &&
          _listEquals(other.awayPlayerIds, awayPlayerIds);

  @override
  int get hashCode => Object.hash(
    homeName,
    awayName,
    homeTeamId,
    awayTeamId,
    Object.hashAll(homePlayerIds),
    Object.hashAll(awayPlayerIds),
  );

  @override
  String toString() =>
      'MatchTeams(home: $homeName, away: $awayName, homePlayers: $homePlayerIds, awayPlayers: $awayPlayerIds, homeTeamId: $homeTeamId, awayTeamId: $awayTeamId)';
}

bool _listEquals(List<String> a, List<String> b) {
  if (identical(a, b)) return true;
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}
