import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:volei/app/theme.dart';
import 'package:volei/core/turma/turma.dart';
import 'package:volei/data/database/app_database.dart';
import 'package:volei/data/repositories/attendance_repository.dart';
import 'package:volei/data/repositories/player_repository.dart';
import 'package:volei/data/repositories/turma_repository.dart';
import 'package:volei/features/turma/turma.dart';

import '../../helpers/l10n.dart';
import '../../helpers/screen.dart';

class _TurmaTestDates {
  _TurmaTestDates._({
    required this.occDate,
    required this.upcomingDates,
    required this.cancelledDate,
  });

  factory _TurmaTestDates.fromNow([DateTime? reference]) {
    final now = reference ?? DateTime.now();
    final occDate = nextOccurrences(
      defaultTurmaRecurrence,
      from: now,
      count: 1,
    ).first;
    final upcomingDates = nextOccurrences(
      defaultTurmaRecurrence,
      from: DateTime(occDate.year, occDate.month, occDate.day + 1),
      count: 4,
    );
    return _TurmaTestDates._(
      occDate: occDate,
      upcomingDates: upcomingDates,
      cancelledDate: upcomingDates[2],
    );
  }

  final DateTime occDate;
  final List<DateTime> upcomingDates;
  final DateTime cancelledDate;

  static String _pad(int n) => n.toString().padLeft(2, '0');

  static String formatOccurrencePt(DateTime date) {
    const weekdays = ['SEG', 'TER', 'QUA', 'QUI', 'SEX', 'SÁB', 'DOM'];
    const months = [
      'JAN',
      'FEV',
      'MAR',
      'ABR',
      'MAI',
      'JUN',
      'JUL',
      'AGO',
      'SET',
      'OUT',
      'NOV',
      'DEZ',
    ];
    return '${weekdays[date.weekday - 1]} ${_pad(date.day)} ${months[date.month - 1]}';
  }

  static String formatChipDate(DateTime date) =>
      '${_pad(date.day)}/${_pad(date.month)}';

  static ValueKey<String> chipKey(DateTime date) =>
      ValueKey('turma_date_${_pad(date.day)}_${_pad(date.month)}');
}

int _renderedLineCount(WidgetTester tester, Finder textFinder) {
  final text = tester.widget<Text>(textFinder).data!;
  final paragraph = tester.renderObject<RenderParagraph>(textFinder);
  final boxes = paragraph.getBoxesForSelection(
    TextSelection(baseOffset: 0, extentOffset: text.length),
  );
  return boxes.map((b) => b.top.round()).toSet().length;
}

Future<void> _tapAsync(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await settle(tester);
  await tester.tap(finder);
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 50)),
  );
  await settle(tester);
}

