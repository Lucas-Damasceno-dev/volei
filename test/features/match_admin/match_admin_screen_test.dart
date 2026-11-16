import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:volei/app/theme.dart';
import 'package:volei/features/match_admin/match_admin.dart';

import '../../helpers/l10n.dart';

Widget createTestApp({
  VoleiColors colors = VoleiColors.night,
  Widget? home,
  VoidCallback? onBack,
  ValueChanged<String>? onEndMatch,
}) {
  return ProviderScope(
    child: MaterialApp(
      locale: testLocale,
      localizationsDelegates: testDelegates,
      supportedLocales: testSupportedLocales,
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
        expect(find.text(ptL10n.matchAdminKicker), findsOneWidget);
        expect(find.text(ptL10n.matchAdminTitle), findsOneWidget);
        expect(find.text(ptL10n.matchAdminStatusLive), findsOneWidget);
        expect(
          find.bySemanticsLabel(ptL10n.matchAdminBackLabel),
          findsOneWidget,
        );

        // Placar
        expect(find.text(ptL10n.matchAdminTeamHome), findsOneWidget);
        expect(find.text(ptL10n.matchAdminTeamAway), findsOneWidget);
        expect(find.text('10'), findsOneWidget);
        expect(find.text('8'), findsOneWidget);
        expect(find.text(ptL10n.matchAdminNoAdjustments), findsOneWidget);

        // Botões de ação
        expect(find.text(ptL10n.matchAdminPause), findsOneWidget);
        expect(find.text(ptL10n.matchAdminSubstitute), findsOneWidget);
        expect(find.text(ptL10n.matchAdminAdjust), findsOneWidget);
        expect(find.text(ptL10n.matchAdminEnd), findsOneWidget);

        // Histórico do set
        expect(find.text(ptL10n.matchAdminHistoryTitle), findsOneWidget);
        expect(find.text(ptL10n.matchAdminUndo), findsOneWidget);
      },
    );

    testWidgets(
      'pausar e retomar altera rótulo, badge e registra no histórico',
      (tester) async {
        await tester.pumpWidget(createTestApp());
        await tester.pumpAndSettle();

        // Toca em Pausar
        await tester.tap(find.text(ptL10n.matchAdminPause));
        await tester.pumpAndSettle();

        expect(find.text(ptL10n.matchAdminResume), findsOneWidget);
        expect(find.text(ptL10n.matchAdminStatusPaused), findsOneWidget);
        expect(find.text(ptL10n.matchAdminMatchPausedNote), findsOneWidget);

        // Toca em Retomar
        await tester.tap(find.text(ptL10n.matchAdminResume));
        await tester.pumpAndSettle();

        expect(find.text(ptL10n.matchAdminPause), findsOneWidget);
        expect(find.text(ptL10n.matchAdminStatusLive), findsOneWidget);
        expect(find.text(ptL10n.matchAdminMatchResumedNote), findsOneWidget);
      },
    );

    testWidgets(
      'painel de ajuste permite somar e subtrair pontos e atualiza placar',
      (tester) async {
        await tester.pumpWidget(createTestApp());
        await tester.pumpAndSettle();

        // Abre painel de ajuste
        await tester.tap(find.text(ptL10n.matchAdminAdjust));
        await tester.pumpAndSettle();

        expect(
          find.bySemanticsLabel(ptL10n.matchAdminAdjustPlusHome),
          findsOneWidget,
        );
        expect(
          find.bySemanticsLabel(ptL10n.matchAdminAdjustMinusAway),
          findsOneWidget,
        );

        // Dá 1 ponto para Laranja (10 -> 11)
        await tester.tap(
          find.bySemanticsLabel(ptL10n.matchAdminAdjustPlusHome),
        );
        await tester.pumpAndSettle();

        expect(find.text('11'), findsOneWidget);
        expect(find.text(ptL10n.matchAdminAdjustmentsCount(1)), findsOneWidget);
        expect(find.text('Ajuste: +1 LARANJA'), findsOneWidget);

        // Tira 1 ponto do Azul (8 -> 7)
        await tester.tap(
          find.bySemanticsLabel(ptL10n.matchAdminAdjustMinusAway),
        );
        await tester.pumpAndSettle();

        expect(find.text('7'), findsOneWidget);
        expect(find.text(ptL10n.matchAdminAdjustmentsCount(2)), findsOneWidget);
        expect(find.text('Ajuste: -1 AZUL'), findsOneWidget);

        // Fecha o painel tocando em Ajustar novamente
        await tester.tap(find.text(ptL10n.matchAdminAdjust));
        await tester.pumpAndSettle();

        expect(
          find.bySemanticsLabel(ptL10n.matchAdminAdjustPlusHome),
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
        await tester.tap(find.text(ptL10n.matchAdminSubstitute));
        await tester.pumpAndSettle();

        expect(find.text(ptL10n.matchAdminSubOutTitle), findsOneWidget);
        expect(find.text(ptL10n.matchAdminSubInTitle), findsOneWidget);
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
        await tester.tap(find.text(ptL10n.matchAdminConfirmSub));
        await tester.pumpAndSettle();

        // Painel deve ter fechado
        expect(find.text(ptL10n.matchAdminSubOutTitle), findsNothing);

        // Histórico registra a substituição
        expect(find.text('Substituição: sai Bruno, entra Gui'), findsOneWidget);

        // Ao abrir o painel de novo, a quantidade de substituições restantes diminuiu
        await tester.tap(find.text(ptL10n.matchAdminSubstitute));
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
        await tester.tap(find.text(ptL10n.matchAdminEnd));
        await tester.pumpAndSettle();

        expect(find.text(ptL10n.matchAdminEndOption1Title), findsOneWidget);
        expect(find.text(ptL10n.matchAdminEndOption2Title), findsOneWidget);
        expect(find.text(ptL10n.matchAdminEndOption3Title), findsOneWidget);

        // Escolhe opção 1 (Finalizar)
        await tester.tap(find.text(ptL10n.matchAdminEndOption1Title));
        await tester.pumpAndSettle();

        expect(endedResult, ptL10n.matchAdminStatusEnded);
        expect(find.text(ptL10n.matchAdminStatusEnded), findsOneWidget);
        // Painel fechou
        expect(find.text(ptL10n.matchAdminEndOption1Title), findsNothing);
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
        expect(find.text(ptL10n.matchAdminRemoveRally), findsOneWidget);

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

        await tester.tap(find.text(ptL10n.matchAdminRemoveRally));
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
      await tester.tap(find.text(ptL10n.matchAdminAdjust));
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel(ptL10n.matchAdminAdjustPlusHome));
      await tester.pumpAndSettle();
      expect(find.text('11'), findsOneWidget);

      // Toca em DESFAZER
      await tester.tap(find.text(ptL10n.matchAdminUndo));
      await tester.pumpAndSettle();

      // Placar voltou para 10
      expect(find.text('10'), findsOneWidget);
      expect(find.text(ptL10n.matchAdminNoAdjustments), findsOneWidget);
    });

    testWidgets('botão voltar chama callback ou efetua pop', (tester) async {
      var backCalled = false;

      await tester.pumpWidget(createTestApp(onBack: () => backCalled = true));
      await tester.pumpAndSettle();

      await tester.tap(find.bySemanticsLabel(ptL10n.matchAdminBackLabel));
      await tester.pumpAndSettle();

      expect(backCalled, isTrue);
    });

    testWidgets('renderiza no Modo Sol sem erros visuais', (tester) async {
      await tester.pumpWidget(createTestApp(colors: VoleiColors.sun));
      await tester.pumpAndSettle();

      expect(find.text(ptL10n.matchAdminTitle), findsOneWidget);
      expect(find.text(ptL10n.matchAdminTeamHome), findsOneWidget);
      expect(find.text(ptL10n.matchAdminTeamAway), findsOneWidget);
      expect(find.text('10'), findsOneWidget);
      expect(find.text('8'), findsOneWidget);
    });
  });
}
