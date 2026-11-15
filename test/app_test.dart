import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:volei/app/theme.dart';
import 'package:volei/app/theme_mode.dart';
import 'package:volei/features/draw/strings.dart';
import 'package:volei/features/queue/strings.dart';
import 'package:volei/features/rotation/strings.dart';
import 'package:volei/main.dart';

Future<ProviderContainer> pumpApp(WidgetTester tester) async {
  final container = ProviderContainer();
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: const MainApp(locale: Locale('pt')),
    ),
  );
  await tester.pumpAndSettle();
  return container;
}

void main() {
  testWidgets('app inicia na aba Início com a navegação inferior', (
    tester,
  ) async {
    await pumpApp(tester);
    expect(find.byType(MainApp), findsOneWidget);
    for (final label in ['Início', 'Turma', 'Jogo', 'Treinos', 'Stats']) {
      expect(find.text(label), findsWidgets);
    }
    expect(find.text('INÍCIO'), findsOneWidget);
  });

  testWidgets('tocar numa aba troca a tela', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('Turma'));
    await tester.pumpAndSettle();
    expect(find.text('TURMA'), findsOneWidget);
    await tester.tap(find.text('Stats'));
    await tester.pumpAndSettle();
    expect(find.text('STATS'), findsOneWidget);
  });

  testWidgets('Modo Sol troca os tokens de cor', (tester) async {
    final container = await pumpApp(tester);
    BuildContext ctx() => tester.element(find.text('INÍCIO'));
    expect(ctx().colors.bg, VoleiColors.night.bg);
    container.read(themePrefProvider.notifier).toggleSun();
    await tester.pumpAndSettle();
    expect(ctx().colors.bg, VoleiColors.sun.bg);
    expect(ctx().colors.borderWidth, 2);
  });

  testWidgets('na aba Turma, toca em Fila da pelada e abre a QueueScreen', (
    tester,
  ) async {
    await pumpApp(tester);
    await tester.tap(find.text('Turma'));
    await tester.pumpAndSettle();
    expect(find.text('TURMA'), findsOneWidget);

    final link = find.text('Fila da pelada');
    await tester.scrollUntilVisible(link, 200);
    await tester.tap(link);
    await tester.pumpAndSettle();

    expect(find.text(QueueStrings.kicker), findsOneWidget);
  });

  testWidgets('na aba Turma, toca em Montar times e abre a DrawScreen', (
    tester,
  ) async {
    await pumpApp(tester);
    await tester.tap(find.text('Turma'));
    await tester.pumpAndSettle();
    expect(find.text('TURMA'), findsOneWidget);

    final link = find.text('Montar times');
    await tester.scrollUntilVisible(link, 200);
    await tester.tap(link);
    await tester.pumpAndSettle();

    expect(find.text(DrawStrings.title), findsOneWidget);
  });

  testWidgets('na aba Jogo, toca em Rotação e abre a RotationScreen', (
    tester,
  ) async {
    await pumpApp(tester);
    await tester.tap(find.text('Jogo'));
    await tester.pumpAndSettle();
    expect(find.text('JOGO'), findsOneWidget);

    final link = find.text('Rotação');
    await tester.scrollUntilVisible(link, 200);
    await tester.tap(link);
    await tester.pumpAndSettle();

    expect(find.text(RotationStrings.semSobreposicao), findsOneWidget);
  });
}
