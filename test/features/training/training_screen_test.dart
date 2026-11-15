import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:volei/app/theme.dart';
import 'package:volei/features/training/training.dart';

Widget _buildTestApp({
  VoleiColors colors = VoleiColors.night,
  VoidCallback? onSolo,
  VoidCallback? onNewDrill,
  VoidCallback? onStart,
  ValueChanged<DrillFixture>? onDrillTap,
  VoidCallback? onAddScoutSuggestion,
}) {
  return ProviderScope(
    child: MaterialApp(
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

void main() {
  group('TrainingScreen', () {
    testWidgets('renderiza estado inicial com sessão, blocos e sugestão', (
      tester,
    ) async {
      await tester.pumpWidget(_buildTestApp());
      await tester.pumpAndSettle();

      // Cabeçalho
      expect(find.text(TrainingStrings.kicker), findsOneWidget);
      expect(find.text(TrainingStrings.title), findsOneWidget);
      expect(find.text(TrainingStrings.newDrill), findsOneWidget);

      // Card Treino Sozinho
      expect(find.text(TrainingStrings.soloTitle), findsOneWidget);
      expect(find.text(TrainingStrings.soloSubtitle), findsOneWidget);

      // Abas
      expect(find.text(TrainingStrings.tabSessions), findsOneWidget);
      expect(find.text(TrainingStrings.tabLibrary), findsOneWidget);
      expect(find.text(TrainingStrings.tabAttendance), findsOneWidget);

      // Sessão
      expect(find.text(TrainingStrings.nextSessionKicker), findsOneWidget);
      expect(find.text(TrainingStrings.nextSessionTitle), findsOneWidget);
      expect(find.text(TrainingStrings.nextSessionSubtitle), findsOneWidget);
      expect(find.text(TrainingStrings.confirmedBadge), findsOneWidget);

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
      expect(find.text(TrainingStrings.startTraining), findsOneWidget);

      // Sugestão Scout
      expect(find.text(TrainingStrings.scoutKicker), findsOneWidget);
      expect(find.text(TrainingStrings.scoutSuggestion), findsOneWidget);
      expect(find.text(TrainingStrings.add), findsOneWidget);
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
      await tester.tap(find.text(TrainingStrings.newDrill));
      await tester.pumpAndSettle();
      expect(newDrillCalls, 1);

      // Tocar no card "Treino sozinho"
      await tester.tap(find.text(TrainingStrings.soloTitle));
      await tester.pumpAndSettle();
      expect(soloCalls, 1);

      // Tocar em "INICIAR TREINO"
      await tester.tap(find.text(TrainingStrings.startTraining));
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
      expect(find.text(TrainingStrings.add), findsOneWidget);

      await tester.ensureVisible(find.text(TrainingStrings.add));
      await tester.pumpAndSettle();
      await tester.tap(find.text(TrainingStrings.add));
      await tester.pumpAndSettle();

      expect(addCalls, 1);
      expect(find.text(scoutSuggestedBlock.name), findsOneWidget);
      expect(find.text(TrainingStrings.added), findsOneWidget);
    });

    testWidgets('alternar para aba Biblioteca exibe filtros e drills', (
      tester,
    ) async {
      DrillFixture? tappedDrill;

      await tester.pumpWidget(
        _buildTestApp(onDrillTap: (drill) => tappedDrill = drill),
      );
      await tester.pumpAndSettle();

      // Alterna para Biblioteca
      await tester.tap(find.text(TrainingStrings.tabLibrary));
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
    });

    testWidgets(
      'alternar para aba Presença permite marcar e desmarcar chamada',
      (tester) async {
        await tester.pumpWidget(_buildTestApp());
        await tester.pumpAndSettle();

        // Alterna para Presença
        await tester.tap(find.text(TrainingStrings.tabAttendance));
        await tester.pumpAndSettle();

        expect(find.text(TrainingStrings.attendanceKicker), findsOneWidget);
        expect(find.text('Rafael'), findsOneWidget);
        expect(find.text('92%'), findsOneWidget);
        expect(find.text('Diego'), findsOneWidget);
        expect(find.text('62%'), findsOneWidget);

        // Diego começa ausente (sem check ✓)
        // O número de checks iniciais é 7 (dos 8 jogadores, 7 presentes e 1 ausente)
        expect(find.text('✓'), findsNWidgets(7));

        // Tocar em Diego marca presença
        await tester.ensureVisible(find.text('Diego'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Diego'));
        await tester.pumpAndSettle();

        // Agora todos os 8 estão presentes
        expect(find.text('✓'), findsNWidgets(8));

        // Tocar em Diego novamente desmarca
        await tester.tap(find.text('Diego'));
        await tester.pumpAndSettle();

        expect(find.text('✓'), findsNWidgets(7));
      },
    );

    testWidgets('renderiza sem erros no tema Modo Sol (sun)', (tester) async {
      await tester.pumpWidget(_buildTestApp(colors: VoleiColors.sun));
      await tester.pumpAndSettle();

      expect(find.text(TrainingStrings.title), findsOneWidget);

      // Alterna pelas 3 abas no Modo Sol
      await tester.tap(find.text(TrainingStrings.tabLibrary));
      await tester.pumpAndSettle();
      expect(find.text('Recepção + ataque de entrada'), findsOneWidget);

      await tester.tap(find.text(TrainingStrings.tabAttendance));
      await tester.pumpAndSettle();
      expect(find.text('Rafael'), findsOneWidget);
    });
  });
}
