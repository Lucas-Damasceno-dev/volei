import 'package:drift/drift.dart' hide Column;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:volei/app/theme.dart';
import 'package:volei/data/database/app_database.dart';
import 'package:volei/data/repositories/attendance_repository.dart';
import 'package:volei/data/repositories/drill_repository.dart';
import 'package:volei/data/repositories/player_repository.dart';
import 'package:volei/data/repositories/turma_repository.dart';
import 'package:volei/features/drill_editor/drill_model.dart';
import 'package:volei/features/training/training.dart';

import '../../helpers/db.dart';
import '../../helpers/l10n.dart';

Widget _buildTestApp({
  AppDatabase? db,
  VoleiColors colors = VoleiColors.night,
  VoidCallback? onSolo,
  VoidCallback? onNewDrill,
  VoidCallback? onStart,
  ValueChanged<DrillFixture>? onDrillTap,
  VoidCallback? onAddScoutSuggestion,
}) {
  return ProviderScope(
    overrides: [if (db != null) dbOverride(db)],
    child: MaterialApp(
      locale: testLocale,
      localizationsDelegates: testDelegates,
      supportedLocales: testSupportedLocales,
      theme: buildTheme(colors),
      home: Scaffold(
        body: TrainingScreen(
          onSolo: onSolo,
          onNewDrill: onNewDrill,
          onStart: onStart,
          onDrillTap: onDrillTap,
          onAddScoutSuggestion: onAddScoutSuggestion,
        ),
      ),
    ),
  );
}

Future<void> _populateTestTurma(AppDatabase db) async {
  final turmaRepo = TurmaRepository(db);
  final playerRepo = PlayerRepository(db);
  final attendanceRepo = AttendanceRepository(db);

  await turmaRepo.createTurma(
    const TurmasCompanion(
      id: Value('t-1'),
      nome: Value('Pelada Terça'),
      weekday: Value(2),
      hour: Value(19),
    ),
  );
  await turmaRepo.createOccurrence(
    OccurrencesCompanion.insert(
      id: 'occ-1',
      turmaId: 't-1',
      data: DateTime.now(),
    ),
  );

  await playerRepo.createPlayer(
    const PlayersCompanion(
      id: Value('p-1'),
      nome: Value('Rafael'),
      posicao: Value('any'),
      mao: Value('right'),
      jogos: Value(9),
    ),
  );
  await playerRepo.createPlayer(
    const PlayersCompanion(
      id: Value('p-2'),
      nome: Value('Diego'),
      posicao: Value('any'),
      mao: Value('right'),
      jogos: Value(6),
    ),
  );

  await attendanceRepo.setAttendance(
    const AttendanceCompanion(
      id: Value('att-1'),
      occurrenceId: Value('occ-1'),
      playerId: Value('p-1'),
      status: Value('confirmed'),
      ordem: Value(1),
    ),
  );
}

