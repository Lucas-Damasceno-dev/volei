import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:volei/app/routes.dart';
import 'package:volei/app/theme.dart';
import 'package:volei/core/match/match.dart';
import 'package:volei/core/match/teams.dart';
import 'package:volei/core/queue/pelada_team.dart';
import 'package:volei/core/queue/queue.dart';
import 'package:volei/data/data.dart';
import 'package:volei/features/drill_editor/drill_model.dart';
import 'package:volei/features/home/home.dart';
import 'package:volei/ui/widgets.dart';

import '../../helpers/db.dart';
import '../../helpers/l10n.dart';
import '../../helpers/screen.dart';

Future<void> _seedTurmaWith2Confirmed(AppDatabase db) async {
  final turmaRepo = TurmaRepository(db);
  final playerRepo = PlayerRepository(db);
  final attRepo = AttendanceRepository(db);

  await turmaRepo.createTurma(
    TurmasCompanion.insert(
      id: 't1',
      nome: 'Vôlei de Quinta',
      local: const Value('Ginásio Municipal'),
      weekday: 4,
      hour: 19,
      minute: const Value(30),
      capacity: const Value(18),
    ),
  );

  await playerRepo.createPlayer(
    PlayersCompanion.insert(
      id: 'p_voce',
      nome: 'Lucas Dias',
      apelido: const Value('Lucas'),
      posicao: 'opposite',
      mao: 'destro',
      elo: const Value(1284.0),
      jogos: const Value(10),
    ),
  );
  await playerRepo.createPlayer(
    PlayersCompanion.insert(
      id: 'p1',
      nome: 'Carlos',
      posicao: 'outside',
      mao: 'destro',
    ),
  );
  await playerRepo.createPlayer(
    PlayersCompanion.insert(
      id: 'p2',
      nome: 'Mariana',
      posicao: 'setter',
      mao: 'destro',
    ),
  );

  await turmaRepo.createOccurrence(
    OccurrencesCompanion.insert(
      id: 'occ1',
      turmaId: 't1',
      data: DateTime(2026, 11, 19, 19, 30),
      cancelada: const Value(false),
    ),
  );

  await attRepo.setAttendance(
    AttendanceCompanion.insert(
      id: 'att1',
      occurrenceId: 'occ1',
      playerId: 'p1',
      status: 'confirmed',
      ordem: 1,
    ),
  );
  await attRepo.setAttendance(
    AttendanceCompanion.insert(
      id: 'att2',
      occurrenceId: 'occ1',
      playerId: 'p2',
      status: 'confirmed',
      ordem: 2,
    ),
  );
}

List<MatchEvent> _buildSetEvents(int startSeq, int homePoints, int awayPoints) {
  final events = <MatchEvent>[];
  var seq = startSeq;
  final common = homePoints < awayPoints ? homePoints : awayPoints;
  for (var i = 0; i < common; i++) {
    events.add(RallyWon(seq++, Side.home));
    events.add(RallyWon(seq++, Side.away));
  }
  for (var i = common; i < homePoints; i++) {
    events.add(RallyWon(seq++, Side.home));
  }
  for (var i = common; i < awayPoints; i++) {
    events.add(RallyWon(seq++, Side.away));
  }
  return events;
}

