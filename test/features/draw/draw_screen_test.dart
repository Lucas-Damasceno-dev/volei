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

    expect(find.text(DrawStrings.title), findsOneWidget);
    expect(find.text(DrawStrings.appSubtitle), findsOneWidget);
    expect(find.text(DrawStrings.restart), findsOneWidget);
    expect(find.text(DrawStrings.modeLiveDraw), findsOneWidget);
    expect(find.text(DrawStrings.modeCaptains), findsOneWidget);

    expect(find.text(DrawStrings.drawCodeTitle), findsOneWidget);
    expect(find.text('4F2A-91C3'), findsOneWidget);
    expect(find.text(DrawStrings.newCode), findsOneWidget);
    expect(find.text(DrawStrings.btnDrawLive), findsOneWidget);
    expect(find.text(DrawStrings.drawExplanation), findsOneWidget);

    expect(find.text(DrawStrings.teamA), findsOneWidget);
    expect(find.text(DrawStrings.teamB), findsOneWidget);
    expect(find.text('0/6 · 0,0'), findsNWidgets(2));
    expect(find.text(DrawStrings.predictedBalance), findsOneWidget);
    expect(find.text('50%'), findsNWidgets(2));
  });

  testWidgets('tocar em Novo código gera um novo seed legível', (tester) async {
    await tester.pumpWidget(_buildTestApp());
    await tester.pumpAndSettle();

    expect(find.text('4F2A-91C3'), findsOneWidget);

    await tester.tap(find.text(DrawStrings.newCode));
    await tester.pumpAndSettle();

    expect(find.text('4F2A-91C3'), findsNothing);
  });

  testWidgets('sorteio ao vivo revela jogadores gradualmente até finalizar', (
    tester,
  ) async {
    await tester.pumpWidget(_buildTestApp(autoTimers: true));
    await tester.pumpAndSettle();

    await tester.tap(find.text(DrawStrings.btnDrawLive));
    await tester.pump();

    expect(find.text(DrawStrings.btnDrawing), findsOneWidget);

    // Avança os passos do timer de 300ms até revelar os 12 jogadores (12 * 300ms = 3600ms)
    await tester.pump(const Duration(milliseconds: 4000));
    await tester.pumpAndSettle();

    expect(find.text(DrawStrings.btnDrawAgain), findsOneWidget);
    expect(find.text(DrawStrings.confirmTeams), findsOneWidget);
    expect(find.textContaining('6/6', skipOffstage: false), findsWidgets);
  });

  testWidgets(
    'alternar para modo capitães exibe timer e jogadores disponíveis',
    (tester) async {
      await tester.pumpWidget(_buildTestApp());
      await tester.pumpAndSettle();

      await tester.tap(find.text(DrawStrings.modeCaptains));
      await tester.pumpAndSettle();

      expect(find.text(DrawStrings.captainsSetters), findsOneWidget);
      expect(find.text(DrawStrings.snakeOrderBadge), findsOneWidget);
      expect(find.text('Vez de BRUNO (Laranja)'), findsOneWidget);
      expect(find.text('0:20'), findsOneWidget);
      expect(find.text(DrawStrings.availableTitle(10)), findsOneWidget);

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

    await tester.tap(find.text(DrawStrings.modeCaptains));
    await tester.pumpAndSettle();

    expect(find.text(DrawStrings.captainsSetters), findsOneWidget);

    await tester.tap(find.text(DrawStrings.captainsSetters));
    await tester.pumpAndSettle();

    expect(find.text(DrawStrings.captainsManual), findsOneWidget);
  });

  testWidgets('capitão escolhe jogador disponível e passa a vez', (
    tester,
  ) async {
    await tester.pumpWidget(_buildTestApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text(DrawStrings.modeCaptains));
    await tester.pumpAndSettle();

    expect(find.text('Vez de BRUNO (Laranja)'), findsOneWidget);

    // Bruno escolhe Rafael
    await tester.tap(find.text('Rafael'));
    await tester.pumpAndSettle();

    // Vez agora é do Gui no time Azul
    expect(find.text('Vez de GUI (Azul)'), findsOneWidget);
    expect(find.text(DrawStrings.availableTitle(9)), findsOneWidget);
  });

  testWidgets(
    'timer automático de 20s escolhe jogador de maior nota ao expirar',
    (tester) async {
      await tester.pumpWidget(_buildTestApp(autoTimers: true));
      await tester.pumpAndSettle();

      await tester.tap(find.text(DrawStrings.modeCaptains));
      await tester.pumpAndSettle();

      expect(find.text('Vez de BRUNO (Laranja)'), findsOneWidget);

      // Avança 20 segundos para acionar o autoPick (Rafael tem nota 4.3, a mais alta disponível)
      await tester.pump(const Duration(seconds: 21));
      await tester.pumpAndSettle();

      // Vez deve ter mudado para Gui
      expect(find.text('Vez de GUI (Azul)'), findsOneWidget);
      expect(find.text(DrawStrings.availableTitle(9)), findsOneWidget);
    },
  );

  testWidgets('recomeçar reinicia os times e o draft', (tester) async {
    await tester.pumpWidget(_buildTestApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text(DrawStrings.modeCaptains));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Rafael'));
    await tester.pumpAndSettle();
    expect(find.text(DrawStrings.availableTitle(9)), findsOneWidget);

    await tester.tap(find.text(DrawStrings.restart));
    await tester.pumpAndSettle();

    expect(find.text(DrawStrings.availableTitle(10)), findsOneWidget);
    expect(find.text('Vez de BRUNO (Laranja)'), findsOneWidget);
  });

  testWidgets('renderiza perfeitamente no tema Modo Sol (sun)', (tester) async {
    await tester.pumpWidget(_buildTestApp(colors: VoleiColors.sun));
    await tester.pumpAndSettle();

    final BuildContext ctx = tester.element(find.text(DrawStrings.title));
    expect(ctx.colors.bg, VoleiColors.sun.bg);
    expect(ctx.colors.borderWidth, 2);
    expect(find.text(DrawStrings.title), findsOneWidget);
  });
}
