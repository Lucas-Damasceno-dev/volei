import 'package:drift/drift.dart' hide isNull, isNotNull, Column;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:volei/app/theme.dart';
import 'package:volei/data/data.dart';
import 'package:volei/features/home/home.dart';

import '../../helpers/db.dart';
import '../../helpers/l10n.dart';

Widget _buildTestApp({
  required ProviderContainer container,
  VoidCallback? onCreateTurma,
  VoidCallback? onSoloScout,
  VoidCallback? onStartFirstGame,
  VoleiColors colors = VoleiColors.night,
}) {
  return UncontrolledProviderScope(
    container: container,
    child: MaterialApp(
      locale: testLocale,
      localizationsDelegates: testDelegates,
      supportedLocales: testSupportedLocales,
      theme: buildTheme(colors),
      home: HomeScreen(
        onCreateTurma: onCreateTurma,
        onSoloScout: onSoloScout,
        onStartFirstGame: onStartFirstGame,
      ),
    ),
  );
}

void main() {
  testWidgets('estado vazio: exibe mensagem e ilustracao quando nao ha turma', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final db = memoryDb();
    addTearDown(db.close);
    final container = ProviderContainer(overrides: [dbOverride(db)]);
    addTearDown(container.dispose);

    var createTurmaCalled = false;
    var soloScoutCalled = false;

    await tester.pumpWidget(
      _buildTestApp(
        container: container,
        onCreateTurma: () => createTurmaCalled = true,
        onSoloScout: () => soloScoutCalled = true,
      ),
    );
    await tester.pumpAndSettle();

    // Textos do estado vazio
    expect(find.text(ptL10n.homeKicker), findsOneWidget);
    expect(find.text(ptL10n.homeEmptyTitle.toUpperCase()), findsOneWidget);
    expect(find.text(ptL10n.homeEmptyMessage), findsOneWidget);

    // Botão Criar turma
    final btnCreate = find.text(ptL10n.homeBtnCreateTurma);
    await tester.tap(btnCreate);
    await tester.pumpAndSettle();
    expect(createTurmaCalled, isTrue);

    // Botão Entrar com convite exibe SnackBar
    final btnInvite = find.text(ptL10n.homeBtnJoinWithInvite);
    await tester.tap(btnInvite);
    await tester.pumpAndSettle();
    expect(find.text(ptL10n.homeJoinUnavailableSoon), findsOneWidget);

    // Drena o timer do SnackBar
    await tester.pump(const Duration(seconds: 5));

    // Botão Só marcar um placar agora
    final btnScout = find.text(ptL10n.homeBtnSoloScout);
    await tester.tap(btnScout);
    await tester.pumpAndSettle();
    expect(soloScoutCalled, isTrue);
  });

  testWidgets(
    'estado com turma: exibe checklist com contagem de jogadores e botao de comecar',
    (tester) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final db = memoryDb();
      addTearDown(db.close);
      final container = ProviderContainer(overrides: [dbOverride(db)]);
      addTearDown(container.dispose);

      // Insere turma e 2 jogadores antes do pump
      await TurmaRepository(db).createTurma(
        TurmasCompanion.insert(
          id: 't-1',
          nome: 'Pelada de Terça',
          local: const Value('Arena Vôlei'),
          weekday: 2,
          hour: 20,
        ),
      );

      final playerRepo = PlayerRepository(db);
      await playerRepo.createPlayer(
        PlayersCompanion.insert(
          id: 'p-1',
          nome: 'Ana Lima',
          posicao: 'setter',
          mao: 'right',
        ),
      );
      await playerRepo.createPlayer(
        PlayersCompanion.insert(
          id: 'p-2',
          nome: 'Bruno Souza',
          posicao: 'outsideHitter',
          mao: 'right',
        ),
      );

      var startFirstGameCalled = false;

      await tester.pumpWidget(
        _buildTestApp(
          container: container,
          onStartFirstGame: () => startFirstGameCalled = true,
        ),
      );
      await tester.pumpAndSettle();

      // Nome da turma e local
      expect(find.text('PELADA DE TERÇA'), findsOneWidget);
      expect(find.text('Arena Vôlei'), findsOneWidget);

      // Checklist
      expect(find.text(ptL10n.homeChecklistTitle), findsOneWidget);
      expect(find.text(ptL10n.homeChecklistTurmaCreated), findsOneWidget);
      expect(find.text(ptL10n.homeChecklistPlayersCount(2)), findsOneWidget);
      expect(find.text(ptL10n.homeChecklistFirstGame), findsOneWidget);

      // Botão Montar times e começar
      final btnStart = find.text(ptL10n.homeBtnStartFirstGame);
      await tester.tap(btnStart);
      await tester.pumpAndSettle();
      expect(startFirstGameCalled, isTrue);
    },
  );

  testWidgets(
    'persistência e reabertura: recriar ProviderScope com o mesmo db exibe estado atualizado',
    (tester) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final db = memoryDb();
      addTearDown(db.close);

      final c1 = ProviderContainer(overrides: [dbOverride(db)]);
      addTearDown(c1.dispose);

      // 1. Inicialmente vazio
      await tester.pumpWidget(_buildTestApp(container: c1));
      await tester.pumpAndSettle();
      expect(find.text(ptL10n.homeEmptyTitle.toUpperCase()), findsOneWidget);

      // 2. Insere turma no banco
      await TurmaRepository(db).createTurma(
        TurmasCompanion.insert(
          id: 't-99',
          nome: 'Quarta Nobre',
          weekday: 3,
          hour: 19,
        ),
      );

      final c2 = ProviderContainer(overrides: [dbOverride(db)]);
      addTearDown(c2.dispose);

      // 3. Recria com novo container usando o mesmo banco
      await tester.pumpWidget(_buildTestApp(container: c2));
      await tester.pumpAndSettle();

      expect(find.text('QUARTA NOBRE'), findsOneWidget);
      expect(find.text(ptL10n.homeChecklistTurmaCreated), findsOneWidget);
    },
  );
}
