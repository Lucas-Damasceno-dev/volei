import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:volei/app/theme.dart';
import 'package:volei/features/match_admin/match_admin.dart';

Widget createTestApp({
  VoleiColors colors = VoleiColors.night,
  Widget? home,
  VoidCallback? onBack,
  ValueChanged<String>? onEndMatch,
}) {
  return ProviderScope(
    child: MaterialApp(
      theme: buildTheme(colors),
      home:
          home ??
          Scaffold(
            body: MatchAdminScreen(onBack: onBack, onEndMatch: onEndMatch),
          ),
    ),
  );
}

void main() {
  group('MatchAdminScreen', () {
    testWidgets(
      'renderiza estado inicial com placar 11-7, status AO VIVO e 4 ações',
      (tester) async {
        await tester.pumpWidget(createTestApp());
        await tester.pumpAndSettle();

        // Header
        expect(find.text(MatchAdminStrings.kicker), findsOneWidget);
        expect(find.text(MatchAdminStrings.title), findsOneWidget);
        expect(find.text(MatchAdminStrings.statusLive), findsOneWidget);
        expect(
          find.bySemanticsLabel(MatchAdminStrings.backLabel),
          findsOneWidget,
        );

        // Placar
        expect(find.text(MatchAdminStrings.teamHome), findsOneWidget);
        expect(find.text(MatchAdminStrings.teamAway), findsOneWidget);
        expect(find.text('10'), findsOneWidget);
        expect(find.text('8'), findsOneWidget);
        expect(find.text(MatchAdminStrings.noAdjustments), findsOneWidget);

        // Botões de ação
        expect(find.text(MatchAdminStrings.pause), findsOneWidget);
        expect(find.text(MatchAdminStrings.substitute), findsOneWidget);
        expect(find.text(MatchAdminStrings.adjust), findsOneWidget);
        expect(find.text(MatchAdminStrings.end), findsOneWidget);

        // Histórico do set
        expect(find.text(MatchAdminStrings.historyTitle), findsOneWidget);
        expect(find.text(MatchAdminStrings.undo), findsOneWidget);
      },
    );

    testWidgets(
      'pausar e retomar altera rótulo, badge e registra no histórico',
      (tester) async {
        await tester.pumpWidget(createTestApp());
        await tester.pumpAndSettle();

        // Toca em Pausar
        await tester.tap(find.text(MatchAdminStrings.pause));
        await tester.pumpAndSettle();

        expect(find.text(MatchAdminStrings.resume), findsOneWidget);
        expect(find.text(MatchAdminStrings.statusPaused), findsOneWidget);
        expect(find.text(MatchAdminStrings.matchPausedNote), findsOneWidget);

        // Toca em Retomar
        await tester.tap(find.text(MatchAdminStrings.resume));
        await tester.pumpAndSettle();

        expect(find.text(MatchAdminStrings.pause), findsOneWidget);
        expect(find.text(MatchAdminStrings.statusLive), findsOneWidget);
        expect(find.text(MatchAdminStrings.matchResumedNote), findsOneWidget);
      },
    );

    testWidgets(
      'painel de ajuste permite somar e subtrair pontos e atualiza placar',
      (tester) async {
        await tester.pumpWidget(createTestApp());
        await tester.pumpAndSettle();

        // Abre painel de ajuste
        await tester.tap(find.text(MatchAdminStrings.adjust));
        await tester.pumpAndSettle();

        expect(
          find.bySemanticsLabel(MatchAdminStrings.adjustPlusHome),
          findsOneWidget,
        );
        expect(
          find.bySemanticsLabel(MatchAdminStrings.adjustMinusAway),
          findsOneWidget,
        );

        // Dá 1 ponto para Laranja (10 -> 11)
        await tester.tap(
          find.bySemanticsLabel(MatchAdminStrings.adjustPlusHome),
        );
        await tester.pumpAndSettle();

        expect(find.text('11'), findsOneWidget);
        expect(
          find.text(MatchAdminStrings.adjustmentsCount(1)),
          findsOneWidget,
        );
        expect(find.text('Ajuste: +1 LARANJA'), findsOneWidget);

        // Tira 1 ponto do Azul (8 -> 7)
        await tester.tap(
          find.bySemanticsLabel(MatchAdminStrings.adjustMinusAway),
        );
        await tester.pumpAndSettle();

        expect(find.text('7'), findsOneWidget);
        expect(
          find.text(MatchAdminStrings.adjustmentsCount(2)),
          findsOneWidget,
        );
        expect(find.text('Ajuste: -1 AZUL'), findsOneWidget);

        // Fecha o painel tocando em Ajustar novamente
        await tester.tap(find.text(MatchAdminStrings.adjust));
        await tester.pumpAndSettle();

        expect(
          find.bySemanticsLabel(MatchAdminStrings.adjustPlusHome),
          findsNothing,
        );
      },
    );

    testWidgets(
      'painel de substituição troca jogadores em quadra e banco ao confirmar',
      (tester) async {
        await tester.pumpWidget(createTestApp());
        await tester.pumpAndSettle();

        // Abre painel de substituição
        await tester.tap(find.text(MatchAdminStrings.substitute));
        await tester.pumpAndSettle();

        expect(find.text(MatchAdminStrings.subOutTitle), findsOneWidget);
        expect(find.text(MatchAdminStrings.subInTitle), findsOneWidget);
        expect(
          find.text(
            '5 substituições restantes no set · stats e Elo contam só os ralis jogados',
          ),
          findsOneWidget,
        );

        // Seleciona Bruno (sai) e Gui (entra)
        await tester.tap(find.text('Bruno'));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Gui'));
        await tester.pumpAndSettle();

        // Confirma substituição
        await tester.tap(find.text(MatchAdminStrings.confirmSub));
        await tester.pumpAndSettle();

        // Painel deve ter fechado
        expect(find.text(MatchAdminStrings.subOutTitle), findsNothing);

        // Histórico registra a substituição
        expect(find.text('Substituição: sai Bruno, entra Gui'), findsOneWidget);

        // Ao abrir o painel de novo, a quantidade de substituições restantes diminuiu
        await tester.tap(find.text(MatchAdminStrings.substitute));
        await tester.pumpAndSettle();
        expect(
          find.text(
            '4 substituições restantes no set · stats e Elo contam só os ralis jogados',
          ),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'painel de encerrar exibe 3 opções e atualiza badge e callback',
      (tester) async {
        String? endedResult;

        await tester.pumpWidget(
          createTestApp(onEndMatch: (res) => endedResult = res),
        );
        await tester.pumpAndSettle();

        // Abre painel encerrar
        await tester.tap(find.text(MatchAdminStrings.end));
        await tester.pumpAndSettle();

        expect(find.text(MatchAdminStrings.endOption1Title), findsOneWidget);
        expect(find.text(MatchAdminStrings.endOption2Title), findsOneWidget);
        expect(find.text(MatchAdminStrings.endOption3Title), findsOneWidget);

        // Escolhe opção 1 (Finalizar)
        await tester.tap(find.text(MatchAdminStrings.endOption1Title));
        await tester.pumpAndSettle();

        expect(endedResult, MatchAdminStrings.statusEnded);
        expect(find.text(MatchAdminStrings.statusEnded), findsOneWidget);
        // Painel fechou
        expect(find.text(MatchAdminStrings.endOption1Title), findsNothing);
      },
    );

    testWidgets(
      'toque no rali do histórico permite corrigir vencedor ou remover rali',
      (tester) async {
        tester.view.physicalSize = const Size(390 * 3, 844 * 3);
        tester.view.devicePixelRatio = 3.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(createTestApp());
        await tester.pumpAndSettle();

        // Placar inicial 10-8
        expect(find.text('10'), findsOneWidget);
        expect(find.text('8'), findsOneWidget);

        // O item mais recente no topo do histórico é r17 (Ataque Azul)
        final rallyFinder = find.text('Ataque Azul').first;
        expect(rallyFinder, findsOneWidget);

        // Toca na linha para abrir as ações de correção
        await tester.tap(rallyFinder);
        await tester.pumpAndSettle();

        // Como era do Azul, a opção deve ser 'Ponto foi do Laranja'
        expect(find.text('Ponto foi do Laranja'), findsOneWidget);
        expect(find.text(MatchAdminStrings.removeRally), findsOneWidget);

        // Inverte o ponto para o Laranja
        await tester.tap(find.text('Ponto foi do Laranja'));
        await tester.pumpAndSettle();

        // Placar deve ser 11-7 agora
        expect(find.text('11'), findsOneWidget);
        expect(find.text('7'), findsOneWidget);
        expect(find.text('Ataque Azul (corrigido)'), findsOneWidget);

        // Agora toca novamente e clica em Remover rali
        await tester.tap(find.text('Ataque Azul (corrigido)'));
        await tester.pumpAndSettle();

        await tester.tap(find.text(MatchAdminStrings.removeRally));
        await tester.pumpAndSettle();

        // Rali removido: rali anterior deixa de pontuar, placar atualizado para 10-7
        expect(find.text('10'), findsOneWidget);
        expect(find.text('7'), findsOneWidget);
        expect(find.text('Ataque Azul (corrigido)'), findsNothing);
      },
    );

    testWidgets('botão DESFAZER anula a ação mais recente', (tester) async {
      await tester.pumpWidget(createTestApp());
      await tester.pumpAndSettle();

      // Faz um ajuste +1 no Laranja (10 -> 11)
      await tester.tap(find.text(MatchAdminStrings.adjust));
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel(MatchAdminStrings.adjustPlusHome));
      await tester.pumpAndSettle();
      expect(find.text('11'), findsOneWidget);

      // Toca em DESFAZER
      await tester.tap(find.text(MatchAdminStrings.undo));
      await tester.pumpAndSettle();

      // Placar voltou para 10
      expect(find.text('10'), findsOneWidget);
      expect(find.text(MatchAdminStrings.noAdjustments), findsOneWidget);
    });

    testWidgets('botão voltar chama callback ou efetua pop', (tester) async {
      var backCalled = false;

      await tester.pumpWidget(createTestApp(onBack: () => backCalled = true));
      await tester.pumpAndSettle();

      await tester.tap(find.bySemanticsLabel(MatchAdminStrings.backLabel));
      await tester.pumpAndSettle();

      expect(backCalled, isTrue);
    });

    testWidgets('renderiza no Modo Sol sem erros visuais', (tester) async {
      await tester.pumpWidget(createTestApp(colors: VoleiColors.sun));
      await tester.pumpAndSettle();

      expect(find.text(MatchAdminStrings.title), findsOneWidget);
      expect(find.text(MatchAdminStrings.teamHome), findsOneWidget);
      expect(find.text(MatchAdminStrings.teamAway), findsOneWidget);
      expect(find.text('10'), findsOneWidget);
      expect(find.text('8'), findsOneWidget);
    });
  });
}
