import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:volei/app/theme.dart';
import 'package:volei/data/database/app_database.dart';
import 'package:volei/data/repositories/attendance_repository.dart';
import 'package:volei/data/repositories/player_repository.dart';
import 'package:volei/data/repositories/turma_repository.dart';
import 'package:volei/features/turma/turma.dart';

import '../../helpers/l10n.dart';
import '../../helpers/screen.dart';

Future<void> _tapAsync(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await settle(tester);
  await tester.tap(finder);
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 50)),
  );
  await settle(tester);
}

Future<void> _seedTurmaData(AppDatabase db) async {
  final turmaRepo = TurmaRepository(db);
  final playerRepo = PlayerRepository(db);
  final attRepo = AttendanceRepository(db);

  await turmaRepo.createTurma(
    TurmasCompanion.insert(
      id: 't1',
      nome: 'Vôlei de Quinta',
      local: const Value('Ginásio [LOCAL]'),
      weekday: 4,
      hour: 19,
      minute: const Value(30),
      capacity: const Value(18),
      openHoursBefore: const Value(48),
      fixedPriorityHours: const Value(24),
    ),
  );

  // Usuário atual ("Você" é o primeiro jogador cadastrado até existir login)
  await playerRepo.createPlayer(
    PlayersCompanion.insert(
      id: 'p_voce',
      nome: 'Você',
      posicao: 'outside',
      mao: 'destro',
      convidado: const Value(false),
    ),
  );

  // 9 membros fixos
  final fixos = [
    'Bruno',
    'Rafael',
    'Caio',
    'Gui',
    'Ícaro',
    'Fábio',
    'Hugo',
    'João',
    'Léo',
  ];
  for (final name in fixos) {
    await playerRepo.createPlayer(
      PlayersCompanion.insert(
        id: name,
        nome: name,
        posicao: 'outside',
        mao: 'destro',
        convidado: const Value(false),
      ),
    );
  }

  // 9 outros confirmados
  final outrosConfirmados = [
    'Diego',
    'Edu',
    'Kauã',
    'Marcos',
    'Tiago',
    'Vini',
    'Pedro',
    'Ana',
    'Rui',
  ];
  for (final name in outrosConfirmados) {
    await playerRepo.createPlayer(
      PlayersCompanion.insert(
        id: name,
        nome: name,
        posicao: 'outside',
        mao: 'destro',
        convidado: const Value(true),
      ),
    );
  }

  // 2 na espera
  final espera = ['Bia', 'Davi'];
  for (final name in espera) {
    await playerRepo.createPlayer(
      PlayersCompanion.insert(
        id: name,
        nome: name,
        posicao: 'outside',
        mao: 'destro',
        convidado: const Value(true),
      ),
    );
  }

  // 1 jogador extra para fechar os 22 membros do protótipo
  await playerRepo.createPlayer(
    PlayersCompanion.insert(
      id: 'Lucas',
      nome: 'Lucas',
      posicao: 'outside',
      mao: 'destro',
      convidado: const Value(true),
    ),
  );

  // Ocorrência principal (qui 19 nov 2026)
  final occDate = DateTime(2026, 11, 19, 19, 30);
  await turmaRepo.createOccurrence(
    OccurrencesCompanion.insert(
      id: 'occ1',
      turmaId: 't1',
      data: occDate,
      cancelada: const Value(false),
    ),
  );

  // Ocorrência cancelada (10/12/2026)
  await turmaRepo.createOccurrence(
    OccurrencesCompanion.insert(
      id: 'occ2',
      turmaId: 't1',
      data: DateTime(2026, 12, 10, 19, 30),
      cancelada: const Value(true),
    ),
  );

  // Presenças: 18 confirmados
  final todosConfirmados = [...fixos, ...outrosConfirmados];
  for (var i = 0; i < todosConfirmados.length; i++) {
    final name = todosConfirmados[i];
    await attRepo.setAttendance(
      AttendanceCompanion.insert(
        id: 'att_${occDate.millisecondsSinceEpoch}_$name',
        occurrenceId: 'occ1',
        playerId: name,
        status: 'confirmed',
        ordem: i + 1,
      ),
    );
  }

  // Presenças: 2 na espera
  for (var i = 0; i < espera.length; i++) {
    final name = espera[i];
    await attRepo.setAttendance(
      AttendanceCompanion.insert(
        id: 'att_${occDate.millisecondsSinceEpoch}_$name',
        occurrenceId: 'occ1',
        playerId: name,
        status: 'waiting',
        ordem: todosConfirmados.length + i + 1,
      ),
    );
  }
}

