import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:volei/app/theme.dart';
import 'package:volei/data/database/app_database.dart';
import 'package:volei/data/repositories/attendance_repository.dart';
import 'package:volei/data/repositories/player_repository.dart';
import 'package:volei/data/repositories/turma_repository.dart';
import 'package:volei/features/turma/turma.dart';

import '../../helpers/db.dart';
import '../../helpers/l10n.dart';

Widget _buildTestApp({
  required ProviderContainer container,
  VoleiColors colors = VoleiColors.night,
  VoidCallback? onBuildTeams,
  VoidCallback? onSettings,
  VoidCallback? onAddGuest,
  VoidCallback? onQueue,
}) {
  return UncontrolledProviderScope(
    container: container,
    child: MaterialApp(
      locale: testLocale,
      localizationsDelegates: testDelegates,
      supportedLocales: testSupportedLocales,
      theme: buildTheme(colors),
      home: Scaffold(
        body: TurmaScreen(
          onBuildTeams: onBuildTeams,
          onSettings: onSettings,
          onAddGuest: onAddGuest,
          onQueue: onQueue,
        ),
      ),
    ),
  );
}

Future<ProviderContainer> _pumpScreen(
  WidgetTester tester, {
  required AppDatabase db,
  VoleiColors colors = VoleiColors.night,
  VoidCallback? onBuildTeams,
  VoidCallback? onSettings,
  VoidCallback? onAddGuest,
  VoidCallback? onQueue,
}) async {
  tester.view.physicalSize = const Size(800, 1400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  final container = ProviderContainer(overrides: [dbOverride(db)]);
  addTearDown(container.dispose);

  await tester.pumpWidget(
    _buildTestApp(
      container: container,
      colors: colors,
      onBuildTeams: onBuildTeams,
      onSettings: onSettings,
      onAddGuest: onAddGuest,
      onQueue: onQueue,
    ),
  );
  await tester.pumpAndSettle();
  return container;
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
    testWidgets('exibe estado vazio quando não há turma cadastrada', (
      tester,
    ) async {
      final db = memoryDb();
      addTearDown(db.close);

      await _pumpScreen(tester, db: db);

      expect(find.text(ptL10n.turmaEmptyTitle.toUpperCase()), findsOneWidget);
      expect(find.text(ptL10n.turmaEmptyMessage), findsOneWidget);
      expect(find.text(ptL10n.turmaEmptyCreateLink), findsOneWidget);
    });

    testWidgets('renderiza tela inicial com layout e dados do protótipo', (
      tester,
    ) async {
      final db = memoryDb();
      addTearDown(db.close);
      await _seedTurmaData(db);

      await _pumpScreen(tester, db: db);

      // Cabeçalho
      expect(find.text('VQ'), findsOneWidget);
      expect(find.text('VÔLEI DE QUINTA'), findsOneWidget);
      expect(find.text(ptL10n.turmaHeaderSubtitle(22, 9)), findsOneWidget);
      expect(find.byIcon(Icons.format_list_numbered), findsOneWidget);
      expect(find.byIcon(Icons.settings_outlined), findsOneWidget);

      // Card de Informações e Regras
      expect(find.text('QUANDO'), findsOneWidget);
      expect(
        find.text(ptL10n.turmaInfoQuandoVal('quinta', '19:30', '21:30')),
        findsOneWidget,
      );
      expect(find.text('ONDE'), findsOneWidget);
      expect(find.text('Ginásio [LOCAL]'), findsOneWidget);
      expect(find.text('LISTA ABRE'), findsOneWidget);
      expect(
        find.text(ptL10n.turmaInfoListaAbreVal(48, 'ter 19:30')),
        findsOneWidget,
      );
      expect(find.text('VAGAS'), findsOneWidget);
      expect(find.text(ptL10n.turmaInfoVagasVal(18)), findsOneWidget);
      expect(find.text(ptL10n.turmaInfoFixedPriorityNote(24)), findsOneWidget);

      // Card de Status
      expect(find.text('LISTA ABERTA'), findsOneWidget);
      expect(find.text('QUI 19 NOV'), findsOneWidget);
      expect(find.text('18'), findsWidgets);
      expect(find.text('/18'), findsOneWidget);
      expect(find.text(ptL10n.turmaWaitingCountText(2)), findsOneWidget);

      // Botões de Ação
      expect(find.text('Entrar na espera'), findsOneWidget);
      expect(find.text('Montar times'), findsOneWidget);

      // Seção de Confirmados
      expect(find.text('CONFIRMADOS'), findsOneWidget);
      expect(find.text('+ convidado'), findsOneWidget);
      expect(find.text('Bruno'), findsOneWidget);
      expect(find.text('Rafael'), findsOneWidget);
      expect(find.text('Rui'), findsOneWidget);
      // 9 fixos com badge 'F'
      expect(find.text('F'), findsNWidgets(9));

      // Seção de Lista de Espera
      expect(
        find.text('LISTA DE ESPERA · SOBE SOZINHA QUANDO ABRE VAGA'),
        findsOneWidget,
      );
      expect(find.text('1º'), findsOneWidget);
      expect(find.text('Bia'), findsOneWidget);
      expect(find.text('2º'), findsOneWidget);
      expect(find.text('Davi'), findsOneWidget);

      // Próximas Datas
      expect(find.text('PRÓXIMAS DATAS'), findsOneWidget);
      expect(find.text('26/11'), findsOneWidget);
      expect(find.text('03/12'), findsOneWidget);
      expect(find.text('10/12'), findsOneWidget);
      expect(find.text('17/12'), findsOneWidget);
      expect(find.text('abre ter'), findsOneWidget);
      expect(find.text('cancelada'), findsOneWidget);
      expect(find.text('agendada'), findsNWidgets(2));
    });

    testWidgets('entrar na espera adiciona "Você" e atualiza status no banco', (
      tester,
    ) async {
      final db = memoryDb();
      addTearDown(db.close);
      await _seedTurmaData(db);

      await _pumpScreen(tester, db: db);

      await tester.tap(find.text('Entrar na espera'));
      await tester.pumpAndSettle();

      expect(find.text('Na espera'), findsOneWidget);
      expect(find.text(ptL10n.turmaWaitingCountText(3)), findsOneWidget);
      expect(find.text('3º'), findsOneWidget);
      expect(find.text('Você'), findsOneWidget);
      expect(find.text(ptL10n.turmaNoteYouJoinedWaiting), findsOneWidget);

      // Validação no banco Drift
      final attRepo = AttendanceRepository(db);
      final rows = await attRepo.getAttendance('occ1');
      expect(
        rows.any((r) => r.playerId == 'p_voce' && r.status == 'waiting'),
        isTrue,
      );
    });

    testWidgets('desistência de confirmado promove o primeiro da espera', (
      tester,
    ) async {
      final db = memoryDb();
      addTearDown(db.close);
      await _seedTurmaData(db);

      await _pumpScreen(tester, db: db);

      // Rui desiste tocando no seu chip
      await tester.ensureVisible(find.text('Rui'));
      await tester.tap(find.text('Rui'));
      await tester.pumpAndSettle();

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
      final attRepo = AttendanceRepository(db);
      final rows = await attRepo.getAttendance('occ1');
      expect(rows.any((r) => r.playerId == 'Rui'), isFalse);
      expect(
        rows.any((r) => r.playerId == 'Bia' && r.status == 'confirmed'),
        isTrue,
      );
    });

    testWidgets(
      'promoção em cadeia da espera até promover "Você" para confirmados',
      (tester) async {
        final db = memoryDb();
        addTearDown(db.close);
        await _seedTurmaData(db);

        await _pumpScreen(tester, db: db);

        // Usuário entra na espera
        await tester.tap(find.text('Entrar na espera'));
        await tester.pumpAndSettle();
        expect(find.text('Na espera'), findsOneWidget);

        // 1ª desistência: Rui -> Bia sobe
        await tester.ensureVisible(find.text('Rui'));
        await tester.tap(find.text('Rui'));
        await tester.pumpAndSettle();

        // 2ª desistência: Ana -> Davi sobe
        await tester.ensureVisible(find.text('Ana'));
        await tester.tap(find.text('Ana'));
        await tester.pumpAndSettle();

        // 3ª desistência: Pedro -> Você sobe!
        await tester.ensureVisible(find.text('Pedro'));
        await tester.tap(find.text('Pedro'));
        await tester.pumpAndSettle();

        // Agora "Você" está confirmado!
        expect(find.text('Vou ✓ (toque p/ sair)'), findsOneWidget);
        expect(
          find.text(ptL10n.turmaNotePlayerDropped('Pedro', 'Você')),
          findsOneWidget,
        );
        expect(find.text(ptL10n.turmaEmptyWaiting), findsOneWidget);
      },
    );

    testWidgets('alternar cancelamento de data persiste e atualiza status', (
      tester,
    ) async {
      final db = memoryDb();
      addTearDown(db.close);
      await _seedTurmaData(db);

      await _pumpScreen(tester, db: db);

      // Toca na data 10/12 (atualmente cancelada) para reativá-la
      await tester.ensureVisible(find.text('10/12'));
      await tester.tap(find.text('10/12'));
      await tester.pumpAndSettle();

      expect(find.text(ptL10n.turmaStatusScheduled), findsNWidgets(3));
    });

    testWidgets(
      'dados gravados reaparecem após recriar ProviderScope com o mesmo db',
      (tester) async {
        final db = memoryDb();
        addTearDown(db.close);
        await _seedTurmaData(db);

        // Primeira sessão: Rui desiste
        await _pumpScreen(tester, db: db);
        await tester.ensureVisible(find.text('Rui'));
        await tester.tap(find.text('Rui'));
        await tester.pumpAndSettle();
        expect(find.text('Rui'), findsNothing);
        expect(find.text('Bia'), findsOneWidget);

        // Desmonta o widget
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpAndSettle();

        // Segunda sessão: recria o ProviderScope com o mesmo db
        await _pumpScreen(tester, db: db);
        expect(find.text('Rui'), findsNothing);
        expect(find.text('Bia'), findsOneWidget);
      },
    );

    testWidgets('tocar no botão de fila aciona callback onQueue', (
      tester,
    ) async {
      final db = memoryDb();
      addTearDown(db.close);
      await _seedTurmaData(db);

      var queueCalled = false;
      await _pumpScreen(tester, db: db, onQueue: () => queueCalled = true);

      await tester.tap(find.byIcon(Icons.format_list_numbered));
      await tester.pumpAndSettle();

      expect(queueCalled, isTrue);
    });
  });
}
