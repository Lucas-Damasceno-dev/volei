import 'dart:convert';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:volei/core/match/match.dart';
import 'package:volei/core/match/teams.dart';
import 'package:volei/core/queue/pelada_team.dart';
import 'package:volei/data/database/app_database.dart';
import 'package:volei/data/providers.dart';
import 'package:volei/data/repositories/pelada_session_repository.dart';
import 'package:volei/data/repositories/player_repository.dart';
import 'package:volei/features/pelada/pelada.dart';

import '../../helpers/db.dart';

void main() {
  group('PeladaController', () {
    late AppDatabase db;
    late ProviderContainer container;
    late ProviderSubscription<PeladaController> sub;

    setUp(() {
      db = memoryDb();
      container = ProviderContainer(overrides: [dbOverride(db)]);
      sub = container.listen(peladaControllerProvider, (_, _) {});
    });

    tearDown(() async {
      sub.close();
      container.dispose();
      await db.close();
    });

    Future<void> seedPlayers(List<String> ids) async {
      final playerRepo = PlayerRepository(db);
      for (final id in ids) {
        await playerRepo.createPlayer(
          PlayersCompanion.insert(
            id: id,
            nome: 'Jogador $id',
            apelido: Value(id),
            posicao: 'ponteiro',
            mao: 'destro',
            elo: const Value(1000.0),
            jogos: const Value(0),
          ),
        );
      }
    }

    final t1Players = ['p1', 'p2', 'p3', 'p4', 'p5', 'p6'];
    final t2Players = ['p7', 'p8', 'p9', 'p10', 'p11', 'p12'];
    final t3Players = ['p13', 'p14'];

    final sampleTeams = [
      PeladaTeam(id: 'T1', name: 'Time A', playerIds: t1Players),
      PeladaTeam(id: 'T2', name: 'Time B', playerIds: t2Players),
      PeladaTeam(id: 'T3', name: 'Time C', playerIds: t3Players),
    ];

    test('startPelada com 3 times (6,6,2) e MatchRules.official6x6 → sessão ativa, 1 partida em_andamento T1×T2; com partida ativa → false', () async {
      await seedPlayers([...t1Players, ...t2Players, ...t3Players]);

      final controller = container.read(peladaControllerProvider);
      final started = await controller.startPelada(
        teams: sampleTeams,
        rules: MatchRules.official6x6,
      );

      expect(started, isTrue);

      final sessionRepo = container.read(peladaSessionRepositoryProvider);
      final session = await sessionRepo.getActiveSession();
      expect(session, isNotNull);
      expect(session!.status, 'ativa');
      expect(session.gameNumber, 1);

      final matchRepo = container.read(matchRepositoryProvider);
      final matches = await matchRepo.getAllMatches();
      expect(matches.length, 1);

      final match = matches.first;
      expect(match.status, 'em_andamento');

      final matchRules = MatchRules.fromJson(
        jsonDecode(match.regras) as Map<String, dynamic>,
      );
      expect(matchRules.playersPerSide, 6);

      final matchTeams = MatchTeams.fromJson(
        jsonDecode(match.times) as Map<String, dynamic>,
      );
      expect(matchTeams.homeTeamId, 'T1');
      expect(matchTeams.awayTeamId, 'T2');
      expect(matchTeams.homeName, 'Time A');
      expect(matchTeams.awayName, 'Time B');
      expect(matchTeams.homePlayerIds, t1Players);
      expect(matchTeams.awayPlayerIds, t2Players);

      // Tentativa de startPelada enquanto já existe partida ativa → false
      final secondStart = await controller.startPelada(
        teams: sampleTeams,
        rules: MatchRules.official6x6,
      );
      expect(secondStart, isFalse);
    });

    test('recordResult(T1 vence) → fila: playing [T1, T3], waiting [T2]; startNextMatch → T1 × T3 com T3 completado por 4 jogadores de T2', () async {
      await seedPlayers([...t1Players, ...t2Players, ...t3Players]);

      final controller = container.read(peladaControllerProvider);
      await controller.startPelada(
        teams: sampleTeams,
        rules: MatchRules.official6x6,
      );

      final matchRepo = container.read(matchRepositoryProvider);
      final initialMatches = await matchRepo.getAllMatches();
      final firstMatch = initialMatches.first;

      // T1 vence o jogo
      await controller.recordResult(firstMatch, Side.home);

      final sessionRepo = container.read(peladaSessionRepositoryProvider);
      final sessionAfterWin = await sessionRepo.getActiveSession();
      expect(sessionAfterWin, isNotNull);

      final queue = PeladaSessionRepository.decodeQueue(sessionAfterWin!.queue);
      expect(queue.playing, ['T1', 'T3']);
      expect(queue.waiting, ['T2']);

      // Encerra a primeira partida para liberar a criação da próxima
      await matchRepo.updateMatchStatus(firstMatch.id, 'finalizada');

      final nextMatchId = await controller.startNextMatch();
      expect(nextMatchId, isNotNull);

      final nextMatch = await matchRepo.getMatch(nextMatchId!);
      expect(nextMatch, isNotNull);
      expect(nextMatch!.status, 'em_andamento');

      final nextTeams = MatchTeams.fromJson(
        jsonDecode(nextMatch.times) as Map<String, dynamic>,
      );
      expect(nextTeams.homeTeamId, 'T1');
      expect(nextTeams.awayTeamId, 'T3');
      expect(nextTeams.homePlayerIds, t1Players);

      // T3 começou com 2 jogadores ('p13', 'p14') e foi completado por 4 jogadores de T2
      expect(nextTeams.awayPlayerIds.length, 6);
      expect(nextTeams.awayPlayerIds.sublist(0, 2), t3Players);
      expect(nextTeams.awayPlayerIds.sublist(2), ['p7', 'p8', 'p9', 'p10']);

      // Sem repetir ninguém de T1
      final homeSet = nextTeams.homePlayerIds.toSet();
      final awaySet = nextTeams.awayPlayerIds.toSet();
      expect(homeSet.intersection(awaySet), isEmpty);
    });

    test(
      'recordResult em partida sem homeTeamId (scout avulso) → fila inalterada',
      () async {
        await seedPlayers([...t1Players, ...t2Players, ...t3Players]);

        final controller = container.read(peladaControllerProvider);
        await controller.startPelada(
          teams: sampleTeams,
          rules: MatchRules.official6x6,
        );

        final sessionRepo = container.read(peladaSessionRepositoryProvider);
        final beforeSession = await sessionRepo.getActiveSession();
        expect(beforeSession, isNotNull);
        final beforeQueue = beforeSession!.queue;
        final beforeGameNumber = beforeSession.gameNumber;

        // Partida sem homeTeamId nem awayTeamId (scout avulso)
        final avulsoMatch = MatchEntry(
          id: 'scout-avulso-1',
          regras: '{}',
          times: jsonEncode(
            const MatchTeams(
              homeName: 'Time X',
              awayName: 'Time Y',
              homePlayerIds: ['p1'],
              awayPlayerIds: ['p2'],
            ).toJson(),
          ),
          status: 'finalizada',
          createdAt: DateTime.now(),
        );

        await controller.recordResult(avulsoMatch, Side.home);

        final afterSession = await sessionRepo.getActiveSession();
        expect(afterSession, isNotNull);
        expect(afterSession!.queue, equals(beforeQueue));
        expect(afterSession.gameNumber, equals(beforeGameNumber));
      },
    );
  });
}
