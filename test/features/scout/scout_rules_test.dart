import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:volei/core/match/match.dart';
import 'package:volei/core/match/teams.dart';
import 'package:volei/data/database/app_database.dart';
import 'package:volei/data/providers.dart';
import 'package:volei/features/scout/scout.dart';

import '../../helpers/db.dart';

void main() {
  group('ScoutNotifier com regras pelada15', () {
    late AppDatabase db;
    late ProviderContainer container;

    setUp(() {
      db = memoryDb();
      container = ProviderContainer(overrides: [dbOverride(db)]);
    });

    tearDown(() async {
      container.dispose();
      await db.close();
    });

    test('15 ralis vencidos pelo Time A encerram o set (pelada15)', () async {
      final sub = container.listen(scoutProvider, (_, _) {});
      addTearDown(sub.close);

      final matchRepo = container.read(matchRepositoryProvider);
      await matchRepo.createMatch(
        MatchesCompanion.insert(
          id: 'partida-pelada15',
          regras: jsonEncode(MatchRules.pelada15.toJson()),
          times: jsonEncode(
            const MatchTeams(
              homeName: 'Time Laranja',
              awayName: 'Time Azul',
              homePlayerIds: ['p1', 'p2'],
              awayPlayerIds: ['p3', 'p4'],
            ).toJson(),
          ),
          status: 'em_andamento',
          createdAt: Value(DateTime.now()),
        ),
      );

      // Aguarda o activeMatchProvider sincronizar com o banco
      await container.read(activeMatchProvider.future);
      container.read(scoutProvider);

      final notifier = container.read(scoutProvider.notifier);

      // Pontua 14 vezes para o Time A
      for (var i = 0; i < 14; i++) {
        notifier.recordOurPoint();
        while (container.read(scoutProvider).matchEvents.length < i + 1) {
          await Future<void>.delayed(const Duration(milliseconds: 5));
        }
      }

      var state = container.read(scoutProvider);
      expect(state.homeScore, 14);
      expect(state.awayScore, 0);
      expect(state.setsHome, 0);
      expect(state.matchScore.sets, isEmpty);
      expect(state.matchScore.finished, isFalse);

      // 15º ponto do Time A: deve encerrar o set em 15-0 conforme pelada15
      notifier.recordOurPoint();
      while (container.read(scoutProvider).matchEvents.length < 15) {
        await Future<void>.delayed(const Duration(milliseconds: 5));
      }

      state = container.read(scoutProvider);
      expect(state.setsHome, 1);
      expect(state.matchScore.sets.length, 1);
      expect(state.matchScore.sets.first.home, 15);
      expect(state.matchScore.sets.first.away, 0);
      expect(state.matchScore.finished, isTrue);
      expect(state.matchScore.winner, Side.home);
    });
  });
}
