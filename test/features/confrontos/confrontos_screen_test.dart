import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:volei/app/theme.dart';
import 'package:volei/core/match/match.dart';
import 'package:volei/data/data.dart';
import 'package:volei/features/confrontos/confrontos.dart';
import 'package:volei/ui/widgets.dart';

import '../../helpers/db.dart';
import '../../helpers/l10n.dart';

late AppDatabase currentConfrontosDb;

Future<void> seedConfrontosData(AppDatabase db) async {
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
          notas: const Value('{}'),
          elo: const Value(1284.0),
          jogos: const Value(23),
        ),
      );
  await db
      .into(db.matches)
      .insert(
        MatchesCompanion.insert(
          id: 'm-1',
          regras: '{}',
          times: '{"home": ["p-rafael"], "away": []}',
          status: 'finalizada',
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
    testWidgets('renderiza estado inicial fiel ao protótipo no tema Night', (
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
        find.text(
          'Rafael e Bruno juntos: 11 vitórias em 14 jogos, a dupla mais vencedora da turma.',
        ),
        findsOneWidget,
      );

      // Seletor de jogadores
      expect(find.text('Rafael'), findsWidgets);
      expect(find.text('Bruno'), findsWidgets);
      expect(find.text('Caio'), findsWidgets);
      expect(find.text('Gui'), findsWidgets);
      expect(find.text('Edu'), findsWidgets);
      expect(find.text('Fábio'), findsWidgets);

      // Parceiros do Rafael
      expect(find.text(ptL10n.confrontosBestPartnersHeader), findsOneWidget);
      expect(find.text('79%'), findsOneWidget);
      expect(find.text('14 j'), findsOneWidget);
      expect(find.text('64%'), findsOneWidget);
      expect(find.text('11 j'), findsWidgets);
      expect(find.text('58%'), findsOneWidget);
      expect(find.text('12 j'), findsOneWidget);

      // Rivais do Rafael
      expect(find.text(ptL10n.confrontosToughestRivalsHeader), findsOneWidget);
      expect(find.text('Ícaro'), findsOneWidget);
      expect(find.text('33%'), findsOneWidget);
      expect(find.text('9 j'), findsOneWidget);
      expect(find.text('40%'), findsOneWidget);
      expect(find.text('10 j'), findsOneWidget);
      expect(find.text('45%'), findsOneWidget);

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
        find.text('Bruno nunca perdeu quando jogou contra o Kauã (6 jogos).'),
        findsOneWidget,
      );
      // Rivais do Bruno incluem João
      expect(find.text('João'), findsOneWidget);
      expect(find.text('50%'), findsOneWidget);

      // Seleciona Caio
      final caioFinder = find.widgetWithText(InkWell, 'Caio');
      expect(caioFinder, findsOneWidget);
      await tester.tap(caioFinder);
      await tester.pumpAndSettle();

      // Fato do Caio
      expect(
        find.text(
          'Caio vence 2 de cada 3 jogos quando o levantador é o Bruno.',
        ),
        findsOneWidget,
      );
      // Rivais do Caio incluem Diego
      expect(find.text('Diego'), findsOneWidget);
      expect(find.text('47%'), findsOneWidget);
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

      // Card de destaque (Laranja x Azul)
      expect(find.text('LARANJA'), findsOneWidget);
      expect(find.text('AZUL'), findsOneWidget);
      expect(find.text('7'), findsWidgets);
      expect(find.text('4'), findsWidgets);
      expect(find.text(ptL10n.confrontosVictoriesInGames(11)), findsOneWidget);

      // Métricas
      expect(find.text('16–10'), findsOneWidget);
      expect(find.text(ptL10n.confrontosStatSets), findsOneWidget);
      expect(find.text('+2,8'), findsOneWidget);
      expect(find.text(ptL10n.confrontosStatPointsPerSet), findsOneWidget);
      expect(find.text(ptL10n.confrontosStatLongestStreak), findsOneWidget);

      // Placares recentes
      expect(find.text(ptL10n.confrontosLabelRecent), findsOneWidget);
      expect(find.text('25–21'), findsOneWidget);
      expect(find.text('19–25'), findsOneWidget);
      expect(find.text('15–12'), findsOneWidget);
      expect(find.text('25–23'), findsOneWidget);
      expect(find.text('22–25'), findsOneWidget);

      // Seção de todos os confrontos
      expect(find.text(ptL10n.confrontosAllMatchupsHeader), findsOneWidget);
      expect(find.text('7–4'), findsOneWidget);
      expect(find.text('3–3'), findsOneWidget);
      expect(find.text('2–5'), findsOneWidget);
      expect(find.text('4–1'), findsOneWidget);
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
    test('estado inicial corresponde aos padrões de fixtures', () {
      final container = ProviderContainer(
        overrides: [dbOverride(currentConfrontosDb)],
      );
      addTearDown(container.dispose);

      final state = container.read(confrontosProvider);
      expect(state.selectedTab, ConfrontosTab.players);
      expect(state.selectedPlayer, 'Rafael');
      expect(state.currentProfile.name, 'Rafael');
      expect(state.matchups.length, 4);
      expect(state.featuredMatchup.totalGames, 11);
    });

    test('selectTab altera a aba entre Times e Com e contra', () {
      final container = ProviderContainer(
        overrides: [dbOverride(currentConfrontosDb)],
      );
      addTearDown(container.dispose);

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

    test('selectPlayer atualiza o jogador e perfil ativo', () {
      final container = ProviderContainer(
        overrides: [dbOverride(currentConfrontosDb)],
      );
      addTearDown(container.dispose);

      final notifier = container.read(confrontosProvider.notifier);

      notifier.selectPlayer('Edu');
      final state = container.read(confrontosProvider);
      expect(state.selectedPlayer, 'Edu');
      expect(state.currentProfile.name, 'Edu');
      expect(state.currentProfile.partners.first.name, 'Bruno');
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
  });
}
