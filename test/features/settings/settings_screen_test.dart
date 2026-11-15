import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:volei/app/theme.dart';
import 'package:volei/app/theme_mode.dart';
import 'package:volei/features/settings/settings.dart';

Widget _buildTestApp({
  VoleiColors colors = VoleiColors.night,
  ProviderContainer? container,
  VoidCallback? onBack,
  VoidCallback? onProfileTap,
  VoidCallback? onFeedbackTap,
  VoidCallback? onRulesTap,
  VoidCallback? onOnboardingTap,
  VoidCallback? onExportData,
  VoidCallback? onDeleteAccount,
  Widget? home,
}) {
  final child = MaterialApp(
    theme: buildTheme(colors),
    home:
        home ??
        Scaffold(
          body: SettingsScreen(
            onBack: onBack,
            onProfileTap: onProfileTap,
            onFeedbackTap: onFeedbackTap,
            onRulesTap: onRulesTap,
            onOnboardingTap: onOnboardingTap,
            onExportData: onExportData,
            onDeleteAccount: onDeleteAccount,
          ),
        ),
  );

  if (container != null) {
    return UncontrolledProviderScope(container: container, child: child);
  }
  return ProviderScope(child: child);
}

void _setLargeTestViewport(WidgetTester tester) {
  tester.view.physicalSize = const Size(800, 2400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

void main() {
  group('SettingsScreen', () {
    testWidgets('renderiza todos os elementos do protótipo no tema Night', (
      tester,
    ) async {
      _setLargeTestViewport(tester);
      await tester.pumpWidget(_buildTestApp());
      await tester.pumpAndSettle();

      // Header
      expect(find.text(SettingsStrings.title.toUpperCase()), findsOneWidget);
      expect(find.byIcon(Icons.chevron_left), findsOneWidget);

      // Perfil
      expect(find.text(SettingsStrings.myProfile), findsOneWidget);
      expect(find.text(SettingsStrings.defaultProfileInitials), findsOneWidget);
      expect(find.text(SettingsStrings.defaultProfileSubtitle), findsOneWidget);

      // Aparência e idioma
      expect(find.text(SettingsStrings.appearanceAndLanguage), findsOneWidget);
      expect(find.text(SettingsStrings.themeNight), findsOneWidget);
      expect(find.text(SettingsStrings.themeSun), findsOneWidget);
      expect(find.text(SettingsStrings.themeAuto), findsOneWidget);
      expect(find.text(SettingsStrings.themeHintNight), findsOneWidget);
      expect(find.text(SettingsStrings.langPt), findsOneWidget);
      expect(find.text(SettingsStrings.langEn), findsOneWidget);

      // Notificações
      expect(find.text(SettingsStrings.notifications), findsOneWidget);
      expect(find.text(SettingsStrings.notifTurmaOpened), findsOneWidget);
      expect(find.text(SettingsStrings.notifWaitlistLeft), findsOneWidget);
      expect(find.text(SettingsStrings.notifGameReminder), findsOneWidget);
      expect(find.text(SettingsStrings.notifFeedbackReply), findsOneWidget);

      // Regras da turma
      expect(find.text(SettingsStrings.defaultTurmaRules), findsOneWidget);
      expect(find.text(SettingsStrings.pointsPerSet), findsOneWidget);
      expect(find.text('25'), findsOneWidget);
      expect(find.text(SettingsStrings.winsToRest), findsOneWidget);
      expect(find.text('2'), findsOneWidget);
      expect(find.text(SettingsStrings.spotsPerDate), findsOneWidget);
      expect(find.text('18'), findsOneWidget);
      expect(find.text(SettingsStrings.listOpensBefore), findsOneWidget);
      expect(find.text('48h'), findsOneWidget);

      // Privacidade
      expect(find.text(SettingsStrings.privacy), findsOneWidget);
      expect(find.text(SettingsStrings.whoSeesPlayerNotes), findsOneWidget);
      expect(find.text(SettingsStrings.noteVisAdmins), findsOneWidget);
      expect(find.text(SettingsStrings.noteVisSelf), findsOneWidget);
      expect(find.text(SettingsStrings.noteVisAll), findsOneWidget);
      expect(find.text(SettingsStrings.eloRankingMatches), findsOneWidget);
      expect(find.text(SettingsStrings.eloAll), findsOneWidget);
      expect(find.text(SettingsStrings.eloSelf), findsOneWidget);

      // LGPD
      expect(find.text(SettingsStrings.yourDataLgpd), findsOneWidget);
      expect(find.text(SettingsStrings.exportData), findsOneWidget);
      expect(find.text(SettingsStrings.exportFormats), findsOneWidget);
      expect(find.text(SettingsStrings.deleteAccount), findsOneWidget);

      // Ajuda
      expect(find.text(SettingsStrings.help), findsOneWidget);
      expect(
        find.text(SettingsStrings.feedbackBugsSuggestions),
        findsOneWidget,
      );
      expect(find.text(SettingsStrings.volleyballRules), findsOneWidget);
      expect(find.text(SettingsStrings.replayOnboarding), findsOneWidget);
      expect(find.text(SettingsStrings.footerVersion), findsOneWidget);
    });

    testWidgets('renderiza sem erros ou overflow no tema Sol', (tester) async {
      _setLargeTestViewport(tester);
      await tester.pumpWidget(_buildTestApp(colors: VoleiColors.sun));
      await tester.pumpAndSettle();

      expect(find.text(SettingsStrings.title.toUpperCase()), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'selecionar tema altera o themePrefProvider e atualiza o hint textual',
      (tester) async {
        _setLargeTestViewport(tester);
        final container = ProviderContainer();
        addTearDown(container.dispose);

        await tester.pumpWidget(_buildTestApp(container: container));
        await tester.pumpAndSettle();

        expect(container.read(themePrefProvider), ThemePref.night);
        expect(find.text(SettingsStrings.themeHintNight), findsOneWidget);

        // Toca em "Sol"
        await tester.tap(find.text(SettingsStrings.themeSun));
        await tester.pumpAndSettle();

        expect(container.read(themePrefProvider), ThemePref.sun);
        expect(find.text(SettingsStrings.themeHintSun), findsOneWidget);

        // Toca em "Automático"
        await tester.tap(find.text(SettingsStrings.themeAuto));
        await tester.pumpAndSettle();

        expect(container.read(themePrefProvider), ThemePref.auto);
        expect(find.text(SettingsStrings.themeHintAuto), findsOneWidget);
      },
    );

    testWidgets('alternar idioma altera a seleção no controle segmentado', (
      tester,
    ) async {
      _setLargeTestViewport(tester);
      final container = ProviderContainer();
      addTearDown(container.dispose);

      await tester.pumpWidget(_buildTestApp(container: container));
      await tester.pumpAndSettle();

      expect(container.read(settingsProvider).language, LanguagePref.pt);

      await tester.tap(find.text(SettingsStrings.langEn));
      await tester.pumpAndSettle();

      expect(container.read(settingsProvider).language, LanguagePref.en);
    });

    testWidgets('alternar notificações inverte o estado de cada switch', (
      tester,
    ) async {
      _setLargeTestViewport(tester);
      final container = ProviderContainer();
      addTearDown(container.dispose);

      await tester.pumpWidget(_buildTestApp(container: container));
      await tester.pumpAndSettle();

      // Inicialmente "Resposta do seu feedback" é false
      expect(container.read(settingsProvider).notifFeedbackReply, isFalse);

      await tester.tap(find.text(SettingsStrings.notifFeedbackReply));
      await tester.pumpAndSettle();

      expect(container.read(settingsProvider).notifFeedbackReply, isTrue);

      // Alterna de volta
      await tester.tap(find.text(SettingsStrings.notifFeedbackReply));
      await tester.pumpAndSettle();

      expect(container.read(settingsProvider).notifFeedbackReply, isFalse);

      // Alterna "Lista da turma abriu" (inicialmente true)
      expect(container.read(settingsProvider).notifTurmaOpened, isTrue);
      await tester.tap(find.text(SettingsStrings.notifTurmaOpened));
      await tester.pumpAndSettle();
      expect(container.read(settingsProvider).notifTurmaOpened, isFalse);
    });

    testWidgets(
      'steppers aumentam e diminuem respeitando limites e formatação',
      (tester) async {
        _setLargeTestViewport(tester);
        final container = ProviderContainer();
        addTearDown(container.dispose);

        await tester.pumpWidget(_buildTestApp(container: container));
        await tester.pumpAndSettle();

        // 1. Pontos por set (25)
        expect(container.read(settingsProvider).pointsPerSet, 25);
        expect(find.text('25'), findsOneWidget);
        final decPts = find.bySemanticsLabel(
          SettingsStrings.decreaseLabel(SettingsStrings.pointsPerSet),
        );
        final incPts = find.bySemanticsLabel(
          SettingsStrings.increaseLabel(SettingsStrings.pointsPerSet),
        );

        await tester.tap(decPts);
        await tester.pumpAndSettle();
        expect(container.read(settingsProvider).pointsPerSet, 23);
        expect(find.text('23'), findsOneWidget);

        await tester.tap(incPts);
        await tester.pumpAndSettle();
        expect(container.read(settingsProvider).pointsPerSet, 25);
        expect(find.text('25'), findsOneWidget);

        // Tenta aumentar além do máx (25)
        await tester.tap(incPts);
        await tester.pumpAndSettle();
        expect(container.read(settingsProvider).pointsPerSet, 25);

        // 2. Vitórias para descansar (2 -> 1 -> 0/'off')
        expect(container.read(settingsProvider).winsToRest, 2);
        expect(find.text('2'), findsOneWidget);
        final decWins = find.bySemanticsLabel(
          SettingsStrings.decreaseLabel(SettingsStrings.winsToRest),
        );
        final incWins = find.bySemanticsLabel(
          SettingsStrings.increaseLabel(SettingsStrings.winsToRest),
        );

        await tester.tap(decWins);
        await tester.pumpAndSettle();
        expect(container.read(settingsProvider).winsToRest, 1);
        expect(find.text('1'), findsOneWidget);

        await tester.tap(decWins);
        await tester.pumpAndSettle();
        expect(container.read(settingsProvider).winsToRest, 0);
        expect(find.text(SettingsStrings.off), findsOneWidget);

        // Tenta diminuir abaixo de 0
        await tester.tap(decWins);
        await tester.pumpAndSettle();
        expect(container.read(settingsProvider).winsToRest, 0);
        expect(find.text(SettingsStrings.off), findsOneWidget);

        await tester.tap(incWins);
        await tester.pumpAndSettle();
        expect(container.read(settingsProvider).winsToRest, 1);
        expect(find.text('1'), findsOneWidget);

        // 3. Vagas por data (18)
        expect(container.read(settingsProvider).spotsPerDate, 18);
        expect(find.text('18'), findsOneWidget);
        final incSpots = find.bySemanticsLabel(
          SettingsStrings.increaseLabel(SettingsStrings.spotsPerDate),
        );
        await tester.tap(incSpots);
        await tester.pumpAndSettle();
        expect(container.read(settingsProvider).spotsPerDate, 19);
        expect(find.text('19'), findsOneWidget);

        // 4. Lista abre antes (48h -> 36h)
        expect(container.read(settingsProvider).listOpensBeforeHours, 48);
        expect(find.text('48h'), findsOneWidget);
        final decHours = find.bySemanticsLabel(
          SettingsStrings.decreaseLabel(SettingsStrings.listOpensBefore),
        );
        await tester.tap(decHours);
        await tester.pumpAndSettle();
        expect(container.read(settingsProvider).listOpensBeforeHours, 36);
        expect(find.text('36h'), findsOneWidget);
      },
    );

    testWidgets(
      'privacidade: altera visibilidade de notas e visibilidade de Elo',
      (tester) async {
        _setLargeTestViewport(tester);
        final container = ProviderContainer();
        addTearDown(container.dispose);

        await tester.pumpWidget(_buildTestApp(container: container));
        await tester.pumpAndSettle();

        // Notas: default é "Admins e o próprio"
        expect(
          container.read(settingsProvider).noteVisibility,
          NoteVisibility.self,
        );

        // Seleciona "Só admins"
        await tester.tap(find.text(SettingsStrings.noteVisAdmins));
        await tester.pumpAndSettle();

        expect(
          container.read(settingsProvider).noteVisibility,
          NoteVisibility.admins,
        );

        // Seleciona "Todos da turma"
        await tester.tap(find.text(SettingsStrings.noteVisAll));
        await tester.pumpAndSettle();

        expect(
          container.read(settingsProvider).noteVisibility,
          NoteVisibility.all,
        );

        // Elo: default é "Todos veem", toca em "Só o próprio"
        expect(
          container.read(settingsProvider).eloVisibility,
          EloVisibility.all,
        );

        await tester.tap(find.text(SettingsStrings.eloSelf));
        await tester.pumpAndSettle();

        expect(
          container.read(settingsProvider).eloVisibility,
          EloVisibility.self,
        );
      },
    );

    testWidgets('exportar dados altera rótulo e chama callback', (
      tester,
    ) async {
      _setLargeTestViewport(tester);
      final container = ProviderContainer();
      addTearDown(container.dispose);

      var exportedCalled = false;
      await tester.pumpWidget(
        _buildTestApp(
          container: container,
          onExportData: () {
            exportedCalled = true;
          },
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text(SettingsStrings.exportData), findsOneWidget);
      expect(find.text(SettingsStrings.exportDataReady), findsNothing);
      expect(container.read(settingsProvider).isExported, isFalse);

      await tester.tap(find.text(SettingsStrings.exportData));
      await tester.pumpAndSettle();

      expect(exportedCalled, isTrue);
      expect(container.read(settingsProvider).isExported, isTrue);
      expect(find.text(SettingsStrings.exportDataReady), findsOneWidget);
    });

    testWidgets('apagar conta: fluxo de confirmação e cancelamento', (
      tester,
    ) async {
      _setLargeTestViewport(tester);
      final container = ProviderContainer();
      addTearDown(container.dispose);

      var deleteCalled = false;
      await tester.pumpWidget(
        _buildTestApp(
          container: container,
          onDeleteAccount: () {
            deleteCalled = true;
          },
        ),
      );
      await tester.pumpAndSettle();

      // Inicialmente o botão vermelho simples está visível
      expect(find.text(SettingsStrings.deleteAccount), findsOneWidget);
      expect(find.text(SettingsStrings.deleteConfirmationText), findsNothing);
      expect(container.read(settingsProvider).isConfirmingDelete, isFalse);

      // Toca em "Apagar minha conta e meus dados"
      await tester.tap(find.text(SettingsStrings.deleteAccount));
      await tester.pumpAndSettle();

      // Painel de confirmação aparece
      expect(container.read(settingsProvider).isConfirmingDelete, isTrue);
      expect(find.text(SettingsStrings.deleteConfirmationText), findsOneWidget);
      expect(find.text(SettingsStrings.cancel), findsOneWidget);
      expect(find.text(SettingsStrings.deleteForGood), findsOneWidget);

      // Toca em "Cancelar"
      await tester.tap(find.text(SettingsStrings.cancel));
      await tester.pumpAndSettle();

      // Volta ao estado inicial
      expect(container.read(settingsProvider).isConfirmingDelete, isFalse);
      expect(find.text(SettingsStrings.deleteAccount), findsOneWidget);
      expect(find.text(SettingsStrings.deleteConfirmationText), findsNothing);

      // Abre confirmação novamente e confirma a exclusão
      await tester.tap(find.text(SettingsStrings.deleteAccount));
      await tester.pumpAndSettle();

      await tester.tap(find.text(SettingsStrings.deleteForGood));
      await tester.pumpAndSettle();

      expect(deleteCalled, isTrue);
    });

    testWidgets(
      'navegação: dispara callbacks de perfil, voltar e links de ajuda',
      (tester) async {
        _setLargeTestViewport(tester);
        var backCalled = false;
        var profileCalled = false;
        var feedbackCalled = false;
        var rulesCalled = false;
        var onboardingCalled = false;

        await tester.pumpWidget(
          _buildTestApp(
            onBack: () => backCalled = true,
            onProfileTap: () => profileCalled = true,
            onFeedbackTap: () => feedbackCalled = true,
            onRulesTap: () => rulesCalled = true,
            onOnboardingTap: () => onboardingCalled = true,
          ),
        );
        await tester.pumpAndSettle();

        // Voltar
        await tester.tap(find.bySemanticsLabel(SettingsStrings.back));
        await tester.pumpAndSettle();
        expect(backCalled, isTrue);

        // Perfil
        await tester.tap(find.text(SettingsStrings.myProfile));
        await tester.pumpAndSettle();
        expect(profileCalled, isTrue);

        // Ajuda: Feedback
        await tester.tap(find.text(SettingsStrings.feedbackBugsSuggestions));
        await tester.pumpAndSettle();
        expect(feedbackCalled, isTrue);

        // Ajuda: Regras
        await tester.tap(find.text(SettingsStrings.volleyballRules));
        await tester.pumpAndSettle();
        expect(rulesCalled, isTrue);

        // Ajuda: Onboarding
        await tester.tap(find.text(SettingsStrings.replayOnboarding));
        await tester.pumpAndSettle();
        expect(onboardingCalled, isTrue);
      },
    );

    testWidgets(
      'botão voltar realiza pop quando há tela anterior e onBack é nulo',
      (tester) async {
        await tester.pumpWidget(
          _buildTestApp(
            home: Builder(
              builder: (context) => Scaffold(
                body: ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const Scaffold(body: SettingsScreen()),
                      ),
                    );
                  },
                  child: const Text('Abrir Settings'),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Abrir Settings'));
        await tester.pumpAndSettle();
        expect(find.byType(SettingsScreen), findsOneWidget);

        await tester.tap(find.bySemanticsLabel(SettingsStrings.back));
        await tester.pumpAndSettle();
        expect(find.byType(SettingsScreen), findsNothing);
      },
    );
  });
}
