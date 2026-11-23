import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:volei/app/theme.dart';
import 'package:volei/core/match/match.dart';
import 'package:volei/data/database/app_database.dart';
import 'package:volei/data/repositories/match_event_repository.dart';
import 'package:volei/data/repositories/match_repository.dart';
import 'package:volei/features/match_admin/match_admin.dart';
import 'package:volei/ui/widgets.dart';

import '../../helpers/db.dart';
import '../../helpers/l10n.dart';

Widget createTestApp({
  AppDatabase? db,
  VoleiColors colors = VoleiColors.night,
  Widget? home,
  VoidCallback? onBack,
  ValueChanged<String>? onEndMatch,
  VoidCallback? onQueue,
  VoidCallback? onNextGame,
}) {
  return ProviderScope(
    overrides: [if (db != null) dbOverride(db)],
    child: MaterialApp(
      locale: testLocale,
      localizationsDelegates: testDelegates,
      supportedLocales: testSupportedLocales,
      theme: buildTheme(colors),
      home:
          home ??
          Scaffold(
            body: MatchAdminScreen(
              onBack: onBack,
              onEndMatch: onEndMatch,
              onQueue: onQueue,
              onNextGame: onNextGame,
            ),
          ),
    ),
  );
}

Future<void> _seedMatch(
  AppDatabase db, {
  String matchId = 'm-active',
  String status = 'em_andamento',
}) async {
  final matchRepo = MatchRepository(db);
  final eventRepo = MatchEventRepository(db);

  await matchRepo.createMatch(
    MatchesCompanion.insert(
      id: matchId,
      regras: '{}',
      times: '{"home": "LARANJA", "away": "AZUL"}',
      status: status,
    ),
  );

  const seq = 'ABAABBABAAABABBAAB'; // 10 A (home), 8 B (away)
  final events = <MatchEvent>[
    for (var i = 0; i < seq.length; i++)
      RallyWon(i + 1, seq[i] == 'A' ? Side.home : Side.away),
  ];
  await eventRepo.appendEvents(matchId: matchId, events: events);
}

Future<void> _disposeTestApp(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(milliseconds: 10));
}

