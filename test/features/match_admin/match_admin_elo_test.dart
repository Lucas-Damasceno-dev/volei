import 'dart:convert';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:volei/core/match/match.dart';
import 'package:volei/core/match/teams.dart';
import 'package:volei/core/queue/pelada_team.dart';
import 'package:volei/data/database/app_database.dart';
import 'package:volei/data/repositories/match_event_repository.dart';
import 'package:volei/data/repositories/match_repository.dart';
import 'package:volei/data/repositories/pelada_session_repository.dart';
import 'package:volei/data/repositories/player_repository.dart';
import 'package:volei/features/match_admin/match_admin.dart';

import '../../helpers/db.dart';

void main() {
  group(
    'MatchAdminNotifier - Atualização de Elo e Jogos ao encerrar partida',
    () {
      late AppDatabase db;
      late ProviderContainer container;
      late ProviderSubscription<MatchAdminState> sub;

      setUp(() {
        db = memoryDb();
        container = ProviderContainer(overrides: [dbOverride(db)]);
        sub = container.listen(matchAdminProvider, (_, _) {});
      });

      tearDown(() async {
        sub.close();
        container.dispose();
        await db.close();
      });

      Future<void> seedPlayers() async {
        final playerRepo = PlayerRepository(db);
        for (final id in ['p1', 'p2', 'p3', 'p4']) {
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

      Future<void> seedMatch({
        required String matchId,
        required String timesJson,
        List<MatchEvent>? events,
      }) async {
        final matchRepo = MatchRepository(db);
        await matchRepo.createMatch(
          MatchesCompanion.insert(
            id: matchId,
            regras: '{}',
            times: timesJson,
            status: 'em_andamento',
          ),
        );

        if (events != null && events.isNotEmpty) {
          final eventRepo = MatchEventRepository(db);
          await eventRepo.appendEvents(matchId: matchId, events: events);
        }
      }

      Future<void> waitForMatchReady() async {
        for (var i = 0; i < 100; i++) {
          if (container.read(matchAdminProvider).matchId != null) {
            return;
          }
          await Future<void>.delayed(const Duration(milliseconds: 10));
        }
        fail('Timeout aguardando matchAdminProvider carregar partida ativa');
      }

      test('(a) endMatch("FINALIZADA") atualiza elo (>1000 vencedores, <1000 perdedores) e incrementa jogos para todos', () async {
        await seedPlayers();
        await seedMatch(
          matchId: 'match-a',
          timesJson: jsonEncode({
            'home': 'LARANJA',
            'away': 'AZUL',
            'homePlayers': ['p1', 'p2'],
            'awayPlayers': ['p3', 'p4'],
          }),
          events: const [
            RallyWon(1, Side.home),
            RallyWon(2, Side.home),
            RallyWon(3, Side.away),
          ],
        );

        await waitForMatchReady();

        await container
            .read(matchAdminProvider.notifier)
            .endMatch('FINALIZADA');

        final playerRepo = PlayerRepository(db);
        final p1 = await playerRepo.getPlayer('p1');
        final p2 = await playerRepo.getPlayer('p2');
        final p3 = await playerRepo.getPlayer('p3');
        final p4 = await playerRepo.getPlayer('p4');

        expect(p1, isNotNull);
        expect(p2, isNotNull);
        expect(p3, isNotNull);
        expect(p4, isNotNull);

        expect(p1!.elo, greaterThan(1000.0));
        expect(p2!.elo, greaterThan(1000.0));
        expect(p3!.elo, lessThan(1000.0));
        expect(p4!.elo, lessThan(1000.0));

        expect(p1.jogos, equals(1));
        expect(p2.jogos, equals(1));
        expect(p3.jogos, equals(1));
        expect(p4.jogos, equals(1));
      });

      test(
        '(b) endMatch("ANULADA") não altera Elo nem jogos de nenhum jogador',
        () async {
          await seedPlayers();
          await seedMatch(
            matchId: 'match-b',
            timesJson: jsonEncode({
              'home': 'LARANJA',
              'away': 'AZUL',
              'homePlayers': ['p1', 'p2'],
              'awayPlayers': ['p3', 'p4'],
            }),
            events: const [
              RallyWon(1, Side.home),
              RallyWon(2, Side.home),
              RallyWon(3, Side.away),
            ],
          );

          await waitForMatchReady();

          await container.read(matchAdminProvider.notifier).endMatch('ANULADA');

          final playerRepo = PlayerRepository(db);
          final p1 = await playerRepo.getPlayer('p1');
          final p2 = await playerRepo.getPlayer('p2');
          final p3 = await playerRepo.getPlayer('p3');
          final p4 = await playerRepo.getPlayer('p4');

          expect(p1!.elo, equals(1000.0));
          expect(p2!.elo, equals(1000.0));
          expect(p3!.elo, equals(1000.0));
          expect(p4!.elo, equals(1000.0));

          expect(p1.jogos, equals(0));
          expect(p2.jogos, equals(0));
          expect(p3.jogos, equals(0));
          expect(p4.jogos, equals(0));
        },
      );

      test('(c) homePlayers contém id inexistente → é ignorado e os demais são atualizados', () async {
        await seedPlayers();
        await seedMatch(
          matchId: 'match-c',
          timesJson: jsonEncode({
            'home': 'LARANJA',
            'away': 'AZUL',
            'homePlayers': ['p1', 'p2', 'p-inexistente'],
            'awayPlayers': ['p3', 'p4'],
          }),
          events: const [
            RallyWon(1, Side.home),
            RallyWon(2, Side.home),
            RallyWon(3, Side.away),
          ],
        );

        await waitForMatchReady();

        await container
            .read(matchAdminProvider.notifier)
            .endMatch('FINALIZADA');

        final playerRepo = PlayerRepository(db);
        final p1 = await playerRepo.getPlayer('p1');
        final p2 = await playerRepo.getPlayer('p2');
        final p3 = await playerRepo.getPlayer('p3');
        final p4 = await playerRepo.getPlayer('p4');
        final ghost = await playerRepo.getPlayer('p-inexistente');

        expect(ghost, isNull);

        expect(p1!.elo, greaterThan(1000.0));
        expect(p2!.elo, greaterThan(1000.0));
        expect(p3!.elo, lessThan(1000.0));
        expect(p4!.elo, lessThan(1000.0));

        expect(p1.jogos, equals(1));
        expect(p2.jogos, equals(1));
        expect(p3.jogos, equals(1));
        expect(p4.jogos, equals(1));
      });

      test('(d) times no formato antigo (só nomes) → nada muda', () async {
        await seedPlayers();
        await seedMatch(
          matchId: 'match-d',
          timesJson: jsonEncode({'home': 'LARANJA', 'away': 'AZUL'}),
          events: const [
            RallyWon(1, Side.home),
            RallyWon(2, Side.home),
            RallyWon(3, Side.away),
          ],
        );

        await waitForMatchReady();

        await container
            .read(matchAdminProvider.notifier)
            .endMatch('FINALIZADA');

        final playerRepo = PlayerRepository(db);
        final p1 = await playerRepo.getPlayer('p1');
        final p2 = await playerRepo.getPlayer('p2');
        final p3 = await playerRepo.getPlayer('p3');
        final p4 = await playerRepo.getPlayer('p4');

        expect(p1!.elo, equals(1000.0));
        expect(p2!.elo, equals(1000.0));
        expect(p3!.elo, equals(1000.0));
        expect(p4!.elo, equals(1000.0));

        expect(p1.jogos, equals(0));
        expect(p2.jogos, equals(0));
        expect(p3.jogos, equals(0));
        expect(p4.jogos, equals(0));
      });

      test(
        'endMatch("FINALIZADA") numa partida da sessão avança a fila',
        () async {
          await seedPlayers();
          final sessionRepo = PeladaSessionRepository(db);
          final sessionId = await sessionRepo.startSession(
            teams: const [
              PeladaTeam(id: 'T1', name: 'Time 1', playerIds: ['p1', 'p2']),
              PeladaTeam(id: 'T2', name: 'Time 2', playerIds: ['p3', 'p4']),
              PeladaTeam(id: 'T3', name: 'Time 3', playerIds: ['p5', 'p6']),
            ],
          );

          await seedMatch(
            matchId: 'match-sessao-1',
            timesJson: jsonEncode(
              const MatchTeams(
                homeName: 'Time 1',
                awayName: 'Time 2',
                homeTeamId: 'T1',
                awayTeamId: 'T2',
                homePlayerIds: ['p1', 'p2'],
                awayPlayerIds: ['p3', 'p4'],
              ).toJson(),
            ),
            events: const [RallyWon(1, Side.home), RallyWon(2, Side.home)],
          );

          await waitForMatchReady();

          await container
              .read(matchAdminProvider.notifier)
              .endMatch('FINALIZADA');

          final active = await sessionRepo.getActiveSession();
          expect(active, isNotNull);
          expect(active!.id, equals(sessionId));
          expect(active.gameNumber, equals(2));

          final queue = PeladaSessionRepository.decodeQueue(active.queue);
          expect(queue.playing, equals(['T1', 'T3']));
          expect(queue.waiting, equals(['T2']));
        },
      );

      test(
        'endMatch("ANULADA") numa partida da sessão não avança a fila',
        () async {
          await seedPlayers();
          final sessionRepo = PeladaSessionRepository(db);
          final sessionId = await sessionRepo.startSession(
            teams: const [
              PeladaTeam(id: 'T1', name: 'Time 1', playerIds: ['p1', 'p2']),
              PeladaTeam(id: 'T2', name: 'Time 2', playerIds: ['p3', 'p4']),
              PeladaTeam(id: 'T3', name: 'Time 3', playerIds: ['p5', 'p6']),
            ],
          );

          await seedMatch(
            matchId: 'match-sessao-2',
            timesJson: jsonEncode(
              const MatchTeams(
                homeName: 'Time 1',
                awayName: 'Time 2',
                homeTeamId: 'T1',
                awayTeamId: 'T2',
                homePlayerIds: ['p1', 'p2'],
                awayPlayerIds: ['p3', 'p4'],
              ).toJson(),
            ),
            events: const [RallyWon(1, Side.home), RallyWon(2, Side.home)],
          );

          await waitForMatchReady();

          await container.read(matchAdminProvider.notifier).endMatch('ANULADA');

          final active = await sessionRepo.getActiveSession();
          expect(active, isNotNull);
          expect(active!.id, equals(sessionId));
          expect(active.gameNumber, equals(1));

          final queue = PeladaSessionRepository.decodeQueue(active.queue);
          expect(queue.playing, equals(['T1', 'T2']));
          expect(queue.waiting, equals(['T3']));
        },
      );
    },
  );
}
