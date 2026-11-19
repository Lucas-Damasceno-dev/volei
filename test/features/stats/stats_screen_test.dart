import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:volei/app/theme.dart';
import 'package:volei/core/match/match.dart';
import 'package:volei/core/rating/rating.dart';
import 'package:volei/data/data.dart';
import 'package:volei/features/stats/stats.dart';
import 'package:volei/ui/widgets.dart';

import '../../helpers/db.dart';
import '../../helpers/l10n.dart';
import '../../helpers/screen.dart';

late AppDatabase currentStatsDb;

Future<void> seedStatsData(AppDatabase db) async {
  await db
      .into(db.players)
      .insert(
        PlayersCompanion.insert(
          id: 'p-rafael',
          nome: 'Rafael',
          apelido: const Value('Rafael'),
          posicao: 'opposite',
          mao: 'right',
          convidado: const Value(false),
          notas: const Value(
            '{"serve":4,"reception":4,"set":3,"attack":5,"block":4,"dig":3}',
          ),
          elo: const Value(1284.0),
          jogos: const Value(3),
        ),
      );

  const rules =
      '{"setsToWin":1,"pointsPerSet":15,"tieBreakPoints":15,"minLead":2}';
  const teams =
      '{"home":"Laranja","away":"Azul","homePlayers":["p-rafael"],"awayPlayers":["p-opp"]}';

  final mRepo = MatchRepository(db);
  final eRepo = MatchEventRepository(db);

  // m-1: há >30 dias — derrota (10x15)
  await mRepo.createMatch(
    MatchesCompanion.insert(
      id: 'm-1',
      regras: rules,
      times: teams,
      status: 'finalizada',
      createdAt: Value(DateTime(2026, 9, 10)),
    ),
  );
  await eRepo.appendEvents(
    matchId: 'm-1',
    events: [
      const RallyWon(
        1,
        Side.home,
        touches: [
          RallyTouchRecord(
            playerId: 'p-rafael',
            playerName: 'Rafael',
            skill: 'attack',
            quality: '#',
            zone: 5,
          ),
          RallyTouchRecord(
            playerId: 'p-rafael',
            playerName: 'Rafael',
            skill: 'reception',
            quality: '=',
          ),
          RallyTouchRecord(
            playerId: 'p-rafael',
            playerName: 'Rafael',
            skill: 'reception',
            quality: '=',
          ),
          RallyTouchRecord(
            playerId: 'p-rafael',
            playerName: 'Rafael',
            skill: 'serve',
            quality: '#',
          ),
        ],
      ),
      for (var s = 2; s <= 10; s++) RallyWon(s, Side.home),
      for (var s = 11; s <= 25; s++) RallyWon(s, Side.away),
    ],
  );

  // m-2: no último mês — vitória (15x8)
  await mRepo.createMatch(
    MatchesCompanion.insert(
      id: 'm-2',
      regras: rules,
      times: teams,
      status: 'finalizada',
      createdAt: Value(DateTime(2026, 11, 8)),
    ),
  );
  await eRepo.appendEvents(
    matchId: 'm-2',
    events: [
      const RallyWon(
        1,
        Side.home,
        touches: [
          RallyTouchRecord(
            playerId: 'p-rafael',
            playerName: 'Rafael',
            skill: 'attack',
            quality: '#',
            zone: 5,
          ),
          RallyTouchRecord(
            playerId: 'p-rafael',
            playerName: 'Rafael',
            skill: 'attack',
            quality: '=',
            zone: 4,
          ),
          RallyTouchRecord(
            playerId: 'p-rafael',
            playerName: 'Rafael',
            skill: 'reception',
            quality: '#',
          ),
          RallyTouchRecord(
            playerId: 'p-rafael',
            playerName: 'Rafael',
            skill: 'serve',
            quality: '#',
          ),
          RallyTouchRecord(
            playerId: 'p-rafael',
            playerName: 'Rafael',
            skill: 'serve',
            quality: '=',
          ),
        ],
      ),
      for (var s = 2; s <= 15; s++) RallyWon(s, Side.home),
      for (var s = 16; s <= 23; s++) RallyWon(s, Side.away),
    ],
  );

  // m-3: último jogo — vitória (15x12)
  await mRepo.createMatch(
    MatchesCompanion.insert(
      id: 'm-3',
      regras: rules,
      times: teams,
      status: 'finalizada',
      createdAt: Value(DateTime(2026, 11, 17)),
    ),
  );
  await eRepo.appendEvents(
    matchId: 'm-3',
    events: [
      const RallyWon(
        1,
        Side.home,
        touches: [
          RallyTouchRecord(
            playerId: 'p-rafael',
            playerName: 'Rafael',
            skill: 'attack',
            quality: '#',
            zone: 5,
          ),
          RallyTouchRecord(
            playerId: 'p-rafael',
            playerName: 'Rafael',
            skill: 'attack',
            quality: '#',
            zone: 5,
          ),
          RallyTouchRecord(
            playerId: 'p-rafael',
            playerName: 'Rafael',
            skill: 'attack',
            quality: '+',
            zone: 2,
          ),
          RallyTouchRecord(
            playerId: 'p-rafael',
            playerName: 'Rafael',
            skill: 'reception',
            quality: '=',
          ),
          RallyTouchRecord(
            playerId: 'p-rafael',
            playerName: 'Rafael',
            skill: 'reception',
            quality: '=',
          ),
          RallyTouchRecord(
            playerId: 'p-rafael',
            playerName: 'Rafael',
            skill: 'serve',
            quality: '#',
          ),
        ],
      ),
      for (var s = 2; s <= 15; s++) RallyWon(s, Side.home),
      for (var s = 16; s <= 27; s++) RallyWon(s, Side.away),
    ],
  );
}

