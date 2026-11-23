import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:volei/app/theme.dart';
import 'package:volei/data/database/app_database.dart';
import 'package:volei/data/repositories/attendance_repository.dart';
import 'package:volei/data/repositories/player_repository.dart';
import 'package:volei/data/repositories/turma_repository.dart';
import 'package:volei/features/draw/draw.dart';

import 'package:volei/features/draw/team_names.dart';

import '../../helpers/db.dart';
import '../../helpers/l10n.dart';
import '../../helpers/screen.dart';

Widget _buildTestApp({
  required ProviderContainer container,
  VoleiColors colors = VoleiColors.night,
  VoidCallback? onBack,
  VoidCallback? onConfirm,
  VoidCallback? onQueueTap,
}) {
  return UncontrolledProviderScope(
    container: container,
    child: MaterialApp(
      locale: testLocale,
      localizationsDelegates: testDelegates,
      supportedLocales: testSupportedLocales,
      theme: buildTheme(colors),
      home: Scaffold(
        body: DrawScreen(
          onBack: onBack,
          onConfirm: onConfirm,
          onQueueTap: onQueueTap,
        ),
      ),
    ),
  );
}

Future<ProviderContainer> _pumpScreen(
  WidgetTester tester, {
  required AppDatabase db,
  VoleiColors colors = VoleiColors.night,
  bool autoTimers = false,
  VoidCallback? onBack,
  VoidCallback? onConfirm,
  VoidCallback? onQueueTap,
}) async {
  tester.view.physicalSize = const Size(800, 1400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  final container = ProviderContainer(
    overrides: [
      dbOverride(db),
      drawAutoTimersProvider.overrideWithValue(autoTimers),
    ],
  );
  addTearDown(container.dispose);

  await tester.pumpWidget(
    _buildTestApp(
      container: container,
      colors: colors,
      onBack: onBack,
      onConfirm: onConfirm,
      onQueueTap: onQueueTap,
    ),
  );
  await tester.pumpAndSettle();
  return container;
}

Future<void> _seedDrawPlayers(AppDatabase db) async {
  final playerRepo = PlayerRepository(db);

  final playersData = [
    ('Bruno', 'Bruno', 'setter', 4.1),
    ('Gui', 'Gui', 'setter', 3.7),
    ('Rafael', 'Rafael', 'opposite', 4.3),
    ('Hugo', 'Hugo', 'opposite', 3.9),
    ('Caio', 'Caio', 'middle', 3.8),
    ('Ícaro', 'Ícaro', 'middle', 4.0),
    ('Diego', 'Diego', 'outside', 3.6),
    ('João', 'João', 'outside', 3.8),
    ('Edu', 'Edu', 'outside', 3.4),
    ('Kauã', 'Kauã', 'outside', 3.5),
    ('Fábio', 'Fábio', 'libero', 3.9),
    ('Léo', 'Léo', 'libero', 3.7),
  ];

  for (final (id, name, pos, rating) in playersData) {
    final notasJson = jsonEncode({'set': (rating * 10).round()});
    await playerRepo.createPlayer(
      PlayersCompanion.insert(
        id: id,
        nome: name,
        posicao: pos,
        mao: 'destro',
        elo: Value(rating * 400),
        notas: Value(notasJson),
      ),
    );
  }
}

void main() {
  group('DrawScreen', () {
    testWidgets('exibe estado vazio quando há menos de 4 jogadores', (
      tester,
    ) async {
      final db = memoryDb();
      addTearDown(db.close);

      await _pumpScreen(tester, db: db);

      expect(find.text(ptL10n.drawEmptyTitle.toUpperCase()), findsOneWidget);
      expect(find.text(ptL10n.drawEmptyMessage), findsOneWidget);
      expect(find.text(ptL10n.drawEmptyCreateLink), findsOneWidget);
    });

    testWidgets(
      'renderiza tela inicial de sorteio com elementos do protótipo',
      (tester) async {
        final db = memoryDb();
        addTearDown(db.close);
        await _seedDrawPlayers(db);

        await _pumpScreen(tester, db: db);

        expect(find.text(ptL10n.drawTitle), findsOneWidget);
        expect(
          find.textContaining(ptL10n.drawAppSubtitle(12, 6)),
          findsOneWidget,
        );
        expect(find.text(ptL10n.drawRestart), findsOneWidget);
        expect(find.text(ptL10n.drawModeLiveDraw), findsOneWidget);
        expect(find.text(ptL10n.drawModeCaptains), findsOneWidget);

        expect(find.text(ptL10n.drawCodeTitle), findsOneWidget);
        expect(find.text('4F2A-91C3'), findsOneWidget);
        expect(find.text(ptL10n.drawNewCode), findsOneWidget);
        expect(find.text(ptL10n.drawBtnDrawLive), findsOneWidget);
        expect(find.text(ptL10n.drawExplanation), findsOneWidget);

        expect(find.text(ptL10n.drawTeamA), findsOneWidget);
        expect(find.text(ptL10n.drawTeamB), findsOneWidget);
        expect(find.text('0/6 · 0,0'), findsNWidgets(2));
        expect(find.text(ptL10n.drawPredictedBalance), findsOneWidget);
        expect(find.text('50%'), findsNWidgets(2));
      },
    );

    testWidgets('tocar em Novo código gera um novo seed legível', (
      tester,
    ) async {
      final db = memoryDb();
      addTearDown(db.close);
      await _seedDrawPlayers(db);

      await _pumpScreen(tester, db: db);

      expect(find.text('4F2A-91C3'), findsOneWidget);

      await tester.tap(find.text(ptL10n.drawNewCode));
      await tester.pumpAndSettle();

      expect(find.text('4F2A-91C3'), findsNothing);
    });

    testWidgets('sorteio ao vivo revela jogadores gradualmente até finalizar', (
      tester,
    ) async {
      final db = memoryDb();
      addTearDown(db.close);
      await _seedDrawPlayers(db);

      await _pumpScreen(tester, db: db, autoTimers: true);

      await tester.tap(find.text(ptL10n.drawBtnDrawLive));
      await tester.pump();

      expect(find.text(ptL10n.drawBtnDrawing), findsOneWidget);

      // Avança os passos do timer de 300ms até revelar os 12 jogadores (12 * 300ms = 3600ms)
      await tester.pump(const Duration(milliseconds: 4000));
      await tester.pumpAndSettle();

      expect(find.text(ptL10n.drawBtnDrawAgain), findsOneWidget);
      expect(find.text(ptL10n.drawConfirmTeams), findsOneWidget);
      expect(find.textContaining('6/6', skipOffstage: false), findsWidgets);
    });

    testWidgets(
      'alternar para modo capitães exibe timer e jogadores disponíveis',
      (tester) async {
        final db = memoryDb();
        addTearDown(db.close);
        await _seedDrawPlayers(db);

        await _pumpScreen(tester, db: db);

        await tester.tap(find.text(ptL10n.drawModeCaptains));
        await tester.pumpAndSettle();

        expect(find.text(ptL10n.drawCaptainsSetters), findsOneWidget);
        expect(find.text(ptL10n.drawSnakeOrderBadge), findsOneWidget);
        expect(find.text('Vez de BRUNO (Laranja)'), findsOneWidget);
        expect(find.text('0:20'), findsOneWidget);
        expect(find.text(ptL10n.drawAvailableTitle(10)), findsOneWidget);
      },
    );

    testWidgets('capitão escolhe jogador da lista de disponíveis', (
      tester,
    ) async {
      final db = memoryDb();
      addTearDown(db.close);
      await _seedDrawPlayers(db);

      await _pumpScreen(tester, db: db);

      await tester.tap(find.text(ptL10n.drawModeCaptains));
      await tester.pumpAndSettle();

      // Rafael é o jogador de maior nota disponível (4.3)
      final rafaelCard = find.text('Rafael');
      expect(rafaelCard, findsOneWidget);

      await tester.tap(rafaelCard);
      await tester.pumpAndSettle();

      // Rafael foi para o Time A (Laranja)
      expect(find.text(ptL10n.drawAvailableTitle(9)), findsOneWidget);
      expect(find.text('Vez de GUI (Azul)'), findsOneWidget);
    });

    testWidgets(
      'jogadores do banco persistem ao recriar ProviderScope com o mesmo db',
      (tester) async {
        final db = memoryDb();
        addTearDown(db.close);
        await _seedDrawPlayers(db);

        // Primeira sessão
        await _pumpScreen(tester, db: db);
        expect(find.text(ptL10n.drawTitle), findsOneWidget);

        // Desmonta
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpAndSettle();

        // Segunda sessão: recria o ProviderScope com o mesmo db
        await _pumpScreen(tester, db: db);
        expect(find.text(ptL10n.drawTitle), findsOneWidget);
        expect(find.text('4F2A-91C3'), findsOneWidget);
      },
    );

    testScreen(
      'com 14 confirmados semeados e 6 por lado -> 3 times visíveis (A, B, C) e selo incompleto no C; trocar para 4 por lado -> 4 times',
      (tester) async {
        await pumpScreen(
          tester,
          const DrawScreen(),
          seed: (db) async {
            final playerRepo = PlayerRepository(db);
            final turmaRepo = TurmaRepository(db);
            final attRepo = AttendanceRepository(db);

            await turmaRepo.createTurma(
              TurmasCompanion.insert(
                id: 't1',
                nome: 'Pelada 14',
                weekday: 3,
                hour: 19,
              ),
            );

            final occDate = DateTime.now().add(const Duration(hours: 1));
            await turmaRepo.createOccurrence(
              OccurrencesCompanion.insert(
                id: 'occ1',
                turmaId: 't1',
                data: occDate,
                cancelada: const Value(false),
              ),
            );

            for (var i = 1; i <= 14; i++) {
              final id = 'P${i.toString().padLeft(2, '0')}';
              await playerRepo.createPlayer(
                PlayersCompanion.insert(
                  id: id,
                  nome: 'Jogador $id',
                  posicao: i <= 3 ? 'setter' : 'outside',
                  mao: 'destro',
                  elo: Value(3.5 * 400),
                  notas: const Value('{}'),
                ),
              );
            }

            for (var i = 1; i <= 14; i++) {
              final id = 'P${i.toString().padLeft(2, '0')}';
              await attRepo.setAttendance(
                AttendanceCompanion.insert(
                  id: 'att_$id',
                  occurrenceId: 'occ1',
                  playerId: id,
                  status: 'confirmed',
                  ordem: i,
                ),
              );
            }
          },
        );

        // 6 por lado: 14 confirmados -> 3 times visíveis (A, B, C) e selo incompleto no C
        expect(
          find.text(teamColorName(ptL10n, 0).toUpperCase()),
          findsOneWidget,
        );
        expect(
          find.text(teamColorName(ptL10n, 1).toUpperCase()),
          findsOneWidget,
        );
        expect(
          find.text(teamColorName(ptL10n, 2).toUpperCase()),
          findsOneWidget,
        );
        expect(find.text(ptL10n.drawNIncomplete), findsOneWidget);

        // Trocar para 4 por lado
        final chip4 = find.byKey(const Key('chip_players_4'));
        expect(chip4, findsOneWidget);
        await tester.tap(chip4);
        await settle(tester);

        // 4 por lado: 14 confirmados -> 4 times visíveis (A, B, C, D)
        expect(
          find.text(teamColorName(ptL10n, 0).toUpperCase()),
          findsOneWidget,
        );
        expect(
          find.text(teamColorName(ptL10n, 1).toUpperCase()),
          findsOneWidget,
        );
        expect(
          find.text(teamColorName(ptL10n, 2).toUpperCase()),
          findsOneWidget,
        );
        expect(
          find.text(teamColorName(ptL10n, 3).toUpperCase()),
          findsOneWidget,
        );
        expect(find.text(ptL10n.drawNIncomplete), findsOneWidget);
      },
    );

    testScreen(
      'ordem de chegada: confirmados respeitam ordem da attendance e não a ordem dos jogadores',
      (tester) async {
        await pumpScreen(
          tester,
          const DrawScreen(),
          seed: (db) async {
            final playerRepo = PlayerRepository(db);
            final turmaRepo = TurmaRepository(db);
            final attRepo = AttendanceRepository(db);

            await turmaRepo.createTurma(
              TurmasCompanion.insert(
                id: 't_ordem',
                nome: 'Turma Ordem',
                weekday: 2,
                hour: 20,
              ),
            );

            await turmaRepo.createOccurrence(
              OccurrencesCompanion.insert(
                id: 'occ_ordem',
                turmaId: 't_ordem',
                data: DateTime.now().add(const Duration(hours: 1)),
                cancelada: const Value(false),
              ),
            );

            // Inseridos no banco como P01..P06
            for (var i = 1; i <= 6; i++) {
              final id = 'P0$i';
              await playerRepo.createPlayer(
                PlayersCompanion.insert(
                  id: id,
                  nome: 'Jogador $id',
                  posicao: 'outside',
                  mao: 'destro',
                  elo: Value(3.0 * 400),
                  notas: const Value('{}'),
                ),
              );
            }

            // Presença com ordem invertida: P06 chegou em 1º, P01 em 6º
            for (var i = 1; i <= 6; i++) {
              final id = 'P0$i';
              await attRepo.setAttendance(
                AttendanceCompanion.insert(
                  id: 'att_$id',
                  occurrenceId: 'occ_ordem',
                  playerId: id,
                  status: 'confirmed',
                  ordem: 7 - i,
                ),
              );
            }
          },
        );

        final container = ProviderScope.containerOf(
          tester.element(find.byType(DrawScreen)),
        );
        final state = container.read(drawControllerProvider);
        expect(state.allPlayers.map((p) => p.id).toList(), [
          'P06',
          'P05',
          'P04',
          'P03',
          'P02',
          'P01',
        ]);
      },
    );

    testScreen('atalho da fila no header aciona onQueueTap', (tester) async {
      var queueTapped = false;
      final db = memoryDb();
      await _seedDrawPlayers(db);
      await _pumpScreen(tester, db: db, onQueueTap: () => queueTapped = true);

      final btnQueue = find.byKey(const Key('btn_queue_shortcut'));
      expect(btnQueue, findsOneWidget);
      await tester.tap(btnQueue);
      await tester.pumpAndSettle();

      expect(queueTapped, isTrue);
    });

    testScreen('formato livre exibe controles de decremento e incremento', (
      tester,
    ) async {
      final db = memoryDb();
      await _seedDrawPlayers(db);
      final container = await _pumpScreen(tester, db: db);

      // Toca no chip 'Livre'
      final chipFree = find.byKey(const Key('chip_players_free'));
      expect(chipFree, findsOneWidget);
      await tester.tap(chipFree);
      await tester.pumpAndSettle();

      // Botoes - e + aparecem
      expect(find.byKey(const Key('btn_dec_players')), findsOneWidget);
      expect(find.byKey(const Key('btn_inc_players')), findsOneWidget);

      // Decrementa de 6 para 5
      await tester.tap(find.byKey(const Key('btn_dec_players')));
      await tester.pumpAndSettle();
      expect(container.read(drawControllerProvider).playersPerSide, 5);

      // Incrementa de volta para 6
      await tester.tap(find.byKey(const Key('btn_inc_players')));
      await tester.pumpAndSettle();
      expect(container.read(drawControllerProvider).playersPerSide, 6);
    });

    testScreen(
      'troca manual de atletas por toque realiza swap entre os times',
      (tester) async {
        final db = memoryDb();
        await _seedDrawPlayers(db);
        final container = await _pumpScreen(tester, db: db, autoTimers: true);

        // Revela os jogadores do sorteio ao vivo
        await tester.tap(find.text(ptL10n.drawBtnDrawLive));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 4000));
        await tester.pumpAndSettle();

        final stateBefore = container.read(drawControllerProvider);
        final teamAIdsBefore = stateBefore.teamAPlayers
            .map((p) => p.id)
            .toList();
        final teamBIdsBefore = stateBefore.teamBPlayers
            .map((p) => p.id)
            .toList();

        final firstAId = teamAIdsBefore.first;
        final firstBId = teamBIdsBefore.first;

        // Toca no primeiro jogador do time A
        await tester.tap(find.byKey(Key('player_card_$firstAId')));
        await tester.pumpAndSettle();

        // Toca no primeiro jogador do time B para completar a troca
        await tester.tap(find.byKey(Key('player_card_$firstBId')));
        await tester.pumpAndSettle();

        final stateAfter = container.read(drawControllerProvider);
        final teamAIdsAfter = stateAfter.teamAPlayers.map((p) => p.id).toList();
        final teamBIdsAfter = stateAfter.teamBPlayers.map((p) => p.id).toList();

        expect(teamAIdsAfter.contains(firstBId), isTrue);
        expect(teamBIdsAfter.contains(firstAId), isTrue);
        expect(stateAfter.manualSwapUsed, isTrue);
      },
    );
  });
}