Future<void> _seedTurmaData(
  AppDatabase db, {
  String nome = 'Vôlei de Quinta',
  _TurmaTestDates? dates,
}) async {
  final testDates = dates ?? _TurmaTestDates.fromNow();
  final turmaRepo = TurmaRepository(db);
  final playerRepo = PlayerRepository(db);
  final attRepo = AttendanceRepository(db);

  await turmaRepo.createTurma(
    TurmasCompanion.insert(
      id: 't1',
      nome: nome,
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

  // Ocorrência principal (próxima quinta calculada a partir de agora)
  final occDate = testDates.occDate;
  await turmaRepo.createOccurrence(
    OccurrencesCompanion.insert(
      id: 'occ1',
      turmaId: 't1',
      data: occDate,
      cancelada: const Value(false),
    ),
  );

  // Ocorrência cancelada (3ª data futura)
  await turmaRepo.createOccurrence(
    OccurrencesCompanion.insert(
      id: 'occ2',
      turmaId: 't1',
      data: testDates.cancelledDate,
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

      final dates = _TurmaTestDates.fromNow();
      await pumpScreen(
        tester,
        const TurmaScreen(),
        seed: (db) => _seedTurmaData(db, dates: dates),
      );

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
      expect(
        find.text(_TurmaTestDates.formatOccurrencePt(dates.occDate)),
        findsOneWidget,
      );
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
      for (final upcoming in dates.upcomingDates) {
        expect(
          find.text(_TurmaTestDates.formatChipDate(upcoming)),
          findsOneWidget,
        );
      }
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
            final dates = _TurmaTestDates.fromNow();
            await turmaRepo.createOccurrence(
              OccurrencesCompanion.insert(
                id: 'occ1',
                turmaId: 't1',
                data: dates.occDate,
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
        final dates = _TurmaTestDates.fromNow();
        final db = await pumpScreen(
          tester,
          const TurmaScreen(),
          seed: (db) => _seedTurmaData(db, dates: dates),
        );

        final chip0Date = dates.upcomingDates[0];
        final chip1Date = dates.upcomingDates[1];
        final chip2Date = dates.upcomingDates[2];
        final chip3Date = dates.upcomingDates[3];

        // Os 4 chips ficam alinhados horizontalmente na mesma linha
        final chip0 = find.byKey(_TurmaTestDates.chipKey(chip0Date));
        final chip1 = find.byKey(_TurmaTestDates.chipKey(chip1Date));
        final chip2 = find.byKey(_TurmaTestDates.chipKey(chip2Date));
        final chip3 = find.byKey(_TurmaTestDates.chipKey(chip3Date));

        await tester.ensureVisible(chip1);
        await settle(tester);

        expect(
          tester.getTopLeft(chip0).dy,
          equals(tester.getTopLeft(chip1).dy),
        );
        expect(
          tester.getTopLeft(chip1).dy,
          equals(tester.getTopLeft(chip2).dy),
        );
        expect(
          tester.getTopLeft(chip2).dy,
          equals(tester.getTopLeft(chip3).dy),
        );
        expect(
          tester.getTopLeft(chip0).dx,
          lessThan(tester.getTopLeft(chip1).dx),
        );
        expect(
          tester.getTopLeft(chip1).dx,
          lessThan(tester.getTopLeft(chip2).dx),
        );

        // chip1 começa agendada (não cancelada)
        expect(tester.widget<TurmaDateChip>(chip1).isCancelled, isFalse);

        // Tocar em chip1 marca o chip como cancelado após settle
        await _tapAsync(tester, chip1);

        final cancelledChip = tester.widget<TurmaDateChip>(chip1);
        expect(cancelledChip.isCancelled, isTrue);
        expect(cancelledChip.statusLabel, ptL10n.turmaStatusCancelled);
        final dayText = tester.widget<Text>(
          find.descendant(
            of: chip1,
            matching: find.text(_TurmaTestDates.formatChipDate(chip1Date)),
          ),
        );
        expect(dayText.style?.decoration, TextDecoration.lineThrough);
        expect(find.text(ptL10n.turmaStatusCancelled), findsNWidgets(2));

        final occsAfterCancel = await tester.runAsync(
          () => TurmaRepository(db).getOccurrences('t1'),
        );
        expect(
          occsAfterCancel!.any(
            (o) =>
                o.data.year == chip1Date.year &&
                o.data.month == chip1Date.month &&
                o.data.day == chip1Date.day &&
                o.cancelada,
          ),
          isTrue,
        );

        // Tocar nas datas canceladas (chip1 e chip2) reativa ambas para agendada
        await _tapAsync(tester, chip1);
        await _tapAsync(tester, chip2);

        expect(tester.widget<TurmaDateChip>(chip1).isCancelled, isFalse);
        expect(tester.widget<TurmaDateChip>(chip2).isCancelled, isFalse);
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

    for (final (themeName, colors) in [
      ('Night', VoleiColors.night),
      ('Modo Sol', VoleiColors.sun),
    ]) {
      testScreen(
        'viewport estreita 360x800 ($themeName) com nome longo renderiza sem overflow e mantém Montar times em 1 linha',
        (tester) async {
          tester.view.physicalSize = const Size(360, 800);
          tester.view.devicePixelRatio = 1.0;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);

          await pumpScreen(
            tester,
            const TurmaScreen(),
            colors: colors,
            seed: (db) =>
                _seedTurmaData(db, nome: 'Vôlei de Quinta — Quadra Central'),
          );

          expect(tester.takeException(), isNull);

          // Título longo ocupa largura cheia com tipografia Kinetic e no máximo 2 linhas
          final titleFinder = find.text('VÔLEI DE QUINTA — QUADRA CENTRAL');
          expect(titleFinder, findsOneWidget);
          final titleWidget = tester.widget<Text>(titleFinder);
          expect(titleWidget.maxLines, 2);
          expect(titleWidget.overflow, TextOverflow.ellipsis);
          expect(titleWidget.style?.fontSize, 26);
          expect(titleWidget.style?.fontStyle, FontStyle.italic);
          expect(tester.getRect(titleFinder).width, greaterThan(200));

          final subtitleFinder = find.text(ptL10n.turmaHeaderSubtitle(22, 9));
          expect(subtitleFinder, findsOneWidget);

          // Ações rápidas em linha própria abaixo do título e subtítulo, preservando Semantics
          final shareFinder = find.byIcon(Icons.share);
          final queueFinder = find.byIcon(Icons.format_list_numbered);
          final settingsFinder = find.byIcon(Icons.settings_outlined);
          expect(shareFinder, findsOneWidget);
          expect(queueFinder, findsOneWidget);
          expect(settingsFinder, findsOneWidget);
          expect(find.bySemanticsLabel(ptL10n.shareAttendance), findsOneWidget);
          expect(find.bySemanticsLabel(ptL10n.queueTitle), findsOneWidget);
          expect(
            find.bySemanticsLabel(ptL10n.turmaSettingsAria),
            findsOneWidget,
          );

          expect(
            tester.getTopLeft(shareFinder).dy,
            greaterThan(tester.getBottomLeft(subtitleFinder).dy),
          );
          expect(
            tester.getTopLeft(shareFinder).dy,
            equals(tester.getTopLeft(queueFinder).dy),
          );
          expect(
            tester.getTopLeft(queueFinder).dy,
            equals(tester.getTopLeft(settingsFinder).dy),
          );
          expect(
            tester.getBottomRight(settingsFinder).dx,
            lessThanOrEqualTo(360),
          );

          // Botões de ação no status card permanecem em 1 linha sem quebra
          final toggleFinder = find.text(ptL10n.turmaBtnJoinWait);
          final buildTeamsFinder = find.text(ptL10n.turmaBtnBuildTeams);
          expect(toggleFinder, findsOneWidget);
          expect(buildTeamsFinder, findsOneWidget);

          final toggleText = tester.widget<Text>(toggleFinder);
          final buildTeamsText = tester.widget<Text>(buildTeamsFinder);
          expect(toggleText.maxLines, 1);
          expect(toggleText.softWrap, isFalse);
          expect(buildTeamsText.maxLines, 1);
          expect(buildTeamsText.softWrap, isFalse);

          expect(_renderedLineCount(tester, toggleFinder), 1);
          expect(_renderedLineCount(tester, buildTeamsFinder), 1);

          // Glow apenas no Night; zero glow no Modo Sol
          final avatarContainer = tester.widget<Container>(
            find
                .ancestor(of: find.text('VQ'), matching: find.byType(Container))
                .first,
          );
          final avatarDeco = avatarContainer.decoration! as BoxDecoration;
          final primaryContainer = tester.widget<Container>(
            find
                .ancestor(
                  of: find.byType(ElevatedButton),
                  matching: find.byType(Container),
                )
                .first,
          );
          final primaryDeco = primaryContainer.decoration! as BoxDecoration;

          if (colors.isDark) {
            expect(avatarDeco.boxShadow, isNotNull);
            expect(avatarDeco.boxShadow, isNotEmpty);
            expect(primaryDeco.boxShadow, isNotNull);
            expect(primaryDeco.boxShadow, isNotEmpty);
          } else {
            expect(avatarDeco.boxShadow, isNull);
            expect(primaryDeco.boxShadow, isNull);
          }
        },
      );
    }
  });
}