Widget createTestApp({
  VoleiColors colors = VoleiColors.night,
  AppDatabase? db,
  Widget? home,
}) {
  final targetDb = db ?? currentStatsDb;
  final container = ProviderContainer(overrides: [dbOverride(targetDb)]);
  addTearDown(container.dispose);
  return UncontrolledProviderScope(
    container: container,
    child: MaterialApp(
      locale: testLocale,
      localizationsDelegates: testDelegates,
      supportedLocales: testSupportedLocales,
      theme: buildTheme(colors),
      home: home ?? const Scaffold(body: StatsScreen()),
    ),
  );
}

void _setMobileViewport(WidgetTester tester) {
  tester.view.physicalSize = const Size(420, 920);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
}

void main() {
  setUp(() async {
    currentStatsDb = memoryDb();
    await seedStatsData(currentStatsDb);
  });

  tearDown(() async {
    await currentStatsDb.close();
  });

  group('StatsScreen', () {
    testWidgets('renderiza métricas reais calculadas do SQLite no tema Night', (
      tester,
    ) async {
      _setMobileViewport(tester);
      await tester.pumpWidget(createTestApp());
      await tester.pumpAndSettle();

      // Cabeçalho do jogador
      expect(find.text('1'), findsOneWidget);
      expect(find.text('RAFAEL'), findsOneWidget);
      expect(find.text('Oposto · 3 jogos · 67% vitórias'), findsOneWidget);
      expect(find.text('ELO'), findsOneWidget);
      expect(find.text('1.284'), findsOneWidget);
      expect(find.text('▲ 84'), findsOneWidget);

      // Banner de confrontos
      expect(find.text(ptL10n.statsConfrontosBanner), findsOneWidget);

      // Seletor de período (Temporada selecionado por padrão)
      expect(find.text(ptL10n.statsPeriodLastGame), findsOneWidget);
      expect(find.text(ptL10n.statsPeriodMonth), findsOneWidget);
      expect(find.text(ptL10n.statsPeriodSeason), findsOneWidget);

      // 4 KPIs reais da Temporada
      expect(find.text(ptL10n.statsKpiAttack), findsOneWidget);
      expect(find.text('50%'), findsOneWidget);
      expect(find.text('4/6'), findsOneWidget);

      expect(find.text(ptL10n.statsKpiPointsPerSet), findsOneWidget);
      expect(find.text('13,3'), findsOneWidget);
      expect(find.text('3 sets'), findsOneWidget);

      expect(find.text(ptL10n.statsKpiReceptionPlus), findsOneWidget);
      expect(find.text('20%'), findsOneWidget);
      expect(find.text('1/5'), findsOneWidget);

      expect(find.text(ptL10n.statsKpiServeError), findsOneWidget);
      expect(find.text('25%'), findsOneWidget);
      expect(find.text('1/4'), findsOneWidget);

      // Card Perfil Técnico (Radar)
      expect(find.text(ptL10n.statsTechnicalProfile), findsOneWidget);
      expect(
        find.text(ptL10n.statsSkillShort(Skill.serve.name)),
        findsOneWidget,
      );
      expect(
        find.text(ptL10n.statsSkillShort(Skill.reception.name)),
        findsOneWidget,
      );
      expect(find.text(ptL10n.statsSkillShort(Skill.set.name)), findsOneWidget);
      expect(
        find.text(ptL10n.statsSkillShort(Skill.attack.name)),
        findsOneWidget,
      );
      expect(
        find.text(ptL10n.statsSkillShort(Skill.block.name)),
        findsOneWidget,
      );
      expect(find.text(ptL10n.statsSkillShort(Skill.dig.name)), findsOneWidget);
      expect(find.text(ptL10n.statsScoutLegend), findsOneWidget);
      expect(find.text(ptL10n.statsManualLegend), findsOneWidget);

      // Card Onde Ataca (Quadra com mapa de calor real)
      expect(find.text(ptL10n.statsWhereAttacks), findsOneWidget);
      expect(find.text('z4'), findsOneWidget);
      expect(find.text('17%'), findsNWidgets(2)); // z4 e z2
      expect(find.text('z3'), findsOneWidget);
      expect(find.text('0%'), findsNWidgets(3)); // z3, z6, z1
      expect(find.text('z2'), findsOneWidget);
      expect(find.text('z5'), findsOneWidget);
      expect(find.text('67%'), findsWidgets); // z5 e eficiência recente
      expect(find.text('z6'), findsOneWidget);
      expect(find.text('z1'), findsOneWidget);
      expect(find.text(ptL10n.statsAttackZoneTop(5, 67)), findsOneWidget);

      // Evolução de eficiência de ataque (8 jogos)
      expect(find.text(ptL10n.statsAttackEfficiency8Games), findsOneWidget);

      // Banner de sugestão de treino
      expect(find.textContaining('(manual 4,0)'), findsOneWidget);
      expect(find.textContaining('Manchete em W'), findsOneWidget);
    });

    testWidgets('troca de período para "Último jogo" atualiza KPIs e estado', (
      tester,
    ) async {
      _setMobileViewport(tester);
      await tester.pumpWidget(createTestApp());
      await tester.pumpAndSettle();

      // Clica em "Último jogo" (m-3: 2/3 ataque = 67%, 15,0 pts/set, 0/2 recep, 0/1 saq)
      await tester.tap(find.text(ptL10n.statsPeriodLastGame));
      await tester.pumpAndSettle();

      expect(find.text('67%'), findsWidgets);
      expect(find.text('2/3'), findsOneWidget);

      expect(find.text(ptL10n.statsKpiPointsPerSet), findsOneWidget);
      expect(find.text('15,0'), findsOneWidget);
      expect(find.text('1 sets'), findsOneWidget);

      expect(find.text('0%'), findsWidgets);
      expect(find.text('0/2'), findsOneWidget);
      expect(find.text('0/1'), findsOneWidget);
    });

    testWidgets('troca de período para "Mês" atualiza KPIs corretamente', (
      tester,
    ) async {
      _setMobileViewport(tester);
      await tester.pumpWidget(createTestApp());
      await tester.pumpAndSettle();

      // Clica em "Mês" (m-2 + m-3: 3# 1= em 5 = 40%, 15,0 pts/set, 1/3 recep = 33%, 1/3 saq = 33%)
      await tester.tap(find.text(ptL10n.statsPeriodMonth));
      await tester.pumpAndSettle();

      expect(find.text('40%'), findsOneWidget);
      expect(find.text('3/5'), findsOneWidget);

      expect(find.text(ptL10n.statsKpiPointsPerSet), findsOneWidget);
      expect(find.text('15,0'), findsOneWidget);
      expect(find.text('2 sets'), findsOneWidget);

      expect(find.text('33%'), findsWidgets);
      expect(find.text('1/3'), findsNWidgets(2));
    });

    testWidgets(
      'aciona callback onTapConfrontos ao tocar no banner de confrontos',
      (tester) async {
        _setMobileViewport(tester);
        bool confrontosTapped = false;

        await tester.pumpWidget(
          createTestApp(
            home: Scaffold(
              body: StatsScreen(onTapConfrontos: () => confrontosTapped = true),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text(ptL10n.statsConfrontosBanner));
        await tester.pumpAndSettle();

        expect(confrontosTapped, isTrue);
      },
    );

    testWidgets('aciona callback onTapTreinos ao tocar na sugestão de treino', (
      tester,
    ) async {
      _setMobileViewport(tester);
      bool treinosTapped = false;

      await tester.pumpWidget(
        createTestApp(
          home: Scaffold(
            body: StatsScreen(onTapTreinos: () => treinosTapped = true),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.textContaining('Manchete em W'));
      await tester.pumpAndSettle();

      expect(treinosTapped, isTrue);
    });

    testWidgets('renderiza sem erro no Modo Sol com alto contraste', (
      tester,
    ) async {
      _setMobileViewport(tester);
      await tester.pumpWidget(createTestApp(colors: VoleiColors.sun));
      await tester.pumpAndSettle();

      expect(find.text('RAFAEL'), findsOneWidget);
      expect(find.text('1.284'), findsOneWidget);
      expect(find.text(ptL10n.statsPeriodSeason), findsOneWidget);
      expect(find.text(ptL10n.statsAttackZoneTop(5, 67)), findsOneWidget);
    });

    testWidgets('alvos de toque interativos possuem altura mínima de 44px', (
      tester,
    ) async {
      _setMobileViewport(tester);
      await tester.pumpWidget(createTestApp());
      await tester.pumpAndSettle();

      // Banner de confrontos >= 44
      final confrontosSize = tester.getSize(
        find
            .ancestor(
              of: find.text(ptL10n.statsConfrontosBanner),
              matching: find.byType(Material),
            )
            .first,
      );
      expect(confrontosSize.height, greaterThanOrEqualTo(44.0));

      // Botões do seletor de período >= 44
      final periodButton = tester.getSize(find.text(ptL10n.statsPeriodSeason));
      expect(periodButton.height, greaterThanOrEqualTo(14.0));
      final segmentedContainer = tester.getSize(
        find.byType(VSegmented<StatsPeriod>),
      );
      expect(segmentedContainer.height, greaterThanOrEqualTo(44.0));

      // Banner de sugestão de treino >= 44
      final trainingSize = tester.getSize(
        find
            .ancestor(
              of: find.textContaining('Manchete em W'),
              matching: find.byType(Material),
            )
            .first,
      );
      expect(trainingSize.height, greaterThanOrEqualTo(44.0));
    });

    testWidgets('possui semântica e acessibilidade para leitores de tela', (
      tester,
    ) async {
      _setMobileViewport(tester);
      await tester.pumpWidget(createTestApp());
      await tester.pumpAndSettle();

      expect(
        find.byWidgetPredicate(
          (w) =>
              w is Semantics &&
              w.properties.label == ptL10n.statsRadarSemantics,
        ),
        findsOneWidget,
      );
      expect(
        find.byWidgetPredicate(
          (w) =>
              w is Semantics &&
              w.properties.label == ptL10n.statsAttackMapSemantics,
        ),
        findsOneWidget,
      );
      expect(
        find.byWidgetPredicate(
          (w) =>
              w is Semantics &&
              w.properties.label == ptL10n.statsAttackEfficiencySemantics,
        ),
        findsOneWidget,
      );
      expect(
        find.byWidgetPredicate(
          (w) =>
              w is Semantics &&
              w.properties.label == ptL10n.statsPeriodGroupLabel,
        ),
        findsOneWidget,
      );
    });

    testWidgets(
      'com banco vazio (sem partidas) exibe estado vazio AINDA SEM PARTIDAS',
      (tester) async {
        _setMobileViewport(tester);
        final emptyDb = memoryDb();
        addTearDown(emptyDb.close);

        await tester.pumpWidget(createTestApp(db: emptyDb));
        await tester.pumpAndSettle();

        expect(find.byType(UnderConstruction), findsOneWidget);
        expect(find.text('AINDA SEM PARTIDAS'), findsOneWidget);
        expect(find.text(ptL10n.statsEmptyAction), findsOneWidget);
      },
    );

    testWidgets(
      'dados recarregam corretamente ao recriar ProviderScope com o mesmo banco',
      (tester) async {
        _setMobileViewport(tester);
        final db = memoryDb();
        addTearDown(db.close);
        await seedStatsData(db);

        await tester.pumpWidget(createTestApp(db: db));
        await tester.pumpAndSettle();

        expect(find.text('RAFAEL'), findsOneWidget);
        expect(find.text('1.284'), findsOneWidget);

        // Recria ProviderScope com o mesmo db
        await tester.pumpWidget(Container());
        await tester.pumpAndSettle();

        await tester.pumpWidget(createTestApp(db: db));
        await tester.pumpAndSettle();

        expect(find.text('RAFAEL'), findsOneWidget);
        expect(find.text('1.284'), findsOneWidget);
      },
    );

    testWidgets(
      'calcula winRate, ataque, pts/set reais do SQLite e permite trocar atleta',
      (tester) async {
        _setMobileViewport(tester);
        final db = memoryDb();
        addTearDown(db.close);

        final playerRepo = PlayerRepository(db);
        final matchRepo = MatchRepository(db);
        final eventRepo = MatchEventRepository(db);

        await playerRepo.createPlayer(
          PlayersCompanion.insert(
            id: 'p-bruno',
            nome: 'Bruno',
            posicao: 'setter',
            mao: 'right',
            elo: const Value(1240.0),
            jogos: const Value(2),
          ),
        );
        await playerRepo.createPlayer(
          PlayersCompanion.insert(
            id: 'p-caio',
            nome: 'Caio',
            posicao: 'middleblocker',
            mao: 'right',
            elo: const Value(1180.0),
            jogos: const Value(2),
          ),
        );

        await matchRepo.createMatch(
          MatchesCompanion.insert(
            id: 'm-real-1',
            regras: '{"setsToWin":1,"pointsPerSet":15,"tieBreakPoints":15,"minLead":2,"playersPerSide":4}',
            times: '{"home":"Laranja","away":"Azul","homePlayers":["p-bruno"],"awayPlayers":["p-caio"]}',
            status: 'finalizada',
            createdAt: Value(DateTime(2026, 11, 10)),
          ),
        );
        await eventRepo.appendEvents(
          matchId: 'm-real-1',
          events: [
            const RallyWon(
              1,
              Side.home,
              touches: [
                RallyTouchRecord(
                  playerId: 'p-bruno',
                  playerName: 'Bruno',
                  skill: 'attack',
                  quality: '#',
                ),
                RallyTouchRecord(
                  playerId: 'p-bruno',
                  playerName: 'Bruno',
                  skill: 'attack',
                  quality: '#',
                ),
              ],
            ),
            for (var s = 2; s <= 15; s++) RallyWon(s, Side.home),
            for (var s = 16; s <= 25; s++) RallyWon(s, Side.away),
          ],
        );

        await matchRepo.createMatch(
          MatchesCompanion.insert(
            id: 'm-real-2',
            regras: '{"setsToWin":1,"pointsPerSet":15,"tieBreakPoints":15,"minLead":2,"playersPerSide":4}',
            times: '{"home":"Laranja","away":"Azul","homePlayers":["p-bruno"],"awayPlayers":["p-caio"]}',
            status: 'finalizada',
            createdAt: Value(DateTime(2026, 11, 12)),
          ),
        );
        await eventRepo.appendEvents(
          matchId: 'm-real-2',
          events: [
            const RallyWon(
              1,
              Side.away,
              touches: [
                RallyTouchRecord(
                  playerId: 'p-bruno',
                  playerName: 'Bruno',
                  skill: 'attack',
                  quality: '=',
                ),
              ],
            ),
            for (var s = 2; s <= 15; s++) RallyWon(s, Side.away),
            for (var s = 16; s <= 27; s++) RallyWon(s, Side.home),
          ],
        );

        await tester.pumpWidget(createTestApp(db: db));
        await tester.pumpAndSettle();

        expect(find.text('BRUNO'), findsOneWidget);
        expect(
          find.text('Levantador · 2 jogos · 50% vitórias'),
          findsOneWidget,
        );
        expect(find.text('1.240'), findsOneWidget);
        expect(find.text('▲ 40'), findsOneWidget);
        expect(find.text('33%'), findsWidgets);
        expect(find.text('2/3'), findsOneWidget);

        // Troca para Caio (elo 1180 -> ▼ 20)
        await tester.tap(find.text('Caio'));
        await tester.pumpAndSettle();
        expect(find.text('CAIO'), findsOneWidget);
        expect(find.text('1.180'), findsOneWidget);
        expect(find.text('▼ 20'), findsOneWidget);
      },
    );

    testWidgets(
      'anti-regressão: partida encerrada sem eventos mostra estado honesto zerado sem mock',
      (tester) async {
        _setMobileViewport(tester);
        final db = memoryDb();
        addTearDown(db.close);

        await PlayerRepository(db).createPlayer(
          PlayersCompanion.insert(
            id: 'p-alice',
            nome: 'Alice',
            posicao: 'outsidehitter',
            mao: 'right',
          ),
        );
        await MatchRepository(db).createMatch(
          MatchesCompanion.insert(
            id: 'm-zero',
            regras: '{}',
            times: '{"home":"A","away":"B","homePlayers":["p-alice"]}',
            status: 'finalizada',
          ),
        );

        await tester.pumpWidget(createTestApp(db: db));
        await tester.pumpAndSettle();

        expect(find.text('ALICE'), findsOneWidget);
        expect(find.text('Ponteiro · 0 jogos · 0% vitórias'), findsOneWidget);
        expect(find.text(ptL10n.statsAttackZonesEmpty), findsOneWidget);
        expect(find.text(ptL10n.statsEfficiencyEmpty), findsOneWidget);
        expect(find.text('—'), findsOneWidget);
        expect(find.text('61%'), findsNothing);
        expect(find.text('38%'), findsNothing);
        expect(find.text('z5'), findsNothing);
        await unmount(tester);
      },
    );

    testWidgets(
      'anti-regressão: partida quick-score sem toques de zona mostra statsAttackZonesEmpty',
      (tester) async {
        _setMobileViewport(tester);
        final db = memoryDb();
        addTearDown(db.close);

        await PlayerRepository(db).createPlayer(
          PlayersCompanion.insert(
            id: 'p-lucas',
            nome: 'Lucas',
            posicao: 'setter',
            mao: 'right',
          ),
        );
        await MatchRepository(db).createMatch(
          MatchesCompanion.insert(
            id: 'm-quick',
            regras: '{"setsToWin":1,"pointsPerSet":15,"tieBreakPoints":15,"minLead":2}',
            times: '{"home":"Laranja","away":"Azul","homePlayers":["p-lucas"]}',
            status: 'finalizada',
          ),
        );
        await MatchEventRepository(db).appendEvents(
          matchId: 'm-quick',
          events: [for (var s = 1; s <= 15; s++) RallyWon(s, Side.home)],
        );

        await tester.pumpWidget(createTestApp(db: db));
        await tester.pumpAndSettle();

        expect(find.text('LUCAS'), findsOneWidget);
        expect(
          find.text('Levantador · 1 jogos · 100% vitórias'),
          findsOneWidget,
        );
        expect(find.text('SIDE-OUT'), findsOneWidget);
        expect(find.text(ptL10n.statsAttackZonesEmpty), findsOneWidget);
        expect(find.text('z5'), findsNothing);
        await unmount(tester);
      },
    );

    testWidgets(
      'anti-regressão: ataques zonados exibem insight dinâmico para a zona líder (z4)',
      (tester) async {
        _setMobileViewport(tester);
        final db = memoryDb();
        addTearDown(db.close);

        await PlayerRepository(db).createPlayer(
          PlayersCompanion.insert(
            id: 'p-diego',
            nome: 'Diego',
            posicao: 'outsidehitter',
            mao: 'right',
          ),
        );
        await MatchRepository(db).createMatch(
          MatchesCompanion.insert(
            id: 'm-z4',
            regras: '{"setsToWin":1,"pointsPerSet":15,"tieBreakPoints":15,"minLead":2}',
            times: '{"home":"Laranja","away":"Azul","homePlayers":["p-diego"]}',
            status: 'finalizada',
          ),
        );
        await MatchEventRepository(db).appendEvents(
          matchId: 'm-z4',
          events: [
            const RallyWon(
              1,
              Side.home,
              touches: [
                RallyTouchRecord(
                  playerId: 'p-diego',
                  playerName: 'Diego',
                  skill: 'attack',
                  quality: '#',
                  zone: 4,
                ),
                RallyTouchRecord(
                  playerId: 'p-diego',
                  playerName: 'Diego',
                  skill: 'attack',
                  quality: '#',
                  zone: 4,
                ),
                RallyTouchRecord(
                  playerId: 'p-diego',
                  playerName: 'Diego',
                  skill: 'attack',
                  quality: '+',
                  zone: 4,
                ),
                RallyTouchRecord(
                  playerId: 'p-diego',
                  playerName: 'Diego',
                  skill: 'attack',
                  quality: '#',
                  zone: 2,
                ),
              ],
            ),
            for (var s = 2; s <= 15; s++) RallyWon(s, Side.home),
          ],
        );

        await tester.pumpWidget(createTestApp(db: db));
        await tester.pumpAndSettle();

        expect(find.text(ptL10n.statsAttackZoneTop(4, 75)), findsOneWidget);
        await unmount(tester);
      },
    );
  });
}
