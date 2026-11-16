import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:volei/app/theme.dart';
import 'package:volei/data/data.dart';
import 'package:volei/features/turma_setup/turma_setup.dart';

import '../../helpers/db.dart';
import '../../helpers/l10n.dart';

Widget _buildTestApp({
  required ProviderContainer container,
  VoidCallback? onDone,
  VoidCallback? onBack,
  VoleiColors colors = VoleiColors.night,
}) {
  return UncontrolledProviderScope(
    container: container,
    child: MaterialApp(
      locale: testLocale,
      localizationsDelegates: testDelegates,
      supportedLocales: testSupportedLocales,
      theme: buildTheme(colors),
      home: TurmaSetupScreen(onDone: onDone, onBack: onBack),
    ),
  );
}

void main() {
  testWidgets(
    'passo 1: validação de campo obrigatório ao tentar avançar vazio',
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

      await tester.pumpWidget(_buildTestApp(container: container));
      await tester.pumpAndSettle();

      expect(
        find.text(ptL10n.turmaSetupStep1Title.toUpperCase()),
        findsOneWidget,
      );
      expect(find.text(ptL10n.turmaSetupStep1Kicker), findsOneWidget);

      // Tenta avançar sem preencher nome
      await tester.tap(find.text(ptL10n.turmaSetupBtnAdvance));
      await tester.pumpAndSettle();

      expect(find.text(ptL10n.turmaSetupNomeError), findsOneWidget);
    },
  );

  testWidgets('passo 1 -> passo 2: preenche turma, avança e grava no drift', (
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

    await tester.pumpWidget(_buildTestApp(container: container));
    await tester.pumpAndSettle();

    // Preenche nome e local
    final nomeField = find.widgetWithText(TextFormField, '');
    await tester.enterText(nomeField.first, 'Vôlei de Sexta');
    await tester.pumpAndSettle();

    // Clica em Avançar
    await tester.tap(find.text(ptL10n.turmaSetupBtnAdvance));
    await tester.pumpAndSettle();

    // Deve estar no passo 2
    expect(
      find.text(ptL10n.turmaSetupStep2Title.toUpperCase()),
      findsOneWidget,
    );

    // Verifica se gravou no banco
    final turmas = await TurmaRepository(db).getAllTurmas();
    expect(turmas, hasLength(1));
    expect(turmas.first.nome, equals('Vôlei de Sexta'));
  });

  testWidgets('passo 2: adiciona jogador, exibe na lista, remove e conclui', (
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
    var doneCalled = false;

    await tester.pumpWidget(
      _buildTestApp(container: container, onDone: () => doneCalled = true),
    );
    await tester.pumpAndSettle();

    // Passo 1: Turma
    await tester.enterText(
      find.widgetWithText(TextFormField, '').first,
      'Pelada Semanal',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text(ptL10n.turmaSetupBtnAdvance));
    await tester.pumpAndSettle();

    // Passo 2: Inicialmente lista vazia
    expect(find.text(ptL10n.turmaSetupNoPlayersYet), findsOneWidget);

    // Preenche jogador
    final playerFields = find.byType(TextFormField);
    await tester.enterText(playerFields.first, 'Carlos Meio');
    await tester.enterText(playerFields.at(1), 'Carlão');
    await tester.pumpAndSettle();

    // Clica em adicionar jogador
    await tester.tap(find.text(ptL10n.turmaSetupBtnAddPlayer));
    await tester.pumpAndSettle();

    // Jogador aparece na lista
    expect(find.text('Carlos Meio (Carlão)'), findsOneWidget);

    // Verifica persistência no banco
    final players = await PlayerRepository(db).getAllPlayers();
    expect(players, hasLength(1));
    expect(players.first.nome, equals('Carlos Meio'));

    // Remove jogador
    final removeButton = find.byTooltip(ptL10n.turmaSetupBtnRemove);
    expect(removeButton, findsOneWidget);
    await tester.tap(removeButton);
    await tester.pumpAndSettle();

    // Lista volta a ficar vazia
    expect(find.text(ptL10n.turmaSetupNoPlayersYet), findsOneWidget);
    final remaining = await PlayerRepository(db).getAllPlayers();
    expect(remaining, isEmpty);

    // Conclui
    await tester.tap(find.text(ptL10n.turmaSetupBtnFinish));
    await tester.pumpAndSettle();

    expect(doneCalled, isTrue);
  });

  testWidgets(
    'persistência: dados gravados reaparecem após recriar o ProviderScope com o mesmo db',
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

      // Primeira montagem do app
      await tester.pumpWidget(_buildTestApp(container: c1));
      await tester.pumpAndSettle();

      // Cadastra turma
      await tester.enterText(
        find.widgetWithText(TextFormField, '').first,
        'Turma Persistente',
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text(ptL10n.turmaSetupBtnAdvance));
      await tester.pumpAndSettle();

      // Cadastra jogador
      final playerFields = find.byType(TextFormField);
      await tester.enterText(playerFields.first, 'Lucas Setter');
      await tester.pumpAndSettle();
      await tester.tap(find.text(ptL10n.turmaSetupBtnAddPlayer));
      await tester.pumpAndSettle();

      expect(find.text('Lucas Setter'), findsOneWidget);

      final c2 = ProviderContainer(overrides: [dbOverride(db)]);
      addTearDown(c2.dispose);

      // Recria com novo container usando o MESMO db
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: c2,
          child: MaterialApp(
            locale: testLocale,
            localizationsDelegates: testDelegates,
            supportedLocales: testSupportedLocales,
            home: Consumer(
              builder: (context, ref, _) {
                final turma = ref.watch(currentTurmaProvider).asData?.value;
                final players = ref.watch(playersProvider).asData?.value ?? [];
                return Scaffold(
                  body: Column(
                    children: [
                      Text('Turma: ${turma?.nome}'),
                      Text('Jogadores: ${players.length}'),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Turma: Turma Persistente'), findsOneWidget);
      expect(find.text('Jogadores: 1'), findsOneWidget);
    },
  );
}
