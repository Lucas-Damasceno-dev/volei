import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:volei/core/match/match.dart';
import 'package:volei/core/match/teams.dart';
import 'package:volei/data/database/app_database.dart';
import 'package:volei/data/providers.dart';
import 'package:volei/features/draw/draw.dart';

import '../../helpers/db.dart';

void main() {
  group('DrawController startMatch', () {
    late AppDatabase db;
    late ProviderContainer container;

    setUp(() {
      db = memoryDb();
      container = ProviderContainer(
        overrides: [
          dbOverride(db),
          drawAutoTimersProvider.overrideWithValue(false),
          drawPlayersProvider.overrideWith(
            (ref) => Stream.value([
              const DrawPlayerInfo(
                id: 'p1',
                name: 'Bruno',
                position: PlayerPosition.setter,
                rating: 4.5,
              ),
              const DrawPlayerInfo(
                id: 'p2',
                name: 'Gui',
                position: PlayerPosition.setter,
                rating: 4.0,
              ),
              const DrawPlayerInfo(
                id: 'p3',
                name: 'Rafa',
                position: PlayerPosition.outside,
                rating: 4.2,
              ),
              const DrawPlayerInfo(
                id: 'p4',
                name: 'Caio',
                position: PlayerPosition.middle,
                rating: 3.8,
              ),
            ]),
          ),
        ],
      );
    });

    tearDown(() async {
      container.dispose();
      await db.close();
    });

    test('startMatch(MatchRules.pelada21) cria 1 partida em_andamento com regras e times decodificados', () async {
      final sub = container.listen(drawControllerProvider, (_, _) {});
      addTearDown(sub.close);

      // Aguarda jogadores emitidos e popula estado do sorteio
      await container.read(drawPlayersProvider.future);
      container.read(drawControllerProvider);

      final notifier = container.read(drawControllerProvider.notifier);
      final created = await notifier.startMatch(MatchRules.pelada21);

      expect(created, isTrue);

      final matchRepo = container.read(matchRepositoryProvider);
      final allMatches = await matchRepo.getAllMatches();
      expect(allMatches.length, 1);

      final match = allMatches.first;
      expect(match.status, 'em_andamento');

      final decodedRules = MatchRules.fromJson(
        jsonDecode(match.regras) as Map<String, dynamic>,
      );
      expect(decodedRules, equals(MatchRules.pelada21));

      final teams = MatchTeams.fromJson(
        jsonDecode(match.times) as Map<String, dynamic>,
      );
      expect(teams.homePlayerIds, isNotEmpty);
      expect(teams.awayPlayerIds, isNotEmpty);
      final allAssignedIds = [...teams.homePlayerIds, ...teams.awayPlayerIds];
      expect(allAssignedIds, containsAll(['p1', 'p2', 'p3', 'p4']));
    });

    test('com partida ativa semeada retorna false e não cria outra', () async {
      final sub = container.listen(drawControllerProvider, (_, _) {});
      addTearDown(sub.close);

      final matchRepo = container.read(matchRepositoryProvider);
      await matchRepo.createMatch(
        MatchesCompanion.insert(
          id: 'partida-ativa-existente',
          regras: jsonEncode(MatchRules.official6x6.toJson()),
          times: jsonEncode(
            const MatchTeams(
              homeName: 'A',
              awayName: 'B',
              homePlayerIds: ['p1'],
              awayPlayerIds: ['p2'],
            ).toJson(),
          ),
          status: 'em_andamento',
        ),
      );

      final notifier = container.read(drawControllerProvider.notifier);
      final created = await notifier.startMatch(MatchRules.pelada21);

      expect(created, isFalse);

      final allMatches = await matchRepo.getAllMatches();
      expect(allMatches.length, 1);
      expect(allMatches.first.id, 'partida-ativa-existente');
    });

    test(
      'com partida pausada semeada retorna false e não cria outra',
      () async {
        final sub = container.listen(drawControllerProvider, (_, _) {});
        addTearDown(sub.close);

        final matchRepo = container.read(matchRepositoryProvider);
        await matchRepo.createMatch(
          MatchesCompanion.insert(
            id: 'partida-pausada-existente',
            regras: jsonEncode(MatchRules.official6x6.toJson()),
            times: jsonEncode(
              const MatchTeams(
                homeName: 'A',
                awayName: 'B',
                homePlayerIds: ['p1'],
                awayPlayerIds: ['p2'],
              ).toJson(),
            ),
            status: 'pausada',
          ),
        );

        final notifier = container.read(drawControllerProvider.notifier);
        final created = await notifier.startMatch(MatchRules.pelada21);

        expect(created, isFalse);

        final allMatches = await matchRepo.getAllMatches();
        expect(allMatches.length, 1);
        expect(allMatches.first.id, 'partida-pausada-existente');
      },
    );
  });
}
