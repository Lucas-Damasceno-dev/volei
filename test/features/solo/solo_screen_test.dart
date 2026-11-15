import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:volei/app/theme.dart';
import 'package:volei/features/solo/solo.dart';

Widget _buildTestApp({
  VoleiColors colors = VoleiColors.night,
  VoidCallback? onBack,
  VoidCallback? onStartSession,
}) {
  return ProviderScope(
    child: MaterialApp(
      theme: buildTheme(colors),
      home: Scaffold(
        body: SoloScreen(onBack: onBack, onStartSession: onStartSession),
      ),
    ),
  );
}

void _setViewport(WidgetTester tester) {
  tester.view.physicalSize = const Size(390 * 3, 844 * 3);
  tester.view.devicePixelRatio = 3.0;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
}

void main() {
  group('SoloScreen', () {
    testWidgets('renderiza tela inicial com todos os elementos do protótipo', (
      tester,
    ) async {
      _setViewport(tester);

      await tester.pumpWidget(_buildTestApp());
      await tester.pumpAndSettle();

      // Cabeçalho
      expect(find.text(SoloStrings.kicker), findsOneWidget);
      expect(find.text(SoloStrings.title), findsOneWidget);
      expect(find.bySemanticsLabel(SoloStrings.back), findsOneWidget);

      // Seção Onde
      expect(find.text(SoloStrings.sectionWhere), findsOneWidget);
      expect(find.text(SoloStrings.placeHome), findsOneWidget);
      expect(find.text(SoloStrings.placeWall), findsOneWidget);
      expect(find.text(SoloStrings.placeSquare), findsOneWidget);
      expect(find.text(SoloStrings.placeCourt), findsOneWidget);

      // Seção Equipamento
      expect(find.text(SoloStrings.sectionGear), findsOneWidget);
      expect(find.text('✓ ${SoloStrings.gearBall}'), findsOneWidget);
      expect(find.text('✓ ${SoloStrings.gearWall}'), findsOneWidget);
      expect(find.text(SoloStrings.gearElastic), findsOneWidget);
      expect(find.text(SoloStrings.gearRope), findsOneWidget);
      expect(find.text(SoloStrings.gearChair), findsOneWidget);
      expect(find.text(SoloStrings.gearNone), findsOneWidget);

      // Seção Objetivo
      expect(find.text(SoloStrings.sectionGoal), findsOneWidget);
      expect(find.text(SoloStrings.goalFundamentals), findsOneWidget);
      expect(find.text(SoloStrings.goalJump), findsOneWidget);
      expect(find.text(SoloStrings.goalPhysical), findsOneWidget);
      expect(find.text(SoloStrings.goalPrevention), findsOneWidget);

      // Tempo e Modo Apartamento
      expect(find.text('10 min'), findsOneWidget);
      expect(find.text('20 min'), findsOneWidget);
      expect(find.text('30 min'), findsOneWidget);
      expect(find.text(SoloStrings.apartmentMode), findsOneWidget);
      expect(find.text(SoloStrings.apartmentModeDesc), findsNothing);

      // Seção Sua Sessão
      expect(find.text(SoloStrings.sectionSession), findsOneWidget);
      expect(find.text(SoloStrings.sessionTitleFundamentals), findsOneWidget);
      expect(find.text("17'"), findsOneWidget);
      expect(find.text('Mobilidade de ombro e quadril'), findsOneWidget);
      expect(find.text('Manchete na parede'), findsOneWidget);
      expect(find.text('Toque na parede'), findsOneWidget);
      expect(find.text('Alongamento final'), findsOneWidget);
      expect(find.text(SoloStrings.startSession), findsOneWidget);

      // Recorde
      expect(find.text(SoloStrings.recordReps), findsOneWidget);
      expect(find.text(SoloStrings.recordDesc), findsOneWidget);
    });

    testWidgets(
      'interações com filtros atualizam o plano e a sessão dinamicamente',
      (tester) async {
        _setViewport(tester);

        await tester.pumpWidget(_buildTestApp());
        await tester.pumpAndSettle();

        // Trocar tempo para 10 min
        await tester.tap(find.text('10 min'));
        await tester.pumpAndSettle();
        expect(find.text("7'"), findsOneWidget);
        expect(find.text('Manchete na parede'), findsNothing);

        // Trocar objetivo para Salto e explosão
        await tester.tap(find.text(SoloStrings.goalJump));
        await tester.pumpAndSettle();
        expect(find.text(SoloStrings.sessionTitleJump), findsOneWidget);

        // Trocar tempo para 20 min
        await tester.tap(find.text('20 min'));
        await tester.pumpAndSettle();
        expect(find.text('Passada de ataque sem bola'), findsOneWidget);

        // Ativar Modo Apartamento
        await tester.tap(find.text(SoloStrings.apartmentMode));
        await tester.pumpAndSettle();
        expect(find.text(SoloStrings.apartmentModeDesc), findsOneWidget);

        // Passada e saltos são filtrados no modo apartamento
        expect(find.text('Agachamento com salto'), findsNothing);
      },
    );

    testWidgets('botão começar e voltar disparam callbacks corretamente', (
      tester,
    ) async {
      _setViewport(tester);

      var backCalled = false;
      var startCalled = false;

      await tester.pumpWidget(
        _buildTestApp(
          onBack: () => backCalled = true,
          onStartSession: () => startCalled = true,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.bySemanticsLabel(SoloStrings.back));
      await tester.pumpAndSettle();
      expect(backCalled, isTrue);

      await tester.ensureVisible(find.text(SoloStrings.startSession));
      await tester.tap(find.text(SoloStrings.startSession));
      await tester.pumpAndSettle();
      expect(startCalled, isTrue);
    });

    testWidgets(
      'renderiza perfeitamente no Modo Sol (tema claro de alto contraste)',
      (tester) async {
        _setViewport(tester);

        await tester.pumpWidget(_buildTestApp(colors: VoleiColors.sun));
        await tester.pumpAndSettle();

        expect(find.text(SoloStrings.title), findsOneWidget);
        expect(find.text(SoloStrings.sectionSession), findsOneWidget);
        expect(find.text(SoloStrings.startSession), findsOneWidget);
        expect(find.text(SoloStrings.recordReps), findsOneWidget);
      },
    );

    testWidgets('alvos de toque possuem dimensões acessíveis (≥ 44 px)', (
      tester,
    ) async {
      _setViewport(tester);

      await tester.pumpWidget(_buildTestApp());
      await tester.pumpAndSettle();

      // Botão voltar
      final backButton = tester.getSize(
        find.bySemanticsLabel(SoloStrings.back),
      );
      expect(backButton.width, greaterThanOrEqualTo(44.0));
      expect(backButton.height, greaterThanOrEqualTo(44.0));

      // Chips de Onde
      final homeChip = tester.getSize(
        find.ancestor(
          of: find.text(SoloStrings.placeHome),
          matching: find.byType(InkWell),
        ),
      );
      expect(homeChip.height, greaterThanOrEqualTo(44.0));

      // Chips de Equipamento
      final ballChip = tester.getSize(
        find.ancestor(
          of: find.text('✓ ${SoloStrings.gearBall}'),
          matching: find.byType(InkWell),
        ),
      );
      expect(ballChip.height, greaterThanOrEqualTo(44.0));

      // Cards de Objetivo
      final goalCard = tester.getSize(
        find.ancestor(
          of: find.text(SoloStrings.goalFundamentals),
          matching: find.byType(InkWell),
        ),
      );
      expect(goalCard.height, greaterThanOrEqualTo(44.0));

      // Botão Modo Apartamento
      final quietButton = tester.getSize(
        find.ancestor(
          of: find.text(SoloStrings.apartmentMode),
          matching: find.byType(InkWell),
        ),
      );
      expect(quietButton.height, greaterThanOrEqualTo(44.0));

      // Botão Começar
      final startButton = tester.getSize(
        find.ancestor(
          of: find.text(SoloStrings.startSession),
          matching: find.byType(InkWell),
        ),
      );
      expect(startButton.height, greaterThanOrEqualTo(44.0));
    });
  });
}
