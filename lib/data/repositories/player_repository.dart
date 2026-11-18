import 'dart:convert';

import 'package:drift/drift.dart';

import '../../core/rating/rating.dart';
import '../database/app_database.dart';

/// Repositório de jogadores.
class PlayerRepository {
  const PlayerRepository(this.db);

  final AppDatabase db;

  /// Converte JSON de notas para [Map<Skill, int>].
  static Map<Skill, int> parseRatings(String notasJson) {
    if (notasJson.trim().isEmpty) return const {};
    try {
      final decoded = jsonDecode(notasJson) as Map<String, dynamic>;
      final result = <Skill, int>{};
      for (final entry in decoded.entries) {
        final skill = Skill.values
            .where((s) => s.name == entry.key)
            .firstOrNull;
        if (skill != null && entry.value is num) {
          result[skill] = (entry.value as num).toInt();
        }
      }
      return Map.unmodifiable(result);
    } catch (_) {
      return const {};
    }
  }

  /// Serializa [Map<Skill, int>] para JSON.
  static String encodeRatings(Map<Skill, int> ratings) {
    final map = {
      for (final entry in ratings.entries) entry.key.name: entry.value,
    };
    return jsonEncode(map);
  }

  Future<void> createPlayer(PlayersCompanion player) async {
    await db.into(db.players).insert(player);
  }

  Future<PlayerEntry?> getPlayer(String id) async {
    return (db.select(
      db.players,
    )..where((tbl) => tbl.id.equals(id))).getSingleOrNull();
  }

  Future<List<PlayerEntry>> getAllPlayers() async {
    return (db.select(
      db.players,
    )..orderBy([(tbl) => OrderingTerm.asc(tbl.nome)])).get();
  }

  Future<void> updatePlayer(PlayersCompanion player) async {
    await db.update(db.players).replace(player);
  }

  Future<void> updateEloAndGames({
    required String id,
    required double newElo,
    required int gamesPlayed,
  }) async {
    await (db.update(db.players)..where((tbl) => tbl.id.equals(id))).write(
      PlayersCompanion(elo: Value(newElo), jogos: Value(gamesPlayed)),
    );
  }

  Future<void> deletePlayer(String id) async {
    await db.transaction(() async {
      await (db.delete(
        db.attendance,
      )..where((tbl) => tbl.playerId.equals(id))).go();
      await (db.delete(db.players)..where((tbl) => tbl.id.equals(id))).go();
    });
  }

  Stream<PlayerEntry?> watchPlayer(String id) {
    return (db.select(
      db.players,
    )..where((tbl) => tbl.id.equals(id))).watchSingleOrNull();
  }

  Stream<List<PlayerEntry>> watchAllPlayers() {
    return (db.select(
      db.players,
    )..orderBy([(tbl) => OrderingTerm.asc(tbl.nome)])).watch();
  }
}
