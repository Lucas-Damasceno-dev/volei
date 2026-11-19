import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:volei/data/data.dart';

import '../helpers/db.dart';

void main() {
  test('exportDatabaseToJson exporta schema v5 e todas as 11 tabelas em JSON válido', () async {
    final db = memoryDb();
    addTearDown(db.close);

    final now = DateTime.utc(2026, 11, 18, 20, 0);

    await db
        .into(db.players)
        .insert(
          PlayersCompanion.insert(
            id: 'p1',
            nome: 'Lucas',
            apelido: const Value('Lu'),
            posicao: 'setter',
            mao: 'right',
          ),
        );
    await db
        .into(db.turmas)
        .insert(
          TurmasCompanion.insert(
            id: 't1',
            nome: 'Quinta 19h',
            local: const Value('Ginásio'),
            weekday: 4,
            hour: 19,
          ),
        );
    await db
        .into(db.occurrences)
        .insert(
          OccurrencesCompanion.insert(id: 'o1', turmaId: 't1', data: now),
        );
    await db
        .into(db.attendance)
        .insert(
          AttendanceCompanion.insert(
            id: 'a1',
            occurrenceId: 'o1',
            playerId: 'p1',
            status: 'confirmed',
            ordem: 1,
          ),
        );
    await db
        .into(db.matches)
        .insert(
          MatchesCompanion.insert(
            id: 'm1',
            regras: '{}',
            times: '{"home":["p1"],"away":[]}',
            status: 'finalizada',
            sessionId: const Value('s1'),
            createdAt: Value(now),
          ),
        );
    await db
        .into(db.matchEvents)
        .insert(
          MatchEventsCompanion.insert(
            matchId: 'm1',
            seq: 1,
            tipo: 'rally_won',
            payload: '{"side":"home"}',
            createdAt: Value(now),
          ),
        );
    await db
        .into(db.drills)
        .insert(
          DrillsCompanion.insert(
            id: 'd1',
            title: const Value('Saque'),
            data: '{"steps":[]}',
            updatedAt: Value(now),
          ),
        );
    await db
        .into(db.feedbacks)
        .insert(
          FeedbacksCompanion.insert(
            id: 'f1',
            tipo: 'suggestion',
            texto: 'Mais treinos',
            status: 'sent',
            createdAt: Value(now),
          ),
        );
    await db
        .into(db.peladaSessions)
        .insert(
          PeladaSessionsCompanion.insert(
            id: 's1',
            teams: '[]',
            queue: '{"playing":["T1","T2"]}',
            status: 'ativa',
            createdAt: Value(now),
          ),
        );
    await db
        .into(db.appNotifications)
        .insert(
          AppNotificationsCompanion.insert(
            id: 'n1',
            kind: 'mvp',
            createdAt: now,
          ),
        );
    await PreferencesRepository(db).set('settings.language', 'en');

    final rawJson = await exportDatabaseToJson(db);
    final decoded = jsonDecode(rawJson) as Map<String, dynamic>;

    expect(decoded['schemaVersion'], equals(5));
    expect(
      () => DateTime.parse(decoded['exportedAt'] as String),
      returnsNormally,
    );

    expect((decoded['players'] as List).single['id'], equals('p1'));
    expect((decoded['turmas'] as List).single['id'], equals('t1'));
    expect((decoded['occurrences'] as List).single['id'], equals('o1'));
    expect((decoded['attendance'] as List).single['id'], equals('a1'));
    expect((decoded['matches'] as List).single['id'], equals('m1'));
    expect((decoded['matchEvents'] as List).single['matchId'], equals('m1'));
    expect((decoded['drills'] as List).single['id'], equals('d1'));
    expect((decoded['feedbacks'] as List).single['id'], equals('f1'));
    expect((decoded['peladaSessions'] as List).single['id'], equals('s1'));
    expect((decoded['appNotifications'] as List).single['id'], equals('n1'));
    expect(
      (decoded['appPreferences'] as List).single['key'],
      equals('settings.language'),
    );
  });
}