void main() {
  group('MatchAdminScreen', () {
    testWidgets(
      'estado vazio com UnderConstruction quando não há partida em andamento no banco',
      (tester) async {
        tester.view.physicalSize = const Size(390 * 2, 844 * 2);
        tester.view.devicePixelRatio = 2.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final db = memoryDb();
        addTearDown(db.close);

        await tester.pumpWidget(createTestApp(db: db));
        await tester.pumpAndSettle();

        expect(find.byType(MatchAdminScreen), findsOneWidget);
        expect(find.text(ptL10n.matchAdminTitle), findsOneWidget);
        expect(find.text(ptL10n.matchAdminEmptyTitle), findsOneWidget);
        expect(find.text(ptL10n.matchAdminEmptyMessage), findsOneWidget);
        expect(find.byType(UnderConstruction), findsOneWidget);
        expect(find.text(ptL10n.matchAdminEmptyGoToScout), findsOneWidget);
        expect(find.text(ptL10n.matchAdminEmptyBackToGame), findsOneWidget);
        await _disposeTestApp(tester);
      },
    );

    testWidgets(
      'renderiza estado com partida do banco: placar 10-8, status AO VIVO e 4 ações',
      (tester) async {
        final db = memoryDb();
        addTearDown(db.close);

        await _seedMatch(db);

        await tester.pumpWidget(createTestApp(db: db));
        await tester.pumpAndSettle();

        // Header
        expect(find.byType(UnderConstruction), findsNothing);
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
        await _disposeTestApp(tester);
      },
    );

    testWidgets(
      'gravação de ajuste manual persiste no Drift e reaparece após recriar ProviderScope',
      (tester) async {
        final db = memoryDb();
        addTearDown(db.close);

        await _seedMatch(db);

        // 1. Abre a tela com placar 10-8
        await tester.pumpWidget(createTestApp(db: db));
        await tester.pumpAndSettle();

        expect(find.text('10'), findsOneWidget);

        // 2. Ajusta placar: +1 para o Laranja
        await tester.tap(find.text(ptL10n.matchAdminAdjust));
        await tester.pumpAndSettle();

        await tester.tap(
          find.bySemanticsLabel(ptL10n.matchAdminAdjustPlusHome),
        );
        await tester.pumpAndSettle();

        expect(find.text('11'), findsOneWidget);
        expect(find.text(ptL10n.matchAdminAdjustmentsCount(1)), findsOneWidget);

        // 3. Recria o ProviderScope com o mesmo banco
        await tester.pumpWidget(const SizedBox());
        await tester.pumpAndSettle();

        await tester.pumpWidget(createTestApp(db: db));
        await tester.pumpAndSettle();

        // O placar 11 persiste
        expect(find.text('11'), findsOneWidget);
        await _disposeTestApp(tester);
      },
    );

    testWidgets(
      'pausar e retomar altera rótulo, badge e persiste status no Drift',
      (tester) async {
        final db = memoryDb();
        addTearDown(db.close);

        await _seedMatch(db);

        await tester.pumpWidget(createTestApp(db: db));
        await tester.pumpAndSettle();

        // Toca em Pausar
        await tester.tap(find.text(ptL10n.matchAdminPause));
        await tester.pumpAndSettle();

        expect(find.text(ptL10n.matchAdminResume), findsOneWidget);
        expect(find.text(ptL10n.matchAdminStatusPaused), findsOneWidget);

        // Verifica status no banco
        final match = await db.select(db.matches).getSingle();
        expect(match.status, equals('pausada'));

        // Toca em Retomar
        await tester.tap(find.text(ptL10n.matchAdminResume));
        await tester.pumpAndSettle();

        expect(find.text(ptL10n.matchAdminPause), findsOneWidget);
        expect(find.text(ptL10n.matchAdminStatusLive), findsOneWidget);

        final matchResumed = await db.select(db.matches).getSingle();
        expect(matchResumed.status, equals('em_andamento'));
        await _disposeTestApp(tester);
      },
    );

    testWidgets(
      'painel de ajuste permite somar e subtrair pontos e atualiza placar',
      (tester) async {
        final db = memoryDb();
        addTearDown(db.close);

        await _seedMatch(db);

        await tester.pumpWidget(createTestApp(db: db));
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
        await _disposeTestApp(tester);
      },
    );

    testWidgets(
      'painel de substituição troca jogadores em quadra e banco ao confirmar',
      (tester) async {
        final db = memoryDb();
        addTearDown(db.close);

        await _seedMatch(db);

        await tester.pumpWidget(createTestApp(db: db));
        await tester.pumpAndSettle();

        // Abre painel de substituição
        await tester.tap(find.text(ptL10n.matchAdminSubstitute));
        await tester.pumpAndSettle();

        expect(find.text(ptL10n.matchAdminSubOutTitle), findsOneWidget);
        expect(find.text(ptL10n.matchAdminSubInTitle), findsOneWidget);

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
        await _disposeTestApp(tester);
      },
    );

    testWidgets(
      'painel de encerrar exibe 3 opções e atualiza status final no Drift',
      (tester) async {
        final db = memoryDb();
        addTearDown(db.close);

        await _seedMatch(db);

        String? endedResult;

        await tester.pumpWidget(
          createTestApp(db: db, onEndMatch: (res) => endedResult = res),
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

        // Status gravado no banco como finalizada
        final match = await db.select(db.matches).getSingle();
        expect(match.status, equals('finalizada'));
        await _disposeTestApp(tester);
      },
    );

    testWidgets(
      'toque no rali do histórico permite corrigir vencedor e grava RallyCorrected',
      (tester) async {
        tester.view.physicalSize = const Size(390 * 3, 844 * 3);
        tester.view.devicePixelRatio = 3.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final db = memoryDb();
        addTearDown(db.close);

        await _seedMatch(db);

        await tester.pumpWidget(createTestApp(db: db));
        await tester.pumpAndSettle();

        // Placar inicial 10-8
        expect(find.text('10'), findsOneWidget);
        expect(find.text('8'), findsOneWidget);

        // O item mais recente é r18 (Ponto Azul)
        final rallyFinder = find.text('Ponto AZUL').first;
        expect(rallyFinder, findsOneWidget);

        // Toca na linha para abrir as ações de correção
        await tester.tap(rallyFinder);
        await tester.pumpAndSettle();

        // Inverte o ponto para o Laranja
        expect(find.text('Ponto foi do LARANJA'), findsOneWidget);
        expect(find.text(ptL10n.matchAdminRemoveRally), findsOneWidget);

        await tester.tap(find.text('Ponto foi do LARANJA'));
        await tester.pumpAndSettle();

        // Placar deve ser 11-7 agora
        expect(find.text('11'), findsOneWidget);
        expect(find.text('7'), findsOneWidget);

        // Verifica RallyCorrected no Drift
        final events = await db.select(db.matchEvents).get();
        expect(events.last.tipo, equals('rally_corrected'));
        await _disposeTestApp(tester);
      },
    );

    testWidgets(
      'botão DESFAZER anula a ação mais recente persistindo UndoLast no Drift',
      (tester) async {
        final db = memoryDb();
        addTearDown(db.close);

        await _seedMatch(db);

        await tester.pumpWidget(createTestApp(db: db));
        await tester.pumpAndSettle();

        expect(find.text('10'), findsOneWidget);

        // Ajusta placar
        await tester.tap(find.text(ptL10n.matchAdminAdjust));
        await tester.pumpAndSettle();

        await tester.tap(
          find.bySemanticsLabel(ptL10n.matchAdminAdjustPlusHome),
        );
        await tester.pumpAndSettle();

        expect(find.text('11'), findsOneWidget);

        // Desfaz
        await tester.tap(find.text(ptL10n.matchAdminUndo));
        await tester.pumpAndSettle();

        expect(find.text('10'), findsOneWidget);

        final events = await db.select(db.matchEvents).get();
        expect(events.last.tipo, equals('undo_last'));
        await _disposeTestApp(tester);
      },
    );

    testWidgets('botão voltar chama callback ou efetua pop', (tester) async {
      final db = memoryDb();
      addTearDown(db.close);

      await _seedMatch(db);

      var backPressed = false;
      await tester.pumpWidget(
        createTestApp(db: db, onBack: () => backPressed = true),
      );
      await tester.pumpAndSettle();

      final backButton = find.bySemanticsLabel(ptL10n.matchAdminBackLabel);
      expect(backButton, findsOneWidget);

      await tester.tap(backButton);
      await tester.pumpAndSettle();

      expect(backPressed, isTrue);
      await _disposeTestApp(tester);
    });

    testWidgets('renderiza no Modo Sol sem erros visuais', (tester) async {
      final db = memoryDb();
      addTearDown(db.close);

      await _seedMatch(db);

      await tester.pumpWidget(createTestApp(db: db, colors: VoleiColors.sun));
      await tester.pumpAndSettle();

      expect(find.text(ptL10n.matchAdminTitle), findsOneWidget);
      expect(find.text(ptL10n.matchAdminTeamHome), findsOneWidget);
      await _disposeTestApp(tester);
    });

    testWidgets(
      'ao selecionar Finalizar com placar atual, exibe confirmação amigável com atalhos para Fila e Próximo Jogo',
      (tester) async {
        final db = memoryDb();
        addTearDown(db.close);

        await _seedMatch(db);

        var queueTapped = false;
        await tester.pumpWidget(
          createTestApp(db: db, onQueue: () => queueTapped = true),
        );
        await tester.pumpAndSettle();

        // Abre painel Encerrar
        await tester.tap(find.text(ptL10n.matchAdminEnd));
        await tester.pumpAndSettle();

        // Escolhe Finalizar com o placar atual
        await tester.tap(find.text(ptL10n.matchAdminEndOption1Title));
        await tester.pumpAndSettle();

        // Confirmação amigável em modal
        expect(find.text('Partida finalizada!'), findsOneWidget);
        expect(find.text('Ir para a Fila'), findsOneWidget);
        expect(find.text('Próximo Jogo'), findsOneWidget);

        // Alvos de toque >= 44 px
        final queueBtnSize = tester.getSize(
          find.widgetWithText(OutlinedButton, 'Ir para a Fila'),
        );
        expect(queueBtnSize.height, greaterThanOrEqualTo(44));

        final nextGameBtnSize = tester.getSize(
          find.widgetWithText(FilledButton, 'Próximo Jogo'),
        );
        expect(nextGameBtnSize.height, greaterThanOrEqualTo(44));

        // Toca em Ir para a Fila
        await tester.tap(find.text('Ir para a Fila'));
        await tester.pumpAndSettle();

        expect(queueTapped, isTrue);
        await _disposeTestApp(tester);
      },
    );

    testWidgets(
      'atalho Próximo Jogo no diálogo de confirmação dispara callback correto',
      (tester) async {
        final db = memoryDb();
        addTearDown(db.close);

        await _seedMatch(db);

        var nextGameTapped = false;
        await tester.pumpWidget(
          createTestApp(db: db, onNextGame: () => nextGameTapped = true),
        );
        await tester.pumpAndSettle();

        // Abre painel Encerrar
        await tester.tap(find.text(ptL10n.matchAdminEnd));
        await tester.pumpAndSettle();

        // Escolhe Finalizar com o placar atual
        await tester.tap(find.text(ptL10n.matchAdminEndOption1Title));
        await tester.pumpAndSettle();

        // Toca em Próximo Jogo
        await tester.tap(find.text('Próximo Jogo'));
        await tester.pumpAndSettle();

        expect(nextGameTapped, isTrue);
        await _disposeTestApp(tester);
      },
    );
  });
}
