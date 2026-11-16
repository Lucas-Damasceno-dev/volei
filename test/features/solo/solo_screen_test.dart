import '../../helpers/l10n.dart';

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
      locale: testLocale,
      localizationsDelegates: testDelegates,
      supportedLocales: testSupportedLocales,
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
      expect(find.text(ptL10n.soloKicker), findsOneWidget);
      expect(find.text(ptL10n.soloTitle), findsOneWidget);
      expect(find.bySemanticsLabel(ptL10n.soloBack), findsOneWidget);

      // Seção Onde
      expect(find.text(ptL10n.soloSectionWhere), findsOneWidget);
      expect(find.text(ptL10n.soloPlaceHome), findsOneWidget);
      expect(find.text(ptL10n.soloPlaceWall), findsOneWidget);
      expect(find.text(ptL10n.soloPlaceSquare), findsOneWidget);
      expect(find.text(ptL10n.soloPlaceCourt), findsOneWidget);

      // Seção Equipamento
      expect(find.text(ptL10n.soloSectionGear), findsOneWidget);
      expect(find.text('✓ ${ptL10n.soloGearBall}'), findsOneWidget);
      expect(find.text('✓ ${ptL10n.soloGearWall}'), findsOneWidget);
      expect(find.text(ptL10n.soloGearElastic), findsOneWidget);
      expect(find.text(ptL10n.soloGearRope), findsOneWidget);
      expect(find.text(ptL10n.soloGearChair), findsOneWidget);
      expect(find.text(ptL10n.soloGearNone), findsOneWidget);

      // Seção Objetivo
      expect(find.text(ptL10n.soloSectionGoal), findsOneWidget);
      expect(find.text(ptL10n.soloGoalFundamentals), findsOneWidget);
      expect(find.text(ptL10n.soloGoalJump), findsOneWidget);
      expect(find.text(ptL10n.soloGoalPhysical), findsOneWidget);
      expect(find.text(ptL10n.soloGoalPrevention), findsOneWidget);

      // Tempo e Modo Apartamento
      expect(find.text('10 min'), findsOneWidget);
      expect(find.text('20 min'), findsOneWidget);
      expect(find.text('30 min'), findsOneWidget);
      expect(find.text(ptL10n.soloApartmentMode), findsOneWidget);
      expect(find.text(ptL10n.soloApartmentModeDesc), findsNothing);

      // Seção Sua Sessão
      expect(find.text(ptL10n.soloSectionSession), findsOneWidget);
      expect(find.text(ptL10n.soloSessionTitleFundamentals), findsOneWidget);
      expect(find.text("17'"), findsOneWidget);
      expect(find.text('Mobilidade de ombro e quadril'), findsOneWidget);
      expect(find.text('Manchete na parede'), findsOneWidget);
      expect(find.text('Toque na parede'), findsOneWidget);
      expect(find.text('Alongamento final'), findsOneWidget);
      expect(find.text(ptL10n.soloStartSession), findsOneWidget);

      // Recorde
      expect(find.text(ptL10n.soloRecordReps), findsOneWidget);
      expect(find.text(ptL10n.soloRecordDesc), findsOneWidget);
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
        await tester.tap(find.text(ptL10n.soloGoalJump));
        await tester.pumpAndSettle();
        expect(find.text(ptL10n.soloSessionTitleJump), findsOneWidget);

        // Trocar tempo para 20 min
        await tester.tap(find.text('20 min'));
        await tester.pumpAndSettle();
        expect(find.text('Passada de ataque sem bola'), findsOneWidget);

        // Ativar Modo Apartamento
        await tester.tap(find.text(ptL10n.soloApartmentMode));
        await tester.pumpAndSettle();
        expect(find.text(ptL10n.soloApartmentModeDesc), findsOneWidget);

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

      await tester.tap(find.bySemanticsLabel(ptL10n.soloBack));
      await tester.pumpAndSettle();
      expect(backCalled, isTrue);

      await tester.ensureVisible(find.text(ptL10n.soloStartSession));
      await tester.tap(find.text(ptL10n.soloStartSession));
      await tester.pumpAndSettle();
      expect(startCalled, isTrue);
    });

    testWidgets(
      'renderiza perfeitamente no Modo Sol (tema claro de alto contraste)',
      (tester) async {
        _setViewport(tester);

        await tester.pumpWidget(_buildTestApp(colors: VoleiColors.sun));
        await tester.pumpAndSettle();

        expect(find.text(ptL10n.soloTitle), findsOneWidget);
        expect(find.text(ptL10n.soloSectionSession), findsOneWidget);
        expect(find.text(ptL10n.soloStartSession), findsOneWidget);
        expect(find.text(ptL10n.soloRecordReps), findsOneWidget);
      },
    );

    testWidgets('alvos de toque possuem dimensões acessíveis (≥ 44 px)', (
      tester,
    ) async {
      _setViewport(tester);

      await tester.pumpWidget(_buildTestApp());
      await tester.pumpAndSettle();

      // Botão voltar
      final backButton = tester.getSize(find.bySemanticsLabel(ptL10n.soloBack));
      expect(backButton.width, greaterThanOrEqualTo(44.0));
      expect(backButton.height, greaterThanOrEqualTo(44.0));

      // Chips de Onde
      final homeChip = tester.getSize(
        find.ancestor(
          of: find.text(ptL10n.soloPlaceHome),
          matching: find.byType(InkWell),
        ),
      );
      expect(homeChip.height, greaterThanOrEqualTo(44.0));

      // Chips de Equipamento
      final ballChip = tester.getSize(
        find.ancestor(
          of: find.text('✓ ${ptL10n.soloGearBall}'),
          matching: find.byType(InkWell),
        ),
      );
      expect(ballChip.height, greaterThanOrEqualTo(44.0));

      // Cards de Objetivo
      final goalCard = tester.getSize(
        find.ancestor(
          of: find.text(ptL10n.soloGoalFundamentals),
          matching: find.byType(InkWell),
        ),
      );
      expect(goalCard.height, greaterThanOrEqualTo(44.0));

      // Botão Modo Apartamento
      final quietButton = tester.getSize(
        find.ancestor(
          of: find.text(ptL10n.soloApartmentMode),
          matching: find.byType(InkWell),
        ),
      );
      expect(quietButton.height, greaterThanOrEqualTo(44.0));

      // Botão Começar
      final startButton = tester.getSize(
        find.ancestor(
          of: find.text(ptL10n.soloStartSession),
          matching: find.byType(InkWell),
        ),
      );
      expect(startButton.height, greaterThanOrEqualTo(44.0));
    });
  });
}
