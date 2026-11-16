import 'dart:convert';

import 'package:drift/drift.dart';

import '../../features/drill_editor/drill_model.dart';
import '../database/app_database.dart';

/// Repositório de treinos e pranchetas táticas (Drills).
class DrillRepository {
  const DrillRepository(this.db);

  final AppDatabase db;

  /// Salva ou atualiza um exercício [Drill].
  Future<void> saveDrill(Drill drill, {DateTime? updatedAt}) async {
    final payload = jsonEncode(drill.toJson());
    await db
        .into(db.drills)
        .insert(
          DrillsCompanion.insert(
            id: drill.id,
            title: Value(drill.title),
            data: payload,
            updatedAt: Value(updatedAt ?? DateTime.now()),
          ),
          mode: InsertMode.insertOrReplace,
        );
  }

  /// Busca um exercício por id.
  Future<Drill?> getDrill(String id) async {
    final row = await (db.select(
      db.drills,
    )..where((tbl) => tbl.id.equals(id))).getSingleOrNull();
    if (row == null) return null;
    final map = jsonDecode(row.data) as Map<String, dynamic>;
    return Drill.fromJson(map);
  }

  /// Retorna todos os exercícios cadastrados.
  Future<List<Drill>> getAllDrills() async {
    final rows = await (db.select(
      db.drills,
    )..orderBy([(tbl) => OrderingTerm.desc(tbl.updatedAt)])).get();

    return rows.map((r) {
      final map = jsonDecode(r.data) as Map<String, dynamic>;
      return Drill.fromJson(map);
    }).toList();
  }

  /// Remove um exercício por id.
  Future<void> deleteDrill(String id) async {
    await (db.delete(db.drills)..where((tbl) => tbl.id.equals(id))).go();
  }

  /// Stream reativo com todos os exercícios.
  Stream<List<Drill>> watchAllDrills() {
    return (db.select(
      db.drills,
    )..orderBy([(tbl) => OrderingTerm.desc(tbl.updatedAt)])).watch().map(
      (rows) => rows.map((r) {
        final map = jsonDecode(r.data) as Map<String, dynamic>;
        return Drill.fromJson(map);
      }).toList(),
    );
  }
}
