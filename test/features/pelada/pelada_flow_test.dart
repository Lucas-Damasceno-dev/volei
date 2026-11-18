import 'dart:convert';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:volei/core/draw/draw.dart';
import 'package:volei/core/match/match.dart';
import 'package:volei/core/match/teams.dart';
import 'package:volei/core/queue/pelada_team.dart';
import 'package:volei/data/database/app_database.dart';
import 'package:volei/data/providers.dart';
import 'package:volei/data/repositories/pelada_session_repository.dart';
import 'package:volei/data/repositories/player_repository.dart';
import 'package:volei/features/match_admin/match_admin.dart';
import 'package:volei/features/pelada/pelada.dart';
import 'package:volei/features/queue/queue.dart';

import '../../helpers/db.dart';

void main() {
  group('Pelada — fluxo completo ponta a ponta', () {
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

    Future<void> seedPlayers(int count) async {
      final playerRepo = PlayerRepository(db);
      for (var i = 1; i <= count; i++) {
        final id = 'p$i';
        await playerRepo.createPlayer(
          PlayersCompanion.insert(
            id: id,
            nome: 'Jogador $i',
            apelido: Value('J$i'),
            posicao: i % 6 == 1 ? 'levantador' : 'ponteiro',
            mao: 'destro',
            elo: const Value(1000.0),
            jogos: const Value(0),
          ),
        );
      }
    }

    List<MatchEvent> winningRallies(Side winner, {int points = 15}) => [
      for (var seq = 1; seq <= points; seq++) RallyWon(seq, winner),
    ];

    Future<MatchEntry> expectSingleActiveMatch({
      required String expectedHomeId,
      required String expectedAwayId,
      int expectedPlayersPerSide = 6,
    }) async {
      final matchRepo = container.read(matchRepositoryProvider);
      final allMatches = await matchRepo.getAllMatches();
      final active = allMatches
          .where((m) => PeladaController.isActiveMatchStatus(m.status))
          .toList();
      expect(
        active.length,
        1,
        reason: 'Deve existir exatamente 1 partida ativa por vez',
      );

      // Tentar iniciar outra partida enquanto já há uma ativa não deve duplicar
      final duplicate = await container
          .read(peladaControllerProvider)
          .startNextMatch();
      expect(duplicate, isNull);

      final match = active.single;
      final teams = MatchTeams.fromJson(
        jsonDecode(match.times) as Map<String, dynamic>,
      );
      expect(teams.homeTeamId, expectedHomeId);
      expect(teams.awayTeamId, expectedAwayId);
      expect(teams.homePlayerIds.length, expectedPlayersPerSide);
      expect(teams.awayPlayerIds.length, expectedPlayersPerSide);
      expect(
        teams.homePlayerIds.toSet().intersection(teams.awayPlayerIds.toSet()),
        isEmpty,
      );
      return match;
    }

    test('4 times de 6 (T1..T4): 5 partidas seguidas com descanso na 2ª vitória, fila, gameNumber e Elo', () async {
      await seedPlayers(24);

      final teams = [
        PeladaTeam(
          id: 'T1',
          name: 'Laranja',
          playerIds: [for (var i = 1; i <= 6; i++) 'p$i'],
        ),
        PeladaTeam(
          id: 'T2',
          name: 'Azul',
          playerIds: [for (var i = 7; i <= 12; i++) 'p$i'],
        ),
        PeladaTeam(
          id: 'T3',
          name: 'Verde',
          playerIds: [for (var i = 13; i <= 18; i++) 'p$i'],
        ),
        PeladaTeam(
          id: 'T4',
          name: 'Roxo',
          playerIds: [for (var i = 19; i <= 24; i++) 'p$i'],
        ),
      ];

      final pelada = container.read(peladaControllerProvider);
      final sessionRepo = container.read(peladaSessionRepositoryProvider);
      final eventRepo = container.read(matchEventRepositoryProvider);
      final playerRepo = container.read(playerRepositoryProvider);

      final started = await pelada.startPelada(
        teams: teams,
        rules: MatchRules.pelada15,
      );
      expect(started, isTrue);

      // --- Jogo 1: T1 × T2 -> T1 vence (1ª seguida) ---
      var session = (await sessionRepo.getActiveSession())!;
      expect(session.gameNumber, 1);
      var queue = PeladaSessionRepository.decodeQueue(session.queue);
      expect(queue.playing, ['T1', 'T2']);
      expect(queue.waiting, ['T3', 'T4']);
      expect(queue.resting, isNull);

      final m1 = await expectSingleActiveMatch(
        expectedHomeId: 'T1',
        expectedAwayId: 'T2',
      );
      await eventRepo.appendEvents(
        matchId: m1.id,
        events: winningRallies(Side.home),
      );
      await container.read(matchAdminProvider.notifier).endMatch('finalizada');

      session = (await sessionRepo.getActiveSession())!;
      expect(session.gameNumber, 2);
      queue = PeladaSessionRepository.decodeQueue(session.queue);
      expect(queue.playing, ['T1', 'T3']);
      expect(queue.waiting, ['T4', 'T2']);
      expect(queue.resting, isNull);
      expect(queue.streakOf('T1'), 1);
      expect(queue.streakOf('T2'), 0);

      final p1AfterG1 = (await playerRepo.getPlayer('p1'))!;
      final p7AfterG1 = (await playerRepo.getPlayer('p7'))!;
      expect(p1AfterG1.elo, greaterThan(1000.0));
      expect(p1AfterG1.jogos, 1);
      expect(p7AfterG1.elo, lessThan(1000.0));
      expect(p7AfterG1.jogos, 1);

      // --- Jogo 2: T1 × T3 -> T1 vence (2ª seguida -> T1 descansa!) ---
      expect(await pelada.startNextMatch(), isNotNull);
      final m2 = await expectSingleActiveMatch(
        expectedHomeId: 'T1',
        expectedAwayId: 'T3',
      );
      await eventRepo.appendEvents(
        matchId: m2.id,
        events: winningRallies(Side.home),
      );
      await container.read(matchAdminProvider.notifier).endMatch('finalizada');

      session = (await sessionRepo.getActiveSession())!;
      expect(session.gameNumber, 3);
      queue = PeladaSessionRepository.decodeQueue(session.queue);
      expect(queue.resting, 'T1');
      expect(queue.streakOf('T1'), 0);
      expect(queue.playing, ['T4', 'T2']);
      expect(queue.waiting, ['T3']);

      final p1AfterG2 = (await playerRepo.getPlayer('p1'))!;
      final p13AfterG2 = (await playerRepo.getPlayer('p13'))!;
      expect(p1AfterG2.elo, greaterThan(p1AfterG1.elo));
      expect(p1AfterG2.jogos, 2);
      expect(p13AfterG2.elo, lessThan(1000.0));
      expect(p13AfterG2.jogos, 1);

      // --- Jogo 3: T4 × T2 (vale vaga contra campeão T1) -> T4 vence ---
      expect(await pelada.startNextMatch(), isNotNull);
      final m3 = await expectSingleActiveMatch(
        expectedHomeId: 'T4',
        expectedAwayId: 'T2',
      );
      await eventRepo.appendEvents(
        matchId: m3.id,
        events: winningRallies(Side.home),
      );
      await container.read(matchAdminProvider.notifier).endMatch('finalizada');

      session = (await sessionRepo.getActiveSession())!;
      expect(session.gameNumber, 4);
      queue = PeladaSessionRepository.decodeQueue(session.queue);
      expect(queue.resting, isNull);
      expect(queue.playing, ['T1', 'T4']);
      expect(queue.waiting, ['T3', 'T2']);
      expect(queue.streakOf('T4'), 1);
      expect(queue.streakOf('T1'), 0);

      final p19AfterG3 = (await playerRepo.getPlayer('p19'))!;
      expect(p19AfterG3.elo, greaterThan(1000.0));
      expect(p19AfterG3.jogos, 1);

      // --- Jogo 4: T1 × T4 -> T4 vence (2ª seguida de T4 -> T4 descansa!) ---
      expect(await pelada.startNextMatch(), isNotNull);
      final m4 = await expectSingleActiveMatch(
        expectedHomeId: 'T1',
        expectedAwayId: 'T4',
      );
      await eventRepo.appendEvents(
        matchId: m4.id,
        events: winningRallies(Side.away),
      );
      await container.read(matchAdminProvider.notifier).endMatch('finalizada');

      session = (await sessionRepo.getActiveSession())!;
      expect(session.gameNumber, 5);
      queue = PeladaSessionRepository.decodeQueue(session.queue);
      expect(queue.resting, 'T4');
      expect(queue.streakOf('T4'), 0);
      expect(queue.playing, ['T3', 'T2']);
      expect(queue.waiting, ['T1']);

      final p1AfterG4 = (await playerRepo.getPlayer('p1'))!;
      final p19AfterG4 = (await playerRepo.getPlayer('p19'))!;
      expect(p1AfterG4.elo, lessThan(p1AfterG2.elo));
      expect(p1AfterG4.jogos, 3);
      expect(p19AfterG4.elo, greaterThan(p19AfterG3.elo));
      expect(p19AfterG4.jogos, 2);

      // --- Jogo 5: T3 × T2 (vale vaga contra campeão T4) -> T2 vence ---
      expect(await pelada.startNextMatch(), isNotNull);
      final m5 = await expectSingleActiveMatch(
        expectedHomeId: 'T3',
        expectedAwayId: 'T2',
      );
      await eventRepo.appendEvents(
        matchId: m5.id,
        events: winningRallies(Side.away),
      );
      await container.read(matchAdminProvider.notifier).endMatch('finalizada');

      session = (await sessionRepo.getActiveSession())!;
      expect(session.gameNumber, 6);
      queue = PeladaSessionRepository.decodeQueue(session.queue);
      expect(queue.resting, isNull);
      expect(queue.playing, ['T4', 'T2']);
      expect(queue.waiting, ['T1', 'T3']);
      expect(queue.streakOf('T2'), 1);
      expect(queue.streakOf('T3'), 0);

      final allMatches = await container
          .read(matchRepositoryProvider)
          .getAllMatches();
      expect(allMatches.length, 5);
      expect(allMatches.every((m) => m.status == 'finalizada'), isTrue);

      // Confere projeção da tela de Fila após os 5 jogos no mesmo segundo
      final queueSub = container.listen(queueProvider, (_, _) {});
      addTearDown(queueSub.close);
      final queueUiState = await container.read(queueProvider.future);
      expect(queueUiState, isNotNull);
      expect(queueUiState!.gameNumber, 6);
      expect(queueUiState.history.length, 5);
      expect(queueUiState.history[0].gameNumber, 5);
      expect(queueUiState.history[0].winner, 'Azul');
      expect(queueUiState.history[0].star, isFalse);
      expect(queueUiState.history[1].gameNumber, 4);
      expect(queueUiState.history[1].winner, 'Roxo');
      expect(queueUiState.history[1].star, isTrue);
      expect(queueUiState.history[3].gameNumber, 2);
      expect(queueUiState.history[3].winner, 'Laranja');
      expect(queueUiState.history[3].star, isTrue);
    });

    test('20 jogadores em 6x6 (sorteio com T4 incompleto de 2 jogadores): completa com perdedor anterior sem duplicar em quadra', () async {
      await seedPlayers(20);

      final drawPlayers = [
        for (var i = 1; i <= 20; i++)
          DrawPlayer('p$i', 3.0 + (i % 3) * 0.5, isSetter: i <= 4),
      ];
      final draw = drawPeladaTeams(drawPlayers, seed: 42, playersPerSide: 6);
      expect(draw.teams.map((t) => t.length).toList(), [6, 6, 6, 2]);

      final teams = [
        for (var i = 0; i < draw.teams.length; i++)
          PeladaTeam(
            id: 'T${i + 1}',
            name: 'Time ${i + 1}',
            playerIds: draw.teams[i],
          ),
      ];

      final pelada = container.read(peladaControllerProvider);
      final eventRepo = container.read(matchEventRepositoryProvider);
      final sessionRepo = container.read(peladaSessionRepositoryProvider);
      final playerRepo = container.read(playerRepositoryProvider);

      expect(
        await pelada.startPelada(teams: teams, rules: MatchRules.pelada15),
        isTrue,
      );

      // Jogo 1: T1 × T2 -> T1 vence -> fila waiting: [T4(2), T2(6)], playing: [T1, T3]
      final m1 = await expectSingleActiveMatch(
        expectedHomeId: 'T1',
        expectedAwayId: 'T2',
      );
      await eventRepo.appendEvents(
        matchId: m1.id,
        events: winningRallies(Side.home),
      );
      await container.read(matchAdminProvider.notifier).endMatch('finalizada');

      // Jogo 2: T1 × T3 -> T3 vence -> fila waiting: [T2(6), T1(6)], playing: [T3(6), T4(2)]
      expect(await pelada.startNextMatch(), isNotNull);
      final m2 = await expectSingleActiveMatch(
        expectedHomeId: 'T1',
        expectedAwayId: 'T3',
      );
      await eventRepo.appendEvents(
        matchId: m2.id,
        events: winningRallies(Side.away),
      );
      await container.read(matchAdminProvider.notifier).endMatch('finalizada');

      // Jogo 3: T3(6) × T4(2), onde último de waiting (perdedor anterior) é T1(6)
      final m3Id = await pelada.startNextMatch();
      expect(m3Id, isNotNull);
      final m3 = await expectSingleActiveMatch(
        expectedHomeId: 'T3',
        expectedAwayId: 'T4',
      );
      final m3Teams = MatchTeams.fromJson(
        jsonDecode(m3.times) as Map<String, dynamic>,
      );
      expect(m3Teams.homePlayerIds, teams[2].playerIds);
      expect(m3Teams.awayPlayerIds.sublist(0, 2), teams[3].playerIds);
      expect(
        m3Teams.awayPlayerIds.sublist(2),
        teams[0].playerIds.sublist(0, 4),
      );

      // T4 vence T3 -> T4 fica em quadra contra T2, e waiting fica [T1(6), T3(6)]
      await eventRepo.appendEvents(
        matchId: m3.id,
        events: winningRallies(Side.away),
      );
      await container.read(matchAdminProvider.notifier).endMatch('finalizada');

      final sessionAfterM3 = (await sessionRepo.getActiveSession())!;
      final queueAfterM3 = PeladaSessionRepository.decodeQueue(
        sessionAfterM3.queue,
      );
      expect(queueAfterM3.playing, ['T4', 'T2']);
      expect(queueAfterM3.waiting, ['T1', 'T3']);

      for (final pid in m3Teams.awayPlayerIds) {
        final p = (await playerRepo.getPlayer(pid))!;
        expect(p.jogos, greaterThanOrEqualTo(1));
      }
    });

    test('partida anulada ("anulada") não avança a fila nem altera Elo e permite rejogar o mesmo confronto', () async {
      await seedPlayers(24);

      final teams = [
        PeladaTeam(
          id: 'T1',
          name: 'Laranja',
          playerIds: [for (var i = 1; i <= 6; i++) 'p$i'],
        ),
        PeladaTeam(
          id: 'T2',
          name: 'Azul',
          playerIds: [for (var i = 7; i <= 12; i++) 'p$i'],
        ),
        PeladaTeam(
          id: 'T3',
          name: 'Verde',
          playerIds: [for (var i = 13; i <= 18; i++) 'p$i'],
        ),
        PeladaTeam(
          id: 'T4',
          name: 'Roxo',
          playerIds: [for (var i = 19; i <= 24; i++) 'p$i'],
        ),
      ];

      final pelada = container.read(peladaControllerProvider);
      final sessionRepo = container.read(peladaSessionRepositoryProvider);
      final matchRepo = container.read(matchRepositoryProvider);
      final eventRepo = container.read(matchEventRepositoryProvider);
      final playerRepo = container.read(playerRepositoryProvider);

      await pelada.startPelada(teams: teams, rules: MatchRules.pelada15);

      final voidedMatch = await expectSingleActiveMatch(
        expectedHomeId: 'T1',
        expectedAwayId: 'T2',
      );
      await eventRepo.appendEvents(
        matchId: voidedMatch.id,
        events: const [
          RallyWon(1, Side.home),
          RallyWon(2, Side.home),
          RallyWon(3, Side.away),
        ],
      );

      await container.read(matchAdminProvider.notifier).endMatch('anulada');

      final updatedVoided = (await matchRepo.getMatch(voidedMatch.id))!;
      expect(updatedVoided.status, 'anulada');

      final sessionAfterVoid = (await sessionRepo.getActiveSession())!;
      expect(sessionAfterVoid.gameNumber, 1);
      final queueAfterVoid = PeladaSessionRepository.decodeQueue(
        sessionAfterVoid.queue,
      );
      expect(queueAfterVoid.playing, ['T1', 'T2']);
      expect(queueAfterVoid.waiting, ['T3', 'T4']);
      expect(queueAfterVoid.resting, isNull);
      expect(queueAfterVoid.streakOf('T1'), 0);
      expect(queueAfterVoid.streakOf('T2'), 0);

      for (var i = 1; i <= 12; i++) {
        final p = (await playerRepo.getPlayer('p$i'))!;
        expect(p.elo, 1000.0);
        expect(p.jogos, 0);
      }

      // Rejoga o confronto T1 × T2 e finaliza normalmente com vitória de T2
      final replayedId = await pelada.startNextMatch();
      expect(replayedId, isNotNull);
      expect(replayedId, isNot(voidedMatch.id));

      final replayed = await expectSingleActiveMatch(
        expectedHomeId: 'T1',
        expectedAwayId: 'T2',
      );
      await eventRepo.appendEvents(
        matchId: replayed.id,
        events: winningRallies(Side.away),
      );
      await container.read(matchAdminProvider.notifier).endMatch('finalizada');

      final sessionAfterReplay = (await sessionRepo.getActiveSession())!;
      expect(sessionAfterReplay.gameNumber, 2);
      final queueAfterReplay = PeladaSessionRepository.decodeQueue(
        sessionAfterReplay.queue,
      );
      expect(queueAfterReplay.playing, ['T2', 'T3']);
      expect(queueAfterReplay.waiting, ['T4', 'T1']);

      final p1 = (await playerRepo.getPlayer('p1'))!;
      final p7 = (await playerRepo.getPlayer('p7'))!;
      expect(p1.elo, lessThan(1000.0));
      expect(p1.jogos, 1);
      expect(p7.elo, greaterThan(1000.0));
      expect(p7.jogos, 1);
    });

    test('isolamento por sessionId: histórico da nova pelada não herda jogos de sessão antiga com mesmos IDs', () async {
      await seedPlayers(12);
      final pelada = container.read(peladaControllerProvider);
      final sessionRepo = container.read(peladaSessionRepositoryProvider);
      final eventRepo = container.read(matchEventRepositoryProvider);

      final teams = [
        const PeladaTeam(
          id: 'T1',
          name: 'Laranja',
          playerIds: ['p1', 'p2', 'p3', 'p4'],
        ),
        const PeladaTeam(
          id: 'T2',
          name: 'Azul',
          playerIds: ['p5', 'p6', 'p7', 'p8'],
        ),
        const PeladaTeam(
          id: 'T3',
          name: 'Verde',
          playerIds: ['p9', 'p10', 'p11', 'p12'],
        ),
      ];

      const rules4x4 = MatchRules(
        setsToWin: 1,
        pointsPerSet: 15,
        tieBreakPoints: 15,
        minLead: 2,
        playersPerSide: 4,
        libero: false,
        rotation: true,
      );

      // Sessão 1: joga e finaliza 1 partida com T1 x T2
      final ok1 = await pelada.startPelada(teams: teams, rules: rules4x4);
      expect(ok1, isTrue);

      final s1 = (await sessionRepo.getActiveSession())!;
      final m1 = await expectSingleActiveMatch(
        expectedHomeId: 'T1',
        expectedAwayId: 'T2',
        expectedPlayersPerSide: 4,
      );
      expect(m1.sessionId, s1.id);

      await eventRepo.appendEvents(
        matchId: m1.id,
        events: winningRallies(Side.home),
      );
      await container.read(matchAdminProvider.notifier).endMatch('finalizada');

      final queueSub = container.listen(queueProvider, (_, _) {});
      addTearDown(queueSub.close);
      final queueS1 = await container.read(queueProvider.future);
      expect(queueS1!.history, hasLength(1));

      // Encerra Sessão 1 e inicia Sessão 2 usando os MESMOS IDs (T1, T2, T3)
      await sessionRepo.endSession(s1.id);
      final ok2 = await pelada.startPelada(teams: teams, rules: rules4x4);
      expect(ok2, isTrue);

      final s2 = (await sessionRepo.getActiveSession())!;
      expect(s2.id, isNot(s1.id));

      // Aguarda propagação do stream para o FutureProvider
      await Future<void>.delayed(const Duration(milliseconds: 30));

      // Histórico da Fila na Sessão 2 deve começar zerado
      final queueS2 = await container.read(queueProvider.future);
      expect(queueS2, isNotNull);
      expect(queueS2!.session.id, s2.id);
      expect(queueS2.history, isEmpty);
    });
  });
}
