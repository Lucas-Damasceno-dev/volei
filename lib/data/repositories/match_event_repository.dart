import 'dart:convert';

import 'package:drift/drift.dart';

import '../../core/match/match.dart';
import '../database/app_database.dart';

/// Repositório de eventos de partida (event sourcing, append-only).
class MatchEventRepository {
  const MatchEventRepository(this.db);

  final AppDatabase db;

  /// Serializa um [MatchEvent] do domínio para par (tipo, payload JSON).
  static (String tipo, String payload) serialize(MatchEvent event) {
    return switch (event) {
      RallyWon(:final winner, :final touches) => (
        'rally_won',
        jsonEncode({
          'winner': winner.name,
          if (touches.isNotEmpty)
            'touches': touches.map((t) => t.toJson()).toList(),
        }),
      ),
      RallyCorrected(:final targetSeq, :final winner) => (
        'rally_corrected',
        jsonEncode({'targetSeq': targetSeq, 'winner': winner.name}),
      ),
      RallyRemoved(:final targetSeq) => (
        'rally_removed',
        jsonEncode({'targetSeq': targetSeq}),
      ),
      ScoreAdjusted(:final side, :final delta) => (
        'score_adjusted',
        jsonEncode({'side': side.name, 'delta': delta}),
      ),
      UndoLast() => ('undo_last', jsonEncode(<String, dynamic>{})),
    };
  }

  /// Deserializa uma linha do banco para o [MatchEvent] correspondente.
  static MatchEvent deserialize({
    required int seq,
    required String tipo,
    required String payload,
  }) {
    final Map<String, dynamic> data = payload.isNotEmpty
        ? (jsonDecode(payload) as Map<String, dynamic>)
        : const {};

    return switch (tipo) {
      'rally_won' => RallyWon(
        seq,
        Side.values.byName(data['winner'] as String),
        touches: _decodeTouches(data['touches']),
      ),
      'rally_corrected' => RallyCorrected(
        seq,
        targetSeq: data['targetSeq'] as int,
        winner: Side.values.byName(data['winner'] as String),
      ),
      'rally_removed' => RallyRemoved(seq, targetSeq: data['targetSeq'] as int),
      'score_adjusted' => ScoreAdjusted(
        seq,
        side: Side.values.byName(data['side'] as String),
        delta: data['delta'] as int,
      ),
      'undo_last' => UndoLast(seq),
      _ => throw FormatException('Tipo de evento de rali desconhecido: $tipo'),
    };
  }

  static List<RallyTouchRecord> _decodeTouches(Object? raw) {
    if (raw is! List) return const [];
    final out = <RallyTouchRecord>[];
    for (final item in raw) {
      if (item is Map<String, dynamic>) {
        out.add(RallyTouchRecord.fromJson(item));
      } else if (item is Map) {
        out.add(RallyTouchRecord.fromJson(item.cast<String, dynamic>()));
      }
    }
    return List.unmodifiable(out);
  }

  /// Adiciona um evento ao log da partida.
  Future<void> appendEvent({
    required String matchId,
    required MatchEvent event,
    DateTime? createdAt,
  }) async {
    final (tipo, payload) = serialize(event);
    await db
        .into(db.matchEvents)
        .insert(
          MatchEventsCompanion.insert(
            matchId: matchId,
            seq: event.seq,
            tipo: tipo,
            payload: payload,
            createdAt: Value(createdAt ?? DateTime.now()),
          ),
        );
  }

  /// Adiciona múltiplos eventos em lote na mesma transação.
  Future<void> appendEvents({
    required String matchId,
    required List<MatchEvent> events,
  }) async {
    await db.batch((batch) {
      for (final event in events) {
        final (tipo, payload) = serialize(event);
        batch.insert(
          db.matchEvents,
          MatchEventsCompanion.insert(
            matchId: matchId,
            seq: event.seq,
            tipo: tipo,
            payload: payload,
            createdAt: Value(DateTime.now()),
          ),
        );
      }
    });
  }

  /// Retorna todos os eventos da partida ordenados por [seq].
  Future<List<MatchEvent>> getEvents(String matchId) async {
    final rows =
        await (db.select(db.matchEvents)
              ..where((tbl) => tbl.matchId.equals(matchId))
              ..orderBy([(tbl) => OrderingTerm.asc(tbl.seq)]))
            .get();

    return rows
        .map((r) => deserialize(seq: r.seq, tipo: r.tipo, payload: r.payload))
        .toList();
  }

  /// Stream reativo dos eventos da partida em ordem de [seq].
  Stream<List<MatchEvent>> watchEvents(String matchId) {
    return (db.select(db.matchEvents)
          ..where((tbl) => tbl.matchId.equals(matchId))
          ..orderBy([(tbl) => OrderingTerm.asc(tbl.seq)]))
        .watch()
        .map(
          (rows) => rows
              .map(
                (r) =>
                    deserialize(seq: r.seq, tipo: r.tipo, payload: r.payload),
              )
              .toList(),
        );
  }

  /// Projeta o placar da partida lendo todos os eventos do banco.
  Future<MatchScore> getProjectedScore(
    String matchId, {
    MatchRules rules = const MatchRules(),
    Side firstServer = Side.home,
  }) async {
    final events = await getEvents(matchId);
    return projectMatch(events, rules: rules, firstServer: firstServer);
  }
}
