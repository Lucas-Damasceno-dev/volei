import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:volei/app/theme.dart';
import 'package:volei/app/theme_mode.dart';
import 'package:volei/features/confrontos/confrontos_screen.dart';
import 'package:volei/features/confrontos/strings.dart';
import 'package:volei/features/draw/strings.dart';
import 'package:volei/features/drill_editor/drill_editor_screen.dart';
import 'package:volei/features/drill_editor/strings.dart';
import 'package:volei/features/drill_player/drill_player_controller.dart';
import 'package:volei/features/drill_player/drill_player_screen.dart';
import 'package:volei/features/drill_player/strings.dart';
import 'package:volei/features/feedback/strings.dart';
import 'package:volei/features/match_admin/match_admin_screen.dart';
import 'package:volei/features/match_admin/strings.dart';
import 'package:volei/features/notifications/strings.dart';
import 'package:volei/features/onboarding/strings.dart';
import 'package:volei/features/player/strings.dart';
import 'package:volei/features/queue/strings.dart';
import 'package:volei/features/rotation/rotation_screen.dart';
import 'package:volei/features/rotation/strings.dart';
import 'package:volei/features/rules/strings.dart';
import 'package:volei/features/scout/scout_screen.dart';
import 'package:volei/features/scout/strings.dart';
import 'package:volei/features/settings/strings.dart';
import 'package:volei/features/solo/solo_screen.dart';
import 'package:volei/features/solo/strings.dart';
import 'package:volei/features/stats/stats_screen.dart';
import 'package:volei/features/stats/strings.dart';
import 'package:volei/features/training/strings.dart';
import 'package:volei/features/training/training_screen.dart';
import 'package:volei/features/turma/strings.dart';
import 'package:volei/main.dart';

