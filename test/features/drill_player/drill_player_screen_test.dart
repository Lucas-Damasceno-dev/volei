import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:volei/app/theme.dart';
import 'package:volei/features/drill_player/drill_player.dart';

Widget _buildTestApp({
  VoleiColors colors = VoleiColors.night,
  bool autoTimers = false,
  VoidCallback? onClose,
  VoidCallback? onNextDrill,
}) {
  return ProviderScope(
    overrides: [drillPlayerAutoTimersProvider.overrideWithValue(autoTimers)],
    child: MaterialApp(
      theme: buildTheme(colors),
      home: Scaffold(
        body: DrillPlayerScreen(onClose: onClose, onNextDrill: onNextDrill),
      ),
    ),
  );
}

void _setMobileViewport(WidgetTester tester) {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
}

void main() {
  testWidgets('renderiza tela inicial de execução com elementos do protótipo', (
    tester,
  ) async {
    _setMobileViewport(tester);
    await tester.pumpWidget(_buildTestApp());
    await tester.pumpAndSettle();

    // 1. Cabeçalho
    expect(find.text(DrillPlayerStrings.blockProgress), findsOneWidget);
    expect(
      find.bySemanticsLabel(DrillPlayerStrings.closeTraining),
      findsOneWidget,
    );

    // 2. Identificação do exercício
    expect(find.text(DrillPlayerStrings.exerciseCounter), findsOneWidget);
    expect(
      find.text(DrillPlayerStrings.drillTitle.toUpperCase()),
      findsOneWidget,
    );

    // 3. Quadra animada e legenda inicial
    expect(
      find.byWidgetPredicate(
        (w) =>
            w is Semantics &&
            w.properties.label == DrillPlayerStrings.courtAnimationSemantics,
      ),
      findsOneWidget,
    );
    expect(find.text('1/4'), findsOneWidget);
    expect(find.textContaining('Posição inicial'), findsOneWidget);
    expect(find.textContaining('atacante atrás dos cones'), findsOneWidget);

    // 4. Cronômetro e contadores de série/repetição
    expect(find.text('05:12'), findsOneWidget);
    expect(find.text('Série 2/3 · Rep 6/10'), findsOneWidget);

    // 5. Botões de controle
    expect(
      find.bySemanticsLabel(DrillPlayerStrings.countRepSemantics),
      findsOneWidget,
    );
    expect(find.text(DrillPlayerStrings.countRepButton), findsOneWidget);
    expect(find.bySemanticsLabel(DrillPlayerStrings.pause), findsOneWidget);
    expect(
      find.bySemanticsLabel(DrillPlayerStrings.nextExerciseSemantics),
      findsOneWidget,
    );

    // 6. Card a seguir
    expect(find.text(DrillPlayerStrings.nextUpLabel), findsOneWidget);
    expect(find.text(DrillPlayerStrings.nextDrillTitle), findsOneWidget);
    expect(find.text(DrillPlayerStrings.nextDrillDuration), findsOneWidget);
  });

  testWidgets(
    'tocar no botão +1 incrementa repetição e vira série se atingir 10',
    (tester) async {
      _setMobileViewport(tester);
      await tester.pumpWidget(_buildTestApp());
      await tester.pumpAndSettle();

      expect(find.text('Série 2/3 · Rep 6/10'), findsOneWidget);

      final repButton = find.bySemanticsLabel(
        DrillPlayerStrings.countRepSemantics,
      );

      // 6 -> 7
      await tester.tap(repButton);
      await tester.pumpAndSettle();
      expect(find.text('Série 2/3 · Rep 7/10'), findsOneWidget);

      // 7 -> 8
      await tester.tap(repButton);
      await tester.pumpAndSettle();
      expect(find.text('Série 2/3 · Rep 8/10'), findsOneWidget);

      // 8 -> 9
      await tester.tap(repButton);
      await tester.pumpAndSettle();
      expect(find.text('Série 2/3 · Rep 9/10'), findsOneWidget);

      // 9 -> 10
      await tester.tap(repButton);
      await tester.pumpAndSettle();
      expect(find.text('Série 2/3 · Rep 10/10'), findsOneWidget);

      // 10 -> virada para Série 3/3 · Rep 1/10
      await tester.tap(repButton);
      await tester.pumpAndSettle();
      expect(find.text('Série 3/3 · Rep 1/10'), findsOneWidget);
    },
  );

  testWidgets('alternar play e pause via botão central', (tester) async {
    _setMobileViewport(tester);
    await tester.pumpWidget(_buildTestApp());
    await tester.pumpAndSettle();

    final pauseButton = find.bySemanticsLabel(DrillPlayerStrings.pause);
    expect(pauseButton, findsOneWidget);

    // Toca para pausar
    await tester.tap(pauseButton);
    await tester.pumpAndSettle();

    final continueButton = find.bySemanticsLabel(
      DrillPlayerStrings.continuePlay,
    );
    expect(continueButton, findsOneWidget);
    expect(find.bySemanticsLabel(DrillPlayerStrings.pause), findsNothing);

    // Toca para continuar
    await tester.tap(continueButton);
    await tester.pumpAndSettle();

    expect(find.bySemanticsLabel(DrillPlayerStrings.pause), findsOneWidget);
  });

  testWidgets('tocar em Próximo exercício chama o callback onNextDrill', (
    tester,
  ) async {
    _setMobileViewport(tester);
    var nextCalled = false;
    await tester.pumpWidget(
      _buildTestApp(onNextDrill: () => nextCalled = true),
    );
    await tester.pumpAndSettle();

    final nextButton = find.bySemanticsLabel(
      DrillPlayerStrings.nextExerciseSemantics,
    );
    await tester.tap(nextButton);
    await tester.pumpAndSettle();

    expect(nextCalled, isTrue);
  });

  testWidgets('tocar em fechar (X) chama o callback onClose', (tester) async {
    _setMobileViewport(tester);
    var closeCalled = false;
    await tester.pumpWidget(_buildTestApp(onClose: () => closeCalled = true));
    await tester.pumpAndSettle();

    final closeButton = find.bySemanticsLabel(DrillPlayerStrings.closeTraining);
    await tester.tap(closeButton);
    await tester.pumpAndSettle();

    expect(closeCalled, isTrue);
  });

  testWidgets(
    'avanço automático do timer de animação e relógio com autoTimers=true',
    (tester) async {
      _setMobileViewport(tester);
      await tester.pumpWidget(_buildTestApp(autoTimers: true));
      await tester.pump();

      expect(find.text('05:12'), findsOneWidget);
      expect(find.textContaining('Posição inicial'), findsOneWidget);

      // Avança 1300 ms -> deve avançar para o passo 1 (Saque)
      await tester.pump(const Duration(milliseconds: 1300));
      await tester.pump();

      expect(find.textContaining('Saque'), findsOneWidget);
      expect(find.textContaining('zona 5'), findsOneWidget);

      // Avança mais 1300 ms -> deve avançar para o passo 2 (Recepção)
      await tester.pump(const Duration(milliseconds: 1300));
      await tester.pump();

      expect(find.textContaining('Recepção'), findsOneWidget);
      expect(find.textContaining('mão do levantador'), findsOneWidget);

      // Relógio deve ter decrementado
      expect(find.text('05:12'), findsNothing);
    },
  );

  testWidgets('renderiza perfeitamente no tema Modo Sol (sun)', (tester) async {
    _setMobileViewport(tester);
    await tester.pumpWidget(_buildTestApp(colors: VoleiColors.sun));
    await tester.pumpAndSettle();

    final BuildContext ctx = tester.element(
      find.text(DrillPlayerStrings.blockProgress),
    );
    expect(ctx.colors.bg, VoleiColors.sun.bg);
    expect(ctx.colors.borderWidth, 2);
    expect(
      find.text(DrillPlayerStrings.drillTitle.toUpperCase()),
      findsOneWidget,
    );
  });

  testWidgets('alvos de toque interativos respeitam tamanho mínimo de 44 px', (
    tester,
  ) async {
    _setMobileViewport(tester);
    await tester.pumpWidget(_buildTestApp());
    await tester.pumpAndSettle();

    final closeSize = tester.getSize(
      find.bySemanticsLabel(DrillPlayerStrings.closeTraining),
    );
    expect(closeSize.width, greaterThanOrEqualTo(44.0));
    expect(closeSize.height, greaterThanOrEqualTo(44.0));

    final repSize = tester.getSize(
      find.bySemanticsLabel(DrillPlayerStrings.countRepSemantics),
    );
    expect(repSize.width, greaterThanOrEqualTo(44.0));
    expect(repSize.height, greaterThanOrEqualTo(44.0));

    final playSize = tester.getSize(
      find.bySemanticsLabel(DrillPlayerStrings.pause),
    );
    expect(playSize.width, greaterThanOrEqualTo(44.0));
    expect(playSize.height, greaterThanOrEqualTo(44.0));

    final nextSize = tester.getSize(
      find.bySemanticsLabel(DrillPlayerStrings.nextExerciseSemantics),
    );
    expect(nextSize.width, greaterThanOrEqualTo(44.0));
    expect(nextSize.height, greaterThanOrEqualTo(44.0));
  });
}
