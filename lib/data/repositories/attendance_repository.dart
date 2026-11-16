import 'package:drift/drift.dart';

import '../../core/turma/turma.dart';
import '../database/app_database.dart';

/// Repositório de lista de presença (attendance) por ocorrência.
class AttendanceRepository {
  const AttendanceRepository(this.db);

  final AppDatabase db;

  /// Registra ou atualiza presença na ocorrência.
  Future<void> setAttendance(AttendanceCompanion attendance) async {
    await db
        .into(db.attendance)
        .insert(attendance, mode: InsertMode.insertOrReplace);
  }

  /// Retorna lista de presenças da ocorrência na ordem de chegada / confirmação.
  Future<List<AttendanceEntry>> getAttendance(String occurrenceId) async {
    return (db.select(db.attendance)
          ..where((tbl) => tbl.occurrenceId.equals(occurrenceId))
          ..orderBy([(tbl) => OrderingTerm.asc(tbl.ordem)]))
        .get();
  }

  /// Remove presença de um jogador em determinada ocorrência.
  Future<void> removeAttendance({
    required String occurrenceId,
    required String playerId,
  }) async {
    await (db.delete(db.attendance)..where(
          (tbl) =>
              tbl.occurrenceId.equals(occurrenceId) &
              tbl.playerId.equals(playerId),
        ))
        .go();
  }

  /// Observa presenças em tempo real de uma ocorrência.
  Stream<List<AttendanceEntry>> watchAttendance(String occurrenceId) {
    return (db.select(db.attendance)
          ..where((tbl) => tbl.occurrenceId.equals(occurrenceId))
          ..orderBy([(tbl) => OrderingTerm.asc(tbl.ordem)]))
        .watch();
  }

  /// Reconstrói o agregado [Roster] do domínio a partir dos registros do banco.
  Future<Roster> buildRoster({
    required String occurrenceId,
    required int capacity,
    Set<String> fixedMembers = const {},
    bool reserveActive = true,
  }) async {
    final rows = await getAttendance(occurrenceId);
    final confirmed = <String>[];
    final waiting = <String>[];

    for (final row in rows) {
      final s = row.status.toLowerCase();
      if (s == 'confirmed' || s == 'confirmado') {
        confirmed.add(row.playerId);
      } else {
        waiting.add(row.playerId);
      }
    }

    return Roster(
      capacity: capacity,
      confirmed: List.unmodifiable(confirmed),
      waiting: List.unmodifiable(waiting),
      fixedMembers: fixedMembers,
      reserveActive: reserveActive,
    );
  }
}