Future<ProviderContainer> pumpApp(WidgetTester tester) async {
  final container = ProviderContainer(
    overrides: [drillPlayerAutoTimersProvider.overrideWithValue(false)],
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

  testWidgets('na aba Turma, toca em Turma recorrente e abre a TurmaScreen', (
    tester,
  ) async {
    await pumpApp(tester);
    await tester.tap(find.text('Turma'));
    await tester.pumpAndSettle();
    expect(find.text('TURMA'), findsOneWidget);

    final link = find.text('Turma recorrente');
    await tester.scrollUntilVisible(link, 200);
    await tester.tap(link);
    await tester.pumpAndSettle();

    expect(find.text(TurmaStrings.turmaName.toUpperCase()), findsOneWidget);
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

  testWidgets(
    'em Configurações, toca em Regras do vôlei e abre a RulesScreen',
    (tester) async {
      await pumpApp(tester);
      expect(find.text('INÍCIO'), findsOneWidget);

      final link = find.text('Configurações');
      await tester.scrollUntilVisible(link, 200);
      await tester.tap(link);
      await tester.pumpAndSettle();

      final rulesLink = find.text(SettingsStrings.volleyballRules);
      await tester.scrollUntilVisible(
        rulesLink,
        200,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.drag(find.byType(Scrollable).last, const Offset(0, -150));
      await tester.pumpAndSettle();
      await tester.tap(rulesLink);
      await tester.pumpAndSettle();

      expect(find.text(RulesStrings.title), findsOneWidget);
    },
  );

  testWidgets('na aba Início, toca em Configurações e abre a SettingsScreen', (
    tester,
  ) async {
    await pumpApp(tester);
    expect(find.text('INÍCIO'), findsOneWidget);

    final link = find.text('Configurações');
    await tester.scrollUntilVisible(link, 200);
    await tester.tap(link);
    await tester.pumpAndSettle();

    expect(find.text(SettingsStrings.title.toUpperCase()), findsOneWidget);
  });

  testWidgets('na aba Início, toca em Perfil e abre a PlayerScreen', (
    tester,
  ) async {
    await pumpApp(tester);
    expect(find.text('INÍCIO'), findsOneWidget);

    final link = find.text('Perfil');
    await tester.scrollUntilVisible(link, 200);
    await tester.tap(link);
    await tester.pumpAndSettle();

    expect(find.text(PlayerStrings.skillsSection), findsOneWidget);
  });

  testWidgets(
    'na aba Início, toca em Notificações e abre a NotificationsScreen',
    (tester) async {
      await pumpApp(tester);
      expect(find.text('INÍCIO'), findsOneWidget);

      final link = find.text('Notificações');
      await tester.scrollUntilVisible(link, 200);
      await tester.tap(link);
      await tester.pumpAndSettle();

      expect(find.text(NotificationsStrings.title), findsOneWidget);
    },
  );

  testWidgets('na aba Início, toca em Feedback e abre a FeedbackScreen', (
    tester,
  ) async {
    await pumpApp(tester);
    expect(find.text('INÍCIO'), findsOneWidget);

    final link = find.text('Feedback');
    await tester.scrollUntilVisible(link, 200);
    await tester.tap(link);
    await tester.pumpAndSettle();

    expect(find.text(FeedbackStrings.title), findsOneWidget);
  });

  testWidgets('na aba Início, toca em Primeiro uso e abre a OnboardingScreen', (
    tester,
  ) async {
    await pumpApp(tester);
    expect(find.text('INÍCIO'), findsOneWidget);

    final link = find.text('Primeiro uso');
    await tester.scrollUntilVisible(link, 200);
    await tester.tap(link);
    await tester.pumpAndSettle();

    expect(find.text(OnboardingStrings.heroTitle), findsOneWidget);
  });

  testWidgets('em TurmaScreen, tocar em Montar times abre a DrawScreen', (
    tester,
  ) async {
    await pumpApp(tester);
    await tester.tap(find.text('Turma'));
    await tester.pumpAndSettle();

    final link = find.text('Turma recorrente');
    await tester.scrollUntilVisible(link, 200);
    await tester.tap(link);
    await tester.pumpAndSettle();

    expect(find.text(TurmaStrings.turmaName.toUpperCase()), findsOneWidget);

    final buildTeamsBtn = find.text(TurmaStrings.btnBuildTeams);
    await tester.scrollUntilVisible(buildTeamsBtn, 200);
    await tester.tap(buildTeamsBtn);
    await tester.pumpAndSettle();

    expect(find.text(DrawStrings.title), findsOneWidget);
  });

  testWidgets(
    'em NotificationsScreen, tocar em Escolher o que notificar abre SettingsScreen',
    (tester) async {
      await pumpApp(tester);
      final link = find.text('Notificações');
      await tester.scrollUntilVisible(link, 200);
      await tester.tap(link);
      await tester.pumpAndSettle();

      expect(find.text(NotificationsStrings.title), findsOneWidget);

      final settingsLink = find.text(NotificationsStrings.settingsLink);
      await tester.scrollUntilVisible(
        settingsLink,
        200,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.tap(settingsLink);
      await tester.pumpAndSettle();

      expect(find.text(SettingsStrings.title.toUpperCase()), findsOneWidget);
    },
  );

  testWidgets(
    'na aba Jogo, toca em Scout ao vivo e abre a ScoutScreen fora do shell',
    (tester) async {
      await pumpApp(tester);
      await tester.tap(find.text('Jogo'));
      await tester.pumpAndSettle();
      expect(find.text('JOGO'), findsOneWidget);

      final link = find.text('Scout ao vivo');
      await tester.scrollUntilVisible(link, 200);
      await tester.tap(link);
      await tester.pumpAndSettle();

      expect(find.byType(ScoutScreen), findsOneWidget);
      expect(find.text(ScoutStrings.manageButton), findsOneWidget);

      // Callback onManage abre MatchAdminScreen
      await tester.tap(find.text(ScoutStrings.manageButton));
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

      final link = find.text('Scout ao vivo');
      await tester.scrollUntilVisible(link, 200);
      await tester.tap(link);
      await tester.pumpAndSettle();

      expect(find.byType(ScoutScreen), findsOneWidget);
      await tester.tap(find.text('R3 ›'));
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

    final link = find.text('Scout ao vivo');
    await tester.scrollUntilVisible(link, 200);
    await tester.tap(link);
    await tester.pumpAndSettle();

    expect(find.byType(ScoutScreen), findsOneWidget);
    final exitBtn = find.bySemanticsLabel(ScoutStrings.exitGameAria);
    await tester.tap(exitBtn);
    await tester.pumpAndSettle();

    expect(find.text('JOGO'), findsOneWidget);
  });

  testWidgets(
    'na aba Jogo, toca em Gerenciar partida e abre a MatchAdminScreen',
    (tester) async {
      await pumpApp(tester);
      await tester.tap(find.text('Jogo'));
      await tester.pumpAndSettle();
      expect(find.text('JOGO'), findsOneWidget);

      final link = find.text('Gerenciar partida');
      await tester.scrollUntilVisible(link, 200);
      await tester.tap(link);
      await tester.pumpAndSettle();

      expect(find.byType(MatchAdminScreen), findsOneWidget);
      expect(find.text(MatchAdminStrings.title), findsOneWidget);

      // Callback onBack retorna para /jogo
      final backBtn = find.bySemanticsLabel(MatchAdminStrings.backLabel);
      await tester.tap(backBtn);
      await tester.pumpAndSettle();
      expect(find.byType(MatchAdminScreen), findsNothing);
      expect(find.text('Gerenciar partida'), findsOneWidget);
    },
  );

  testWidgets(
    'na aba Stats, toca no banner de confrontos e abre ConfrontosScreen',
    (tester) async {
      await pumpApp(tester);
      await tester.tap(find.text('Stats'));
      await tester.pumpAndSettle();
      expect(find.byType(StatsScreen), findsOneWidget);

      final banner = find.text(StatsStrings.confrontosBanner);
      await tester.scrollUntilVisible(banner, 200);
      await tester.tap(banner);
      await tester.pumpAndSettle();

      expect(find.byType(ConfrontosScreen), findsOneWidget);
      expect(find.text(ConfrontosStrings.title), findsOneWidget);

      // Volta para StatsScreen
      final backBtn = find.bySemanticsLabel(ConfrontosStrings.back);
      await tester.tap(backBtn);
      await tester.pumpAndSettle();
      expect(find.byType(StatsScreen), findsOneWidget);
    },
  );

  testWidgets(
    'na aba Stats, toca no card de treino sugerido e abre a TrainingScreen',
    (tester) async {
      await pumpApp(tester);
      await tester.tap(find.text('Stats'));
      await tester.pumpAndSettle();
      expect(find.byType(StatsScreen), findsOneWidget);

      final trainingFinder = find.textContaining(
        StatsStrings.trainingSuggestedPrefix,
      );
      await tester.scrollUntilVisible(trainingFinder, 200);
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

    final soloCard = find.text(TrainingStrings.soloTitle);
    await tester.scrollUntilVisible(soloCard, 200);
    await tester.tap(soloCard);
    await tester.pumpAndSettle();

    expect(find.byType(SoloScreen), findsOneWidget);
    expect(find.text(SoloStrings.title), findsOneWidget);

    // Em SoloScreen, toca em COMEÇAR e abre DrillPlayerScreen (/treinos/execucao)
    final startSession = find.text(SoloStrings.startSession);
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

    final newDrillBtn = find.text(TrainingStrings.newDrill);
    await tester.scrollUntilVisible(newDrillBtn, 200);
    await tester.tap(newDrillBtn);
    await tester.pumpAndSettle();

    expect(find.byType(DrillEditorScreen), findsOneWidget);
    expect(find.text(DrillEditorStrings.screenKicker), findsOneWidget);

    // Voltar retorna para TrainingScreen
    final backBtn = find.bySemanticsLabel(DrillEditorStrings.back);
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

      final startBtn = find.text(TrainingStrings.startTraining);
      await tester.scrollUntilVisible(startBtn, 200);
      await tester.tap(startBtn);
      await tester.pumpAndSettle();

      expect(find.byType(DrillPlayerScreen), findsOneWidget);
      expect(
        find.text(DrillPlayerStrings.drillTitle.toUpperCase()),
        findsOneWidget,
      );

      // Fecha o player e volta para TrainingScreen
      final closeBtn = find.bySemanticsLabel(DrillPlayerStrings.closeTraining);
      await tester.tap(closeBtn);
      await tester.pumpAndSettle();
      expect(find.byType(TrainingScreen), findsOneWidget);
    },
  );
}
