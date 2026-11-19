import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:volei/app/theme.dart';
import 'package:volei/core/match/match.dart';
import 'package:volei/data/data.dart';
import 'package:volei/features/confrontos/confrontos.dart';
import 'package:volei/features/stats/stats_provider.dart';
import 'package:volei/ui/widgets.dart';

import '../../helpers/db.dart';
import '../../helpers/l10n.dart';
import '../../helpers/screen.dart';

late AppDatabase currentConfrontosDb;

Future<void> seedConfrontosData(AppDatabase db) async {
  final pRepo = PlayerRepository(db);
  for (final entry in [
    ('p-rafael', 'Rafael', 1284.0, 3),
    ('p-bruno', 'Bruno', 1240.0, 3),
    ('p-caio', 'Caio', 1180.0, 3),
    ('p-edu', 'Edu', 1210.0, 3),
  ]) {
    await pRepo.createPlayer(
      PlayersCompanion.insert(
        id: entry.$1,
        nome: entry.$2,
        apelido: Value(entry.$2),
        posicao: 'opposite',
        mao: 'right',
        elo: Value(entry.$3),
        jogos: Value(entry.$4),
      ),
    );
  }

  const rules =
      '{"setsToWin":1,"pointsPerSet":15,"tieBreakPoints":15,"minLead":2}';
  final mRepo = MatchRepository(db);
  final eRepo = MatchEventRepository(db);

  // mc-seed-1: Laranja (Rafael, Bruno) vence Azul (Caio, Edu) por 15x10
  await mRepo.createMatch(
    MatchesCompanion.insert(
      id: 'mc-seed-1',
      regras: rules,
      times: '{"home":"Laranja","away":"Azul","homePlayers":["p-rafael","p-bruno"],"awayPlayers":["p-caio","p-edu"]}',
      status: 'finalizada',
      createdAt: Value(DateTime(2026, 11, 10)),
    ),
  );
  await eRepo.appendEvents(
    matchId: 'mc-seed-1',
    events: [
      for (var s = 1; s <= 10; s++) RallyWon(s, Side.away),
      for (var s = 11; s <= 25; s++) RallyWon(s, Side.home),
    ],
  );

  // mc-seed-2: Laranja (Rafael, Bruno) vence Azul (Caio, Edu) por 15x12
  await mRepo.createMatch(
    MatchesCompanion.insert(
      id: 'mc-seed-2',
      regras: rules,
      times: '{"home":"Laranja","away":"Azul","homePlayers":["p-rafael","p-bruno"],"awayPlayers":["p-caio","p-edu"]}',
      status: 'finalizada',
      createdAt: Value(DateTime(2026, 11, 12)),
    ),
  );
  await eRepo.appendEvents(
    matchId: 'mc-seed-2',
    events: [
      for (var s = 1; s <= 12; s++) RallyWon(s, Side.away),
      for (var s = 13; s <= 27; s++) RallyWon(s, Side.home),
    ],
  );

  // mc-seed-3: Verde (Bruno, Edu) vence Laranja (Rafael, Caio) por 15x11
  await mRepo.createMatch(
    MatchesCompanion.insert(
      id: 'mc-seed-3',
      regras: rules,
      times: '{"home":"Laranja","away":"Verde","homePlayers":["p-rafael","p-caio"],"awayPlayers":["p-bruno","p-edu"]}',
      status: 'finalizada',
      createdAt: Value(DateTime(2026, 11, 14)),
    ),
  );
  await eRepo.appendEvents(
    matchId: 'mc-seed-3',
    events: [
      for (var s = 1; s <= 11; s++) RallyWon(s, Side.home),
      for (var s = 12; s <= 26; s++) RallyWon(s, Side.away),
    ],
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

Widget createTestApp({
  VoleiColors colors = VoleiColors.night,
  VoidCallback? onBack,
  AppDatabase? db,
}) {
  final targetDb = db ?? currentConfrontosDb;
  final container = ProviderContainer(overrides: [dbOverride(targetDb)]);
  addTearDown(container.dispose);
  return UncontrolledProviderScope(
    container: container,
    child: MaterialApp(
      locale: testLocale,
      localizationsDelegates: testDelegates,
      supportedLocales: testSupportedLocales,
      theme: buildTheme(colors),
      home: Scaffold(body: ConfrontosScreen(onBack: onBack)),
    ),
  );
}

void main() {
  setUp(() async {
    currentConfrontosDb = memoryDb();
    await seedConfrontosData(currentConfrontosDb);
  });

  tearDown(() async {
    await currentConfrontosDb.close();
  });

  group('ConfrontosScreen - Widget Tests', () {
    testWidgets('renderiza estado inicial com dados reais no tema Night', (
      tester,
    ) async {
      _setMobileViewport(tester);
      await tester.pumpWidget(createTestApp());
      await tester.pumpAndSettle();

      // Cabeçalho
      expect(find.text(ptL10n.confrontosKicker), findsOneWidget);
      expect(find.text(ptL10n.confrontosTitle), findsOneWidget);
      expect(find.bySemanticsLabel(ptL10n.confrontosBack), findsOneWidget);

      // Abas
      expect(find.text(ptL10n.confrontosTabTeams), findsOneWidget);
      expect(find.text(ptL10n.confrontosTabPlayers), findsOneWidget);

      // Aba inicial é "Com e contra"
      expect(find.text(ptL10n.confrontosCuriosity), findsOneWidget);
      expect(
        find.text('Rafael e Bruno juntos: 2 vitórias em 2 jogos (100%).'),
        findsOneWidget,
      );

      // Seletor de jogadores reais
      expect(find.text('Rafael'), findsWidgets);
      expect(find.text('Bruno'), findsWidgets);
      expect(find.text('Caio'), findsWidgets);
      expect(find.text('Edu'), findsWidgets);

      // Parceiros do Rafael (Bruno 100% 2j, Caio 0% 1j)
      expect(find.text(ptL10n.confrontosBestPartnersHeader), findsOneWidget);
      expect(find.text('100%'), findsWidgets);
      expect(find.text('2 j'), findsWidgets);

      // Rivais do Rafael (Bruno 0% 1j, Edu 67% 3j, Caio 100% 2j)
      expect(find.text(ptL10n.confrontosToughestRivalsHeader), findsOneWidget);
      expect(find.text('67%'), findsOneWidget);
      expect(find.text('3 j'), findsOneWidget);

      // Rodapé explicativo
      expect(find.text(ptL10n.confrontosChemistryFootnote), findsOneWidget);
    });

    testWidgets('renderiza perfeitamente no tema Sol (Modo Sol)', (
      tester,
    ) async {
      _setMobileViewport(tester);
      await tester.pumpWidget(createTestApp(colors: VoleiColors.sun));
      await tester.pumpAndSettle();

      expect(find.text(ptL10n.confrontosTitle), findsOneWidget);
      expect(find.text(ptL10n.confrontosCuriosity), findsOneWidget);
      expect(find.text(ptL10n.confrontosBestPartnersHeader), findsOneWidget);
      expect(find.text(ptL10n.confrontosToughestRivalsHeader), findsOneWidget);
    });

    testWidgets('troca de jogador na aba Com e contra atualiza dados', (
      tester,
    ) async {
      _setMobileViewport(tester);
      await tester.pumpWidget(createTestApp());
      await tester.pumpAndSettle();

      // Seleciona Bruno
      final brunoFinder = find.widgetWithText(InkWell, 'Bruno');
      expect(brunoFinder, findsOneWidget);
      await tester.tap(brunoFinder);
      await tester.pumpAndSettle();

      // Fato do Bruno
      expect(
        find.text('Bruno e Rafael juntos: 2 vitórias em 2 jogos (100%).'),
        findsOneWidget,
      );

      // Seleciona Caio
      final caioFinder = find.widgetWithText(InkWell, 'Caio');
      expect(caioFinder, findsOneWidget);
      await tester.tap(caioFinder);
      await tester.pumpAndSettle();

      // Fato do Caio
      expect(
        find.text('Caio e Edu juntos: 0 vitórias em 2 jogos (0%).'),
        findsOneWidget,
      );
    });

    testWidgets('troca para aba Times exibe confrontos de times', (
      tester,
    ) async {
      _setMobileViewport(tester);
      await tester.pumpWidget(createTestApp());
      await tester.pumpAndSettle();

      // Toca na aba Times
      await tester.tap(find.text(ptL10n.confrontosTabTeams));
      await tester.pumpAndSettle();

      // Card de destaque (Azul x Laranja: 0x2)
      expect(find.text('AZUL'), findsOneWidget);
      expect(find.text('LARANJA'), findsOneWidget);
      expect(find.text('0'), findsOneWidget);
      expect(find.text('2'), findsWidgets);
      expect(find.text(ptL10n.confrontosVictoriesInGames(2)), findsOneWidget);

      // Métricas
      expect(find.text('0–2'), findsWidgets);
      expect(find.text(ptL10n.confrontosStatSets), findsOneWidget);
      expect(find.text('−4,0'), findsOneWidget);
      expect(find.text(ptL10n.confrontosStatPointsPerSet), findsOneWidget);
      expect(find.text(ptL10n.confrontosStatLongestStreak), findsOneWidget);

      // Placares recentes
      expect(find.text(ptL10n.confrontosLabelRecent), findsOneWidget);
      expect(find.text('10–15'), findsOneWidget);
      expect(find.text('12–15'), findsOneWidget);

      // Seção de todos os confrontos
      expect(find.text(ptL10n.confrontosAllMatchupsHeader), findsOneWidget);
      expect(find.text('0–1'), findsOneWidget);
    });

    testWidgets('alvos de toque interativos possuem dimensões >= 44px', (
      tester,
    ) async {
      _setMobileViewport(tester);
      await tester.pumpWidget(createTestApp());
      await tester.pumpAndSettle();

      // Botão Voltar >= 44x44
      final backSize = tester.getSize(
        find.bySemanticsLabel(ptL10n.confrontosBack),
      );
      expect(backSize.width, greaterThanOrEqualTo(44.0));
      expect(backSize.height, greaterThanOrEqualTo(44.0));

      // Container de abas VSegmented >= 44
      final segmentedSize = tester.getSize(
        find.byType(VSegmented<ConfrontosTab>),
      );
      expect(segmentedSize.height, greaterThanOrEqualTo(44.0));

      // Botões/chips de jogador >= 44x44
      for (final name in ['Rafael', 'Bruno', 'Caio']) {
        final pill = tester.getSize(find.widgetWithText(InkWell, name));
        expect(pill.height, greaterThanOrEqualTo(44.0));
        expect(pill.width, greaterThanOrEqualTo(44.0));
      }
    });

    testWidgets('aciona callback onBack quando fornecido', (tester) async {
      _setMobileViewport(tester);
      var backPressed = false;

      await tester.pumpWidget(
        createTestApp(
          onBack: () {
            backPressed = true;
          },
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.bySemanticsLabel(ptL10n.confrontosBack));
      await tester.pumpAndSettle();

      expect(backPressed, isTrue);
    });

    testWidgets(
      'com banco vazio (sem partidas) exibe estado vazio AINDA SEM CONFRONTOS',
      (tester) async {
        _setMobileViewport(tester);
        final emptyDb = memoryDb();
        addTearDown(emptyDb.close);

        await tester.pumpWidget(createTestApp(db: emptyDb));
        await tester.pumpAndSettle();

        expect(find.byType(UnderConstruction), findsOneWidget);
        expect(
          find.text(ptL10n.confrontosEmptyTitle.toUpperCase()),
          findsOneWidget,
        );
        expect(find.text(ptL10n.confrontosEmptyMessage), findsOneWidget);
        expect(find.text(ptL10n.confrontosEmptyAction), findsOneWidget);
        expect(find.text(ptL10n.confrontosCuriosity), findsNothing);
      },
    );

    testWidgets(
      'dados recarregam corretamente ao recriar ProviderScope com o mesmo banco',
      (tester) async {
        _setMobileViewport(tester);
        final db = memoryDb();
        addTearDown(db.close);
        await seedConfrontosData(db);

        // Primeiro ProviderScope
        await tester.pumpWidget(createTestApp(db: db));
        await tester.pumpAndSettle();

        expect(find.text(ptL10n.confrontosTitle), findsOneWidget);
        expect(find.text(ptL10n.confrontosCuriosity), findsOneWidget);

        // Recria ProviderScope com o mesmo banco
        await tester.pumpWidget(createTestApp(db: db));
        await tester.pumpAndSettle();

        expect(find.text(ptL10n.confrontosTitle), findsOneWidget);
        expect(find.text(ptL10n.confrontosCuriosity), findsOneWidget);
      },
    );
  });

  group('ConfrontosNotifier - Unit Tests', () {
    Future<ConfrontosState> waitLoaded(ProviderContainer container) async {
      final sub = container.listen(confrontosProvider, (_, _) {});
      addTearDown(sub.close);
      await container.read(playersProvider.future);
      final matches = await container.read(allMatchesStreamProvider.future);
      for (final m in matches) {
        await container.read(endedMatchEventsStreamProvider(m.id).future);
      }
      return container.read(confrontosProvider);
    }

    test('estado inicial corresponde aos dados agregados do SQLite', () async {
      final container = ProviderContainer(
        overrides: [dbOverride(currentConfrontosDb)],
      );
      addTearDown(container.dispose);

      final state = await waitLoaded(container);
      expect(state.selectedTab, ConfrontosTab.players);
      expect(state.selectedPlayer, 'Rafael');
      expect(state.currentProfile?.name, 'Rafael');
      expect(state.matchups.length, 2);
      expect(state.featuredMatchup?.totalGames, 2);
    });

    test('selectTab altera a aba entre Times e Com e contra', () async {
      final container = ProviderContainer(
        overrides: [dbOverride(currentConfrontosDb)],
      );
      addTearDown(container.dispose);

      await waitLoaded(container);
      final notifier = container.read(confrontosProvider.notifier);

      notifier.selectTab(ConfrontosTab.teams);
      expect(
        container.read(confrontosProvider).selectedTab,
        ConfrontosTab.teams,
      );

      notifier.selectTab(ConfrontosTab.players);
      expect(
        container.read(confrontosProvider).selectedTab,
        ConfrontosTab.players,
      );
    });

    test('selectPlayer atualiza o jogador e perfil ativo', () async {
      final container = ProviderContainer(
        overrides: [dbOverride(currentConfrontosDb)],
      );
      addTearDown(container.dispose);

      await waitLoaded(container);
      final notifier = container.read(confrontosProvider.notifier);

      notifier.selectPlayer('Edu');
      final state = container.read(confrontosProvider);
      expect(state.selectedPlayer, 'Edu');
      expect(state.currentProfile?.name, 'Edu');
      expect(state.currentProfile?.partners.first.name, 'Bruno');
    });

    testWidgets(
      'agrega confrontos de times e química real de duplas a partir do SQLite',
      (tester) async {
        _setMobileViewport(tester);
        final db = memoryDb();
        addTearDown(db.close);

        final pRepo = PlayerRepository(db);
        for (final entry in [
          ('p1', 'Bruno'),
          ('p2', 'Gui'),
          ('p3', 'Caio'),
          ('p4', 'Edu'),
        ]) {
          await pRepo.createPlayer(
            PlayersCompanion.insert(
              id: entry.$1,
              nome: entry.$2,
              posicao: 'outside',
              mao: 'right',
            ),
          );
        }

        final mRepo = MatchRepository(db);
        final eRepo = MatchEventRepository(db);
        await mRepo.createMatch(
          MatchesCompanion.insert(
            id: 'mc-1',
            regras: '{"setsToWin":1,"pointsPerSet":15,"tieBreakPoints":15,"minLead":2}',
            times: '{"home":"Laranja","away":"Azul","homePlayers":["p1","p2"],"awayPlayers":["p3","p4"]}',
            status: 'finalizada',
          ),
        );
        await eRepo.appendEvents(
          matchId: 'mc-1',
          events: [for (var s = 1; s <= 15; s++) RallyWon(s, Side.home)],
        );

        await mRepo.createMatch(
          MatchesCompanion.insert(
            id: 'mc-2',
            regras: '{"setsToWin":1,"pointsPerSet":15,"tieBreakPoints":15,"minLead":2}',
            times: '{"home":"Laranja","away":"Azul","homePlayers":["p1","p2"],"awayPlayers":["p3","p4"]}',
            status: 'finalizada',
          ),
        );
        await eRepo.appendEvents(
          matchId: 'mc-2',
          events: [for (var s = 1; s <= 15; s++) RallyWon(s, Side.away)],
        );

        await tester.pumpWidget(createTestApp(db: db));
        await tester.pumpAndSettle();

        expect(
          find.text('Bruno e Gui juntos: 1 vitórias em 2 jogos (50%).'),
          findsOneWidget,
        );
        expect(find.text('50%'), findsWidgets);
        expect(find.text('2 j'), findsWidgets);

        await tester.tap(find.text(ptL10n.confrontosTabTeams));
        await tester.pumpAndSettle();

        expect(find.text('AZUL'), findsWidgets);
        expect(find.text('LARANJA'), findsWidgets);
        expect(find.text('1–1'), findsWidgets);
      },
    );

    testWidgets(
      'anti-regressão: partida encerrada sem eventos mostra só jogadores reais e estados vazios honestos',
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
            id: 'm-no-events',
            regras: '{}',
            times:
                '{"home":"Time A","away":"Time B","homePlayers":["p-alice"]}',
            status: 'finalizada',
          ),
        );

        await tester.pumpWidget(createTestApp(db: db));
        await tester.pumpAndSettle();

        final container = ProviderScope.containerOf(
          tester.element(find.byType(ConfrontosScreen)),
        );
        final state = container.read(confrontosProvider);
        expect(state.profiles.keys, equals(['Alice']));
        expect(state.featuredMatchup, isNull);
        expect(state.matchups, isEmpty);

        expect(find.text('Alice'), findsOneWidget);
        expect(find.text('Rafael'), findsNothing);
        expect(find.text('Bruno'), findsNothing);
        expect(find.text('Kauã'), findsNothing);
        expect(find.text('João'), findsNothing);
        expect(find.text(ptL10n.confrontosNoPartnersYet), findsOneWidget);
        expect(find.text(ptL10n.confrontosNoRivalsYet), findsOneWidget);

        await tester.tap(find.text(ptL10n.confrontosTabTeams));
        await tester.pumpAndSettle();
        expect(find.text(ptL10n.confrontosTeamsEmpty), findsOneWidget);
        await unmount(tester);
      },
    );

    testWidgets(
      'anti-regressão: partida com nomes de times sem rosters nem jogadores mostra confronto de times e confrontosPlayersEmpty',
      (tester) async {
        _setMobileViewport(tester);
        final db = memoryDb();
        addTearDown(db.close);

        await MatchRepository(db).createMatch(
          MatchesCompanion.insert(
            id: 'm-teams-only',
            regras: '{"setsToWin":1,"pointsPerSet":15,"tieBreakPoints":15,"minLead":2}',
            times: '{"home":"Laranja","away":"Azul"}',
            status: 'finalizada',
          ),
        );
        await MatchEventRepository(db).appendEvents(
          matchId: 'm-teams-only',
          events: [for (var s = 1; s <= 15; s++) RallyWon(s, Side.home)],
        );

        await tester.pumpWidget(createTestApp(db: db));
        await tester.pumpAndSettle();

        final container = ProviderScope.containerOf(
          tester.element(find.byType(ConfrontosScreen)),
        );
        final state = container.read(confrontosProvider);
        expect(state.profiles, isEmpty);
        expect(state.matchups.length, equals(1));
        expect(state.featuredMatchup, isNotNull);

        expect(find.text(ptL10n.confrontosPlayersEmpty), findsOneWidget);
        expect(find.text('Rafael'), findsNothing);

        await tester.tap(find.text(ptL10n.confrontosTabTeams));
        await tester.pumpAndSettle();

        expect(find.text('LARANJA'), findsWidgets);
        expect(find.text('AZUL'), findsWidgets);
        expect(find.text('0–1'), findsWidgets);
        await unmount(tester);
      },
    );
  });
}
