import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:volei/app/router.dart';
import 'package:volei/app/theme.dart';
import 'package:volei/app/theme_mode.dart';
import 'package:volei/data/data.dart';
import 'package:volei/features/confrontos/confrontos_screen.dart';
import 'package:volei/features/draw/draw_screen.dart';
import 'package:volei/features/drill_editor/drill_editor_screen.dart';
import 'package:volei/features/drill_player/drill_player_controller.dart';
import 'package:volei/features/drill_player/drill_player_screen.dart';
import 'package:volei/features/game_hub/game_hub.dart';
import 'package:volei/features/home/home.dart';
import 'package:volei/features/match_admin/match_admin_screen.dart';
import 'package:volei/features/queue/queue_screen.dart';
import 'package:volei/features/rotation/rotation_screen.dart';
import 'package:volei/features/scout/scout_screen.dart';
import 'package:volei/features/season/season_screen.dart';
import 'package:volei/features/solo/solo_screen.dart';
import 'package:volei/features/stats/stats_screen.dart';
import 'package:volei/features/training/training_screen.dart';
import 'package:volei/features/turma/turma_screen.dart';
import 'package:volei/main.dart';
import 'package:volei/ui/local_notifications.dart';

import 'helpers/db.dart';
import 'helpers/l10n.dart';

Future<void> _seedBlockEData(AppDatabase db) async {
  await db
      .into(db.players)
      .insert(
        PlayersCompanion.insert(
          id: 'p-rafael',
          nome: 'Rafael',
          apelido: const Value('Rafael'),
          posicao: 'opposite',
          mao: 'right',
          convidado: const Value(false),
          notas: const Value('{}'),
          elo: const Value(1284.0),
          jogos: const Value(23),
        ),
      );
  await db
      .into(db.matches)
      .insert(
        MatchesCompanion.insert(
          id: 'm-1',
          regras: '{}',
          times: '{"home": ["p-rafael"], "away": []}',
          status: 'finalizada',
        ),
      );
}