void main() {
  testScreen('sem turma: mantém estado vazio e callbacks de criação/scout', (
    tester,
  ) async {
    var createCalled = false;
    var scoutCalled = false;

    await pumpScreen(
      tester,
      HomeScreen(
        onCreateTurma: () => createCalled = true,
        onSoloScout: () => scoutCalled = true,
      ),
    );

    expect(find.text(ptL10n.homeKicker), findsOneWidget);
    expect(find.text(ptL10n.homeEmptyTitle.toUpperCase()), findsOneWidget);
    expect(find.text(ptL10n.homeEmptyMessage), findsOneWidget);
    expect(find.text(ptL10n.homeBtnCreateTurma), findsOneWidget);
    expect(find.text(ptL10n.homeBtnJoinWithInvite), findsOneWidget);
    expect(find.text(ptL10n.homeBtnSoloScout), findsOneWidget);

    await tester.ensureVisible(find.text(ptL10n.homeBtnCreateTurma));
    await settle(tester);
    await tester.tap(find.text(ptL10n.homeBtnCreateTurma));
    await settle(tester);
    expect(createCalled, isTrue);

    await tester.ensureVisible(find.text(ptL10n.homeBtnSoloScout));
    await settle(tester);
    await tester.tap(find.text(ptL10n.homeBtnSoloScout));
    await settle(tester);
    expect(scoutCalled, isTrue);
  });

  testScreen(
    'turma com 2 confirmados: exibe cabeçalho v2, card PRÓXIMA PELADA, 2/18 confirmados e botão de confirmar presença',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await pumpScreen(
        tester,
        HomeScreen(now: DateTime(2026, 11, 15, 13, 30)),
        seed: _seedTurmaWith2Confirmed,
      );

      expect(find.text('DOM · 15 NOV'), findsOneWidget);
      expect(find.text(ptL10n.homeV2Title.toUpperCase()), findsOneWidget);
      expect(find.text('LD'), findsOneWidget);

      expect(find.text(ptL10n.homeV2NextPeladaKicker('6x6')), findsOneWidget);
      expect(find.text('QUI 19:30'), findsOneWidget);
      expect(find.text('Ginásio Municipal'), findsOneWidget);
      expect(find.text('4d 06h'), findsOneWidget);
      expect(find.text(ptL10n.homeV2CountdownRemaining), findsOneWidget);
      expect(find.text('CA'), findsOneWidget);
      expect(find.text('MA'), findsOneWidget);
      expect(find.text(ptL10n.homeV2ConfirmedCount(2, 18)), findsOneWidget);
      expect(find.text(ptL10n.homeV2BtnConfirmPresence), findsOneWidget);
      expect(find.text(ptL10n.homeV2BtnDraw), findsOneWidget);
    },
  );

  testScreen('tocar em confirmar presença: botão vira confirmado após settle', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      HomeScreen(now: DateTime(2026, 11, 15, 13, 30)),
      seed: _seedTurmaWith2Confirmed,
    );

    expect(find.text(ptL10n.homeV2BtnConfirmPresence), findsOneWidget);
    expect(find.text(ptL10n.homeV2ConfirmedCount(2, 18)), findsOneWidget);

    await tester.runAsync(() async {
      await tester.tap(find.text(ptL10n.homeV2BtnConfirmPresence));
    });
    await settle(tester);

    expect(find.text(ptL10n.homeV2BtnPresenceConfirmed), findsOneWidget);
    expect(find.text(ptL10n.homeV2ConfirmedCount(3, 18)), findsOneWidget);
  });

  testScreen(
    'alerta de hegemonia: ausente sem sessão ativa e presente quando um time tem streak >= 3',
    (tester) async {
      final db = await pumpScreen(
        tester,
        HomeScreen(now: DateTime(2026, 11, 15, 13, 30)),
        seed: _seedTurmaWith2Confirmed,
      );

      // Sem sessão ativa → alerta ausente
      expect(find.text(ptL10n.homeV2HegemonyKicker), findsNothing);

      // Cria sessão ativa com time Laranja com streak 3
      await tester.runAsync(() async {
        const teams = [
          PeladaTeam(id: 't_orange', name: 'Laranja', playerIds: ['p1']),
          PeladaTeam(id: 't_blue', name: 'Azul', playerIds: ['p2']),
          PeladaTeam(id: 't_green', name: 'Verde', playerIds: ['p_voce']),
        ];
        const queue = QueueState(
          playing: ['t_orange', 't_blue'],
          waiting: ['t_green'],
          streak: {'t_orange': 3},
          winsToRest: 0,
        );
        await db
            .into(db.peladaSessions)
            .insert(
              PeladaSessionsCompanion.insert(
                id: 's1',
                teams: PeladaSessionRepository.encodeTeams(teams),
                queue: PeladaSessionRepository.encodeQueue(queue),
                status: 'ativa',
              ),
            );
      });
      await settle(tester);

      expect(find.text(ptL10n.homeV2HegemonyKicker), findsOneWidget);
      expect(
        find.text(ptL10n.homeV2HegemonyTitle('Laranja', 3)),
        findsOneWidget,
      );
      expect(find.text(ptL10n.homeV2HegemonySubtitle), findsOneWidget);
    },
  );

  testScreen(
    'métricas e último jogo: exibe Elo real, traço em métricas sem dado e projeta sets da última partida finalizada',
    (tester) async {
      final db = await pumpScreen(
        tester,
        HomeScreen(now: DateTime(2026, 11, 15, 13, 30)),
        seed: _seedTurmaWith2Confirmed,
      );

      // Elo real (1.284), Ataque e Treinos sem dado ("—"), sem card de último jogo
      expect(find.text(ptL10n.homeV2MetricElo), findsOneWidget);
      expect(find.text('1.284'), findsOneWidget);
      expect(find.text(ptL10n.homeV2MetricAttack), findsOneWidget);
      expect(find.text(ptL10n.homeV2MetricWorkouts), findsOneWidget);
      expect(find.text(ptL10n.homeV2MetricNoData), findsNWidgets(2));
      expect(find.textContaining(ptL10n.homeV2LastMatchKicker), findsNothing);

      // Grava partida finalizada (melhor de 3 sets: 25-21, 19-25, 15-12 -> 2 a 1)
      await tester.runAsync(() async {
        const rules = MatchRules(
          setsToWin: 2,
          pointsPerSet: 25,
          tieBreakPoints: 15,
          minLead: 2,
        );
        const teams = MatchTeams(homeName: 'Laranja', awayName: 'Azul');
        await MatchRepository(db).createMatch(
          MatchesCompanion.insert(
            id: 'm1',
            regras: jsonEncode(rules.toJson()),
            times: jsonEncode(teams.toJson()),
            status: 'finalizada',
            createdAt: Value(DateTime(2026, 11, 12, 21, 0)),
          ),
        );

        final s1 = _buildSetEvents(1, 25, 21);
        final s2 = _buildSetEvents(s1.last.seq + 1, 19, 25);
        final s3 = _buildSetEvents(s2.last.seq + 1, 15, 12);
        await MatchEventRepository(db)
            .appendEvents(matchId: 'm1', events: [...s1, ...s2, ...s3]);
      });
      await settle(tester);

      await tester.drag(find.byType(ListView), const Offset(0, -300));
      await settle(tester);

      expect(
        find.text(ptL10n.homeV2LastMatchWithDate('QUI 12 NOV')),
        findsOneWidget,
      );
      expect(find.text('LARANJA'), findsOneWidget);
      expect(find.text('AZUL'), findsOneWidget);
      expect(find.text('2 – 1'), findsOneWidget);
      expect(find.text('25–21'), findsOneWidget);
      expect(find.text('19–25'), findsOneWidget);
      expect(find.text('15–12'), findsOneWidget);
    },
  );

  testScreen(
    'atalhos ficam no bottom sheet do cabeçalho e botão Sortear navega para /turma/montar-times',
    (tester) async {
      final db = memoryDb();
      addTearDown(db.close);
      await tester.runAsync(() => _seedTurmaWith2Confirmed(db));

      var navigatedRoute = '';
      final router = GoRouter(
        initialLocation: '/',
        routes: [
          GoRoute(
            path: '/',
            builder: (_, _) => HomeScreen(now: DateTime(2026, 11, 15, 13, 30)),
          ),
          GoRoute(
            path: '/turma/montar-times',
            builder: (_, _) {
              navigatedRoute = '/turma/montar-times';
              return const Scaffold(body: Text('DRAW_TARGET'));
            },
          ),
          GoRoute(
            path: '/config',
            builder: (_, _) {
              navigatedRoute = '/config';
              return const Scaffold(body: Text('CONFIG_TARGET'));
            },
          ),
        ],
      );
      addTearDown(router.dispose);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [dbOverride(db)],
          child: MaterialApp.router(
            locale: testLocale,
            localizationsDelegates: testDelegates,
            supportedLocales: testSupportedLocales,
            theme: buildTheme(VoleiColors.night),
            routerConfig: router,
          ),
        ),
      );
      await settle(tester);

      // Links não estão expostos diretamente na tela principal
      expect(find.text(ptL10n.homeLinkSettings), findsNothing);

      // Abre o bottom sheet de atalhos pelo botão do cabeçalho
      await tester.tap(find.byKey(HomeScreen.shortcutsMenuButtonKey));
      await settle(tester, const Duration(milliseconds: 400));

      expect(find.text(ptL10n.homeQuickLinksTitle), findsOneWidget);
      expect(find.text(ptL10n.homeLinkSettings), findsOneWidget);
      expect(find.text(ptL10n.homeLinkProfile), findsOneWidget);
      expect(find.text(ptL10n.homeLinkNotifications), findsOneWidget);
      expect(find.text(ptL10n.homeLinkFeedback), findsOneWidget);
      expect(find.text(ptL10n.homeLinkOnboarding), findsOneWidget);

      await tester.tap(find.text(ptL10n.homeLinkSettings));
      await settle(tester, const Duration(milliseconds: 400));
      expect(navigatedRoute, '/config');

      router.go('/');
      await settle(tester);

      await tester.tap(find.text(ptL10n.homeV2BtnDraw));
      await settle(tester);
      expect(navigatedRoute, '/turma/montar-times');
    },
  );

  testScreen(
    'métricas Ataque e Treinos exibem dados reais do SQLite quando há toques e drills salvos',
    (tester) async {
      await pumpScreen(
        tester,
        HomeScreen(now: DateTime(2026, 11, 18, 10, 0)),
        seed: (db) async {
          await _seedTurmaWith2Confirmed(db);
          await MatchRepository(db).createMatch(
            MatchesCompanion.insert(
              id: 'm-home-real',
              regras: jsonEncode(MatchRules.pelada15.toJson()),
              times: jsonEncode(
                const MatchTeams(
                  homeName: 'Laranja',
                  awayName: 'Azul',
                ).toJson(),
              ),
              status: MatchStatus.finished,
            ),
          );
          await MatchEventRepository(db).appendEvents(
            matchId: 'm-home-real',
            events: [
              const RallyWon(
                1,
                Side.home,
                touches: [
                  RallyTouchRecord(skill: 'attack', quality: '#'),
                  RallyTouchRecord(skill: 'attack', quality: '#'),
                  RallyTouchRecord(skill: 'attack', quality: '='),
                ],
              ),
              for (var s = 2; s <= 15; s++) RallyWon(s, Side.home),
              // Rali removido: seus toques não entram na eficiência.
              const RallyWon(
                16,
                Side.away,
                touches: [RallyTouchRecord(skill: 'attack', quality: '=')],
              ),
              const RallyRemoved(17, targetSeq: 16),
            ],
          );
          await DrillRepository(db).saveDrill(
            const Drill(
              id: 'd-home-1',
              title: 'Saque Tático',
              items: [],
              steps: [],
            ),
          );
          await DrillRepository(db).saveDrill(
            const Drill(
              id: 'd-home-2',
              title: 'Manchete',
              items: [],
              steps: [],
            ),
          );
        },
      );

      // Aguarda propagação em cadeia dos streams (turma -> partidas -> eventos/drills)
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await settle(tester);

      expect(find.text('33%'), findsOneWidget);
      expect(find.text('2'), findsWidgets);
    },
  );

  testScreen('card do último jogo mostra o MVP eleito pelo scout', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      HomeScreen(now: DateTime(2026, 11, 18, 10, 0)),
      seed: (db) async {
        await _seedTurmaWith2Confirmed(db);
        await MatchRepository(db).createMatch(
          MatchesCompanion.insert(
            id: 'm-mvp',
            regras: jsonEncode(MatchRules.pelada15.toJson()),
            times: jsonEncode(
              const MatchTeams(homeName: 'Laranja', awayName: 'Azul').toJson(),
            ),
            status: MatchStatus.finished,
          ),
        );
        await MatchEventRepository(db).appendEvents(
          matchId: 'm-mvp',
          events: [
            const RallyWon(
              1,
              Side.home,
              touches: [
                RallyTouchRecord(
                  playerId: 'p-bia',
                  playerName: 'Bia',
                  skill: 'attack',
                  quality: '#',
                ),
                RallyTouchRecord(
                  playerId: 'p-ana',
                  playerName: 'Ana',
                  skill: 'reception',
                  quality: '+',
                ),
              ],
            ),
            for (var s = 2; s <= 15; s++) RallyWon(s, Side.home),
          ],
        );
      },
    );

    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await settle(tester);

    expect(find.text(ptL10n.homeV2LastMatchMvp('Bia', 1)), findsOneWidget);
  });

  group('Kinetic Arena Broadcast e Modo Sol', () {
    Future<void> seedFullKineticHome(AppDatabase db) async {
      await TurmaRepository(db).createTurma(
        TurmasCompanion.insert(
          id: 't1',
          nome: 'Vôlei de Quinta',
          local: const Value('Ginásio Municipal'),
          weekday: 4,
          hour: 19,
          minute: const Value(30),
          capacity: const Value(2),
        ),
      );
      await PlayerRepository(db).createPlayer(
        PlayersCompanion.insert(
          id: 'p_voce',
          nome: 'Lucas Dias',
          apelido: const Value('Lucas'),
          posicao: 'opposite',
          mao: 'destro',
          elo: const Value(1284.0),
        ),
      );
      await PlayerRepository(db).createPlayer(
        PlayersCompanion.insert(
          id: 'p1',
          nome: 'Carlos',
          posicao: 'outside',
          mao: 'destro',
        ),
      );
      await PlayerRepository(db).createPlayer(
        PlayersCompanion.insert(
          id: 'p2',
          nome: 'Mariana',
          posicao: 'setter',
          mao: 'destro',
        ),
      );
      await PlayerRepository(db).createPlayer(
        PlayersCompanion.insert(
          id: 'p3',
          nome: 'Rafael',
          posicao: 'middle',
          mao: 'destro',
        ),
      );
      await TurmaRepository(db).createOccurrence(
        OccurrencesCompanion.insert(
          id: 'occ1',
          turmaId: 't1',
          data: DateTime(2026, 11, 19, 19, 30),
          cancelada: const Value(false),
        ),
      );
      await AttendanceRepository(db).setAttendance(
        AttendanceCompanion.insert(
          id: 'att1',
          occurrenceId: 'occ1',
          playerId: 'p1',
          status: 'confirmed',
          ordem: 1,
        ),
      );
      await AttendanceRepository(db).setAttendance(
        AttendanceCompanion.insert(
          id: 'att2',
          occurrenceId: 'occ1',
          playerId: 'p2',
          status: 'confirmed',
          ordem: 2,
        ),
      );
      await AttendanceRepository(db).setAttendance(
        AttendanceCompanion.insert(
          id: 'att3',
          occurrenceId: 'occ1',
          playerId: 'p3',
          status: 'waiting',
          ordem: 3,
        ),
      );

      const teams = [
        PeladaTeam(id: 't_orange', name: 'Laranja', playerIds: ['p1']),
        PeladaTeam(id: 't_blue', name: 'Azul', playerIds: ['p2']),
        PeladaTeam(id: 't_green', name: 'Verde', playerIds: ['p_voce']),
      ];
      const queue = QueueState(
        playing: ['t_orange', 't_blue'],
        waiting: ['t_green'],
        streak: {'t_orange': 3},
        winsToRest: 0,
      );
      await db
          .into(db.peladaSessions)
          .insert(
            PeladaSessionsCompanion.insert(
              id: 's1',
              teams: PeladaSessionRepository.encodeTeams(teams),
              queue: PeladaSessionRepository.encodeQueue(queue),
              status: 'ativa',
            ),
          );

      const rules = MatchRules(
        setsToWin: 2,
        pointsPerSet: 25,
        tieBreakPoints: 15,
        minLead: 2,
      );
      const matchTeams = MatchTeams(homeName: 'Laranja', awayName: 'Azul');
      await MatchRepository(db).createMatch(
        MatchesCompanion.insert(
          id: 'm1',
          regras: jsonEncode(rules.toJson()),
          times: jsonEncode(matchTeams.toJson()),
          status: 'finalizada',
          createdAt: Value(DateTime(2026, 11, 12, 21, 0)),
        ),
      );
      final s1 = _buildSetEvents(1, 25, 21);
      final s1WithMvp = <MatchEvent>[
        RallyWon(
          s1.first.seq,
          (s1.first as RallyWon).winner,
          touches: const [
            RallyTouchRecord(
              playerId: 'p-bia',
              playerName: 'Bia',
              skill: 'attack',
              quality: '#',
            ),
          ],
        ),
        ...s1.skip(1),
      ];
      final s2 = _buildSetEvents(s1.last.seq + 1, 19, 25);
      final s3 = _buildSetEvents(s2.last.seq + 1, 15, 12);
      await MatchEventRepository(db)
          .appendEvents(matchId: 'm1', events: [...s1WithMvp, ...s2, ...s3]);
    }

    for (final entry in [
      ('night', VoleiColors.night),
      ('sun', VoleiColors.sun),
    ]) {
      testScreen(
        'renderiza Hero Kinetic, espera, SplitMatchupCard e zero overflow em 390x844 (${entry.$1})',
        (tester) async {
          tester.view.physicalSize = const Size(390, 844);
          tester.view.devicePixelRatio = 1.0;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);

          await pumpScreen(
            tester,
            HomeScreen(now: DateTime(2026, 11, 15, 13, 30)),
            colors: entry.$2,
            seed: seedFullKineticHome,
          );
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 50)),
          );
          await settle(tester);

          expect(tester.takeException(), isNull);
          expect(find.byType(CourtLinesBackdrop), findsOneWidget);
          expect(find.byType(LinearProgressIndicator), findsOneWidget);
          expect(find.text(ptL10n.turmaWaitingCountText(1)), findsOneWidget);

          final timeText = tester.widget<Text>(find.text('QUI 19:30'));
          expect(
            timeText.style?.shadows,
            entry.$2.isDark ? hasLength(1) : isNull,
          );

          final confirmTextFinder = find.text(ptL10n.homeV2BtnConfirmPresence);
          final confirmContainer = tester.widget<Container>(
            find
                .ancestor(
                  of: confirmTextFinder,
                  matching: find.byType(Container),
                )
                .first,
          );
          final confirmDecoration =
              confirmContainer.decoration! as BoxDecoration;
          expect(
            confirmDecoration.boxShadow,
            entry.$2.isDark ? hasLength(1) : isNull,
          );

          final todayContainer = tester.widget<Container>(
            find
                .ancestor(of: find.text('15'), matching: find.byType(Container))
                .first,
          );
          final todayDecoration = todayContainer.decoration! as BoxDecoration;
          expect(
            todayDecoration.boxShadow,
            entry.$2.isDark ? hasLength(1) : isNull,
          );

          await tester.drag(find.byType(ListView), const Offset(0, -350));
          await settle(tester);
          expect(tester.takeException(), isNull);

          final splitCard = tester.widget<SplitMatchupCard>(
            find.byType(SplitMatchupCard),
          );
          expect(splitCard.showCourtLines, isFalse);
          expect(find.text('VS'), findsOneWidget);
          expect(find.text('2 – 1'), findsOneWidget);
          expect(
            find.text(ptL10n.homeV2LastMatchMvp('Bia', 1)),
            findsOneWidget,
          );

          final leftScore = tester.widget<Text>(
            find.descendant(
              of: find.byType(SplitMatchupCard),
              matching: find.text('2'),
            ),
          );
          final rightScore = tester.widget<Text>(
            find.descendant(
              of: find.byType(SplitMatchupCard),
              matching: find.text('1'),
            ),
          );
          expect(
            leftScore.style?.shadows,
            entry.$2.isDark ? hasLength(1) : isNull,
          );
          expect(
            rightScore.style?.shadows,
            entry.$2.isDark ? hasLength(1) : isNull,
          );
        },
      );
    }

    testScreen('tocar no card da última partida navega para /jogo', (
      tester,
    ) async {
      final db = memoryDb();
      addTearDown(db.close);
      await tester.runAsync(() => seedFullKineticHome(db));

      var navigatedRoute = '';
      final router = GoRouter(
        initialLocation: '/',
        routes: [
          GoRoute(
            path: '/',
            builder: (_, _) => HomeScreen(now: DateTime(2026, 11, 15, 13, 30)),
          ),
          GoRoute(
            path: AppRoutes.game,
            builder: (_, _) {
              navigatedRoute = AppRoutes.game;
              return const Scaffold(body: Text('GAME_TARGET'));
            },
          ),
        ],
      );
      addTearDown(router.dispose);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [dbOverride(db)],
          child: MaterialApp.router(
            locale: testLocale,
            localizationsDelegates: testDelegates,
            supportedLocales: testSupportedLocales,
            theme: buildTheme(VoleiColors.night),
            routerConfig: router,
          ),
        ),
      );
      await settle(tester);
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await settle(tester);

      await tester.drag(find.byType(ListView), const Offset(0, -350));
      await settle(tester);

      await tester.tap(find.byType(SplitMatchupCard));
      await settle(tester);

      expect(navigatedRoute, AppRoutes.game);
    });

    testScreen('sem turma em Modo Sol renderiza sem erro e com contraste', (
      tester,
    ) async {
      await pumpScreen(tester, const HomeScreen(), colors: VoleiColors.sun);

      expect(tester.takeException(), isNull);
      final ctaText = tester.widget<Text>(find.text(ptL10n.homeBtnCreateTurma));
      expect(ctaText.style?.color, VoleiColors.sun.onTeam);
    });
  });
}
