import 'dart:convert';

import '../database/app_database.dart';

String? _isoOrNull(DateTime? dt) => dt?.toUtc().toIso8601String();

/// Exporta todas as tabelas do [AppDatabase] em JSON legível (LGPD).
Future<String> exportDatabaseToJson(AppDatabase db) async {
  final players = await db.select(db.players).get();
  final turmas = await db.select(db.turmas).get();
  final occurrences = await db.select(db.occurrences).get();
  final attendance = await db.select(db.attendance).get();
  final matches = await db.select(db.matches).get();
  final matchEvents = await db.select(db.matchEvents).get();
  final drills = await db.select(db.drills).get();
  final feedbacks = await db.select(db.feedbacks).get();
  final peladaSessions = await db.select(db.peladaSessions).get();
  final appNotifications = await db.select(db.appNotifications).get();
  final appPreferences = await db.select(db.appPreferences).get();

  final payload = <String, Object?>{
    'schemaVersion': db.schemaVersion,
    'exportedAt': DateTime.now().toUtc().toIso8601String(),
    'players': [
      for (final p in players)
        {
          'id': p.id,
          'nome': p.nome,
          'apelido': p.apelido,
          'posicao': p.posicao,
          'mao': p.mao,
          'convidado': p.convidado,
          'notas': p.notas,
          'elo': p.elo,
          'jogos': p.jogos,
        },
    ],
    'turmas': [
      for (final t in turmas)
        {
          'id': t.id,
          'nome': t.nome,
          'local': t.local,
          'weekday': t.weekday,
          'hour': t.hour,
          'minute': t.minute,
          'capacity': t.capacity,
          'openHoursBefore': t.openHoursBefore,
          'fixedPriorityHours': t.fixedPriorityHours,
        },
    ],
    'occurrences': [
      for (final o in occurrences)
        {
          'id': o.id,
          'turmaId': o.turmaId,
          'data': o.data.toUtc().toIso8601String(),
          'cancelada': o.cancelada,
        },
    ],
    'attendance': [
      for (final a in attendance)
        {
          'id': a.id,
          'occurrenceId': a.occurrenceId,
          'playerId': a.playerId,
          'status': a.status,
          'ordem': a.ordem,
        },
    ],
    'matches': [
      for (final m in matches)
        {
          'id': m.id,
          'regras': m.regras,
          'times': m.times,
          'status': m.status,
          'sessionId': m.sessionId,
          'createdAt': _isoOrNull(m.createdAt),
        },
    ],
    'matchEvents': [
      for (final e in matchEvents)
        {
          'matchId': e.matchId,
          'seq': e.seq,
          'tipo': e.tipo,
          'payload': e.payload,
          'createdAt': _isoOrNull(e.createdAt),
        },
    ],
    'drills': [
      for (final d in drills)
        {
          'id': d.id,
          'title': d.title,
          'data': d.data,
          'updatedAt': _isoOrNull(d.updatedAt),
        },
    ],
    'feedbacks': [
      for (final f in feedbacks)
        {
          'id': f.id,
          'tipo': f.tipo,
          'texto': f.texto,
          'anexos': f.anexos,
          'status': f.status,
          'createdAt': _isoOrNull(f.createdAt),
        },
    ],
    'peladaSessions': [
      for (final s in peladaSessions)
        {
          'id': s.id,
          'occurrenceId': s.occurrenceId,
          'teams': s.teams,
          'bench': s.bench,
          'queue': s.queue,
          'gameNumber': s.gameNumber,
          'status': s.status,
          'regras': s.regras,
          'createdAt': s.createdAt.toUtc().toIso8601String(),
        },
    ],
    'appNotifications': [
      for (final n in appNotifications)
        {
          'id': n.id,
          'kind': n.kind,
          'payload': n.payload,
          'createdAt': n.createdAt.toUtc().toIso8601String(),
          'read': n.read,
          'actionDone': n.actionDone,
        },
    ],
    'appPreferences': [
      for (final pref in appPreferences) {'key': pref.key, 'value': pref.value},
    ],
  };

  return const JsonEncoder.withIndent('  ').convert(payload);
}
