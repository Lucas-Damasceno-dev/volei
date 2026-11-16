import 'package:drift/drift.dart';

import '../../core/turma/turma.dart';
import '../database/app_database.dart';

/// Repositório de turmas e suas ocorrências de peladas.
class TurmaRepository {
  const TurmaRepository(this.db);

  final AppDatabase db;

  /// Converte a linha de turma para o modelo de domínio [Recurrence].
  static Recurrence toRecurrence(TurmaEntry turma) {
    return Recurrence(
      weekday: turma.weekday,
      hour: turma.hour,
      minute: turma.minute,
      capacity: turma.capacity,
      openHoursBefore: turma.openHoursBefore,
      fixedPriorityHours: turma.fixedPriorityHours,
    );
  }

  // --- Operações de Turma ---

  Future<void> createTurma(TurmasCompanion turma) async {
    await db.into(db.turmas).insert(turma);
  }

  Future<TurmaEntry?> getTurma(String id) async {
    return (db.select(
      db.turmas,
    )..where((tbl) => tbl.id.equals(id))).getSingleOrNull();
  }

  Future<List<TurmaEntry>> getAllTurmas() async {
    return (db.select(
      db.turmas,
    )..orderBy([(tbl) => OrderingTerm.asc(tbl.nome)])).get();
  }

  Future<void> updateTurma(TurmasCompanion turma) async {
    await db.update(db.turmas).replace(turma);
  }

  Future<void> deleteTurma(String id) async {
    await db.transaction(() async {
      // Deleta presenças das ocorrências da turma
      final occs = await getOccurrences(id);
      for (final occ in occs) {
        await (db.delete(
          db.attendance,
        )..where((tbl) => tbl.occurrenceId.equals(occ.id))).go();
      }
      await (db.delete(
        db.occurrences,
      )..where((tbl) => tbl.turmaId.equals(id))).go();
      await (db.delete(db.turmas)..where((tbl) => tbl.id.equals(id))).go();
    });
  }

  Stream<List<TurmaEntry>> watchAllTurmas() {
    return (db.select(
      db.turmas,
    )..orderBy([(tbl) => OrderingTerm.asc(tbl.nome)])).watch();
  }

  // --- Operações de Ocorrências (Occurrences) ---

  Future<void> createOccurrence(OccurrencesCompanion occurrence) async {
    await db.into(db.occurrences).insert(occurrence);
  }

  Future<OccurrenceEntry?> getOccurrence(String id) async {
    return (db.select(
      db.occurrences,
    )..where((tbl) => tbl.id.equals(id))).getSingleOrNull();
  }

  Future<List<OccurrenceEntry>> getOccurrences(String turmaId) async {
    return (db.select(db.occurrences)
          ..where((tbl) => tbl.turmaId.equals(turmaId))
          ..orderBy([(tbl) => OrderingTerm.asc(tbl.data)]))
        .get();
  }

  Future<void> setOccurrenceCancelled(String id, bool cancelada) async {
    await (db.update(db.occurrences)..where((tbl) => tbl.id.equals(id))).write(
      OccurrencesCompanion(cancelada: Value(cancelada)),
    );
  }

  Future<void> deleteOccurrence(String id) async {
    await db.transaction(() async {
      await (db.delete(
        db.attendance,
      )..where((tbl) => tbl.occurrenceId.equals(id))).go();
      await (db.delete(db.occurrences)..where((tbl) => tbl.id.equals(id))).go();
    });
  }

  Stream<List<OccurrenceEntry>> watchOccurrences(String turmaId) {
    return (db.select(db.occurrences)
          ..where((tbl) => tbl.turmaId.equals(turmaId))
          ..orderBy([(tbl) => OrderingTerm.asc(tbl.data)]))
        .watch();
  }
}
