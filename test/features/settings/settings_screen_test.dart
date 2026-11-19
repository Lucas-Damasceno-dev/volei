import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:volei/app/theme.dart';
import 'package:volei/app/theme_mode.dart';
import 'package:volei/data/database/app_database.dart';
import 'package:volei/data/repositories/feedback_repository.dart';
import 'package:volei/data/repositories/player_repository.dart';
import 'package:volei/features/settings/settings.dart';
import 'package:volei/ui/local_notifications.dart';
import 'package:volei/ui/share.dart';

import '../../helpers/db.dart';
import '../../helpers/l10n.dart';

class _FakeFileSharer implements FileSharer {
  Uint8List? lastBytes;
  String? lastFileName;
  String? lastMimeType;
  String? lastText;

  @override
  Future<void> sharePng(
    Uint8List bytes, {
    required String fileName,
    String? text,
  }) => shareFile(
    bytes: bytes,
    fileName: fileName,
    mimeType: 'image/png',
    text: text,
  );

  @override
  Future<void> shareFile({
    required Uint8List bytes,
    required String fileName,
    required String mimeType,
    String? text,
  }) async {
    lastBytes = bytes;
    lastFileName = fileName;
    lastMimeType = mimeType;
    lastText = text;
  }
}

ProviderContainer _createTestContainer(
  AppDatabase db, {
  _FakeFileSharer? fileSharer,
}) {
  final container = ProviderContainer(
    overrides: [
      dbOverride(db),
      localNotifierProvider.overrideWithValue(const NoopLocalNotifier()),
      fileSharerProvider.overrideWithValue(fileSharer ?? _FakeFileSharer()),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

Widget _buildTestApp({
  AppDatabase? db,
  FileSharer? fileSharer,
  VoleiColors colors = VoleiColors.night,
  ProviderContainer? container,
  VoidCallback? onBack,
  VoidCallback? onProfileTap,
  VoidCallback? onFeedbackTap,
  VoidCallback? onRulesTap,
  VoidCallback? onOnboardingTap,
  VoidCallback? onExportData,
  VoidCallback? onDeleteAccount,
  VoidCallback? onClearAllData,
  Widget? home,
}) {
  final child = MaterialApp(
    locale: testLocale,
    localizationsDelegates: testDelegates,
    supportedLocales: testSupportedLocales,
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
            onClearAllData: onClearAllData,
          ),
        ),
  );

  if (container != null) {
    return UncontrolledProviderScope(container: container, child: child);
  }
  final effectiveDb = db ?? memoryDb();
  if (db == null) {
    addTearDown(effectiveDb.close);
  }
  return ProviderScope(
    overrides: [
      dbOverride(effectiveDb),
      localNotifierProvider.overrideWithValue(const NoopLocalNotifier()),
      fileSharerProvider.overrideWithValue(fileSharer ?? _FakeFileSharer()),
    ],
    child: child,
  );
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
      expect(find.text(ptL10n.settingsTitle.toUpperCase()), findsOneWidget);
      expect(find.byIcon(Icons.chevron_left), findsOneWidget);

      // Perfil
      expect(find.text(ptL10n.settingsMyProfile), findsOneWidget);
      expect(find.text(ptL10n.settingsDefaultProfileInitials), findsOneWidget);
      expect(find.text(ptL10n.settingsDefaultProfileSubtitle), findsOneWidget);

      // Aparência e idioma
      expect(find.text(ptL10n.settingsAppearanceAndLanguage), findsOneWidget);
      expect(find.text(ptL10n.settingsThemeNight), findsOneWidget);
      expect(find.text(ptL10n.settingsThemeSun), findsOneWidget);
      expect(find.text(ptL10n.settingsThemeAuto), findsOneWidget);
      expect(find.text(ptL10n.settingsThemeHintNight), findsOneWidget);
      expect(find.text(ptL10n.settingsLangPt), findsOneWidget);
      expect(find.text(ptL10n.settingsLangEn), findsOneWidget);

      // Notificações
      expect(find.text(ptL10n.settingsNotifications), findsOneWidget);
      expect(find.text(ptL10n.settingsNotifTurmaOpened), findsOneWidget);
      expect(find.text(ptL10n.settingsNotifWaitlistLeft), findsOneWidget);
      expect(find.text(ptL10n.settingsNotifGameReminder), findsOneWidget);
      expect(find.text(ptL10n.settingsNotifFeedbackReply), findsOneWidget);

      // Regras da turma
      expect(find.text(ptL10n.settingsDefaultTurmaRules), findsOneWidget);
      expect(find.text(ptL10n.settingsPointsPerSet), findsOneWidget);
      expect(find.text('25'), findsOneWidget);
      expect(find.text(ptL10n.settingsWinsToRest), findsOneWidget);
      expect(find.text('2'), findsOneWidget);
      expect(find.text(ptL10n.settingsSpotsPerDate), findsOneWidget);
      expect(find.text('18'), findsOneWidget);
      expect(find.text(ptL10n.settingsListOpensBefore), findsOneWidget);
      expect(find.text('48h'), findsOneWidget);

      // Privacidade
      expect(find.text(ptL10n.settingsPrivacy), findsOneWidget);
      expect(find.text(ptL10n.settingsWhoSeesPlayerNotes), findsOneWidget);
      expect(find.text(ptL10n.settingsNoteVisAdmins), findsOneWidget);
      expect(find.text(ptL10n.settingsNoteVisSelf), findsOneWidget);
      expect(find.text(ptL10n.settingsNoteVisAll), findsOneWidget);
      expect(find.text(ptL10n.settingsEloRankingMatches), findsOneWidget);
      expect(find.text(ptL10n.settingsEloAll), findsOneWidget);
      expect(find.text(ptL10n.settingsEloSelf), findsOneWidget);

      // LGPD
      expect(find.text(ptL10n.settingsYourDataLgpd), findsOneWidget);
      expect(find.text(ptL10n.settingsExportData), findsOneWidget);
      expect(find.text(ptL10n.settingsExportFormats), findsOneWidget);
      expect(find.text(ptL10n.settingsDeleteAccount), findsOneWidget);

      // Ajuda
      expect(find.text(ptL10n.settingsHelp), findsOneWidget);
      expect(find.text(ptL10n.settingsFeedbackBugsSuggestions), findsOneWidget);
      expect(find.text(ptL10n.settingsVolleyballRules), findsOneWidget);
      expect(find.text(ptL10n.settingsReplayOnboarding), findsOneWidget);
      expect(find.text(ptL10n.settingsFooterVersion), findsOneWidget);
    });

    testWidgets('renderiza sem erros ou overflow no tema Sol', (tester) async {
      _setLargeTestViewport(tester);
      await tester.pumpWidget(_buildTestApp(colors: VoleiColors.sun));
      await tester.pumpAndSettle();

      expect(find.text(ptL10n.settingsTitle.toUpperCase()), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'selecionar tema altera o themePrefProvider e atualiza o hint textual',
      (tester) async {
        _setLargeTestViewport(tester);
        final db = memoryDb();
        addTearDown(db.close);
        final container = _createTestContainer(db);

        await tester.pumpWidget(_buildTestApp(container: container));
        await tester.pumpAndSettle();

        expect(container.read(themePrefProvider), ThemePref.night);
        expect(find.text(ptL10n.settingsThemeHintNight), findsOneWidget);

        // Toca em "Sol"
        await tester.tap(find.text(ptL10n.settingsThemeSun));
        await tester.pumpAndSettle();

        expect(container.read(themePrefProvider), ThemePref.sun);
        expect(find.text(ptL10n.settingsThemeHintSun), findsOneWidget);

        // Toca em "Automático"
        await tester.tap(find.text(ptL10n.settingsThemeAuto));
        await tester.pumpAndSettle();

        expect(container.read(themePrefProvider), ThemePref.auto);
        expect(find.text(ptL10n.settingsThemeHintAuto), findsOneWidget);
      },
    );

    testWidgets('alternar idioma altera a seleção no controle segmentado', (
      tester,
    ) async {
      _setLargeTestViewport(tester);
      final db = memoryDb();
      addTearDown(db.close);
      final container = _createTestContainer(db);

      await tester.pumpWidget(_buildTestApp(container: container));
      await tester.pumpAndSettle();

      expect(container.read(settingsProvider).language, LanguagePref.pt);

      await tester.tap(find.text(ptL10n.settingsLangEn));
      await tester.pumpAndSettle();

      expect(container.read(settingsProvider).language, LanguagePref.en);
    });

    testWidgets('alternar notificações inverte o estado de cada switch', (
      tester,
    ) async {
      _setLargeTestViewport(tester);
      final db = memoryDb();
      addTearDown(db.close);
      final container = _createTestContainer(db);

      await tester.pumpWidget(_buildTestApp(container: container));
      await tester.pumpAndSettle();

      // Inicialmente "Resposta do seu feedback" é false
      expect(container.read(settingsProvider).notifFeedbackReply, isFalse);

      await tester.tap(find.text(ptL10n.settingsNotifFeedbackReply));
      await tester.pumpAndSettle();

      expect(container.read(settingsProvider).notifFeedbackReply, isTrue);

      // Alterna de volta
      await tester.tap(find.text(ptL10n.settingsNotifFeedbackReply));
      await tester.pumpAndSettle();

      expect(container.read(settingsProvider).notifFeedbackReply, isFalse);

      // Alterna "Lista da turma abriu" (inicialmente true)
      expect(container.read(settingsProvider).notifTurmaOpened, isTrue);
      await tester.tap(find.text(ptL10n.settingsNotifTurmaOpened));
      await tester.pumpAndSettle();
      expect(container.read(settingsProvider).notifTurmaOpened, isFalse);
    });

    testWidgets(
      'steppers aumentam e diminuem respeitando limites e formatação',
      (tester) async {
        _setLargeTestViewport(tester);
        final db = memoryDb();
        addTearDown(db.close);
        final container = _createTestContainer(db);

        await tester.pumpWidget(_buildTestApp(container: container));
        await tester.pumpAndSettle();

        // 1. Pontos por set (25)
        expect(container.read(settingsProvider).pointsPerSet, 25);
        expect(find.text('25'), findsOneWidget);
        final decPts = find.bySemanticsLabel(
          ptL10n.settingsDecreaseLabel(ptL10n.settingsPointsPerSet),
        );
        final incPts = find.bySemanticsLabel(
          ptL10n.settingsIncreaseLabel(ptL10n.settingsPointsPerSet),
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
          ptL10n.settingsDecreaseLabel(ptL10n.settingsWinsToRest),
        );
        final incWins = find.bySemanticsLabel(
          ptL10n.settingsIncreaseLabel(ptL10n.settingsWinsToRest),
        );

        await tester.tap(decWins);
        await tester.pumpAndSettle();
        expect(container.read(settingsProvider).winsToRest, 1);
        expect(find.text('1'), findsOneWidget);

        await tester.tap(decWins);
        await tester.pumpAndSettle();
        expect(container.read(settingsProvider).winsToRest, 0);
        expect(find.text(ptL10n.settingsOff), findsOneWidget);

        // Tenta diminuir abaixo de 0
        await tester.tap(decWins);
        await tester.pumpAndSettle();
        expect(container.read(settingsProvider).winsToRest, 0);
        expect(find.text(ptL10n.settingsOff), findsOneWidget);

        await tester.tap(incWins);
        await tester.pumpAndSettle();
        expect(container.read(settingsProvider).winsToRest, 1);
        expect(find.text('1'), findsOneWidget);

        // 3. Vagas por data (18)
        expect(container.read(settingsProvider).spotsPerDate, 18);
        expect(find.text('18'), findsOneWidget);
        final incSpots = find.bySemanticsLabel(
          ptL10n.settingsIncreaseLabel(ptL10n.settingsSpotsPerDate),
        );
        await tester.tap(incSpots);
        await tester.pumpAndSettle();
        expect(container.read(settingsProvider).spotsPerDate, 19);
        expect(find.text('19'), findsOneWidget);

        // 4. Lista abre antes (48h -> 36h)
        expect(container.read(settingsProvider).listOpensBeforeHours, 48);
        expect(find.text('48h'), findsOneWidget);
        final decHours = find.bySemanticsLabel(
          ptL10n.settingsDecreaseLabel(ptL10n.settingsListOpensBefore),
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
        final db = memoryDb();
        addTearDown(db.close);
        final container = _createTestContainer(db);

        await tester.pumpWidget(_buildTestApp(container: container));
        await tester.pumpAndSettle();

        // Notas: default é "Admins e o próprio"
        expect(
          container.read(settingsProvider).noteVisibility,
          NoteVisibility.self,
        );

        // Seleciona "Só admins"
        await tester.tap(find.text(ptL10n.settingsNoteVisAdmins));
        await tester.pumpAndSettle();

        expect(
          container.read(settingsProvider).noteVisibility,
          NoteVisibility.admins,
        );

        // Seleciona "Todos da turma"
        await tester.tap(find.text(ptL10n.settingsNoteVisAll));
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

        await tester.tap(find.text(ptL10n.settingsEloSelf));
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
      final db = memoryDb();
      addTearDown(db.close);
      final fakeSharer = _FakeFileSharer();
      final container = _createTestContainer(db, fileSharer: fakeSharer);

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

      expect(find.text(ptL10n.settingsExportData), findsOneWidget);
      expect(find.text(ptL10n.settingsExportDataReady), findsNothing);
      expect(container.read(settingsProvider).isExported, isFalse);

      await tester.tap(find.text(ptL10n.settingsExportData));
      await tester.pumpAndSettle();

      expect(exportedCalled, isTrue);
      expect(container.read(settingsProvider).isExported, isTrue);
      expect(find.text(ptL10n.settingsExportDataReady), findsOneWidget);
      expect(fakeSharer.lastFileName, equals('volei_backup.json'));
      expect(fakeSharer.lastMimeType, equals('application/json'));
      expect(fakeSharer.lastBytes, isNotNull);
      final decoded = jsonDecode(
        utf8.decode(fakeSharer.lastBytes!),
      ) as Map<String, dynamic>;
      expect(decoded['schemaVersion'], equals(5));
    });

    testWidgets('apagar conta: fluxo de confirmação e cancelamento', (
      tester,
    ) async {
      _setLargeTestViewport(tester);
      final db = memoryDb();
      addTearDown(db.close);
      final playerRepo = PlayerRepository(db);
      await playerRepo.createPlayer(
        PlayersCompanion.insert(
          id: 'p-del',
          nome: 'Jogador Teste',
          posicao: 'outside',
          mao: 'right',
        ),
      );
      final container = _createTestContainer(db);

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
      expect(find.text(ptL10n.settingsDeleteAccount), findsOneWidget);
      expect(find.text(ptL10n.settingsDeleteConfirmationText), findsNothing);
      expect(container.read(settingsProvider).isConfirmingDelete, isFalse);

      // Toca em "Apagar minha conta e meus dados"
      await tester.tap(find.text(ptL10n.settingsDeleteAccount));
      await tester.pumpAndSettle();

      // Painel de confirmação aparece
      expect(container.read(settingsProvider).isConfirmingDelete, isTrue);
      expect(find.text(ptL10n.settingsDeleteConfirmationText), findsOneWidget);
      expect(find.text(ptL10n.settingsCancel), findsOneWidget);
      expect(find.text(ptL10n.settingsDeleteForGood), findsOneWidget);

      // Toca em "Cancelar"
      await tester.tap(find.text(ptL10n.settingsCancel));
      await tester.pumpAndSettle();

      // Volta ao estado inicial
      expect(container.read(settingsProvider).isConfirmingDelete, isFalse);
      expect(find.text(ptL10n.settingsDeleteAccount), findsOneWidget);
      expect(find.text(ptL10n.settingsDeleteConfirmationText), findsNothing);

      // Abre confirmação novamente e confirma a exclusão
      await tester.tap(find.text(ptL10n.settingsDeleteAccount));
      await tester.pumpAndSettle();

      await tester.tap(find.text(ptL10n.settingsDeleteForGood));
      await tester.pumpAndSettle();

      expect(deleteCalled, isTrue);
      expect(await playerRepo.getAllPlayers(), isEmpty);
    });

    testWidgets(
      'apagar todos os dados do aparelho: confirmação em 2 toques sem modal apaga drift',
      (tester) async {
        _setLargeTestViewport(tester);
        final db = memoryDb();
        addTearDown(db.close);

        // Popula banco com jogador e feedback
        final playerRepo = PlayerRepository(db);
        await playerRepo.createPlayer(
          PlayersCompanion.insert(
            id: 'p-1',
            nome: 'Lucas',
            posicao: 'Ponteiro',
            mao: 'D',
          ),
        );

        final feedbackRepo = FeedbackRepository(db);
        await feedbackRepo.submitFeedback(
          id: 'fb-test',
          tipo: 'bug',
          texto: 'Erro temporário',
        );

        expect((await playerRepo.getAllPlayers()).length, equals(1));
        expect((await feedbackRepo.getAllFeedback()).length, equals(1));

        await tester.pumpWidget(_buildTestApp(db: db));
        await tester.pumpAndSettle();

        // 1. Estado inicial do botão
        expect(find.text(ptL10n.settingsClearAllData), findsOneWidget);
        expect(find.text(ptL10n.settingsClearAllDataConfirm), findsNothing);

        // 2. Primeiro toque: botão vira confirmação em 2 toques (sem dialog modal)
        await tester.tap(find.text(ptL10n.settingsClearAllData));
        await tester.pumpAndSettle();

        expect(find.text(ptL10n.settingsClearAllDataConfirm), findsOneWidget);
        expect(find.byType(AlertDialog), findsNothing);

        // 3. Segundo toque: executa limpeza de todas as tabelas
        await tester.tap(find.text(ptL10n.settingsClearAllDataConfirm));
        await tester.pumpAndSettle();

        // Verifica que todas as tabelas foram zeradas
        expect(await playerRepo.getAllPlayers(), isEmpty);
        expect(await feedbackRepo.getAllFeedback(), isEmpty);

        // Botão volta ao texto inicial
        expect(find.text(ptL10n.settingsClearAllData), findsOneWidget);

        // Recria ProviderScope com o mesmo banco para provar persistência da limpeza
        await tester.pumpWidget(_buildTestApp(db: db));
        await tester.pumpAndSettle();

        expect(await playerRepo.getAllPlayers(), isEmpty);
        expect(await feedbackRepo.getAllFeedback(), isEmpty);
      },
    );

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
        await tester.tap(find.bySemanticsLabel(ptL10n.settingsBack));
        await tester.pumpAndSettle();
        expect(backCalled, isTrue);

        // Perfil
        await tester.tap(find.text(ptL10n.settingsMyProfile));
        await tester.pumpAndSettle();
        expect(profileCalled, isTrue);

        // Ajuda: Feedback
        await tester.tap(find.text(ptL10n.settingsFeedbackBugsSuggestions));
        await tester.pumpAndSettle();
        expect(feedbackCalled, isTrue);

        // Ajuda: Regras
        await tester.tap(find.text(ptL10n.settingsVolleyballRules));
        await tester.pumpAndSettle();
        expect(rulesCalled, isTrue);

        // Ajuda: Onboarding
        await tester.tap(find.text(ptL10n.settingsReplayOnboarding));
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

        await tester.tap(find.bySemanticsLabel(ptL10n.settingsBack));
        await tester.pumpAndSettle();
        expect(find.byType(SettingsScreen), findsNothing);
      },
    );
  });
}
