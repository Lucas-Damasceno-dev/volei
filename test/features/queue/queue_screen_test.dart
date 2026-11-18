import 'dart:convert';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:volei/core/match/match.dart';
import 'package:volei/core/queue/pelada_team.dart';
import 'package:volei/data/data.dart';
import 'package:volei/features/queue/queue.dart';

import '../../helpers/l10n.dart';
import '../../helpers/screen.dart';

void main() {
  group('QueueScreen', () {
    testScreen('Fila sem sessão → estado vazio', (tester) async {
      await pumpScreen(tester, const QueueScreen());

      expect(find.text(ptL10n.queueSessionEmptyTitle), findsOneWidget);
      expect(find.text(ptL10n.queueSessionEmptyMessage), findsOneWidget);
      expect(find.text(ptL10n.queueSessionDrawTeams), findsOneWidget);
      expect(find.text(ptL10n.queueSessionStartNextMatch), findsNothing);
      expect(find.text(ptL10n.queueSessionOpenScoreboard), findsNothing);
    });

    testScreen(
      'Sessão com 3 times e sem partida ativa → mostra os 2 em quadra e o 3º na fila; tocar Começar próximo jogo cria 1 partida em_andamento',
      (tester) async {
        final sampleTeams = [
          PeladaTeam(
            id: 'T1',
            name: 'Laranja',
            playerIds: ['p1', 'p2', 'p3', 'p4', 'p5', 'p6'],
          ),
          PeladaTeam(
            id: 'T2',
            name: 'Azul',
            playerIds: ['p7', 'p8', 'p9', 'p10', 'p11', 'p12'],
          ),
          PeladaTeam(id: 'T3', name: 'Verde', playerIds: ['p13', 'p14']),
        ];

        final db = await pumpScreen(
          tester,
          const QueueScreen(),
          seed: (database) async {
            final sessionRepo = PeladaSessionRepository(database);
            await sessionRepo.startSession(teams: sampleTeams);
          },
        );

        // Mostra os 2 em quadra (Laranja e Azul) e o 3º na fila (Verde)
        expect(find.text('Laranja'), findsWidgets);
        expect(find.text('Azul'), findsWidgets);
        expect(find.text('Verde'), findsOneWidget);

        // Botão Começar próximo jogo visível, Abrir placar invisível
        expect(find.text(ptL10n.queueSessionStartNextMatch), findsOneWidget);
        expect(find.text(ptL10n.queueSessionOpenScoreboard), findsNothing);

        // Toca em "Começar próximo jogo"
        await tester.runAsync(() async {
          await tester.tap(find.text(ptL10n.queueSessionStartNextMatch));
        });
        await settle(tester);

        // Verifica no banco se 1 partida em_andamento foi criada
        final matches = await MatchRepository(db).getAllMatches();
        expect(matches.length, 1);
        expect(matches.first.status, 'em_andamento');
      },
    );

    testScreen(
      'Com partida ativa → mostra Abrir placar, não Começar próximo jogo',
      (tester) async {
        final sampleTeams = [
          PeladaTeam(id: 'T1', name: 'Laranja', playerIds: ['p1']),
          PeladaTeam(id: 'T2', name: 'Azul', playerIds: ['p2']),
          PeladaTeam(id: 'T3', name: 'Verde', playerIds: ['p3']),
        ];

        await pumpScreen(
          tester,
          const QueueScreen(),
          seed: (database) async {
            final sessionRepo = PeladaSessionRepository(database);
            await sessionRepo.startSession(teams: sampleTeams);

            final matchRepo = MatchRepository(database);
            await matchRepo.createMatch(
              MatchesCompanion.insert(
                id: 'match-live-1',
                regras: '{}',
                times: '{"home": "Laranja", "away": "Azul", "homeTeamId": "T1", "awayTeamId": "T2"}',
                status: 'em_andamento',
              ),
            );
          },
        );

        expect(find.text(ptL10n.queueSessionOpenScoreboard), findsOneWidget);
        expect(find.text(ptL10n.queueSessionStartNextMatch), findsNothing);
      },
    );

    testScreen('Encerrar pelada com diálogo de confirmação encerra a sessão', (
      tester,
    ) async {
      final sampleTeams = [
        PeladaTeam(id: 'T1', name: 'Laranja', playerIds: ['p1']),
        PeladaTeam(id: 'T2', name: 'Azul', playerIds: ['p2']),
      ];

      final db = await pumpScreen(
        tester,
        const QueueScreen(),
        seed: (database) async {
          await PeladaSessionRepository(database)
              .startSession(teams: sampleTeams);
        },
      );

      expect(find.text(ptL10n.queueSessionEnd), findsOneWidget);

      // Toca no botão Encerrar pelada
      await tester.tap(find.text(ptL10n.queueSessionEnd));
      await settle(tester);

      // Diálogo aberto
      expect(find.text(ptL10n.queueSessionEndConfirmTitle), findsOneWidget);

      // Confirma encerramento
      await tester.runAsync(() async {
        await tester.tap(find.text(ptL10n.queueSessionEndConfirmAction));
      });
      await settle(tester);

      // Sessão encerrada no banco
      final activeSession = await PeladaSessionRepository(db)
          .getActiveSession();
      expect(activeSession, isNull);

      // Tela volta para estado vazio
      expect(find.text(ptL10n.queueSessionEmptyTitle), findsOneWidget);
    });

    testScreen(
      'Histórico mostra partidas encerradas da sessão mais recentes primeiro',
      (tester) async {
        final sampleTeams = [
          PeladaTeam(id: 'T1', name: 'Laranja', playerIds: ['p1']),
          PeladaTeam(id: 'T2', name: 'Azul', playerIds: ['p2']),
          PeladaTeam(id: 'T3', name: 'Verde', playerIds: ['p3']),
        ];

        await pumpScreen(
          tester,
          const QueueScreen(),
          seed: (database) async {
            await PeladaSessionRepository(database)
                .startSession(teams: sampleTeams);

            final matchRepo = MatchRepository(database);
            await matchRepo.createMatch(
              MatchesCompanion.insert(
                id: 'm1',
                regras: '{}',
                times: '{"home": "Laranja", "away": "Azul", "homeTeamId": "T1", "awayTeamId": "T2"}',
                status: 'finalizada',
                createdAt: Value(
                  DateTime.now().subtract(const Duration(minutes: 10)),
                ),
              ),
            );
            await matchRepo.createMatch(
              MatchesCompanion.insert(
                id: 'm2',
                regras: '{}',
                times: '{"home": "Laranja", "away": "Verde", "homeTeamId": "T1", "awayTeamId": "T3"}',
                status: 'finalizada',
                createdAt: Value(DateTime.now()),
              ),
            );
          },
        );

        expect(find.text('HISTÓRICO'), findsOneWidget);
        expect(
          find.text(ptL10n.queueMatchLogConsecutive('Laranja', 'Verde')),
          findsOneWidget,
        );
        expect(find.text('Laranja venceu Azul'), findsOneWidget);
      },
    );

    testScreen(
      'Fila-v2: deriva kicker da turma/regras, chips de MatchRules e card de campeão descansando',
      (tester) async {
        final sampleTeams = [
          PeladaTeam(id: 'T1', name: 'Laranja', playerIds: ['p1', 'p2']),
          PeladaTeam(id: 'T2', name: 'Azul', playerIds: ['p3', 'p4']),
          PeladaTeam(id: 'T3', name: 'Verde', playerIds: ['p5', 'p6']),
          PeladaTeam(id: 'T4', name: 'Roxo', playerIds: ['p7', 'p8']),
        ];

        await pumpScreen(
          tester,
          const QueueScreen(),
          seed: (database) async {
            await TurmaRepository(database).createTurma(
              TurmasCompanion.insert(
                id: 'turma-1',
                nome: 'Vôlei de Terça',
                weekday: 2,
                hour: 20,
              ),
            );

            final sessionRepo = PeladaSessionRepository(database);
            final sessionId = await sessionRepo.startSession(
              teams: sampleTeams,
              winsToRest: 2,
              regras: jsonEncode(MatchRules.quarteto4x4.toJson()),
            );

            // Laranja vence 2 seguidas e vai descansar
            await sessionRepo.recordWin(sessionId, 'T1');
            await sessionRepo.recordWin(sessionId, 'T1');
          },
        );

        expect(
          find.text(
            ptL10n.queueV2KickerWithGroup('Vôlei de Terça', 4, 4).toUpperCase(),
          ),
          findsOneWidget,
        );
        expect(find.text(ptL10n.queueRuleTwoWinsRest), findsOneWidget);
        expect(find.text(ptL10n.queueV2RuleGameToPoints(21)), findsOneWidget);
        expect(find.text(ptL10n.queueRestingHeader), findsOneWidget);
        expect(
          find.text(ptL10n.queueRestingSubtitle('Laranja')),
          findsOneWidget,
        );
        expect(find.text(ptL10n.queueChallengerTitle), findsOneWidget);
      },
    );

    testScreen(
      'Fila-v2: regras multi-set (official6x6) e winsToRest desligado (0) atualizam chips',
      (tester) async {
        final sampleTeams = [
          PeladaTeam(id: 'T1', name: 'Laranja', playerIds: ['p1']),
          PeladaTeam(id: 'T2', name: 'Azul', playerIds: ['p2']),
        ];

        await pumpScreen(
          tester,
          const QueueScreen(),
          seed: (database) async {
            await PeladaSessionRepository(database).startSession(
              teams: sampleTeams,
              winsToRest: 0,
              regras: jsonEncode(MatchRules.official6x6.toJson()),
            );
          },
        );

        expect(
          find.text(ptL10n.queueV2RuleSetsToPoints(3, 25)),
          findsOneWidget,
        );
        expect(find.text(ptL10n.queueRuleTwoWinsRest), findsNothing);
        expect(find.text(ptL10n.queueV2WaitingEmpty), findsOneWidget);
      },
    );
  });
}
