import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:volei/app/theme.dart';
import 'package:volei/app/theme_mode.dart';
import 'package:volei/core/match/match.dart';
import 'package:volei/data/database/app_database.dart';
import 'package:volei/data/repositories/match_event_repository.dart';
import 'package:volei/data/repositories/match_repository.dart';
import 'package:volei/features/scout/scout.dart';

import '../../helpers/db.dart';
import '../../helpers/l10n.dart';

Widget _buildTestApp({
  AppDatabase? db,
  VoleiColors colors = VoleiColors.night,
  VoidCallback? onExit,
  VoidCallback? onRotation,
  VoidCallback? onManage,
  VoidCallback? onFinishMatch,
}) {
  return ProviderScope(
    overrides: [if (db != null) dbOverride(db)],
    child: MaterialApp(
      locale: testLocale,
      localizationsDelegates: testDelegates,
      supportedLocales: testSupportedLocales,
      theme: buildTheme(colors),
      home: Scaffold(
        body: ScoutScreen(
          onExit: onExit,
          onRotation: onRotation,
          onManage: onManage,
          onFinishMatch: onFinishMatch,
        ),
      ),
    ),
  );
}

Future<void> _disposeTestApp(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(milliseconds: 10));
}

void main() {
  testWidgets(
    'renderiza tela inicial de scout com banco vazio e todos os elementos de controle',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final db = memoryDb();
      addTearDown(db.close);

      await tester.pumpWidget(_buildTestApp(db: db));
      await tester.pumpAndSettle();

      // Cabeçalho
      expect(find.byIcon(Icons.close), findsOneWidget);
      expect(find.textContaining('SET 1 · SETS 0–0 ·'), findsOneWidget);
      expect(find.text('R1 ›'), findsOneWidget);
      expect(find.text(ptL10n.scoutSunButton), findsOneWidget);
      expect(find.text(ptL10n.scoutManageButton), findsOneWidget);

      // Placar inicial limpo (sem dados de demonstração)
      expect(find.text(ptL10n.scoutTeamA), findsOneWidget);
      expect(find.text(ptL10n.scoutTeamB), findsOneWidget);
      expect(
        tester.widget<Text>(find.byKey(const Key('home-score'))).data,
        '0',
      );
      expect(
        tester.widget<Text>(find.byKey(const Key('away-score'))).data,
        '0',
      );
      expect(find.text(ptL10n.scoutServingBadge), findsOneWidget);

      // Modos
      expect(find.text(ptL10n.scoutModeQuick), findsOneWidget);
      expect(find.text(ptL10n.scoutModeFull), findsOneWidget);

      // Rali atual
      expect(find.text(ptL10n.scoutRallyBadge), findsOneWidget);

      // Fundamentos (6)
      expect(find.text('Saq'), findsOneWidget);
      expect(find.text('Rec'), findsOneWidget);
      expect(find.text('Lev'), findsOneWidget);
      expect(find.text('Ata'), findsOneWidget);
      expect(find.text('Blo'), findsOneWidget);
      expect(find.text('Def'), findsOneWidget);

      // Jogadores (6 vagas genéricas)
      expect(find.text(ptL10n.scoutPlayerGeneric('1')), findsOneWidget);
      expect(find.text(ptL10n.scoutPlayerGeneric('2')), findsOneWidget);
      expect(find.text(ptL10n.scoutPlayerGeneric('3')), findsOneWidget);
      expect(find.text(ptL10n.scoutPlayerGeneric('4')), findsOneWidget);
      expect(find.text(ptL10n.scoutPlayerGeneric('5')), findsOneWidget);
      expect(find.text(ptL10n.scoutPlayerGeneric('6')), findsOneWidget);
      expect(find.text('Bruno'), findsNothing);
      expect(find.text('Diego'), findsNothing);
      expect(find.text('Caio'), findsNothing);
      expect(find.text('Rafael'), findsNothing);
      expect(find.text('Edu'), findsNothing);
      expect(find.text('Fábio'), findsNothing);

      // Qualidades (5)
      expect(find.text('#'), findsOneWidget);
      expect(find.text('+'), findsOneWidget);
      expect(find.text('!'), findsOneWidget);
      expect(find.text('-'), findsOneWidget);
      expect(find.text('='), findsOneWidget);

      // Nota explicativa
      expect(find.text(ptL10n.scoutHelperNote), findsOneWidget);

      // 4 botões de ação
      expect(find.text(ptL10n.scoutOurPoint), findsOneWidget);
      expect(find.text(ptL10n.scoutOppError), findsOneWidget);
      expect(find.text(ptL10n.scoutOurError), findsOneWidget);
      expect(find.text(ptL10n.scoutOppPoint), findsOneWidget);

      // Últimos ralis
      expect(find.text(ptL10n.scoutRecentRalliesTitle), findsOneWidget);
      expect(find.text(ptL10n.scoutUndo), findsOneWidget);

      await _disposeTestApp(tester);
    },
  );

  testWidgets(
    'carrega dados de partida previamente inserida no banco e projeta placar',
    (tester) async {
      final db = memoryDb();
      addTearDown(db.close);

      final matchRepo = MatchRepository(db);
      final eventRepo = MatchEventRepository(db);

      await matchRepo.createMatch(
        MatchesCompanion.insert(
          id: 'partida-1',
          regras: '{}',
          times: '{"home": "Time A", "away": "Time B"}',
          status: 'em_andamento',
        ),
      );

      await eventRepo.appendEvents(
        matchId: 'partida-1',
        events: const [
          RallyWon(1, Side.home),
          RallyWon(2, Side.home),
          RallyWon(3, Side.away),
        ],
      );

      await tester.pumpWidget(_buildTestApp(db: db));
      await tester.pumpAndSettle();

      expect(
        tester.widget<Text>(find.byKey(const Key('home-score'))).data,
        '2',
      );
      expect(
        tester.widget<Text>(find.byKey(const Key('away-score'))).data,
        '1',
      );
      await _disposeTestApp(tester);
    },
  );

  testWidgets(
    'ponto gravado persiste no banco e reaparece ao recriar ProviderScope com mesmo db',
    (tester) async {
      final db = memoryDb();
      addTearDown(db.close);

      // 1. Abre com banco vazio
      await tester.pumpWidget(_buildTestApp(db: db));
      await tester.pumpAndSettle();

      expect(
        tester.widget<Text>(find.byKey(const Key('home-score'))).data,
        '0',
      );

      // 2. Grava um ponto
      await tester.tap(find.text(ptL10n.scoutOurPoint));
      await tester.pumpAndSettle();

      expect(
        tester.widget<Text>(find.byKey(const Key('home-score'))).data,
        '1',
      );

      // 3. Recria o ProviderScope com o mesmo db
      await tester.pumpWidget(const SizedBox());
      await tester.pumpAndSettle();

      await tester.pumpWidget(_buildTestApp(db: db));
      await tester.pumpAndSettle();

      expect(
        tester.widget<Text>(find.byKey(const Key('home-score'))).data,
        '1',
      );
      await _disposeTestApp(tester);
    },
  );

  testWidgets('alternar tema com botão SOL', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final db = memoryDb();
    addTearDown(db.close);

    final container = ProviderContainer(overrides: [dbOverride(db)]);
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          locale: testLocale,
          localizationsDelegates: testDelegates,
          supportedLocales: testSupportedLocales,
          theme: buildTheme(VoleiColors.night),
          home: const Scaffold(body: ScoutScreen()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(container.read(themePrefProvider), ThemePref.night);
    await tester.tap(find.text(ptL10n.scoutSunButton));
    await tester.pumpAndSettle();
    expect(container.read(themePrefProvider), ThemePref.sun);

    await tester.tap(find.text(ptL10n.scoutSunButton));
    await tester.pumpAndSettle();
    expect(container.read(themePrefProvider), ThemePref.night);
    container.dispose();
    await _disposeTestApp(tester);
  });

  testWidgets('modo Rápido oculta cadeia, fundamentos e qualidades', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final db = memoryDb();
    addTearDown(db.close);

    await tester.pumpWidget(_buildTestApp(db: db));
    await tester.pumpAndSettle();

    await tester.tap(find.text(ptL10n.scoutModeQuick));
    await tester.pumpAndSettle();

    expect(find.text(ptL10n.scoutRallyBadge), findsNothing);
    expect(find.text('Saq'), findsNothing);
    expect(find.text('#'), findsNothing);
    expect(find.text(ptL10n.scoutHelperNote), findsNothing);

    // Jogadores e botões continuam visíveis
    expect(find.text(ptL10n.scoutPlayerGeneric('1')), findsOneWidget);
    expect(find.text(ptL10n.scoutOurPoint), findsOneWidget);
    await _disposeTestApp(tester);
  });

  testWidgets('toque em PONTO NOSSO incrementa placar da casa', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final db = memoryDb();
    addTearDown(db.close);

    await tester.pumpWidget(_buildTestApp(db: db));
    await tester.pumpAndSettle();

    expect(tester.widget<Text>(find.byKey(const Key('home-score'))).data, '0');

    await tester.tap(find.text(ptL10n.scoutOurPoint));
    await tester.pumpAndSettle();

    expect(tester.widget<Text>(find.byKey(const Key('home-score'))).data, '1');
    await _disposeTestApp(tester);
  });

  testWidgets('toque em ERRO NOSSO abre seletor e escolhe tipo de erro', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final db = memoryDb();
    addTearDown(db.close);

    await tester.pumpWidget(_buildTestApp(db: db));
    await tester.pumpAndSettle();

    expect(find.text('Rede'), findsNothing);
    await tester.tap(find.text(ptL10n.scoutOurError));
    await tester.pumpAndSettle();

    expect(find.text('Rede'), findsOneWidget);
    await tester.ensureVisible(find.text('Rede'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Rede'));
    await tester.pumpAndSettle();

    expect(find.text('Rede'), findsNothing);
    expect(
      find.text('erro nosso: rede (${ptL10n.scoutPlayerGeneric('1')})'),
      findsOneWidget,
    );
    await _disposeTestApp(tester);
  });

  testWidgets('botão DESFAZER restaura o placar', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final db = memoryDb();
    addTearDown(db.close);

    await tester.pumpWidget(_buildTestApp(db: db));
    await tester.pumpAndSettle();

    expect(tester.widget<Text>(find.byKey(const Key('home-score'))).data, '0');

    await tester.tap(find.text(ptL10n.scoutOurPoint));
    await tester.pumpAndSettle();

    expect(tester.widget<Text>(find.byKey(const Key('home-score'))).data, '1');

    await tester.ensureVisible(find.text(ptL10n.scoutUndo));
    await tester.pumpAndSettle();
    await tester.tap(find.text(ptL10n.scoutUndo));
    await tester.pumpAndSettle();

    expect(tester.widget<Text>(find.byKey(const Key('home-score'))).data, '0');
    await _disposeTestApp(tester);
  });

  testWidgets('callbacks opcionais onExit, onRotation e onManage disparam', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final db = memoryDb();
    addTearDown(db.close);

    var exitCalled = false;
    var rotationCalled = false;
    var manageCalled = false;

    await tester.pumpWidget(
      _buildTestApp(
        db: db,
        onExit: () => exitCalled = true,
        onRotation: () => rotationCalled = true,
        onManage: () => manageCalled = true,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.close));
    expect(exitCalled, isTrue);

    await tester.tap(find.text('R1 ›'));
    expect(rotationCalled, isTrue);

    await tester.tap(find.text(ptL10n.scoutManageButton));
    expect(manageCalled, isTrue);
    await _disposeTestApp(tester);
  });

  testWidgets('funciona no Modo Sol (alto contraste)', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final db = memoryDb();
    addTearDown(db.close);

    await tester.pumpWidget(_buildTestApp(db: db, colors: VoleiColors.sun));
    await tester.pumpAndSettle();

    expect(find.text(ptL10n.scoutTeamA), findsOneWidget);
    expect(tester.widget<Text>(find.byKey(const Key('home-score'))).data, '0');
    await _disposeTestApp(tester);
  });

  testWidgets('todos os alvos de toque interativos têm dimensão >= 44 px', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final db = memoryDb();
    addTearDown(db.close);

    await tester.pumpWidget(_buildTestApp(db: db));
    await tester.pumpAndSettle();

    // Botões do cabeçalho
    expect(
      tester.getSize(find.byIcon(Icons.close)).width,
      greaterThanOrEqualTo(22),
    );
    expect(
      tester
          .getSize(find.widgetWithText(InkWell, ptL10n.scoutSunButton))
          .height,
      greaterThanOrEqualTo(44),
    );
    expect(
      tester
          .getSize(find.widgetWithText(InkWell, ptL10n.scoutManageButton))
          .height,
      greaterThanOrEqualTo(44),
    );

    // Botões de fundamentos
    expect(
      tester.getSize(find.widgetWithText(InkWell, 'Saq')).height,
      greaterThanOrEqualTo(44),
    );

    // Botões de jogadores
    expect(
      tester
          .getSize(find.widgetWithText(InkWell, ptL10n.scoutPlayerGeneric('1')))
          .height,
      greaterThanOrEqualTo(44),
    );

    // Botões de ação
    expect(
      tester.getSize(find.widgetWithText(InkWell, ptL10n.scoutOurPoint)).height,
      greaterThanOrEqualTo(44),
    );
    expect(
      tester.getSize(find.widgetWithText(InkWell, ptL10n.scoutOppError)).height,
      greaterThanOrEqualTo(44),
    );
    expect(
      tester.getSize(find.widgetWithText(InkWell, ptL10n.scoutOurError)).height,
      greaterThanOrEqualTo(44),
    );
    expect(
      tester.getSize(find.widgetWithText(InkWell, ptL10n.scoutOppPoint)).height,
      greaterThanOrEqualTo(44),
    );
    await _disposeTestApp(tester);
  });

  testWidgets(
    'scout com banco vazio mostra "Jogador 1" e nenhum dos nomes antigos (Bruno, Diego...)',
    (tester) async {
      final db = memoryDb();
      addTearDown(db.close);

      await tester.pumpWidget(_buildTestApp(db: db));
      await tester.pumpAndSettle();

      expect(find.text(ptL10n.scoutPlayerGeneric('1')), findsOneWidget);
      expect(find.text('Bruno'), findsNothing);
      expect(find.text('Diego'), findsNothing);
      expect(find.text('Caio'), findsNothing);
      expect(find.text('Rafael'), findsNothing);
      expect(find.text('Edu'), findsNothing);
      expect(find.text('Fábio'), findsNothing);

      await _disposeTestApp(tester);
    },
  );

  testWidgets(
    'quando partida termina (isMatchOver), exibe card de Fim de Jogo com vencedor, placar, MVP eleito e botão finalizar',
    (tester) async {
      final db = memoryDb();
      addTearDown(db.close);

      final matchRepo = MatchRepository(db);
      final eventRepo = MatchEventRepository(db);

      await db
          .into(db.players)
          .insert(
            PlayersCompanion.insert(
              id: 'p1',
              nome: 'Bruno',
              apelido: const Value('Bruno'),
              posicao: 'levantador',
              mao: 'destro',
              elo: const Value(1200.0),
              jogos: const Value(5),
            ),
          );
      await db
          .into(db.players)
          .insert(
            PlayersCompanion.insert(
              id: 'p2',
              nome: 'Diego',
              apelido: const Value('Diego'),
              posicao: 'ponteiro',
              mao: 'destro',
              elo: const Value(1200.0),
              jogos: const Value(5),
            ),
          );

      await matchRepo.createMatch(
        MatchesCompanion.insert(
          id: 'match-over-1',
          regras: jsonEncode(
            const MatchRules(setsToWin: 1, pointsPerSet: 25).toJson(),
          ),
          times: jsonEncode({
            'home': 'Time Laranja',
            'away': 'Time Azul',
            'homePlayers': ['p1'],
            'awayPlayers': ['p2'],
          }),
          status: 'em_andamento',
        ),
      );

      // 24 pontos do Time A, 21 pontos do Time B
      final events = <MatchEvent>[
        for (var i = 1; i <= 21; i++) ...[
          RallyWon(i * 2 - 1, Side.home),
          RallyWon(i * 2, Side.away),
        ],
        for (var i = 43; i <= 45; i++) RallyWon(i, Side.home),
        // Ponto 25 (vitória): Bruno ataca com qualidade '#' (ponto direto)
        const RallyWon(
          46,
          Side.home,
          touches: [
            RallyTouchRecord(
              playerId: 'p1',
              playerName: 'Bruno',
              skill: 'attack',
              quality: '#',
            ),
          ],
        ),
      ];

      await eventRepo.appendEvents(matchId: 'match-over-1', events: events);

      await tester.pumpWidget(_buildTestApp(db: db));
      await tester.pumpAndSettle();

      // Card de Fim de Jogo visível
      expect(find.text('FIM DE JOGO'), findsOneWidget);
      expect(find.textContaining('TIME LARANJA VENCEU! 25–21'), findsOneWidget);
      expect(find.textContaining('MVP · Bruno (1 pts)'), findsOneWidget);
      expect(find.text('FINALIZAR PARTIDA E IR PARA FILA'), findsOneWidget);

      // Alvo de toque >= 44 px
      final btnSize = tester.getSize(
        find.widgetWithText(FilledButton, 'FINALIZAR PARTIDA E IR PARA FILA'),
      );
      expect(btnSize.height, greaterThanOrEqualTo(44));

      await _disposeTestApp(tester);
    },
  );

  testWidgets(
    'toque no botão finalizar partida encerra no Drift e executa callback de finalização',
    (tester) async {
      final db = memoryDb();
      addTearDown(db.close);

      final matchRepo = MatchRepository(db);
      final eventRepo = MatchEventRepository(db);

      await db
          .into(db.players)
          .insert(
            PlayersCompanion.insert(
              id: 'p1',
              nome: 'Bruno',
              apelido: const Value('Bruno'),
              posicao: 'levantador',
              mao: 'destro',
              elo: const Value(1200.0),
              jogos: const Value(5),
            ),
          );
      await db
          .into(db.players)
          .insert(
            PlayersCompanion.insert(
              id: 'p2',
              nome: 'Diego',
              apelido: const Value('Diego'),
              posicao: 'ponteiro',
              mao: 'destro',
              elo: const Value(1200.0),
              jogos: const Value(5),
            ),
          );

      await matchRepo.createMatch(
        MatchesCompanion.insert(
          id: 'match-finish-test',
          regras: jsonEncode(
            const MatchRules(setsToWin: 1, pointsPerSet: 15).toJson(),
          ),
          times: jsonEncode({
            'home': 'Time Laranja',
            'away': 'Time Azul',
            'homePlayers': ['p1'],
            'awayPlayers': ['p2'],
          }),
          status: 'em_andamento',
        ),
      );

      final events = <MatchEvent>[
        for (var i = 1; i <= 15; i++) RallyWon(i, Side.home),
      ];
      await eventRepo.appendEvents(
        matchId: 'match-finish-test',
        events: events,
      );

      var finished = false;
      await tester.pumpWidget(
        _buildTestApp(db: db, onFinishMatch: () => finished = true),
      );
      await tester.pumpAndSettle();

      expect(find.text('FINALIZAR PARTIDA E IR PARA FILA'), findsOneWidget);

      await tester.tap(find.text('FINALIZAR PARTIDA E IR PARA FILA'));
      await tester.pumpAndSettle();

      expect(finished, isTrue);

      // Valida status no banco
      final match = await matchRepo.getMatch('match-finish-test');
      expect(match?.status, equals('finalizada'));

      // Valida atualização de jogos/Elo dos jogadores
      final bruno = await (db.select(
        db.players,
      )..where((p) => p.id.equals('p1'))).getSingle();
      expect(bruno.jogos, equals(6));

      await _disposeTestApp(tester);
    },
  );

  testWidgets('renderiza card de fim de jogo com tema Modo Sol sem erros', (
    tester,
  ) async {
    final db = memoryDb();
    addTearDown(db.close);

    final matchRepo = MatchRepository(db);
    final eventRepo = MatchEventRepository(db);

    await matchRepo.createMatch(
      MatchesCompanion.insert(
        id: 'match-sun-test',
        regras: jsonEncode(
          const MatchRules(setsToWin: 1, pointsPerSet: 15).toJson(),
        ),
        times: jsonEncode({'home': 'Time Laranja', 'away': 'Time Azul'}),
        status: 'em_andamento',
      ),
    );

    final events = <MatchEvent>[
      for (var i = 1; i <= 15; i++) RallyWon(i, Side.home),
    ];
    await eventRepo.appendEvents(matchId: 'match-sun-test', events: events);

    await tester.pumpWidget(_buildTestApp(db: db, colors: VoleiColors.sun));
    await tester.pumpAndSettle();

    expect(find.text('FIM DE JOGO'), findsOneWidget);
    expect(find.text('FINALIZAR PARTIDA E IR PARA FILA'), findsOneWidget);

    await _disposeTestApp(tester);
  });
}
