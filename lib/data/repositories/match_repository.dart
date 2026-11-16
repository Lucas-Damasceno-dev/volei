import 'package:drift/drift.dart';

import '../database/app_database.dart';

/// Repositório de partidas (metadados, regras, times e status).
class MatchRepository {
  const MatchRepository(this.db);

  final AppDatabase db;

  Future<void> createMatch(MatchesCompanion match) async {
    await db.into(db.matches).insert(match);
  }

  Future<MatchEntry?> getMatch(String id) async {
    return (db.select(
      db.matches,
    )..where((tbl) => tbl.id.equals(id))).getSingleOrNull();
  }

  Future<List<MatchEntry>> getAllMatches() async {
    return (db.select(
      db.matches,
    )..orderBy([(tbl) => OrderingTerm.desc(tbl.createdAt)])).get();
  }

  Future<void> updateMatchStatus(String id, String status) async {
    await (db.update(db.matches)..where((tbl) => tbl.id.equals(id))).write(
      MatchesCompanion(status: Value(status)),
    );
  }

  Future<void> updateMatch(MatchesCompanion match) async {
    await db.update(db.matches).replace(match);
  }

  Future<void> deleteMatch(String id) async {
    await db.transaction(() async {
      await (db.delete(
        db.matchEvents,
      )..where((tbl) => tbl.matchId.equals(id))).go();
      await (db.delete(db.matches)..where((tbl) => tbl.id.equals(id))).go();
    });
  }

  Stream<MatchEntry?> watchMatch(String id) {
    return (db.select(
      db.matches,
    )..where((tbl) => tbl.id.equals(id))).watchSingleOrNull();
  }

  Stream<List<MatchEntry>> watchAllMatches() {
    return (db.select(
      db.matches,
    )..orderBy([(tbl) => OrderingTerm.desc(tbl.createdAt)])).watch();
  }
}
