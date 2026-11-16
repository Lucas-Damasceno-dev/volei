import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:volei/app/theme.dart';
import 'package:volei/app/theme_mode.dart';
import 'package:volei/features/scout/scout.dart';

import '../../helpers/l10n.dart';

Widget _buildTestApp({
  VoleiColors colors = VoleiColors.night,
  VoidCallback? onExit,
  VoidCallback? onRotation,
  VoidCallback? onManage,
}) {
  return ProviderScope(
    child: MaterialApp(
      locale: testLocale,
      localizationsDelegates: testDelegates,
      supportedLocales: testSupportedLocales,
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
      expect(find.text(ptL10n.scoutSunButton), findsOneWidget);
      expect(find.text(ptL10n.scoutManageButton), findsOneWidget);

      // Placar
      expect(find.text(ptL10n.scoutTeamA), findsOneWidget);
      expect(find.text(ptL10n.scoutTeamB), findsOneWidget);
      expect(
        tester.widget<Text>(find.byKey(const Key('home-score'))).data,
        '11',
      );
      expect(
        tester.widget<Text>(find.byKey(const Key('away-score'))).data,
        '9',
      );
      expect(find.text(ptL10n.scoutServingBadge), findsOneWidget);

      // Modos
      expect(find.text(ptL10n.scoutModeQuick), findsOneWidget);
      expect(find.text(ptL10n.scoutModeFull), findsOneWidget);

      // Rali atual
      expect(find.text(ptL10n.scoutRallyBadge), findsOneWidget);
      expect(find.text(ptL10n.scoutOppServe), findsOneWidget);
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
      expect(find.text(ptL10n.scoutHelperNote), findsOneWidget);

      // 4 botões de ação
      expect(find.text(ptL10n.scoutOurPoint), findsOneWidget);
      expect(find.text(ptL10n.scoutOppError), findsOneWidget);
      expect(find.text(ptL10n.scoutOurError), findsOneWidget);
      expect(find.text(ptL10n.scoutOppPoint), findsOneWidget);

      // Últimos ralis
      expect(find.text(ptL10n.scoutRecentRalliesTitle), findsOneWidget);
      expect(find.text(ptL10n.scoutUndo), findsOneWidget);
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
          locale: testLocale,
          localizationsDelegates: testDelegates,
          supportedLocales: testSupportedLocales,
          theme: buildTheme(VoleiColors.night),
          home: const Scaffold(body: ScoutScreen()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(container.read(themePrefProvider), ThemePref.night);
    await tester.tap(find.text(ptL10n.scoutSunButton));
    await tester.pumpAndSettle();
    expect(container.read(themePrefProvider), ThemePref.sun);

    await tester.tap(find.text(ptL10n.scoutSunButton));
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

    await tester.tap(find.text(ptL10n.scoutModeQuick));
    await tester.pumpAndSettle();

    expect(find.text(ptL10n.scoutRallyBadge), findsNothing);
    expect(find.text('Saq'), findsNothing);
    expect(find.text('#'), findsNothing);
    expect(find.text(ptL10n.scoutHelperNote), findsNothing);

    // Jogadores e botões continuam visíveis
    expect(find.text('Bruno'), findsOneWidget);
    expect(find.text(ptL10n.scoutOurPoint), findsOneWidget);
  });

  testWidgets('toque em PONTO NOSSO incrementa placar da casa', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_buildTestApp());
    await tester.pumpAndSettle();

    expect(tester.widget<Text>(find.byKey(const Key('home-score'))).data, '11');

    await tester.tap(find.text(ptL10n.scoutOurPoint));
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
    await tester.tap(find.text(ptL10n.scoutOurError));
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

    await tester.tap(find.text(ptL10n.scoutOurPoint));
    await tester.pumpAndSettle();

    expect(tester.widget<Text>(find.byKey(const Key('home-score'))).data, '12');

    await tester.ensureVisible(find.text(ptL10n.scoutUndo));
    await tester.pumpAndSettle();
    await tester.tap(find.text(ptL10n.scoutUndo));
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

    await tester.tap(find.text(ptL10n.scoutManageButton));
    expect(manageCalled, isTrue);
  });

  testWidgets('funciona no Modo Sol (alto contraste)', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_buildTestApp(colors: VoleiColors.sun));
    await tester.pumpAndSettle();

    expect(find.text(ptL10n.scoutTeamA), findsOneWidget);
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
          .getSize(find.widgetWithText(InkWell, ptL10n.scoutSunButton))
          .height,
      greaterThanOrEqualTo(44),
    );
    expect(
      tester
          .getSize(find.widgetWithText(InkWell, ptL10n.scoutManageButton))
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
      tester.getSize(find.widgetWithText(InkWell, ptL10n.scoutOurPoint)).height,
      greaterThanOrEqualTo(44),
    );
    expect(
      tester.getSize(find.widgetWithText(InkWell, ptL10n.scoutOppError)).height,
      greaterThanOrEqualTo(44),
    );
    expect(
      tester.getSize(find.widgetWithText(InkWell, ptL10n.scoutOurError)).height,
      greaterThanOrEqualTo(44),
    );
    expect(
      tester.getSize(find.widgetWithText(InkWell, ptL10n.scoutOppPoint)).height,
      greaterThanOrEqualTo(44),
    );
  });
}
