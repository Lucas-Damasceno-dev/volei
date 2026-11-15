import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:volei/app/theme.dart';
import 'package:volei/core/rating/rating.dart';
import 'package:volei/features/stats/stats.dart';
import 'package:volei/ui/widgets.dart';

void _setMobileViewport(WidgetTester tester) {
  tester.view.physicalSize = const Size(420, 920);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
}

Widget createTestApp({VoleiColors colors = VoleiColors.night, Widget? home}) {
  return ProviderScope(
    child: MaterialApp(
      theme: buildTheme(colors),
      home: home ?? const Scaffold(body: StatsScreen()),
    ),
  );
}

void main() {
  group('StatsScreen', () {
    testWidgets('renderiza estado inicial fiel ao protótipo no tema Night', (
      tester,
    ) async {
      _setMobileViewport(tester);
      await tester.pumpWidget(createTestApp());
      await tester.pumpAndSettle();

      // Cabeçalho do jogador
      expect(find.text('7'), findsOneWidget);
      expect(find.text('RAFAEL'), findsOneWidget);
      expect(find.text('Oposto · 23 jogos · 61% vitórias'), findsOneWidget);
      expect(find.text('ELO'), findsOneWidget);
      expect(find.text('1.284'), findsOneWidget);
      expect(find.text('▲ 32'), findsOneWidget);

      // Banner de confrontos
      expect(find.text(StatsStrings.confrontosBanner), findsOneWidget);

      // Seletor de período (Temporada selecionado por padrão)
      expect(find.text(StatsStrings.periodLastGame), findsOneWidget);
      expect(find.text(StatsStrings.periodMonth), findsOneWidget);
      expect(find.text(StatsStrings.periodSeason), findsOneWidget);

      // 4 KPIs da Temporada
      expect(find.text(StatsStrings.kpiAttack), findsOneWidget);
      expect(find.text('38%'), findsWidgets); // no KPI e no topo da evolução
      expect(find.text('+6'), findsOneWidget);

      expect(find.text(StatsStrings.kpiPointsPerSet), findsOneWidget);
      expect(find.text('4,2'), findsOneWidget);
      expect(find.text('+0,5'), findsOneWidget);

      expect(find.text(StatsStrings.kpiReceptionPlus), findsOneWidget);
      expect(find.text('44%'), findsOneWidget);
      expect(find.text('−3'), findsOneWidget);

      expect(find.text(StatsStrings.kpiServeError), findsOneWidget);
      expect(find.text('9%'), findsOneWidget);
      expect(find.text('−2'), findsOneWidget);

      // Card Perfil Técnico (Radar)
      expect(find.text(StatsStrings.technicalProfile), findsOneWidget);
      expect(find.text(StatsStrings.skillShort(Skill.serve)), findsOneWidget);
      expect(
        find.text(StatsStrings.skillShort(Skill.reception)),
        findsOneWidget,
      );
      expect(find.text(StatsStrings.skillShort(Skill.set)), findsOneWidget);
      expect(find.text(StatsStrings.skillShort(Skill.attack)), findsOneWidget);
      expect(find.text(StatsStrings.skillShort(Skill.block)), findsOneWidget);
      expect(find.text(StatsStrings.skillShort(Skill.dig)), findsOneWidget);
      expect(find.text(StatsStrings.scoutLegend), findsOneWidget);
      expect(find.text(StatsStrings.manualLegend), findsOneWidget);

      // Card Onde Ataca (Quadra com mapa de calor)
      expect(find.text(StatsStrings.whereAttacks), findsOneWidget);
      expect(find.text('z4'), findsOneWidget);
      expect(find.text('8%'), findsOneWidget);
      expect(find.text('z3'), findsOneWidget);
      expect(find.text('6%'), findsOneWidget);
      expect(find.text('z2'), findsOneWidget);
      expect(find.text('14%'), findsOneWidget);
      expect(find.text('z5'), findsOneWidget);
      expect(find.text('34%'), findsOneWidget);
      expect(find.text('z6'), findsOneWidget);
      expect(find.text('22%'), findsOneWidget);
      expect(find.text('z1'), findsOneWidget);
      expect(find.text('16%'), findsOneWidget);
      expect(find.text(StatsStrings.attackZoneInsight), findsOneWidget);

      // Evolução de eficiência de ataque (8 jogos)
      expect(find.text(StatsStrings.attackEfficiency8Games), findsOneWidget);

      // Banner de sugestão de treino
      expect(find.textContaining('Recepção 2,9'), findsOneWidget);
      expect(find.textContaining('(manual 3,5)'), findsOneWidget);
      expect(find.textContaining('Manchete em W'), findsOneWidget);
    });

    testWidgets('troca de período para "Último jogo" atualiza KPIs e estado', (
      tester,
    ) async {
      _setMobileViewport(tester);
      await tester.pumpWidget(createTestApp());
      await tester.pumpAndSettle();

      // Clica em "Último jogo"
      await tester.tap(find.text(StatsStrings.periodLastGame));
      await tester.pumpAndSettle();

      // Verifica KPIs atualizados para Último jogo
      expect(find.text('45%'), findsOneWidget);
      expect(find.text('11/20'), findsOneWidget);

      expect(find.text(StatsStrings.kpiPoints), findsOneWidget);
      expect(find.text('12'), findsOneWidget);
      expect(find.text('MVP'), findsOneWidget);

      expect(find.text('40%'), findsOneWidget);
      expect(find.text('4/10'), findsOneWidget);

      expect(find.text('1'), findsOneWidget);
      expect(find.text('de 9'), findsOneWidget);
    });

    testWidgets('troca de período para "Mês" atualiza KPIs corretamente', (
      tester,
    ) async {
      _setMobileViewport(tester);
      await tester.pumpWidget(createTestApp());
      await tester.pumpAndSettle();

      // Clica em "Mês"
      await tester.tap(find.text(StatsStrings.periodMonth));
      await tester.pumpAndSettle();

      // Verifica KPIs do mês
      expect(find.text('41%'), findsOneWidget);
      expect(find.text('+3'), findsOneWidget);

      expect(find.text(StatsStrings.kpiPointsPerSet), findsOneWidget);
      expect(find.text('4,6'), findsOneWidget);
      expect(find.text('+0,4'), findsOneWidget);

      expect(find.text('42%'), findsOneWidget);
      expect(find.text('−2'), findsOneWidget);

      expect(find.text('8%'), findsNWidgets(2));
      expect(find.text('−1'), findsOneWidget);
    });

    testWidgets(
      'aciona callback onTapConfrontos ao tocar no banner de confrontos',
      (tester) async {
        _setMobileViewport(tester);
        bool confrontosTapped = false;

        await tester.pumpWidget(
          createTestApp(
            home: Scaffold(
              body: StatsScreen(onTapConfrontos: () => confrontosTapped = true),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text(StatsStrings.confrontosBanner));
        await tester.pumpAndSettle();

        expect(confrontosTapped, isTrue);
      },
    );

    testWidgets('aciona callback onTapTreinos ao tocar na sugestão de treino', (
      tester,
    ) async {
      _setMobileViewport(tester);
      bool treinosTapped = false;

      await tester.pumpWidget(
        createTestApp(
          home: Scaffold(
            body: StatsScreen(onTapTreinos: () => treinosTapped = true),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.textContaining('Manchete em W'));
      await tester.pumpAndSettle();

      expect(treinosTapped, isTrue);
    });

    testWidgets('renderiza sem erro no Modo Sol com alto contraste', (
      tester,
    ) async {
      _setMobileViewport(tester);
      await tester.pumpWidget(createTestApp(colors: VoleiColors.sun));
      await tester.pumpAndSettle();

      expect(find.text('RAFAEL'), findsOneWidget);
      expect(find.text('1.284'), findsOneWidget);
      expect(find.text(StatsStrings.periodSeason), findsOneWidget);
      expect(find.text(StatsStrings.attackZoneInsight), findsOneWidget);
    });

    testWidgets('alvos de toque interativos possuem altura mínima de 44px', (
      tester,
    ) async {
      _setMobileViewport(tester);
      await tester.pumpWidget(createTestApp());
      await tester.pumpAndSettle();

      // Banner de confrontos >= 44
      final confrontosSize = tester.getSize(
        find
            .ancestor(
              of: find.text(StatsStrings.confrontosBanner),
              matching: find.byType(Material),
            )
            .first,
      );
      expect(confrontosSize.height, greaterThanOrEqualTo(44.0));

      // Botões do seletor de período >= 44
      final periodButton = tester.getSize(find.text(StatsStrings.periodSeason));
      expect(periodButton.height, greaterThanOrEqualTo(14.0));
      final segmentedContainer = tester.getSize(
        find.byType(VSegmented<StatsPeriod>),
      );
      expect(segmentedContainer.height, greaterThanOrEqualTo(44.0));

      // Banner de sugestão de treino >= 44
      final trainingSize = tester.getSize(
        find
            .ancestor(
              of: find.textContaining('Manchete em W'),
              matching: find.byType(Material),
            )
            .first,
      );
      expect(trainingSize.height, greaterThanOrEqualTo(44.0));
    });

    testWidgets('possui semântica e acessibilidade para leitores de tela', (
      tester,
    ) async {
      _setMobileViewport(tester);
      await tester.pumpWidget(createTestApp());
      await tester.pumpAndSettle();

      expect(
        find.byWidgetPredicate(
          (w) =>
              w is Semantics &&
              w.properties.label == StatsStrings.radarSemantics,
        ),
        findsOneWidget,
      );
      expect(
        find.byWidgetPredicate(
          (w) =>
              w is Semantics &&
              w.properties.label == StatsStrings.attackMapSemantics,
        ),
        findsOneWidget,
      );
      expect(
        find.byWidgetPredicate(
          (w) =>
              w is Semantics &&
              w.properties.label == StatsStrings.attackEfficiencySemantics,
        ),
        findsOneWidget,
      );
      expect(
        find.byWidgetPredicate(
          (w) =>
              w is Semantics &&
              w.properties.label == StatsStrings.periodGroupLabel,
        ),
        findsOneWidget,
      );
    });
  });
}
