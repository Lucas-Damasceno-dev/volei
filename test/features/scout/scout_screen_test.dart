import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:volei/app/theme.dart';
import 'package:volei/app/theme_mode.dart';
import 'package:volei/features/scout/scout.dart';

Widget _buildTestApp({
  VoleiColors colors = VoleiColors.night,
  VoidCallback? onExit,
  VoidCallback? onRotation,
  VoidCallback? onManage,
}) {
  return ProviderScope(
    child: MaterialApp(
      theme: buildTheme(colors),
      home: Scaffold(
        body: ScoutScreen(
          onExit: onExit,
          onRotation: onRotation,
          onManage: onManage,
        ),
      ),
    ),
  );
}

void main() {
  testWidgets(
    'renderiza tela inicial de scout com todos os elementos do protótipo',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(_buildTestApp());
      await tester.pumpAndSettle();

      // Cabeçalho
      expect(find.byIcon(Icons.close), findsOneWidget);
      expect(find.textContaining('SET 3 · SETS 1–1 ·'), findsOneWidget);
      expect(find.text('R3 ›'), findsOneWidget);
      expect(find.text(ScoutStrings.sunButton), findsOneWidget);
      expect(find.text(ScoutStrings.manageButton), findsOneWidget);

      // Placar
      expect(find.text(ScoutStrings.teamA), findsOneWidget);
      expect(find.text(ScoutStrings.teamB), findsOneWidget);
      expect(
        tester.widget<Text>(find.byKey(const Key('home-score'))).data,
        '11',
      );
      expect(
        tester.widget<Text>(find.byKey(const Key('away-score'))).data,
        '9',
      );
      expect(find.text(ScoutStrings.servingBadge), findsOneWidget);

      // Modos
      expect(find.text(ScoutStrings.modeQuick), findsOneWidget);
      expect(find.text(ScoutStrings.modeFull), findsOneWidget);

      // Rali atual
      expect(find.text(ScoutStrings.rallyBadge), findsOneWidget);
      expect(find.text(ScoutStrings.oppServe), findsOneWidget);
      expect(find.text('→ Recepção?'), findsOneWidget);

      // Fundamentos (6)
      expect(find.text('Saq'), findsOneWidget);
      expect(find.text('Rec'), findsOneWidget);
      expect(find.text('Lev'), findsOneWidget);
      expect(find.text('Ata'), findsOneWidget);
      expect(find.text('Blo'), findsOneWidget);
      expect(find.text('Def'), findsOneWidget);

      // Jogadores (6)
      expect(find.text('Bruno'), findsOneWidget);
      expect(find.text('Diego'), findsOneWidget);
      expect(find.text('Caio'), findsOneWidget);
      expect(find.text('Rafael'), findsOneWidget);
      expect(find.text('Edu'), findsOneWidget);
      expect(find.text('Fábio'), findsOneWidget);

      // Qualidades (5)
      expect(find.text('#'), findsOneWidget);
      expect(find.text('+'), findsOneWidget);
      expect(find.text('!'), findsOneWidget);
      expect(find.text('-'), findsOneWidget);
      expect(find.text('='), findsOneWidget);

      // Nota explicativa
      expect(find.text(ScoutStrings.helperNote), findsOneWidget);

      // 4 botões de ação
      expect(find.text(ScoutStrings.ourPoint), findsOneWidget);
      expect(find.text(ScoutStrings.oppError), findsOneWidget);
      expect(find.text(ScoutStrings.ourError), findsOneWidget);
      expect(find.text(ScoutStrings.oppPoint), findsOneWidget);

      // Últimos ralis
      expect(find.text(ScoutStrings.recentRalliesTitle), findsOneWidget);
      expect(find.text(ScoutStrings.undo), findsOneWidget);
      expect(find.text('11–9'), findsOneWidget);
    },
  );

  testWidgets('alternar tema com botão SOL', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final container = ProviderContainer();
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: buildTheme(VoleiColors.night),
          home: const Scaffold(body: ScoutScreen()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(container.read(themePrefProvider), ThemePref.night);
    await tester.tap(find.text(ScoutStrings.sunButton));
    await tester.pumpAndSettle();
    expect(container.read(themePrefProvider), ThemePref.sun);

    await tester.tap(find.text(ScoutStrings.sunButton));
    await tester.pumpAndSettle();
    expect(container.read(themePrefProvider), ThemePref.night);
  });

  testWidgets('modo Rápido oculta cadeia, fundamentos e qualidades', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_buildTestApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text(ScoutStrings.modeQuick));
    await tester.pumpAndSettle();

    expect(find.text(ScoutStrings.rallyBadge), findsNothing);
    expect(find.text('Saq'), findsNothing);
    expect(find.text('#'), findsNothing);
    expect(find.text(ScoutStrings.helperNote), findsNothing);

    // Jogadores e botões continuam visíveis
    expect(find.text('Bruno'), findsOneWidget);
    expect(find.text(ScoutStrings.ourPoint), findsOneWidget);
  });

  testWidgets('toque em PONTO NOSSO incrementa placar da casa', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_buildTestApp());
    await tester.pumpAndSettle();

    expect(tester.widget<Text>(find.byKey(const Key('home-score'))).data, '11');

    await tester.tap(find.text(ScoutStrings.ourPoint));
    await tester.pumpAndSettle();

    expect(tester.widget<Text>(find.byKey(const Key('home-score'))).data, '12');
  });

  testWidgets('toque em ERRO NOSSO abre seletor e escolhe tipo de erro', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_buildTestApp());
    await tester.pumpAndSettle();

    expect(find.text('Rede'), findsNothing);
    await tester.tap(find.text(ScoutStrings.ourError));
    await tester.pumpAndSettle();

    expect(find.text('Rede'), findsOneWidget);
    await tester.ensureVisible(find.text('Rede'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Rede'));
    await tester.pumpAndSettle();

    expect(find.text('Rede'), findsNothing);
    expect(find.text('erro nosso: rede (Edu)'), findsOneWidget);
  });

  testWidgets('botão DESFAZER restaura o placar', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_buildTestApp());
    await tester.pumpAndSettle();

    expect(tester.widget<Text>(find.byKey(const Key('home-score'))).data, '11');

    await tester.tap(find.text(ScoutStrings.ourPoint));
    await tester.pumpAndSettle();

    expect(tester.widget<Text>(find.byKey(const Key('home-score'))).data, '12');

    await tester.ensureVisible(find.text(ScoutStrings.undo));
    await tester.pumpAndSettle();
    await tester.tap(find.text(ScoutStrings.undo));
    await tester.pumpAndSettle();

    expect(tester.widget<Text>(find.byKey(const Key('home-score'))).data, '11');
  });

  testWidgets('callbacks opcionais onExit, onRotation e onManage disparam', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    var exitCalled = false;
    var rotationCalled = false;
    var manageCalled = false;

    await tester.pumpWidget(
      _buildTestApp(
        onExit: () => exitCalled = true,
        onRotation: () => rotationCalled = true,
        onManage: () => manageCalled = true,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.close));
    expect(exitCalled, isTrue);

    await tester.tap(find.text('R3 ›'));
    expect(rotationCalled, isTrue);

    await tester.tap(find.text(ScoutStrings.manageButton));
    expect(manageCalled, isTrue);
  });

  testWidgets('funciona no Modo Sol (alto contraste)', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_buildTestApp(colors: VoleiColors.sun));
    await tester.pumpAndSettle();

    expect(find.text(ScoutStrings.teamA), findsOneWidget);
    expect(tester.widget<Text>(find.byKey(const Key('home-score'))).data, '11');
  });

  testWidgets('todos os alvos de toque interativos têm dimensão >= 44 px', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_buildTestApp());
    await tester.pumpAndSettle();

    // Botões do cabeçalho
    expect(
      tester.getSize(find.byIcon(Icons.close)).width,
      greaterThanOrEqualTo(22),
    );
    expect(
      tester
          .getSize(find.widgetWithText(InkWell, ScoutStrings.sunButton))
          .height,
      greaterThanOrEqualTo(44),
    );
    expect(
      tester
          .getSize(find.widgetWithText(InkWell, ScoutStrings.manageButton))
          .height,
      greaterThanOrEqualTo(44),
    );

    // Botões de fundamentos
    expect(
      tester.getSize(find.widgetWithText(InkWell, 'Saq')).height,
      greaterThanOrEqualTo(44),
    );

    // Botões de jogadores
    expect(
      tester.getSize(find.widgetWithText(InkWell, 'Bruno')).height,
      greaterThanOrEqualTo(44),
    );

    // Botões de ação
    expect(
      tester
          .getSize(find.widgetWithText(InkWell, ScoutStrings.ourPoint))
          .height,
      greaterThanOrEqualTo(44),
    );
    expect(
      tester
          .getSize(find.widgetWithText(InkWell, ScoutStrings.oppError))
          .height,
      greaterThanOrEqualTo(44),
    );
    expect(
      tester
          .getSize(find.widgetWithText(InkWell, ScoutStrings.ourError))
          .height,
      greaterThanOrEqualTo(44),
    );
    expect(
      tester
          .getSize(find.widgetWithText(InkWell, ScoutStrings.oppPoint))
          .height,
      greaterThanOrEqualTo(44),
    );
  });
}
