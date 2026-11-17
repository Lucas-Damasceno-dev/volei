import 'dart:convert';

import 'package:drift/drift.dart';

import '../../core/queue/pelada_team.dart';
import '../../core/queue/queue.dart' as core;
import '../database/app_database.dart';

/// Repositório da sessão de pelada (times sorteados, banco e fila persistidos).
class PeladaSessionRepository {
  const PeladaSessionRepository(this.db);

  final AppDatabase db;

  /// Decodifica a lista de [PeladaTeam] a partir do JSON bruto.
  static List<PeladaTeam> decodeTeams(String raw) {
    if (raw.trim().isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        return decoded
            .map((item) {
              if (item is Map<String, dynamic>) {
                return PeladaTeam.fromJson(item);
              }
              if (item is Map) {
                return PeladaTeam.fromJson(item.cast<String, dynamic>());
              }
              return null;
            })
            .whereType<PeladaTeam>()
            .toList();
      }
    } catch (_) {}
    return const [];
  }

  /// Codifica a lista de [PeladaTeam] em JSON.
  static String encodeTeams(List<PeladaTeam> teams) =>
      jsonEncode(teams.map((t) => t.toJson()).toList());

  /// Decodifica o [core.QueueState] a partir do JSON bruto.
  static core.QueueState decodeQueue(String raw) {
    final decoded = jsonDecode(raw);
    if (decoded is Map<String, dynamic>) {
      return core.QueueState.fromJson(decoded);
    }
    if (decoded is Map) {
      return core.QueueState.fromJson(decoded.cast<String, dynamic>());
    }
    throw FormatException('Formato de fila inválido: $raw');
  }

  /// Codifica o [core.QueueState] em JSON.
  static String encodeQueue(core.QueueState queue) =>
      jsonEncode(queue.toJson());

  /// Encerra qualquer sessão ativa, inicia a fila com [teams] e cria nova sessão.
  Future<String> startSession({
    required List<PeladaTeam> teams,
    List<String> bench = const [],
    int winsToRest = 2,
    String? occurrenceId,
    String regras = '{}',
  }) async {
    final teamIds = teams.map((t) => t.id).toList();
    final initialQueue = core.startQueue(teamIds, winsToRest: winsToRest);
    final id = DateTime.now().microsecondsSinceEpoch.toString();

    await db.transaction(() async {
      await (db.update(db.peladaSessions)
            ..where((tbl) => tbl.status.equals('ativa')))
          .write(const PeladaSessionsCompanion(status: Value('encerrada')));

      await db
          .into(db.peladaSessions)
          .insert(
            PeladaSessionsCompanion.insert(
              id: id,
              occurrenceId: Value(occurrenceId),
              teams: encodeTeams(teams),
              bench: Value(jsonEncode(bench)),
              queue: encodeQueue(initialQueue),
              gameNumber: const Value(1),
              status: 'ativa',
              createdAt: Value(DateTime.now()),
              regras: Value(regras),
            ),
          );
    });

    return id;
  }

  /// Retorna a sessão ativa atual ou null caso não haja nenhuma.
  Future<PeladaSessionEntry?> getActiveSession() async {
    return (db.select(db.peladaSessions)
          ..where((tbl) => tbl.status.equals('ativa'))
          ..limit(1))
        .getSingleOrNull();
  }

  /// Observa a sessão ativa atual.
  Stream<PeladaSessionEntry?> watchActiveSession() {
    return (db.select(db.peladaSessions)
          ..where((tbl) => tbl.status.equals('ativa'))
          ..limit(1))
        .watchSingleOrNull();
  }

  /// Aplica a vitória de [winnerTeamId] na fila, incrementa [gameNumber] e persiste.
  Future<core.QueueState> recordWin(
    String sessionId,
    String winnerTeamId,
  ) async {
    return await db.transaction(() async {
      final session = await (db.select(
        db.peladaSessions,
      )..where((tbl) => tbl.id.equals(sessionId))).getSingleOrNull();

      if (session == null) {
        throw StateError('Sessão $sessionId não encontrada.');
      }

      final currentQueue = decodeQueue(session.queue);
      final nextQueue = core.recordWin(currentQueue, winnerTeamId);
      final nextGameNumber = session.gameNumber + 1;

      await (db.update(
        db.peladaSessions,
      )..where((tbl) => tbl.id.equals(sessionId))).write(
        PeladaSessionsCompanion(
          queue: Value(encodeQueue(nextQueue)),
          gameNumber: Value(nextGameNumber),
        ),
      );

      return nextQueue;
    });
  }

  /// Encerra a sessão com o [id] especificado.
  Future<void> endSession(String id) async {
    await (db.update(db.peladaSessions)..where((tbl) => tbl.id.equals(id)))
        .write(const PeladaSessionsCompanion(status: Value('encerrada')));
  }
}
