import '../../helpers/l10n.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:volei/app/theme.dart';
import 'package:volei/features/rules/rules.dart';

Widget _buildTestApp({
  VoleiColors colors = VoleiColors.night,
  VoidCallback? onBack,
}) {
  return ProviderScope(
    child: MaterialApp(
      locale: testLocale,
      localizationsDelegates: testDelegates,
      supportedLocales: testSupportedLocales,
      theme: buildTheme(colors),
      home: Scaffold(body: RulesScreen(onBack: onBack)),
    ),
  );
}

void main() {
  group('RulesScreen Widget Tests', () {
    testWidgets('renderiza layout inicial fiel ao protótipo', (tester) async {
      await tester.pumpWidget(_buildTestApp());
      await tester.pumpAndSettle();

      // Cabeçalho
      expect(find.text('BASEADO NAS REGRAS OFICIAIS FIVB'), findsOneWidget);
      expect(find.text('REGRAS'), findsOneWidget);
      expect(find.bySemanticsLabel('Voltar'), findsOneWidget);
      expect(find.text('Quadra'), findsOneWidget);
      expect(find.text('Praia'), findsOneWidget);

      // Barra de pesquisa
      expect(
        find.text('Ex.: líbero pode sacar? bola na linha?'),
        findsOneWidget,
      );

      // Quiz inicial
      expect(find.text('QUIZ DO DIA · 1/4'), findsOneWidget);
      expect(find.text('0 acertos'), findsOneWidget);
      expect(
        find.text('A bola tocou só a linha. Dentro ou fora?'),
        findsOneWidget,
      );
      expect(find.text('Dentro'), findsOneWidget);
      expect(find.text('Fora'), findsOneWidget);
      expect(find.text('Repete o ponto'), findsOneWidget);

      // Lista de capítulos
      expect(find.text('CAPÍTULOS · QUADRA 6x6'), findsOneWidget);
      expect(find.text('2/10 lidas'), findsOneWidget);

      // Regra 7 aberta com "NA PRÁTICA"
      expect(find.text('Rotação e posições'), findsOneWidget);
      expect(find.text('NA PRÁTICA'), findsOneWidget);
      expect(
        find.text(
          'Depois do saque, todos podem ir para qualquer lugar: a regra vale só no instante do contato do saque.',
        ),
        findsOneWidget,
      );

      // Marcas de lidas (Regra 6 e 7 iniciam marcadas)
      expect(find.text('✓'), findsNWidgets(2));
    });

    testWidgets('alterna para Praia e atualiza lista de capítulos', (
      tester,
    ) async {
      await tester.pumpWidget(_buildTestApp());
      await tester.pumpAndSettle();

      // Toca em "Praia"
      await tester.tap(find.text('Praia'));
      await tester.pumpAndSettle();

      expect(find.text('CAPÍTULOS · PRAIA 2x2'), findsOneWidget);
      expect(find.text('0/4 lidas'), findsOneWidget);
      expect(find.text('Ordem de saque'), findsOneWidget);
      expect(find.text('Troca de lado'), findsOneWidget);
      expect(find.text('A cada 7 pontos'), findsOneWidget);

      // Capítulos de praia iniciam fechados (sem NA PRÁTICA visível)
      expect(find.text('NA PRÁTICA'), findsNothing);
    });

    testWidgets('busca em tempo real sem acentos esconde quiz e filtra itens', (
      tester,
    ) async {
      await tester.pumpWidget(_buildTestApp());
      await tester.pumpAndSettle();

      // Digita "libero" (sem acento)
      await tester.enterText(find.byType(TextField), 'libero');
      await tester.pumpAndSettle();

      // Quiz deve estar escondido
      expect(find.text('QUIZ DO DIA · 1/4'), findsNothing);
      expect(find.text('RESULTADOS'), findsOneWidget);

      // Apenas a regra do Líbero deve aparecer
      expect(find.text('Líbero'), findsOneWidget);
      expect(find.text('Especialista do fundo'), findsOneWidget);
      expect(find.text('Rotação e posições'), findsNothing);

      // Limpa busca com o botão de limpar (ícone close)
      await tester.tap(find.byIcon(Icons.close_rounded));
      await tester.pumpAndSettle();

      // Quiz reaparece e todos os 10 capítulos voltam
      expect(find.text('QUIZ DO DIA · 1/4'), findsOneWidget);
      expect(find.text('CAPÍTULOS · QUADRA 6x6'), findsOneWidget);
      expect(find.text('Rotação e posições'), findsOneWidget);
    });

    testWidgets('busca sem resultados exibe mensagem amigável', (tester) async {
      await tester.pumpWidget(_buildTestApp());
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'termoinexistente999');
      await tester.pumpAndSettle();

      expect(find.text('RESULTADOS'), findsOneWidget);
      expect(
        find.text('Nada encontrado. Tente “saque”, “rede”, “líbero”…'),
        findsOneWidget,
      );
    });

    testWidgets('interage com o quiz: responde certo e avança para próxima', (
      tester,
    ) async {
      await tester.pumpWidget(_buildTestApp());
      await tester.pumpAndSettle();

      // Responde "Dentro" (opção correta da pergunta 1)
      await tester.tap(find.text('Dentro'));
      await tester.pumpAndSettle();

      // Feedback de acerto
      expect(find.text('✓ certo'), findsOneWidget);
      expect(find.text('1 acerto'), findsOneWidget);
      expect(
        find.text(
          'As linhas fazem parte da quadra: qualquer contato com a linha é bola dentro.',
        ),
        findsOneWidget,
      );
      expect(find.text('Regra 8 · Bola dentro e fora'), findsOneWidget);
      expect(find.text('Próxima →'), findsOneWidget);

      // Clica em "Próxima →"
      await tester.tap(find.text('Próxima →'));
      await tester.pumpAndSettle();

      // Avançou para a pergunta 2
      expect(find.text('QUIZ DO DIA · 2/4'), findsOneWidget);
      expect(find.text('O líbero pode sacar?'), findsOneWidget);
      expect(find.text('1 acerto'), findsOneWidget);
      expect(find.text('Próxima →'), findsNothing);
    });

    testWidgets('expandir capítulo marca como lido e atualiza contador', (
      tester,
    ) async {
      await tester.pumpWidget(_buildTestApp());
      await tester.pumpAndSettle();

      expect(find.text('2/10 lidas'), findsOneWidget);

      // Rola a tela para trazer a Regra 8 ao centro visível
      await tester.drag(find.byType(ListView), const Offset(0, -300));
      await tester.pumpAndSettle();

      final rule8 = find.text('Bola dentro e fora');
      await tester.tap(rule8);
      await tester.pumpAndSettle();

      // Regra 8 agora está expandida com prática
      expect(
        find.text('Pegou um pedacinho da linha? Ponto de quem atacou.'),
        findsOneWidget,
      );

      // Contador aumentou para 3
      expect(find.text('3/10 lidas'), findsOneWidget);
    });

    testWidgets('renderiza sem erro no Modo Sol', (tester) async {
      await tester.pumpWidget(_buildTestApp(colors: VoleiColors.sun));
      await tester.pumpAndSettle();

      expect(find.text('REGRAS'), findsOneWidget);
      expect(find.text('CAPÍTULOS · QUADRA 6x6'), findsOneWidget);
    });

    testWidgets('botão voltar chama onBack quando fornecido', (tester) async {
      var backPressed = false;
      await tester.pumpWidget(_buildTestApp(onBack: () => backPressed = true));
      await tester.pumpAndSettle();

      await tester.tap(find.bySemanticsLabel('Voltar'));
      await tester.pumpAndSettle();

      expect(backPressed, isTrue);
    });

    testWidgets('alvos de toque interativos possuem tamanho mínimo acessível', (
      tester,
    ) async {
      await tester.pumpWidget(_buildTestApp());
      await tester.pumpAndSettle();

      // Botão Voltar (≥ 44 x 44)
      final backSize = tester.getSize(find.bySemanticsLabel('Voltar'));
      expect(backSize.width, greaterThanOrEqualTo(44.0));
      expect(backSize.height, greaterThanOrEqualTo(44.0));

      // Seletor de modalidade (AnimatedContainer do botão Quadra com height: 44, minWidth: 44)
      final quadraContainer = find.ancestor(
        of: find.text('Quadra'),
        matching: find.byType(AnimatedContainer),
      );
      final quadraSize = tester.getSize(quadraContainer.first);
      expect(quadraSize.height, greaterThanOrEqualTo(44.0));
      expect(quadraSize.width, greaterThanOrEqualTo(44.0));

      // Opção do quiz (Container de opção com minHeight: 48)
      final optionContainer = find.ancestor(
        of: find.text('Dentro'),
        matching: find.byType(Container),
      );
      final optionSize = tester.getSize(optionContainer.first);
      expect(optionSize.height, greaterThanOrEqualTo(44.0));
    });
  });
}