void main() {
  group('TrainingScreen', () {
    testWidgets('renderiza estado inicial com sessão, blocos e sugestão', (
      tester,
    ) async {
      await tester.pumpWidget(_buildTestApp());
      await tester.pumpAndSettle();

      // Cabeçalho
      expect(find.text(ptL10n.trainingKicker), findsOneWidget);
      expect(find.text(ptL10n.trainingTitle), findsOneWidget);
      expect(find.text(ptL10n.trainingNewDrill), findsOneWidget);

      // Card Treino Sozinho
      expect(find.text(ptL10n.trainingSoloTitle), findsOneWidget);
      expect(find.text(ptL10n.trainingSoloSubtitle), findsOneWidget);

      // Abas
      expect(find.text(ptL10n.trainingTabSessions), findsOneWidget);
      expect(find.text(ptL10n.trainingTabLibrary), findsOneWidget);
      expect(find.text(ptL10n.trainingTabAttendance), findsOneWidget);

      // Sessão
      expect(find.text(ptL10n.trainingNextSessionKicker), findsOneWidget);
      expect(find.text(ptL10n.trainingNextSessionTitle), findsOneWidget);
      expect(find.text(ptL10n.trainingNextSessionSubtitle), findsOneWidget);
      expect(find.text(ptL10n.trainingConfirmedBadge), findsOneWidget);

      // Blocos da sessão
      expect(find.text('Aquecimento'), findsOneWidget);
      expect(find.text("15'"), findsOneWidget);
      expect(find.text('Fundamentos'), findsOneWidget);
      expect(find.text("35'"), findsOneWidget);
      expect(find.text('Coletivo 6x6'), findsOneWidget);
      expect(find.text("30'"), findsOneWidget);
      expect(find.text('Alongamento'), findsOneWidget);
      expect(find.text("10'"), findsOneWidget);

      // Botão Iniciar Treino
      expect(find.text(ptL10n.trainingStartTraining), findsOneWidget);

      // Sugestão Scout
      expect(find.text(ptL10n.trainingScoutKicker), findsOneWidget);
      expect(find.text(ptL10n.trainingScoutSuggestion), findsOneWidget);
      expect(find.text(ptL10n.trainingAdd), findsOneWidget);
    });

    testWidgets('callbacks onNewDrill, onSolo e onStart são disparados', (
      tester,
    ) async {
      int newDrillCalls = 0;
      int soloCalls = 0;
      int startCalls = 0;

      await tester.pumpWidget(
        _buildTestApp(
          onNewDrill: () => newDrillCalls++,
          onSolo: () => soloCalls++,
          onStart: () => startCalls++,
        ),
      );
      await tester.pumpAndSettle();

      // Tocar no botão "+ Exercício"
      await tester.tap(find.text(ptL10n.trainingNewDrill));
      await tester.pumpAndSettle();
      expect(newDrillCalls, 1);

      // Tocar no card "Treino sozinho"
      await tester.tap(find.text(ptL10n.trainingSoloTitle));
      await tester.pumpAndSettle();
      expect(soloCalls, 1);

      // Tocar em "INICIAR TREINO"
      await tester.tap(find.text(ptL10n.trainingStartTraining));
      await tester.pumpAndSettle();
      expect(startCalls, 1);
    });

    testWidgets('adicionar sugestão do scout atualiza blocos e botão', (
      tester,
    ) async {
      int addCalls = 0;

      await tester.pumpWidget(
        _buildTestApp(onAddScoutSuggestion: () => addCalls++),
      );
      await tester.pumpAndSettle();

      expect(find.text(scoutSuggestedBlock.name), findsNothing);
      expect(find.text(ptL10n.trainingAdd), findsOneWidget);

      await tester.ensureVisible(find.text(ptL10n.trainingAdd));
      await tester.pumpAndSettle();
      await tester.tap(find.text(ptL10n.trainingAdd));
      await tester.pumpAndSettle();

      expect(addCalls, 1);
      expect(find.text(scoutSuggestedBlock.name), findsOneWidget);
      expect(find.text(ptL10n.trainingAdded), findsOneWidget);
    });

    testWidgets('alternar para aba Biblioteca exibe filtros e drills', (
      tester,
    ) async {
      final db = memoryDb();
      addTearDown(db.close);
      DrillFixture? tappedDrill;

      await tester.pumpWidget(
        _buildTestApp(db: db, onDrillTap: (drill) => tappedDrill = drill),
      );
      await tester.pumpAndSettle();

      // Alterna para Biblioteca
      await tester.tap(find.text(ptL10n.trainingTabLibrary));
      await tester.pumpAndSettle();

      // Filtros
      expect(find.text('Todos'), findsOneWidget);
      expect(find.text('Recepção'), findsWidgets);
      expect(find.text('Ataque'), findsWidgets);
      expect(find.text('Bloqueio'), findsWidgets);
      expect(find.text('Saque'), findsOneWidget);
      expect(find.text('Físico'), findsOneWidget);

      // Drills iniciais
      expect(find.text('Recepção + ataque de entrada'), findsOneWidget);
      expect(find.text('Manchete em W'), findsOneWidget);

      // Tocar no filtro Ataque
      await tester.tap(find.text('Ataque').first);
      await tester.pumpAndSettle();

      expect(find.text('Passada de ataque 3 passos'), findsOneWidget);
      expect(find.text('Manchete em W'), findsNothing);

      // Tocar no exercício
      await tester.ensureVisible(find.text('Passada de ataque 3 passos'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Passada de ataque 3 passos'));
      await tester.pumpAndSettle();
      expect(tappedDrill?.name, 'Passada de ataque 3 passos');

      await tester.pumpWidget(const SizedBox());
      await tester.pump(Duration.zero);
    });

    testWidgets(
      'alternar para aba Presença permite marcar e desmarcar chamada',
      (tester) async {
        final db = memoryDb();
        addTearDown(db.close);
        await _populateTestTurma(db);

        await tester.pumpWidget(_buildTestApp(db: db));
        await tester.pumpAndSettle();

        // Alterna para Presença
        await tester.tap(find.text(ptL10n.trainingTabAttendance));
        await tester.pumpAndSettle();

        final expectedDate = DateFormat(
          'EEEE d',
          'pt',
        ).format(DateTime.now()).replaceAll('-feira', '');
        expect(
          find.text(ptL10n.trainingAttendanceKicker(expectedDate)),
          findsOneWidget,
        );
        expect(find.text('Rafael'), findsOneWidget);
        expect(find.text('90%'), findsOneWidget);
        expect(find.text('Diego'), findsOneWidget);
        expect(find.text('60%'), findsOneWidget);

        // Rafael começa presente (1 checkmark)
        expect(find.text('✓'), findsOneWidget);

        // Tocar em Diego marca presença
        await tester.ensureVisible(find.text('Diego'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Diego'));
        await tester.pumpAndSettle();

        // Agora ambos estão presentes
        expect(find.text('✓'), findsNWidgets(2));

        // Tocar em Diego novamente desmarca
        await tester.tap(find.text('Diego'));
        await tester.pumpAndSettle();

        expect(find.text('✓'), findsOneWidget);

        await tester.pumpWidget(const SizedBox());
        await tester.pump(Duration.zero);
      },
    );

    testWidgets('renderiza sem erros no tema Modo Sol (sun)', (tester) async {
      final db = memoryDb();
      addTearDown(db.close);
      await _populateTestTurma(db);

      await tester.pumpWidget(_buildTestApp(db: db, colors: VoleiColors.sun));
      await tester.pumpAndSettle();

      expect(find.text(ptL10n.trainingTitle), findsOneWidget);

      // Alterna pelas 3 abas no Modo Sol
      await tester.tap(find.text(ptL10n.trainingTabLibrary));
      await tester.pumpAndSettle();
      expect(find.text('Recepção + ataque de entrada'), findsOneWidget);

      await tester.tap(find.text(ptL10n.trainingTabAttendance));
      await tester.pumpAndSettle();
      expect(find.text('Rafael'), findsOneWidget);

      await tester.pumpWidget(const SizedBox());
      await tester.pump(Duration.zero);
    });

    testWidgets(
      'com banco vazio, aba Presença mostra aviso sem turma e link para turmaSetup',
      (tester) async {
        final db = memoryDb();
        addTearDown(db.close);

        await tester.pumpWidget(_buildTestApp(db: db));
        await tester.pumpAndSettle();

        await tester.tap(find.text(ptL10n.trainingTabAttendance));
        await tester.pumpAndSettle();

        expect(find.text(ptL10n.trainingNoTurmaNoticeTitle), findsOneWidget);
        expect(find.text(ptL10n.trainingNoTurmaNoticeAction), findsOneWidget);

        await tester.pumpWidget(const SizedBox());
        await tester.pump(Duration.zero);
      },
    );

    testWidgets(
      'com banco vazio, aba Biblioteca mostra estado vazio em Meus Exercícios',
      (tester) async {
        final db = memoryDb();
        addTearDown(db.close);

        await tester.pumpWidget(_buildTestApp(db: db));
        await tester.pumpAndSettle();

        await tester.tap(find.text(ptL10n.trainingTabLibrary));
        await tester.pumpAndSettle();

        expect(find.text(ptL10n.trainingMyDrillsSection), findsOneWidget);
        expect(find.text(ptL10n.trainingMyDrillsEmptyTitle), findsOneWidget);
        expect(find.text(ptL10n.trainingMyDrillsEmptyAction), findsOneWidget);
        expect(find.text(ptL10n.trainingCatalogSection), findsOneWidget);

        await tester.pumpWidget(const SizedBox());
        await tester.pump(Duration.zero);
      },
    );

    testWidgets(
      'com dados inseridos antes do pump, exercícios salvos aparecem em Meus Exercícios',
      (tester) async {
        final db = memoryDb();
        addTearDown(db.close);

        final repo = DrillRepository(db);
        const drill = Drill(
          id: 'meu-drill-1',
          title: 'Defesa Rápida 4x4',
          duration: '12 min',
          focus: 'Defesa',
        );
        await repo.saveDrill(drill);

        await tester.pumpWidget(_buildTestApp(db: db));
        await tester.pumpAndSettle();

        await tester.tap(find.text(ptL10n.trainingTabLibrary));
        await tester.pumpAndSettle();

        expect(find.text('Defesa Rápida 4x4'), findsOneWidget);
        expect(find.text('12 min'), findsOneWidget);

        await tester.pumpWidget(const SizedBox());
        await tester.pump(Duration.zero);
      },
    );

    testWidgets(
      'recriar ProviderScope com o mesmo db preserva presenças marcadas',
      (tester) async {
        final db = memoryDb();
        addTearDown(db.close);

        final turmaRepo = TurmaRepository(db);
        final playerRepo = PlayerRepository(db);

        await turmaRepo.createTurma(
          const TurmasCompanion(
            id: Value('t-persist'),
            nome: Value('Quinta'),
            weekday: Value(4),
            hour: Value(19),
          ),
        );
        await playerRepo.createPlayer(
          const PlayersCompanion(
            id: Value('p-carlos'),
            nome: Value('Carlos'),
            posicao: Value('any'),
            mao: Value('right'),
          ),
        );

        // 1. Abre tela e marca presença de Carlos
        await tester.pumpWidget(_buildTestApp(db: db));
        await tester.pumpAndSettle();
        await tester.tap(find.text(ptL10n.trainingTabAttendance));
        await tester.pumpAndSettle();

        expect(find.text('✓'), findsNothing);
        await tester.tap(find.text('Carlos'));
        await tester.pumpAndSettle();
        expect(find.text('✓'), findsOneWidget);

        // Desmonta o widget antes de recriar
        await tester.pumpWidget(const SizedBox());
        await tester.pump(Duration.zero);

        // 2. Recria ProviderScope com o mesmo banco
        await tester.pumpWidget(_buildTestApp(db: db));
        await tester.pumpAndSettle();
        await tester.tap(find.text(ptL10n.trainingTabAttendance));
        await tester.pumpAndSettle();

        // Carlos continua presente
        expect(find.text('✓'), findsOneWidget);

        await tester.pumpWidget(const SizedBox());
        await tester.pump(Duration.zero);
      },
    );
  });
}
