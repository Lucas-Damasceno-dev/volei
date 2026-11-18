import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:volei/core/match/match.dart';
import 'package:volei/data/database/app_database.dart';
import 'package:volei/data/repositories/match_event_repository.dart';
import 'package:volei/data/repositories/match_repository.dart';

void main() {
  late AppDatabase db;
  late MatchRepository matchRepo;
  late MatchEventRepository eventRepo;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    matchRepo = MatchRepository(db);
    eventRepo = MatchEventRepository(db);

    // Cria a partida para associar os eventos
    await matchRepo.createMatch(
      MatchesCompanion.insert(
        id: 'match-1',
        regras: '{}',
        times: '{}',
        status: 'active',
      ),
    );
  });

  tearDown(() async {
    await db.close();
  });

  group('MatchEventRepository', () {
    test('round-trip de todos os tipos de MatchEvent', () async {
      final events = <MatchEvent>[
        const RallyWon(1, Side.home),
        const RallyWon(2, Side.away),
        const RallyCorrected(3, targetSeq: 2, winner: Side.home),
        const RallyRemoved(4, targetSeq: 1),
        const ScoreAdjusted(5, side: Side.home, delta: 2),
        const ScoreAdjusted(6, side: Side.away, delta: -1),
        const UndoLast(7),
      ];

      for (final event in events) {
        await eventRepo.appendEvent(matchId: 'match-1', event: event);
      }

      final loaded = await eventRepo.getEvents('match-1');
      expect(loaded.length, equals(events.length));

      // 1. RallyWon
      expect(loaded[0], isA<RallyWon>());
      final rw1 = loaded[0] as RallyWon;
      expect(rw1.seq, equals(1));
      expect(rw1.winner, equals(Side.home));

      // 2. RallyWon
      expect(loaded[1], isA<RallyWon>());
      final rw2 = loaded[1] as RallyWon;
      expect(rw2.seq, equals(2));
      expect(rw2.winner, equals(Side.away));

      // 3. RallyCorrected
      expect(loaded[2], isA<RallyCorrected>());
      final rc = loaded[2] as RallyCorrected;
      expect(rc.seq, equals(3));
      expect(rc.targetSeq, equals(2));
      expect(rc.winner, equals(Side.home));

      // 4. RallyRemoved
      expect(loaded[3], isA<RallyRemoved>());
      final rr = loaded[3] as RallyRemoved;
      expect(rr.seq, equals(4));
      expect(rr.targetSeq, equals(1));

      // 5. ScoreAdjusted
      expect(loaded[4], isA<ScoreAdjusted>());
      final sa1 = loaded[4] as ScoreAdjusted;
      expect(sa1.seq, equals(5));
      expect(sa1.side, equals(Side.home));
      expect(sa1.delta, equals(2));

      // 6. ScoreAdjusted
      expect(loaded[5], isA<ScoreAdjusted>());
      final sa2 = loaded[5] as ScoreAdjusted;
      expect(sa2.seq, equals(6));
      expect(sa2.side, equals(Side.away));
      expect(sa2.delta, equals(-1));

      // 7. UndoLast
      expect(loaded[6], isA<UndoLast>());
      final ul = loaded[6] as UndoLast;
      expect(ul.seq, equals(7));
    });

    test(
      'devolve eventos em ordem de seq mesmo se inseridos em lote',
      () async {
        final events = <MatchEvent>[
          const RallyWon(10, Side.home),
          const RallyWon(5, Side.away),
          const RallyWon(20, Side.home),
          const RallyWon(1, Side.home),
        ];

        await eventRepo.appendEvents(matchId: 'match-1', events: events);

        final loaded = await eventRepo.getEvents('match-1');
        expect(loaded.map((e) => e.seq).toList(), equals([1, 5, 10, 20]));
      },
    );

    test(
      'projectMatch sobre eventos lidos do banco calcula placar e rotações',
      () async {
        // Cenário de partida completa
        final events = <MatchEvent>[
          const RallyWon(1, Side.home), // home saca e vence rali -> 1-0
          const RallyWon(
            2,
            Side.away,
          ), // away vence side-out -> 1-1, saque away, rotAway 2
          const RallyWon(
            3,
            Side.home,
          ), // home vence side-out -> 2-1, saque home, rotHome 2
          const ScoreAdjusted(
            4,
            side: Side.home,
            delta: 23,
          ), // 25-1 -> encerra set 1
          const RallyWon(5, Side.away), // set 2, primeiro saque away -> 0-1
          const UndoLast(6), // anula seq 5
        ];

        await eventRepo.appendEvents(matchId: 'match-1', events: events);

        final loaded = await eventRepo.getEvents('match-1');
        final score = projectMatch(loaded);

        // Verificação direta com o repositório
        final projectedFromRepo = await eventRepo.getProjectedScore('match-1');
        expect(projectedFromRepo.sets.length, equals(1));
        expect(projectedFromRepo.sets.first.home, equals(25));
        expect(projectedFromRepo.sets.first.away, equals(1));
        expect(projectedFromRepo.home, equals(0));
        expect(projectedFromRepo.away, equals(0));
        expect(score.sets, equals(projectedFromRepo.sets));
      },
    );

    test('watchEvents emite novos eventos adicionados', () async {
      final stream = eventRepo.watchEvents('match-1');
      final expectation = expectLater(
        stream,
        emitsInOrder([isEmpty, hasLength(2)]),
      );

      await eventRepo.appendEvents(
        matchId: 'match-1',
        events: const [RallyWon(1, Side.home), RallyWon(2, Side.away)],
      );

      await expectation;
    });

    test('round-trip de RallyWon com touches de scout (schema v3)', () async {
      const touches = [
        RallyTouchRecord(
          playerId: 'p1',
          playerName: 'Bruno',
          skill: 'reception',
          quality: '+',
        ),
        RallyTouchRecord(
          playerId: 'p2',
          playerName: 'Rafael',
          skill: 'attack',
          quality: '#',
          zone: 4,
        ),
      ];
      await eventRepo.appendEvent(
        matchId: 'match-1',
        event: const RallyWon(1, Side.home, touches: touches),
      );

      final loaded = await eventRepo.getEvents('match-1');
      expect(loaded, hasLength(1));
      final rw = loaded.single as RallyWon;
      expect(rw.winner, Side.home);
      expect(rw.touches, equals(touches));
    });
  });
}
