import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:volei/core/queue/pelada_team.dart';
import 'package:volei/data/database/app_database.dart';
import 'package:volei/data/repositories/pelada_session_repository.dart';

void main() {
  late AppDatabase db;
  late PeladaSessionRepository repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = PeladaSessionRepository(db);
  });

  tearDown(() async {
    await db.close();
  });

  final sampleTeams = [
    const PeladaTeam(id: 't1', name: 'Time 1', playerIds: ['p1', 'p2']),
    const PeladaTeam(id: 't2', name: 'Time 2', playerIds: ['p3', 'p4']),
    const PeladaTeam(id: 't3', name: 'Time 3', playerIds: ['p5', 'p6']),
    const PeladaTeam(id: 't4', name: 'Time 4', playerIds: ['p7', 'p8']),
  ];

  group('PeladaSessionRepository', () {
    test(
      'startSession com 4 times → playing = 2 primeiros, waiting = 2 últimos',
      () async {
        final sessionId = await repo.startSession(
          teams: sampleTeams,
          bench: ['sub1', 'sub2'],
        );

        final active = await repo.getActiveSession();
        expect(active, isNotNull);
        expect(active!.id, equals(sessionId));
        expect(active.status, equals('ativa'));
        expect(active.gameNumber, equals(1));
        expect(active.regras, equals('{}'));

        final teams = PeladaSessionRepository.decodeTeams(active.teams);
        expect(teams.length, equals(4));
        expect(teams[0].id, equals('t1'));

        final queue = PeladaSessionRepository.decodeQueue(active.queue);
        expect(queue.playing, equals(['t1', 't2']));
        expect(queue.waiting, equals(['t3', 't4']));
        expect(queue.resting, isNull);
        expect(queue.winsToRest, equals(2));
      },
    );

    test('startSession de novo encerra a anterior (só 1 ativa)', () async {
      final session1Id = await repo.startSession(teams: sampleTeams);
      final active1 = await repo.getActiveSession();
      expect(active1?.id, equals(session1Id));

      final session2Id = await repo.startSession(teams: sampleTeams);
      final active2 = await repo.getActiveSession();
      expect(active2?.id, equals(session2Id));

      // Verifica se a primeira sessão foi marcada como encerrada
      final allSessions = await db.select(db.peladaSessions).get();
      expect(allSessions.length, equals(2));

      final session1 = allSessions.firstWhere((s) => s.id == session1Id);
      final session2 = allSessions.firstWhere((s) => s.id == session2Id);
      expect(session1.status, equals('encerrada'));
      expect(session2.status, equals('ativa'));
    });

    test(
      'recordWin persiste (getActiveSession reflete novo queue e gameNumber 2)',
      () async {
        final sessionId = await repo.startSession(teams: sampleTeams);

        final newQueue = await repo.recordWin(sessionId, 't1');
        expect(newQueue.playing, equals(['t1', 't3']));
        expect(newQueue.waiting, equals(['t4', 't2']));
        expect(newQueue.streakOf('t1'), equals(1));

        final active = await repo.getActiveSession();
        expect(active, isNotNull);
        expect(active!.gameNumber, equals(2));

        final persistedQueue = PeladaSessionRepository.decodeQueue(
          active.queue,
        );
        expect(persistedQueue.playing, equals(['t1', 't3']));
        expect(persistedQueue.waiting, equals(['t4', 't2']));
        expect(persistedQueue.streakOf('t1'), equals(1));
      },
    );

    test('2 vitórias seguidas com 4 times → campeão em resting', () async {
      final sessionId = await repo.startSession(
        teams: sampleTeams,
        winsToRest: 2,
      );

      // Jogo 1: t1 vs t2 -> t1 vence (streak t1 = 1), fila: t4, t2; jogam t1 vs t3
      await repo.recordWin(sessionId, 't1');

      // Jogo 2: t1 vs t3 -> t1 vence novamente (streak t1 = 2)
      // Como winsToRest = 2 e waiting tinha 2 times (t4, t2), a regra de descanso é acionada:
      // t1 descansa, os 2 primeiros da fila (t4, t2) vão jogar, perdedor (t3) vai pro fim da fila
      final queueAfterGame2 = await repo.recordWin(sessionId, 't1');

      expect(queueAfterGame2.resting, equals('t1'));
      expect(queueAfterGame2.playing, equals(['t4', 't2']));
      expect(queueAfterGame2.waiting, equals(['t3']));
      expect(queueAfterGame2.streakOf('t1'), equals(0));

      final active = await repo.getActiveSession();
      expect(active!.gameNumber, equals(3));
      final persistedQueue = PeladaSessionRepository.decodeQueue(active.queue);
      expect(persistedQueue.resting, equals('t1'));
      expect(persistedQueue.playing, equals(['t4', 't2']));
      expect(persistedQueue.waiting, equals(['t3']));
    });

    test('endSession → getActiveSession null', () async {
      final sessionId = await repo.startSession(teams: sampleTeams);
      expect(await repo.getActiveSession(), isNotNull);

      await repo.endSession(sessionId);
      expect(await repo.getActiveSession(), isNull);

      final session = await (db.select(
        db.peladaSessions,
      )..where((tbl) => tbl.id.equals(sessionId))).getSingleOrNull();
      expect(session, isNotNull);
      expect(session!.status, equals('encerrada'));
    });

    test('watchActiveSession reflete sessão ativa', () async {
      expect(await repo.watchActiveSession().first, isNull);

      final sessionId = await repo.startSession(teams: sampleTeams);
      final active = await repo.watchActiveSession().first;
      expect(active?.id, equals(sessionId));

      await repo.endSession(sessionId);
      expect(await repo.watchActiveSession().first, isNull);
    });
  });
}