void main() {
  group('TurmaScreen', () {
    testScreen('exibe estado vazio quando não há turma cadastrada', (
      tester,
    ) async {
      await pumpScreen(tester, const TurmaScreen());

      expect(find.text(ptL10n.turmaEmptyTitle.toUpperCase()), findsOneWidget);
      await tester.scrollUntilVisible(find.text(ptL10n.turmaEmptyMessage), 200);
      expect(find.text(ptL10n.turmaEmptyMessage), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text(ptL10n.turmaEmptyCreateLink),
        200,
      );
      expect(find.text(ptL10n.turmaEmptyCreateLink), findsOneWidget);
    });

    testScreen('renderiza tela inicial com layout e dados do protótipo', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await pumpScreen(tester, const TurmaScreen(), seed: _seedTurmaData);

      // Cabeçalho
      expect(find.text('VQ'), findsOneWidget);
      expect(find.text('VÔLEI DE QUINTA'), findsOneWidget);
      expect(find.text(ptL10n.turmaHeaderSubtitle(22, 9)), findsOneWidget);
      expect(find.byIcon(Icons.share), findsOneWidget);
      expect(find.byIcon(Icons.format_list_numbered), findsOneWidget);
      expect(find.byIcon(Icons.settings_outlined), findsOneWidget);

      // Card de Informações e Regras
      expect(find.text(ptL10n.turmaInfoQuandoLabel), findsOneWidget);
      expect(
        find.text(ptL10n.turmaInfoQuandoVal('quinta', '19:30', '21:30')),
        findsOneWidget,
      );
      expect(find.text(ptL10n.turmaInfoOndeLabel), findsOneWidget);
      expect(find.text('Ginásio [LOCAL]'), findsOneWidget);
      expect(find.text(ptL10n.turmaInfoListaAbreLabel), findsOneWidget);
      expect(
        find.text(ptL10n.turmaInfoListaAbreVal(48, 'ter 19:30')),
        findsOneWidget,
      );
      expect(find.text(ptL10n.turmaInfoVagasLabel), findsOneWidget);
      expect(find.text(ptL10n.turmaInfoVagasVal(18)), findsOneWidget);
      expect(find.text(ptL10n.turmaInfoFixedPriorityNote(24)), findsOneWidget);

      // Card de Status
      expect(find.text(ptL10n.turmaStatusOpen), findsOneWidget);
      expect(find.text('QUI 19 NOV'), findsOneWidget);
      expect(find.text('18'), findsWidgets);
      expect(find.text(ptL10n.turmaCapacityText(18)), findsOneWidget);
      expect(find.text(ptL10n.turmaWaitingCountText(2)), findsOneWidget);

      // Botões de Ação
      expect(find.text(ptL10n.turmaBtnJoinWait), findsOneWidget);
      expect(find.text(ptL10n.turmaBtnBuildTeams), findsOneWidget);

      // Seção de Confirmados
      expect(find.text(ptL10n.turmaSectionConfirmed), findsOneWidget);
      expect(find.text(ptL10n.turmaBtnAddGuest), findsOneWidget);
      expect(find.text('Bruno'), findsOneWidget);
      expect(find.text('Rafael'), findsOneWidget);
      expect(find.text('Rui'), findsOneWidget);
      // 9 fixos com badge 'F'
      expect(find.text(ptL10n.turmaFixedBadge), findsNWidgets(9));

      // Seção de Lista de Espera
      expect(find.text(ptL10n.turmaSectionWaiting), findsOneWidget);
      expect(find.text('1º'), findsOneWidget);
      expect(find.text('Bia'), findsOneWidget);
      expect(find.text('2º'), findsOneWidget);
      expect(find.text('Davi'), findsOneWidget);

      // Próximas Datas
      expect(find.text(ptL10n.turmaSectionNextDates), findsOneWidget);
      expect(find.text('26/11'), findsOneWidget);
      expect(find.text('03/12'), findsOneWidget);
      expect(find.text('10/12'), findsOneWidget);
      expect(find.text('17/12'), findsOneWidget);
      expect(find.text(ptL10n.turmaV2StatusOpensOn('ter')), findsOneWidget);
      expect(find.text(ptL10n.turmaStatusCancelled), findsOneWidget);
      expect(find.text(ptL10n.turmaStatusScheduled), findsNWidgets(2));
    });

    testScreen(
      'barra de lotação verde reflete proporção confirmados/capacidade (2/18 ≈ 0.11)',
      (tester) async {
        await pumpScreen(
          tester,
          const TurmaScreen(),
          seed: (db) async {
            final turmaRepo = TurmaRepository(db);
            final playerRepo = PlayerRepository(db);
            final attRepo = AttendanceRepository(db);

            await turmaRepo.createTurma(
              TurmasCompanion.insert(
                id: 't1',
                nome: 'Vôlei de Quinta',
                weekday: 4,
                hour: 19,
                minute: const Value(30),
                capacity: const Value(18),
              ),
            );
            await playerRepo.createPlayer(
              PlayersCompanion.insert(
                id: 'p_voce',
                nome: 'Você',
                posicao: 'outside',
                mao: 'destro',
              ),
            );
            for (final name in ['Bruno', 'Rafael']) {
              await playerRepo.createPlayer(
                PlayersCompanion.insert(
                  id: name,
                  nome: name,
                  posicao: 'outside',
                  mao: 'destro',
                ),
              );
            }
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
                playerId: 'Bruno',
                status: 'confirmed',
                ordem: 1,
              ),
            );
            await attRepo.setAttendance(
              AttendanceCompanion.insert(
                id: 'att2',
                occurrenceId: 'occ1',
                playerId: 'Rafael',
                status: 'confirmed',
                ordem: 2,
              ),
            );
          },
        );

        final bar = tester.widget<LinearProgressIndicator>(
          find.byType(LinearProgressIndicator),
        );
        expect(bar.value, closeTo(2 / 18, 0.005));
        expect(bar.color, VoleiColors.night.success);
        expect(
          (bar.valueColor as AlwaysStoppedAnimation<Color>).value,
          VoleiColors.night.success,
        );

        // Confirmar presença aumenta lotação para 3/18 e muda botão para Vou ✓
        await _tapAsync(tester, find.text(ptL10n.turmaBtnConfirmPresence));
        expect(find.text(ptL10n.turmaBtnVou), findsOneWidget);

        final updatedBar = tester.widget<LinearProgressIndicator>(
          find.byType(LinearProgressIndicator),
        );
        expect(updatedBar.value, closeTo(3 / 18, 0.005));
      },
    );

    testScreen('entrar na espera adiciona "Você" e atualiza status no banco', (
      tester,
    ) async {
      final db = await pumpScreen(
        tester,
        const TurmaScreen(),
        seed: _seedTurmaData,
      );

      await _tapAsync(tester, find.text(ptL10n.turmaBtnJoinWait));

      expect(find.text(ptL10n.turmaBtnInWait), findsOneWidget);
      expect(find.text(ptL10n.turmaWaitingCountText(3)), findsOneWidget);
      expect(find.text('3º'), findsOneWidget);
      expect(find.text('Você'), findsOneWidget);
      expect(find.text(ptL10n.turmaNoteYouJoinedWaiting), findsOneWidget);

      // Validação no banco Drift
      final rows = await tester.runAsync(
        () => AttendanceRepository(db).getAttendance('occ1'),
      );
      expect(
        rows!.any((r) => r.playerId == 'p_voce' && r.status == 'waiting'),
        isTrue,
      );
    });

    testScreen('desistência de confirmado promove o primeiro da espera', (
      tester,
    ) async {
      final db = await pumpScreen(
        tester,
        const TurmaScreen(),
        seed: _seedTurmaData,
      );

      // Rui desiste tocando no seu chip
      await _tapAsync(tester, find.text('Rui'));

      // Rui saiu dos confirmados
      expect(find.text('Rui'), findsNothing);

      // Bia foi promovida da espera para confirmados
      expect(find.text('Bia'), findsOneWidget);
      expect(find.text(ptL10n.turmaWaitingCountText(1)), findsOneWidget);
      expect(find.text('1º'), findsOneWidget);
      expect(find.text('Davi'), findsOneWidget);

      // Nota informativa
      expect(
        find.text(ptL10n.turmaNotePlayerDropped('Rui', 'Bia')),
        findsOneWidget,
      );

      // Validação no banco
      final rows = await tester.runAsync(
        () => AttendanceRepository(db).getAttendance('occ1'),
      );
      expect(rows!.any((r) => r.playerId == 'Rui'), isFalse);
      expect(
        rows.any((r) => r.playerId == 'Bia' && r.status == 'confirmed'),
        isTrue,
      );
    });

    testScreen(
      'promoção em cadeia da espera até promover "Você" para confirmados',
      (tester) async {
        await pumpScreen(tester, const TurmaScreen(), seed: _seedTurmaData);

        // Usuário entra na espera
        await _tapAsync(tester, find.text(ptL10n.turmaBtnJoinWait));
        expect(find.text(ptL10n.turmaBtnInWait), findsOneWidget);

        // 1ª desistência: Rui -> Bia sobe
        await _tapAsync(tester, find.text('Rui'));

        // 2ª desistência: Ana -> Davi sobe
        await _tapAsync(tester, find.text('Ana'));

        // 3ª desistência: Pedro -> Você sobe!
        await _tapAsync(tester, find.text('Pedro'));

        // Agora "Você" está confirmado!
        expect(find.text(ptL10n.turmaBtnVou), findsOneWidget);
        expect(
          find.text(ptL10n.turmaNotePlayerDropped('Pedro', 'Você')),
          findsOneWidget,
        );
        expect(find.text(ptL10n.turmaEmptyWaiting), findsOneWidget);
      },
    );

    testScreen(
      'chips de datas horizontais: tocar para cancelar marca o chip como cancelado e reativar restaura',
      (tester) async {
        final db = await pumpScreen(
          tester,
          const TurmaScreen(),
          seed: _seedTurmaData,
        );

        // Os 4 chips ficam alinhados horizontalmente na mesma linha
        final chip26 = find.byKey(const ValueKey('turma_date_26_11'));
        final chip03 = find.byKey(const ValueKey('turma_date_03_12'));
        final chip10 = find.byKey(const ValueKey('turma_date_10_12'));
        final chip17 = find.byKey(const ValueKey('turma_date_17_12'));

        await tester.ensureVisible(chip03);
        await settle(tester);

        expect(
          tester.getTopLeft(chip26).dy,
          equals(tester.getTopLeft(chip03).dy),
        );
        expect(
          tester.getTopLeft(chip03).dy,
          equals(tester.getTopLeft(chip10).dy),
        );
        expect(
          tester.getTopLeft(chip10).dy,
          equals(tester.getTopLeft(chip17).dy),
        );
        expect(
          tester.getTopLeft(chip26).dx,
          lessThan(tester.getTopLeft(chip03).dx),
        );
        expect(
          tester.getTopLeft(chip03).dx,
          lessThan(tester.getTopLeft(chip10).dx),
        );

        // 03/12 começa agendada (não cancelada)
        expect(tester.widget<TurmaDateChip>(chip03).isCancelled, isFalse);

        // Tocar em 03/12 marca o chip como cancelado após settle
        await _tapAsync(tester, chip03);

        final cancelledChip = tester.widget<TurmaDateChip>(chip03);
        expect(cancelledChip.isCancelled, isTrue);
        expect(cancelledChip.statusLabel, ptL10n.turmaStatusCancelled);
        final dayText = tester.widget<Text>(
          find.descendant(of: chip03, matching: find.text('03/12')),
        );
        expect(dayText.style?.decoration, TextDecoration.lineThrough);
        expect(find.text(ptL10n.turmaStatusCancelled), findsNWidgets(2));

        final occsAfterCancel = await tester.runAsync(
          () => TurmaRepository(db).getOccurrences('t1'),
        );
        expect(
          occsAfterCancel!.any(
            (o) => o.data.month == 12 && o.data.day == 3 && o.cancelada,
          ),
          isTrue,
        );

        // Tocar nas datas canceladas (03/12 e 10/12) reativa ambas para agendada
        await _tapAsync(tester, chip03);
        await _tapAsync(tester, chip10);

        expect(tester.widget<TurmaDateChip>(chip03).isCancelled, isFalse);
        expect(tester.widget<TurmaDateChip>(chip10).isCancelled, isFalse);
        expect(find.text(ptL10n.turmaStatusScheduled), findsNWidgets(3));
      },
    );

    testScreen(
      'dados gravados reaparecem após recriar ProviderScope com o mesmo db',
      (tester) async {
        final db = await pumpScreen(
          tester,
          const TurmaScreen(),
          seed: _seedTurmaData,
        );

        // Primeira sessão: Rui desiste
        await _tapAsync(tester, find.text('Rui'));
        expect(find.text('Rui'), findsNothing);
        expect(find.text('Bia'), findsOneWidget);

        // Desmonta o widget e recria o ProviderScope com o mesmo db
        await unmount(tester);
        await pumpScreen(tester, const TurmaScreen(), db: db);

        expect(find.text('Rui'), findsNothing);
        expect(find.text('Bia'), findsOneWidget);
      },
    );

    testScreen('tocar no botão de fila aciona callback onQueue', (
      tester,
    ) async {
      var queueCalled = false;
      await pumpScreen(
        tester,
        TurmaScreen(onQueue: () => queueCalled = true),
        seed: _seedTurmaData,
      );

      await tester.tap(find.byIcon(Icons.format_list_numbered));
      await settle(tester);

      expect(queueCalled, isTrue);
    });

    testScreen(
      'tocar em + convidado adiciona convidado na espera quando lotada',
      (tester) async {
        await pumpScreen(
          tester,
          const TurmaScreen(),
          colors: VoleiColors.sun,
          seed: _seedTurmaData,
        );

        await _tapAsync(tester, find.text(ptL10n.turmaBtnAddGuest));

        expect(find.text(ptL10n.turmaWaitingCountText(3)), findsOneWidget);
        expect(
          find.text(ptL10n.turmaNoteGuestEnteredWaiting('Convidado 19')),
          findsOneWidget,
        );
      },
    );
  });
}
