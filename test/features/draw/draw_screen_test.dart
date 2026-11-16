import '../../helpers/l10n.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:volei/app/theme.dart';
import 'package:volei/features/draw/draw.dart';

Widget _buildTestApp({
  VoleiColors colors = VoleiColors.night,
  bool autoTimers = false,
  VoidCallback? onBack,
  VoidCallback? onConfirm,
}) {
  return ProviderScope(
    overrides: [drawAutoTimersProvider.overrideWithValue(autoTimers)],
    child: MaterialApp(
      locale: testLocale,
      localizationsDelegates: testDelegates,
      supportedLocales: testSupportedLocales,
      theme: buildTheme(colors),
      home: Scaffold(
        body: DrawScreen(onBack: onBack, onConfirm: onConfirm),
      ),
    ),
  );
}

void main() {
  testWidgets('renderiza tela inicial de sorteio com elementos do protótipo', (
    tester,
  ) async {
    await tester.pumpWidget(_buildTestApp());
    await tester.pumpAndSettle();

    expect(find.text(ptL10n.drawTitle), findsOneWidget);
    expect(find.text(ptL10n.drawAppSubtitle), findsOneWidget);
    expect(find.text(ptL10n.drawRestart), findsOneWidget);
    expect(find.text(ptL10n.drawModeLiveDraw), findsOneWidget);
    expect(find.text(ptL10n.drawModeCaptains), findsOneWidget);

    expect(find.text(ptL10n.drawCodeTitle), findsOneWidget);
    expect(find.text('4F2A-91C3'), findsOneWidget);
    expect(find.text(ptL10n.drawNewCode), findsOneWidget);
    expect(find.text(ptL10n.drawBtnDrawLive), findsOneWidget);
    expect(find.text(ptL10n.drawExplanation), findsOneWidget);

    expect(find.text(ptL10n.drawTeamA), findsOneWidget);
    expect(find.text(ptL10n.drawTeamB), findsOneWidget);
    expect(find.text('0/6 · 0,0'), findsNWidgets(2));
    expect(find.text(ptL10n.drawPredictedBalance), findsOneWidget);
    expect(find.text('50%'), findsNWidgets(2));
  });

  testWidgets('tocar em Novo código gera um novo seed legível', (tester) async {
    await tester.pumpWidget(_buildTestApp());
    await tester.pumpAndSettle();

    expect(find.text('4F2A-91C3'), findsOneWidget);

    await tester.tap(find.text(ptL10n.drawNewCode));
    await tester.pumpAndSettle();

    expect(find.text('4F2A-91C3'), findsNothing);
  });

  testWidgets('sorteio ao vivo revela jogadores gradualmente até finalizar', (
    tester,
  ) async {
    await tester.pumpWidget(_buildTestApp(autoTimers: true));
    await tester.pumpAndSettle();

    await tester.tap(find.text(ptL10n.drawBtnDrawLive));
    await tester.pump();

    expect(find.text(ptL10n.drawBtnDrawing), findsOneWidget);

    // Avança os passos do timer de 300ms até revelar os 12 jogadores (12 * 300ms = 3600ms)
    await tester.pump(const Duration(milliseconds: 4000));
    await tester.pumpAndSettle();

    expect(find.text(ptL10n.drawBtnDrawAgain), findsOneWidget);
    expect(find.text(ptL10n.drawConfirmTeams), findsOneWidget);
    expect(find.textContaining('6/6', skipOffstage: false), findsWidgets);
  });

  testWidgets(
    'alternar para modo capitães exibe timer e jogadores disponíveis',
    (tester) async {
      await tester.pumpWidget(_buildTestApp());
      await tester.pumpAndSettle();

      await tester.tap(find.text(ptL10n.drawModeCaptains));
      await tester.pumpAndSettle();

      expect(find.text(ptL10n.drawCaptainsSetters), findsOneWidget);
      expect(find.text(ptL10n.drawSnakeOrderBadge), findsOneWidget);
      expect(find.text('Vez de BRUNO (Laranja)'), findsOneWidget);
      expect(find.text('0:20'), findsOneWidget);
      expect(find.text(ptL10n.drawAvailableTitle(10)), findsOneWidget);

      // Bruno e Gui começam alocados
      expect(find.text('1/6 · 4,1'), findsOneWidget);
      expect(find.text('1/6 · 3,7'), findsOneWidget);
    },
  );

  testWidgets('alternar tipo de capitães troca os líderes iniciais', (
    tester,
  ) async {
    await tester.pumpWidget(_buildTestApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text(ptL10n.drawModeCaptains));
    await tester.pumpAndSettle();

    expect(find.text(ptL10n.drawCaptainsSetters), findsOneWidget);

    await tester.tap(find.text(ptL10n.drawCaptainsSetters));
    await tester.pumpAndSettle();

    expect(find.text(ptL10n.drawCaptainsManual), findsOneWidget);
  });

  testWidgets('capitão escolhe jogador disponível e passa a vez', (
    tester,
  ) async {
    await tester.pumpWidget(_buildTestApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text(ptL10n.drawModeCaptains));
    await tester.pumpAndSettle();

    expect(find.text('Vez de BRUNO (Laranja)'), findsOneWidget);

    // Bruno escolhe Rafael
    await tester.tap(find.text('Rafael'));
    await tester.pumpAndSettle();

    // Vez agora é do Gui no time Azul
    expect(find.text('Vez de GUI (Azul)'), findsOneWidget);
    expect(find.text(ptL10n.drawAvailableTitle(9)), findsOneWidget);
  });

  testWidgets(
    'timer automático de 20s escolhe jogador de maior nota ao expirar',
    (tester) async {
      await tester.pumpWidget(_buildTestApp(autoTimers: true));
      await tester.pumpAndSettle();

      await tester.tap(find.text(ptL10n.drawModeCaptains));
      await tester.pumpAndSettle();

      expect(find.text('Vez de BRUNO (Laranja)'), findsOneWidget);

      // Avança 20 segundos para acionar o autoPick (Rafael tem nota 4.3, a mais alta disponível)
      await tester.pump(const Duration(seconds: 21));
      await tester.pumpAndSettle();

      // Vez deve ter mudado para Gui
      expect(find.text('Vez de GUI (Azul)'), findsOneWidget);
      expect(find.text(ptL10n.drawAvailableTitle(9)), findsOneWidget);
    },
  );

  testWidgets('recomeçar reinicia os times e o draft', (tester) async {
    await tester.pumpWidget(_buildTestApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text(ptL10n.drawModeCaptains));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Rafael'));
    await tester.pumpAndSettle();
    expect(find.text(ptL10n.drawAvailableTitle(9)), findsOneWidget);

    await tester.tap(find.text(ptL10n.drawRestart));
    await tester.pumpAndSettle();

    expect(find.text(ptL10n.drawAvailableTitle(10)), findsOneWidget);
    expect(find.text('Vez de BRUNO (Laranja)'), findsOneWidget);
  });

  testWidgets('renderiza perfeitamente no tema Modo Sol (sun)', (tester) async {
    await tester.pumpWidget(_buildTestApp(colors: VoleiColors.sun));
    await tester.pumpAndSettle();

    final BuildContext ctx = tester.element(find.text(ptL10n.drawTitle));
    expect(ctx.colors.bg, VoleiColors.sun.bg);
    expect(ctx.colors.borderWidth, 2);
    expect(find.text(ptL10n.drawTitle), findsOneWidget);
  });
}
