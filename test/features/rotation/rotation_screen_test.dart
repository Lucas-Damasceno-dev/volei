import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:volei/app/theme.dart';
import 'package:volei/features/rotation/rotation.dart';

Widget _buildScreen({
  VoleiColors colors = VoleiColors.night,
  ProviderContainer? container,
  NavigatorObserver? navigatorObserver,
}) {
  final app = MaterialApp(
    theme: buildTheme(colors),
    navigatorObservers: [?navigatorObserver],
    home: const Scaffold(body: RotationScreen()),
  );

  if (container != null) {
    return UncontrolledProviderScope(container: container, child: app);
  }
  return ProviderScope(child: app);
}

void _setMobileViewport(WidgetTester tester) {
  tester.view.physicalSize = const Size(420, 920);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
}

void main() {
  group('RotationScreen widget tests', () {
    testWidgets(
      'renderiza tela de rotação no estado inicial (R4, 5-1, Recepção)',
      (tester) async {
        _setMobileViewport(tester);
        await tester.pumpWidget(_buildScreen());
        await tester.pumpAndSettle();

        // Header
        expect(
          find.text(RotationStrings.headerKicker.toUpperCase()),
          findsOneWidget,
        );
        expect(find.text('ROTAÇÃO R4'), findsOneWidget);
        expect(find.text(RotationStrings.semSobreposicao), findsOneWidget);

        // Controles
        expect(find.text('5-1'), findsOneWidget);
        expect(find.text('6-2'), findsOneWidget);
        expect(find.text('4-2'), findsOneWidget);
        expect(find.text(RotationStrings.faseSaque), findsOneWidget);
        expect(find.text(RotationStrings.faseRecepcao), findsOneWidget);

        // Quadra e jogadores
        expect(find.byType(CustomPaint), findsWidgets);
        expect(
          find.byWidgetPredicate(
            (w) => w is CustomPaint && w.painter is CourtPainter,
          ),
          findsOneWidget,
        );
        expect(find.text('Bruno'), findsOneWidget);
        expect(find.text('Diego'), findsOneWidget);
        expect(
          find.text('Fábio'),
          findsOneWidget,
        ); // Líbero entra no lugar de central

        // Seletor R1..R6
        for (var r = 1; r <= 6; r++) {
          expect(find.text('R$r'), findsOneWidget);
        }
        expect(find.text('41%'), findsOneWidget);
        expect(find.text('62%'), findsOneWidget);

        // Insight card para rotação mais fraca
        expect(
          find.text('R4 · ROTAÇÃO MAIS FRACA · 41% SIDE-OUT'),
          findsOneWidget,
        );
        expect(find.text(RotationStrings.insightWeakText), findsOneWidget);
      },
    );

    testWidgets('trocar rotação atualiza cabeçalho e insight card', (
      tester,
    ) async {
      _setMobileViewport(tester);
      await tester.pumpWidget(_buildScreen());
      await tester.pumpAndSettle();

      // Toca em R1
      await tester.tap(find.text('R1'));
      await tester.pumpAndSettle();

      expect(find.text('ROTAÇÃO R1'), findsOneWidget);
      expect(find.text('R1 · 62% SIDE-OUT'), findsOneWidget);
      expect(find.text(RotationStrings.insightNormalText), findsOneWidget);

      // Toca em R6
      await tester.tap(find.text('R6'));
      await tester.pumpAndSettle();

      expect(find.text('ROTAÇÃO R6'), findsOneWidget);
      expect(find.text('R6 · 60% SIDE-OUT'), findsOneWidget);
    });

    testWidgets('trocar sistema tático altera o elenco em quadra', (
      tester,
    ) async {
      _setMobileViewport(tester);
      await tester.pumpWidget(_buildScreen());
      await tester.pumpAndSettle();

      // No 5-1 inicial tem Rafael (Oposto)
      expect(find.text('Rafael'), findsOneWidget);
      expect(find.text('Gui'), findsNothing);

      // Troca para 6-2
      await tester.tap(find.text('6-2'));
      await tester.pumpAndSettle();

      // No 6-2 entra Gui (P) no lugar de Rafael
      expect(find.text('Gui'), findsOneWidget);
      expect(find.text('Rafael'), findsNothing);
    });

    testWidgets('trocar fase para Saque oculta trilhas tracejadas', (
      tester,
    ) async {
      _setMobileViewport(tester);
      await tester.pumpWidget(_buildScreen());
      await tester.pumpAndSettle();

      // Inicialmente em Recepção: AnimatedOpacity com 1.0
      AnimatedOpacity opacityWidget() =>
          tester.widget<AnimatedOpacity>(find.byType(AnimatedOpacity).first);
      expect(opacityWidget().opacity, 1.0);

      // Troca para Saque
      await tester.tap(find.text(RotationStrings.faseSaque));
      await tester.pumpAndSettle();

      expect(opacityWidget().opacity, 0.0);

      // Volta para Recepção
      await tester.tap(find.text(RotationStrings.faseRecepcao));
      await tester.pumpAndSettle();

      expect(opacityWidget().opacity, 1.0);
    });

    testWidgets('renderiza sem erros no Modo Sol (VoleiColors.sun)', (
      tester,
    ) async {
      _setMobileViewport(tester);
      await tester.pumpWidget(_buildScreen(colors: VoleiColors.sun));
      await tester.pumpAndSettle();

      expect(
        find.text(RotationStrings.headerKicker.toUpperCase()),
        findsOneWidget,
      );
      expect(find.text('ROTAÇÃO R4'), findsOneWidget);
      expect(find.text(RotationStrings.semSobreposicao), findsOneWidget);
    });

    testWidgets('botão voltar interage com Navigator', (tester) async {
      _setMobileViewport(tester);

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: buildTheme(VoleiColors.night),
            home: Builder(
              builder: (context) {
                return Scaffold(
                  body: ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) =>
                              const Scaffold(body: RotationScreen()),
                        ),
                      );
                    },
                    child: const Text('Abrir'),
                  ),
                );
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Abre a tela de rotação
      await tester.tap(find.text('Abrir'));
      await tester.pumpAndSettle();
      expect(find.text('ROTAÇÃO R4'), findsOneWidget);

      // Clica no botão voltar
      final backButton = find.byTooltip(RotationStrings.voltar);
      expect(backButton, findsOneWidget);
      await tester.tap(backButton);
      await tester.pumpAndSettle();

      // Tela foi desempilhada
      expect(find.text('ROTAÇÃO R4'), findsNothing);
      expect(find.text('Abrir'), findsOneWidget);
    });

    testWidgets(
      'semântica acessível está presente em todos os blocos principais',
      (tester) async {
        _setMobileViewport(tester);
        await tester.pumpWidget(_buildScreen());
        await tester.pumpAndSettle();

        expect(find.bySemanticsLabel(RotationStrings.sistema), findsOneWidget);
        expect(find.bySemanticsLabel(RotationStrings.fase), findsOneWidget);
        expect(
          find.byWidgetPredicate(
            (w) =>
                w is Semantics && w.properties.label == RotationStrings.quadra,
          ),
          findsOneWidget,
        );
        expect(find.bySemanticsLabel(RotationStrings.rotacoes), findsOneWidget);
        expect(
          find.byWidgetPredicate(
            (w) =>
                w is Semantics &&
                w.properties.label == RotationStrings.rotAria(1, 62),
          ),
          findsOneWidget,
        );
      },
    );
  });
}
