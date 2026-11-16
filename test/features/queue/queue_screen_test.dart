import '../../helpers/l10n.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:volei/app/theme.dart';
import 'package:volei/features/queue/queue.dart';

Widget createTestApp({VoleiColors colors = VoleiColors.night, Widget? home}) {
  return ProviderScope(
    child: MaterialApp(
      locale: testLocale,
      localizationsDelegates: testDelegates,
      supportedLocales: testSupportedLocales,
      theme: buildTheme(colors),
      home: home ?? const Scaffold(body: QueueScreen()),
    ),
  );
}

void main() {
  group('QueueScreen', () {
    testWidgets('renderiza estado inicial com times, fila e histórico vazio', (
      tester,
    ) async {
      await tester.pumpWidget(createTestApp());
      await tester.pumpAndSettle();

      // Cabeçalho e regras
      expect(find.text('PELADA DE QUINTA · 4 TIMES DE 6'), findsOneWidget);
      expect(find.text('FILA'), findsWidgets); // Título e seção de fila
      expect(find.text('Reiniciar'), findsOneWidget);
      expect(find.text('QUEM GANHA FICA'), findsWidgets);
      expect(find.text('2 VITÓRIAS SEGUIDAS → DESCANSA'), findsOneWidget);
      expect(find.text('JOGO ATÉ 15'), findsOneWidget);

      // Em quadra (Jogo 1: Laranja × Azul)
      expect(find.text('EM QUADRA · JOGO 1'), findsOneWidget);
      expect(find.text('Laranja'), findsWidgets);
      expect(find.text('Azul'), findsWidgets);
      expect(find.text('sem sequência'), findsNWidgets(2));
      expect(find.text('Laranja venceu'), findsOneWidget);
      expect(find.text('Azul venceu'), findsOneWidget);

      // Fila de espera (C = Verde, D = Roxo)
      expect(find.text('Verde'), findsOneWidget);
      expect(find.text('Roxo'), findsOneWidget);
      expect(find.text('próximo'), findsOneWidget);

      // Sem campeão descansando inicialmente
      expect(find.text('DESCANSANDO · CAMPEÃO'), findsNothing);

      // Histórico vazio com placeholder
      expect(find.text('HISTÓRICO'), findsOneWidget);
      expect(
        find.text('Toque em quem venceu para avançar a fila'),
        findsOneWidget,
      );
    });

    testWidgets('vitória da Laranja atualiza quadra, fila e histórico', (
      tester,
    ) async {
      await tester.pumpWidget(createTestApp());
      await tester.pumpAndSettle();

      // Laranja vence o jogo 1 contra Azul
      await tester.tap(find.text('Laranja venceu'));
      await tester.pumpAndSettle();

      // Agora jogo 2: Laranja (1 vitória seguida) × Verde
      expect(find.text('EM QUADRA · JOGO 2'), findsOneWidget);
      expect(find.text('1 vitória seguida'), findsOneWidget);
      expect(find.text('sem sequência'), findsOneWidget); // Verde

      // Fila agora tem Roxo (próximo) e Azul (perdedor foi pro fim)
      expect(find.text('Roxo'), findsOneWidget);
      expect(find.text('Azul'), findsOneWidget);
      expect(find.text('próximo'), findsOneWidget);

      // Histórico registra jogo 1
      expect(find.text('Laranja venceu Azul'), findsOneWidget);
      expect(find.text('1'), findsWidgets);
    });

    testWidgets(
      'duas vitórias seguidas aciona descanso do campeão com tag DESCANSA',
      (tester) async {
        await tester.pumpWidget(createTestApp());
        await tester.pumpAndSettle();

        // Jogo 1: Laranja vence
        await tester.tap(find.text('Laranja venceu'));
        await tester.pumpAndSettle();

        // Jogo 2: Laranja vence de novo (2ª seguida)
        await tester.tap(find.text('Laranja venceu'));
        await tester.pumpAndSettle();

        // Agora Laranja descansa!
        expect(find.text('DESCANSANDO · CAMPEÃO'), findsOneWidget);
        expect(
          find.text(
            'Laranja enfrenta o vencedor deste jogo. A sequência zera quando voltar.',
          ),
          findsOneWidget,
        );

        // Jogo 3 entre os dois primeiros da fila: Roxo × Azul
        expect(find.text('EM QUADRA · JOGO 3'), findsOneWidget);
        expect(find.text('VALE VAGA CONTRA O CAMPEÃO'), findsOneWidget);
        expect(find.text('Roxo venceu'), findsOneWidget);
        expect(find.text('Azul venceu'), findsOneWidget);

        // Fila tem Verde
        expect(find.text('Verde'), findsOneWidget);

        // Histórico tem registro da 2ª seguida com tag DESCANSA
        expect(find.text('Laranja venceu Verde (2ª seguida)'), findsOneWidget);
        expect(find.text('DESCANSA'), findsOneWidget);
      },
    );

    testWidgets('desafiante vence jogo e enfrenta campeão descansando', (
      tester,
    ) async {
      await tester.pumpWidget(createTestApp());
      await tester.pumpAndSettle();

      // Laranja vence 2 seguidas
      await tester.tap(find.text('Laranja venceu'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Laranja venceu'));
      await tester.pumpAndSettle();

      // Jogo 3: Roxo vence Azul
      await tester.tap(find.text('Roxo venceu'));
      await tester.pumpAndSettle();

      // Agora Jogo 4: Laranja (campeão) × Roxo (desafiante vencedor)
      expect(find.text('EM QUADRA · JOGO 4'), findsOneWidget);
      expect(find.text('QUEM GANHA FICA'), findsWidgets);
      expect(find.text('DESCANSANDO · CAMPEÃO'), findsNothing);

      // Histórico registra jogo 3
      expect(find.text('Roxo venceu Azul'), findsOneWidget);
    });

    testWidgets('botão Reiniciar restaura estado inicial da fila', (
      tester,
    ) async {
      await tester.pumpWidget(createTestApp());
      await tester.pumpAndSettle();

      // Avança a fila com uma vitória
      await tester.tap(find.text('Laranja venceu'));
      await tester.pumpAndSettle();
      expect(find.text('EM QUADRA · JOGO 2'), findsOneWidget);

      // Toca em Reiniciar
      await tester.tap(find.text('Reiniciar'));
      await tester.pumpAndSettle();

      // Volta ao jogo 1
      expect(find.text('EM QUADRA · JOGO 1'), findsOneWidget);
      expect(
        find.text('Toque em quem venceu para avançar a fila'),
        findsOneWidget,
      );
      expect(find.text('DESCANSANDO · CAMPEÃO'), findsNothing);
    });

    testWidgets('renderiza no Modo Sol sem quebrar', (tester) async {
      await tester.pumpWidget(createTestApp(colors: VoleiColors.sun));
      await tester.pumpAndSettle();

      expect(find.text('PELADA DE QUINTA · 4 TIMES DE 6'), findsOneWidget);
      expect(find.text('EM QUADRA · JOGO 1'), findsOneWidget);
      expect(find.text('Laranja venceu'), findsOneWidget);
    });

    testWidgets('botão voltar realiza pop quando há tela anterior', (
      tester,
    ) async {
      await tester.pumpWidget(
        createTestApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: ElevatedButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const Scaffold(body: QueueScreen()),
                    ),
                  );
                },
                child: const Text('Abrir Fila'),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Abrir Fila'));
      await tester.pumpAndSettle();
      expect(find.byType(QueueScreen), findsOneWidget);

      await tester.tap(find.bySemanticsLabel('Voltar'));
      await tester.pumpAndSettle();
      expect(find.byType(QueueScreen), findsNothing);
    });
  });
}