Future<ProviderContainer> pumpApp(
  WidgetTester tester, {
  Future<void> Function(AppDatabase db)? seed,
}) async {
  final db = memoryDb();
  addTearDown(db.close);
  if (seed != null) {
    await seed(db);
  }
  final container = ProviderContainer(
    overrides: [
      drillPlayerAutoTimersProvider.overrideWithValue(false),
      localNotifierProvider.overrideWithValue(const NoopLocalNotifier()),
      onboardingAutoOpenProvider.overrideWithValue(false),
      dbOverride(db),
    ],
  );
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
    expect(find.byType(StatsScreen), findsOneWidget);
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

  testWidgets(
    'tocar na aba Turma mostra TurmaScreen vazia e não mostra Em construção',
    (tester) async {
      await pumpApp(tester);
      await tester.tap(find.text('Turma'));
      await tester.pumpAndSettle();

      expect(find.byType(TurmaScreen), findsOneWidget);
      expect(find.text(ptL10n.turmaEmptyTitle.toUpperCase()), findsOneWidget);
      expect(find.text(ptL10n.underConstruction), findsNothing);
      expect(find.text(ptL10n.underConstructionBody), findsNothing);
    },
  );

  testWidgets('na aba Turma com turma, toca na fila e abre a QueueScreen', (
    tester,
  ) async {
    final container = await pumpApp(tester);
    await container
        .read(turmaRepositoryProvider)
        .createTurma(
          TurmasCompanion.insert(
            id: 't1',
            nome: ptL10n.turmaName,
            weekday: 4,
            hour: 19,
          ),
        );
    await tester.tap(find.text('Turma'));
    await tester.pumpAndSettle();
    expect(find.byType(TurmaScreen), findsOneWidget);

    final queueBtn = find.byIcon(Icons.format_list_numbered);
    await tester.tap(queueBtn);
    await tester.pumpAndSettle();

    expect(find.byType(QueueScreen), findsOneWidget);
    expect(find.text(ptL10n.queueKicker), findsOneWidget);
  });

  testWidgets('na aba Jogo, toca em Rotação e abre a RotationScreen', (
    tester,
  ) async {
    await pumpApp(tester);
    await tester.tap(find.text('Jogo'));
    await tester.pumpAndSettle();
    expect(find.byType(GameHubScreen), findsOneWidget);

    final link = find.text(ptL10n.gameHubRotation);
    await tester.scrollUntilVisible(link, 200);
    await tester.tap(link);
    await tester.pumpAndSettle();

    expect(find.byType(RotationScreen), findsOneWidget);
    expect(find.text(ptL10n.rotationSemSobreposicao), findsOneWidget);
  });

  testWidgets(
    'tocar na aba Jogo mostra o hub e tocar em Marcar placar abre o scout',
    (tester) async {
      await pumpApp(tester);
      await tester.tap(find.text('Jogo'));
      await tester.pumpAndSettle();

      expect(find.byType(GameHubScreen), findsOneWidget);
      expect(find.text(ptL10n.gameHubKicker), findsOneWidget);
      expect(find.text(ptL10n.underConstruction), findsNothing);

      final scoutBtn = find.text(ptL10n.gameHubMarkScore);
      await tester.tap(scoutBtn);
      await tester.pumpAndSettle();

      expect(find.byType(ScoutScreen), findsOneWidget);
      expect(find.text(ptL10n.scoutManageButton), findsOneWidget);
    },
  );

  testWidgets('na aba Jogo, toca em Fila e abre a QueueScreen', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('Jogo'));
    await tester.pumpAndSettle();
    expect(find.byType(GameHubScreen), findsOneWidget);

    final link = find.text(ptL10n.gameHubQueue);
    await tester.scrollUntilVisible(link, 200);
    await tester.tap(link);
    await tester.pumpAndSettle();

    expect(find.byType(QueueScreen), findsOneWidget);
    expect(find.text(ptL10n.queueKicker), findsOneWidget);
  });

  testWidgets(
    'em Configurações, toca em Regras do vôlei e abre a RulesScreen',
    (tester) async {
      await pumpApp(tester);
      expect(find.text('INÍCIO'), findsOneWidget);

      await tester.tap(find.byKey(HomeScreen.shortcutsMenuButtonKey));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Configurações'));
      await tester.pumpAndSettle();

      final rulesLink = find.text(ptL10n.settingsVolleyballRules);
      await tester.scrollUntilVisible(
        rulesLink,
        200,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.drag(find.byType(Scrollable).last, const Offset(0, -150));
      await tester.pumpAndSettle();
      await tester.tap(rulesLink);
      await tester.pumpAndSettle();

      expect(find.text(ptL10n.rulesTitle), findsOneWidget);
    },
  );

  testWidgets('na aba Início, toca em Criar turma e abre a TurmaSetupScreen', (
    tester,
  ) async {
    await pumpApp(tester);
    expect(find.text('INÍCIO'), findsOneWidget);

    final btnCreate = find.text(ptL10n.homeBtnCreateTurma);
    await tester.scrollUntilVisible(
      btnCreate,
      100,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(btnCreate);
    await tester.pumpAndSettle();

    expect(
      find.text(ptL10n.turmaSetupStep1Title.toUpperCase()),
      findsOneWidget,
    );
  });

  testWidgets('na aba Início, toca em Configurações e abre a SettingsScreen', (
    tester,
  ) async {
    await pumpApp(tester);
    expect(find.text('INÍCIO'), findsOneWidget);

    await tester.tap(find.byKey(HomeScreen.shortcutsMenuButtonKey));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Configurações'));
    await tester.pumpAndSettle();

    expect(find.text(ptL10n.settingsTitle.toUpperCase()), findsOneWidget);
  });

  testWidgets('na aba Início, toca em Perfil e abre a PlayerScreen', (
    tester,
  ) async {
    await pumpApp(tester, seed: _seedBlockEData);
    expect(find.text('INÍCIO'), findsOneWidget);

    await tester.tap(find.byKey(HomeScreen.shortcutsMenuButtonKey));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Perfil'));
    await tester.pumpAndSettle();

    expect(find.text(ptL10n.playerSkillsSection), findsOneWidget);
  });

  testWidgets(
    'na aba Início, toca em Notificações e abre a NotificationsScreen',
    (tester) async {
      await pumpApp(tester);
      expect(find.text('INÍCIO'), findsOneWidget);

      await tester.tap(find.byKey(HomeScreen.shortcutsMenuButtonKey));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Notificações'));
      await tester.pumpAndSettle();

      expect(find.text(ptL10n.notificationsTitle), findsOneWidget);
    },
  );

  testWidgets('na aba Início, toca em Feedback e abre a FeedbackScreen', (
    tester,
  ) async {
    await pumpApp(tester);
    expect(find.text('INÍCIO'), findsOneWidget);

    await tester.tap(find.byKey(HomeScreen.shortcutsMenuButtonKey));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Feedback'));
    await tester.pumpAndSettle();

    expect(find.text(ptL10n.feedbackTitle), findsOneWidget);
  });

  testWidgets('na aba Início, toca em Primeiro uso e abre a OnboardingScreen', (
    tester,
  ) async {
    await pumpApp(tester);
    expect(find.text('INÍCIO'), findsOneWidget);

    await tester.tap(find.byKey(HomeScreen.shortcutsMenuButtonKey));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Primeiro uso'));
    await tester.pumpAndSettle();

    expect(find.text(ptL10n.onboardingHeroTitle), findsOneWidget);
  });

  testWidgets('em TurmaScreen, tocar em Montar times abre a DrawScreen', (
    tester,
  ) async {
    final container = await pumpApp(tester);
    await container
        .read(turmaRepositoryProvider)
        .createTurma(
          TurmasCompanion.insert(
            id: 't1',
            nome: ptL10n.turmaName,
            weekday: 4,
            hour: 19,
          ),
        );
    await tester.tap(find.text('Turma'));
    await tester.pumpAndSettle();

    expect(find.text(ptL10n.turmaName.toUpperCase()), findsOneWidget);

    final buildTeamsBtn = find.text(ptL10n.turmaBtnBuildTeams);
    await tester.scrollUntilVisible(buildTeamsBtn, 200);
    await tester.tap(buildTeamsBtn);
    await tester.pumpAndSettle();

    expect(find.byType(DrawScreen), findsOneWidget);
    expect(find.text(ptL10n.drawTitle), findsOneWidget);
  });

  testWidgets(
    'em NotificationsScreen, tocar em Escolher o que notificar abre SettingsScreen',
    (tester) async {
      await pumpApp(tester);
      await tester.tap(find.byKey(HomeScreen.shortcutsMenuButtonKey));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Notificações'));
      await tester.pumpAndSettle();

      expect(find.text(ptL10n.notificationsTitle), findsOneWidget);

      final settingsLink = find.text(ptL10n.notificationsSettingsLink);
      await tester.scrollUntilVisible(
        settingsLink,
        200,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.tap(settingsLink);
      await tester.pumpAndSettle();

      expect(find.text(ptL10n.settingsTitle.toUpperCase()), findsOneWidget);
    },
  );

  testWidgets(
    'na aba Jogo, toca em Marcar placar e abre a ScoutScreen fora do shell',
    (tester) async {
      await pumpApp(tester);
      await tester.tap(find.text('Jogo'));
      await tester.pumpAndSettle();
      expect(find.byType(GameHubScreen), findsOneWidget);

      final link = find.text(ptL10n.gameHubMarkScore);
      await tester.scrollUntilVisible(link, 200);
      await tester.tap(link);
      await tester.pumpAndSettle();

      expect(find.byType(ScoutScreen), findsOneWidget);
      expect(find.text(ptL10n.scoutManageButton), findsOneWidget);

      // Callback onManage abre MatchAdminScreen
      await tester.tap(find.text(ptL10n.scoutManageButton));
      await tester.pumpAndSettle();
      expect(find.byType(MatchAdminScreen), findsOneWidget);
    },
  );

  testWidgets(
    'em ScoutScreen, toca no rótulo de rotação e abre a RotationScreen',
    (tester) async {
      await pumpApp(tester);
      await tester.tap(find.text('Jogo'));
      await tester.pumpAndSettle();

      final link = find.text(ptL10n.gameHubMarkScore);
      await tester.scrollUntilVisible(link, 200);
      await tester.tap(link);
      await tester.pumpAndSettle();

      expect(find.byType(ScoutScreen), findsOneWidget);
      await tester.tap(find.text('R1 ›'));
      await tester.pumpAndSettle();

      expect(find.byType(RotationScreen), findsOneWidget);
    },
  );

  testWidgets('em ScoutScreen, toca no botão de sair e retorna para Jogo', (
    tester,
  ) async {
    await pumpApp(tester);
    await tester.tap(find.text('Jogo'));
    await tester.pumpAndSettle();

    final link = find.text(ptL10n.gameHubMarkScore);
    await tester.scrollUntilVisible(link, 200);
    await tester.tap(link);
    await tester.pumpAndSettle();

    expect(find.byType(ScoutScreen), findsOneWidget);
    final exitBtn = find.bySemanticsLabel(ptL10n.scoutExitGameAria);
    await tester.tap(exitBtn);
    await tester.pumpAndSettle();

    expect(find.byType(GameHubScreen), findsOneWidget);
  });

  testWidgets(
    'na aba Jogo, toca em Gerenciar partida e abre a MatchAdminScreen',
    (tester) async {
      await pumpApp(tester);
      await tester.tap(find.text('Jogo'));
      await tester.pumpAndSettle();
      expect(find.byType(GameHubScreen), findsOneWidget);

      final link = find.text(ptL10n.gameHubManageMatch);
      await tester.scrollUntilVisible(link, 200);
      await tester.tap(link);
      await tester.pumpAndSettle();

      expect(find.byType(MatchAdminScreen), findsOneWidget);
      expect(find.text(ptL10n.matchAdminTitle), findsOneWidget);

      // Callback onBack retorna para /jogo
      final backBtn = find.bySemanticsLabel(ptL10n.matchAdminBackLabel);
      await tester.tap(backBtn);
      await tester.pumpAndSettle();
      expect(find.byType(MatchAdminScreen), findsNothing);
      expect(find.text(ptL10n.gameHubManageMatch), findsOneWidget);
    },
  );

  testWidgets(
    'na aba Stats, toca no banner de confrontos e abre ConfrontosScreen',
    (tester) async {
      await pumpApp(tester, seed: _seedBlockEData);
      await tester.tap(find.text('Stats'));
      await tester.pumpAndSettle();
      expect(find.byType(StatsScreen), findsOneWidget);

      final banner = find.text(ptL10n.statsConfrontosBanner);
      await tester.scrollUntilVisible(banner, 200);
      await tester.tap(banner);
      await tester.pumpAndSettle();

      expect(find.byType(ConfrontosScreen), findsOneWidget);
      expect(find.text(ptL10n.confrontosTitle), findsOneWidget);

      // Volta para StatsScreen
      final backBtn = find.bySemanticsLabel(ptL10n.confrontosBack);
      await tester.tap(backBtn);
      await tester.pumpAndSettle();
      expect(find.byType(StatsScreen), findsOneWidget);
    },
  );

  testWidgets('na aba Stats, toca no banner da temporada e abre SeasonScreen', (
    tester,
  ) async {
    await pumpApp(tester, seed: _seedBlockEData);
    await tester.tap(find.text('Stats'));
    await tester.pumpAndSettle();

    final banner = find.text(ptL10n.statsSeasonBanner);
    await tester.scrollUntilVisible(banner, 200);
    await tester.tap(banner);
    await tester.pumpAndSettle();
    expect(find.byType(SeasonScreen), findsOneWidget);
  });

  testWidgets(
    'na aba Stats sem partidas, exibe estado vazio AINDA SEM PARTIDAS',
    (tester) async {
      await pumpApp(tester);
      await tester.tap(find.text('Stats'));
      await tester.pumpAndSettle();
      expect(find.byType(StatsScreen), findsOneWidget);
      expect(find.text(ptL10n.statsEmptyTitle.toUpperCase()), findsOneWidget);
    },
  );

  testWidgets(
    'na aba Stats, toca no card de treino sugerido e abre a TrainingScreen',
    (tester) async {
      await pumpApp(tester, seed: _seedBlockEData);
      await tester.tap(find.text('Stats'));
      await tester.pumpAndSettle();
      expect(find.byType(StatsScreen), findsOneWidget);

      final trainingFinder = find.textContaining(
        ptL10n.statsTrainingSuggestedPrefix,
      );
      await tester.scrollUntilVisible(trainingFinder, 200);
      // Último card da lista: garante que não fica sob a barra de abas.
      await tester.drag(find.byType(ListView).first, const Offset(0, -300));
      await tester.pumpAndSettle();
      await tester.tap(trainingFinder);
      await tester.pumpAndSettle();

      expect(find.byType(TrainingScreen), findsOneWidget);
    },
  );

  testWidgets('na aba Treinos, toca em Treino sozinho e abre a SoloScreen', (
    tester,
  ) async {
    await pumpApp(tester);
    await tester.tap(find.text('Treinos'));
    await tester.pumpAndSettle();
    expect(find.byType(TrainingScreen), findsOneWidget);

    final soloCard = find.text(ptL10n.trainingSoloTitle);
    await tester.scrollUntilVisible(soloCard, 200);
    await tester.tap(soloCard);
    await tester.pumpAndSettle();

    expect(find.byType(SoloScreen), findsOneWidget);
    expect(find.text(ptL10n.soloTitle), findsOneWidget);

    // Em SoloScreen, toca em COMEÇAR e abre DrillPlayerScreen (/treinos/execucao)
    final startSession = find.text(ptL10n.soloStartSession);
    await tester.scrollUntilVisible(
      startSession,
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(startSession);
    await tester.pumpAndSettle();

    expect(find.byType(DrillPlayerScreen), findsOneWidget);
  });

  testWidgets('na aba Treinos, toca em Exercício e abre a DrillEditorScreen', (
    tester,
  ) async {
    await pumpApp(tester);
    await tester.tap(find.text('Treinos'));
    await tester.pumpAndSettle();
    expect(find.byType(TrainingScreen), findsOneWidget);

    final newDrillBtn = find.text(ptL10n.trainingNewDrill);
    await tester.scrollUntilVisible(newDrillBtn, 200);
    await tester.tap(newDrillBtn);
    await tester.pumpAndSettle();

    expect(find.byType(DrillEditorScreen), findsOneWidget);
    expect(find.text(ptL10n.drillEditorScreenKicker), findsOneWidget);

    // Voltar retorna para TrainingScreen
    final backBtn = find.bySemanticsLabel(ptL10n.drillEditorBack);
    await tester.tap(backBtn);
    await tester.pumpAndSettle();
    expect(find.byType(TrainingScreen), findsOneWidget);
  });

  testWidgets(
    'na aba Treinos, toca em INICIAR TREINO e abre a DrillPlayerScreen',
    (tester) async {
      await pumpApp(tester);
      await tester.tap(find.text('Treinos'));
      await tester.pumpAndSettle();
      expect(find.byType(TrainingScreen), findsOneWidget);

      final startBtn = find.text(ptL10n.trainingStartTraining);
      await tester.scrollUntilVisible(startBtn, 200);
      await tester.tap(startBtn);
      await tester.pumpAndSettle();

      expect(find.byType(DrillPlayerScreen), findsOneWidget);
      expect(
        find.text(ptL10n.drillPlayerDrillTitle.toUpperCase()),
        findsOneWidget,
      );

      // Fecha o player e volta para TrainingScreen
      final closeBtn = find.bySemanticsLabel(ptL10n.drillPlayerCloseTraining);
      await tester.tap(closeBtn);
      await tester.pumpAndSettle();
      expect(find.byType(TrainingScreen), findsOneWidget);
    },
  );
}
