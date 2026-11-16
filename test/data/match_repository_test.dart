import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:volei/data/database/app_database.dart';
import 'package:volei/data/repositories/match_repository.dart';

void main() {
  late AppDatabase db;
  late MatchRepository repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = MatchRepository(db);
  });

  tearDown(() async {
    await db.close();
  });

  group('MatchRepository', () {
    test('CRUD de partida e atualização de status', () async {
      await repo.createMatch(
        MatchesCompanion.insert(
          id: 'm-1',
          regras: '{"setsToWin": 3, "pointsPerSet": 25}',
          times: '{"home": ["p1", "p2"], "away": ["p3", "p4"]}',
          status: 'ativa',
          createdAt: Value(DateTime(2026, 11, 15, 18, 0)),
        ),
      );

      final match = await repo.getMatch('m-1');
      expect(match, isNotNull);
      expect(match!.status, equals('ativa'));
      expect(match.regras, contains('setsToWin'));

      await repo.updateMatchStatus('m-1', 'pausada');
      expect((await repo.getMatch('m-1'))!.status, equals('pausada'));

      await repo.updateMatchStatus('m-1', 'finalizada');
      expect((await repo.getMatch('m-1'))!.status, equals('finalizada'));

      final all = await repo.getAllMatches();
      expect(all.length, equals(1));

      await repo.deleteMatch('m-1');
      expect(await repo.getMatch('m-1'), isNull);
    });
  });
}
