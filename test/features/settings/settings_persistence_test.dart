import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:volei/app/router.dart';
import 'package:volei/app/theme.dart';
import 'package:volei/app/theme_mode.dart';
import 'package:volei/core/match/match.dart';
import 'package:volei/data/data.dart';
import 'package:volei/features/draw/draw.dart';
import 'package:volei/features/drill_player/drill_player_controller.dart';
import 'package:volei/features/home/home.dart';
import 'package:volei/features/onboarding/onboarding.dart';
import 'package:volei/features/settings/settings.dart';
import 'package:volei/features/turma_setup/turma_setup.dart';
import 'package:volei/main.dart';
import 'package:volei/ui/local_notifications.dart';
import 'package:volei/ui/share.dart';

import '../../helpers/db.dart';
import '../../helpers/l10n.dart';
import '../../helpers/screen.dart';

class _RecordingNotifier implements LocalNotifier {
  final calls = <List<ScheduledNotice>>[];

  @override
  Future<void> replaceScheduled(List<ScheduledNotice> notices) async {
    calls.add(notices);
  }
}

class _RecordingSharer implements FileSharer {
  Uint8List? lastBytes;
  String? lastFileName;
  String? lastMimeType;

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
  }
}

ProviderContainer _makeContainer(
  AppDatabase db, {
  LocalNotifier? localNotifier,
  FileSharer? fileSharer,
}) {
  final container = ProviderContainer(
    overrides: [
      dbOverride(db),
      localNotifierProvider.overrideWithValue(
        localNotifier ?? const NoopLocalNotifier(),
      ),
      fileSharerProvider.overrideWithValue(fileSharer ?? _RecordingSharer()),
      drillPlayerAutoTimersProvider.overrideWithValue(false),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

void main() {
  group('Persistência de Settings e ThemePref', () {
    test(
      'persiste SettingsNotifier e ThemePrefNotifier entre containers',
      () async {
        final db = memoryDb();
        addTearDown(db.close);

        final c1 = _makeContainer(db);
        final sSub = c1.listen(settingsProvider, (_, _) {});
        final tSub = c1.listen(themePrefProvider, (_, _) {});
        addTearDown(sSub.close);
        addTearDown(tSub.close);

        await c1.read(settingsProvider.notifier).ensureHydrated();
        await c1.read(themePrefProvider.notifier).ensureHydrated();

        final s1 = c1.read(settingsProvider.notifier);
        s1.setLanguage(LanguagePref.en);
        s1.toggleTurmaOpened();
        s1.toggleFeedbackReply();
        s1.toggleCourtSounds();
        s1.decreasePointsPerSet(); // 23
        s1.increaseWinsToRest(); // 3
        s1.increaseSpotsPerDate(); // 19
        s1.increaseListOpensBefore(); // 60
        s1.setNoteVisibility(NoteVisibility.admins);
        s1.setEloVisibility(EloVisibility.self);
        await s1.markOnboardingCompleted();

        c1.read(themePrefProvider.notifier).set(ThemePref.sun);

        // Aguarda microtasks/gravações pendentes no Drift
        await Future<void>.delayed(Duration.zero);

        final c2 = _makeContainer(db);
        final sSub2 = c2.listen(settingsProvider, (_, _) {});
        final tSub2 = c2.listen(themePrefProvider, (_, _) {});
        addTearDown(sSub2.close);
        addTearDown(tSub2.close);

        await c2.read(settingsProvider.notifier).ensureHydrated();
        await c2.read(themePrefProvider.notifier).ensureHydrated();

        final restored = c2.read(settingsProvider);
        expect(restored.language, equals(LanguagePref.en));
        expect(restored.notifTurmaOpened, isFalse);
        expect(restored.notifFeedbackReply, isTrue);
        expect(restored.courtSoundsEnabled, isFalse);
        expect(restored.pointsPerSet, equals(23));
        expect(restored.winsToRest, equals(3));
        expect(restored.spotsPerDate, equals(19));
        expect(restored.listOpensBeforeHours, equals(60));
        expect(restored.noteVisibility, equals(NoteVisibility.admins));
        expect(restored.eloVisibility, equals(EloVisibility.self));
        expect(restored.onboardingCompleted, isTrue);
        expect(c2.read(themePrefProvider), equals(ThemePref.sun));
      },
    );

    test(
      'race condition: mutação síncrona antes de hydrate() não é sobrescrita',
      () async {
        final db = memoryDb();
        addTearDown(db.close);
        await PreferencesRepository(db).set(SettingsKeys.language, 'en');

        final container = _makeContainer(db);
        final sub = container.listen(settingsProvider, (_, _) {});
        addTearDown(sub.close);

        // Muta sincronamente logo na criação, antes da hidratação completar.
        container.read(settingsProvider.notifier).setLanguage(LanguagePref.pt);
        await container.read(settingsProvider.notifier).ensureHydrated();

        expect(
          container.read(settingsProvider).language,
          equals(LanguagePref.pt),
        );
      },
    );

    test(
      'clearAllData apaga todas as 11 tabelas, cancela lembretes e reseta tema',
      () async {
        final db = memoryDb();
        addTearDown(db.close);
        final notifier = _RecordingNotifier();

        final container = _makeContainer(db, localNotifier: notifier);
        final sSub = container.listen(settingsProvider, (_, _) {});
        final tSub = container.listen(themePrefProvider, (_, _) {});
        addTearDown(sSub.close);
        addTearDown(tSub.close);

        await container.read(settingsProvider.notifier).ensureHydrated();
        await container.read(themePrefProvider.notifier).ensureHydrated();

        container.read(themePrefProvider.notifier).set(ThemePref.sun);
        await db
            .into(db.peladaSessions)
            .insert(
              PeladaSessionsCompanion.insert(
                id: 'ps-1',
                teams: '[]',
                queue: '{}',
                status: 'ativa',
              ),
            );
        await db
            .into(db.appNotifications)
            .insert(
              AppNotificationsCompanion.insert(
                id: 'notif-1',
                kind: 'mvp',
                createdAt: DateTime.now(),
              ),
            );
        await PreferencesRepository(db).set(SettingsKeys.language, 'en');

        await container.read(settingsProvider.notifier).clearAllData();

        expect(await db.select(db.peladaSessions).get(), isEmpty);
        expect(await db.select(db.appNotifications).get(), isEmpty);
        expect(await db.select(db.appPreferences).get(), isEmpty);
        expect(notifier.calls, isNotEmpty);
        expect(notifier.calls.last, isEmpty);
        expect(container.read(themePrefProvider), equals(ThemePref.night));
        expect(container.read(settingsProvider).isDataCleared, isTrue);
      },
    );
  });

  group('Integração MainApp, Idioma e Onboarding', () {
    testWidgets('MainApp reage ao vivo ao mudar idioma em settingsProvider', (
      tester,
    ) async {
      final db = memoryDb();
      addTearDown(db.close);
      final container = ProviderContainer(
        overrides: [
          dbOverride(db),
          localNotifierProvider.overrideWithValue(const NoopLocalNotifier()),
          onboardingAutoOpenProvider.overrideWithValue(false),
          drillPlayerAutoTimersProvider.overrideWithValue(false),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(container: container, child: const MainApp()),
      );
      await tester.pumpAndSettle();

      expect(find.text('Início'), findsWidgets);
      expect(find.text('Turma'), findsWidgets);

      container.read(settingsProvider.notifier).setLanguage(LanguagePref.en);
      await tester.pumpAndSettle();

      expect(find.text('Home'), findsWidgets);
      expect(find.text('Group'), findsWidgets);
      await unmount(tester);
    });

    testWidgets(
      'onboarding 1º acesso abre em banco vazio e não reabre após conclusão',
      (tester) async {
        final db = memoryDb();
        addTearDown(db.close);

        // 1º boot: banco vazio -> redireciona para OnboardingScreen
        final c1 = ProviderContainer(
          overrides: [
            dbOverride(db),
            localNotifierProvider.overrideWithValue(const NoopLocalNotifier()),
            onboardingAutoOpenProvider.overrideWithValue(true),
            drillPlayerAutoTimersProvider.overrideWithValue(false),
          ],
        );
        addTearDown(c1.dispose);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: c1,
            child: const MainApp(key: ValueKey('boot1')),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(OnboardingScreen), findsOneWidget);

        // Conclui onboarding no controller e desmonta 1º boot
        await c1.read(settingsProvider.notifier).markOnboardingCompleted();
        await unmount(tester);

        // 2º boot no mesmo banco: permanece na HomeScreen
        final c2 = ProviderContainer(
          overrides: [
            dbOverride(db),
            localNotifierProvider.overrideWithValue(const NoopLocalNotifier()),
            onboardingAutoOpenProvider.overrideWithValue(true),
            drillPlayerAutoTimersProvider.overrideWithValue(false),
          ],
        );
        addTearDown(c2.dispose);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: c2,
            child: const MainApp(key: ValueKey('boot2')),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(HomeScreen), findsOneWidget);
        expect(find.byType(OnboardingScreen), findsNothing);
        await unmount(tester);
      },
    );

    testWidgets(
      'upgrade v4->v5 com turma existente permanece na Home e marca onboarding concluído',
      (tester) async {
        final db = memoryDb();
        addTearDown(db.close);

        await TurmaRepository(db).createTurma(
          TurmasCompanion.insert(
            id: 't-existing',
            nome: 'Turma Antiga',
            weekday: DateTime.thursday,
            hour: 19,
          ),
        );

        final container = ProviderContainer(
          overrides: [
            dbOverride(db),
            localNotifierProvider.overrideWithValue(const NoopLocalNotifier()),
            onboardingAutoOpenProvider.overrideWithValue(true),
            drillPlayerAutoTimersProvider.overrideWithValue(false),
          ],
        );
        addTearDown(container.dispose);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const MainApp(),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(HomeScreen), findsOneWidget);
        expect(find.byType(OnboardingScreen), findsNothing);
        expect(
          await PreferencesRepository(db).get(SettingsKeys.onboardingCompleted),
          equals('true'),
        );
        await unmount(tester);
      },
    );
  });

  group('Defaults conectados em TurmaSetup, Draw e Pelada', () {
    testWidgets(
      'TurmaSetupScreen usa spotsPerDate e listOpensBeforeHours de settingsProvider',
      (tester) async {
        tester.view.physicalSize = const Size(800, 1400);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final db = memoryDb();
        addTearDown(db.close);
        final container = _makeContainer(db);
        final sSub = container.listen(settingsProvider, (_, _) {});
        addTearDown(sSub.close);
        await container.read(settingsProvider.notifier).ensureHydrated();

        // spotsPerDate: 18 -> 20
        container.read(settingsProvider.notifier).increaseSpotsPerDate();
        container.read(settingsProvider.notifier).increaseSpotsPerDate();
        // listOpensBeforeHours: 48 -> 72
        container.read(settingsProvider.notifier).increaseListOpensBefore();
        container.read(settingsProvider.notifier).increaseListOpensBefore();

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp(
              locale: testLocale,
              localizationsDelegates: testDelegates,
              supportedLocales: testSupportedLocales,
              theme: buildTheme(VoleiColors.night),
              home: const TurmaSetupScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('20'), findsOneWidget);

        await tester.enterText(find.byType(TextFormField).first, 'Pelada Nova');
        await tester.tap(find.text(ptL10n.turmaSetupBtnAdvance));
        await tester.pumpAndSettle();

        final turmas = await TurmaRepository(db).getAllTurmas();
        expect(turmas.length, equals(1));
        expect(turmas.first.capacity, equals(20));
        expect(turmas.first.openHoursBefore, equals(72));
        await unmount(tester);
      },
    );

    test(
      'DrawNotifier.startMatch grava winsToRest de settingsProvider na sessão',
      () async {
        final db = memoryDb();
        addTearDown(db.close);
        final container = ProviderContainer(
          overrides: [
            dbOverride(db),
            drawAutoTimersProvider.overrideWithValue(false),
            drawPlayersProvider.overrideWith(
              (_) => Stream.value(const [
                DrawPlayerInfo(
                  id: 'p1',
                  name: 'Bruno',
                  position: PlayerPosition.setter,
                  rating: 4.5,
                ),
                DrawPlayerInfo(
                  id: 'p2',
                  name: 'Gui',
                  position: PlayerPosition.setter,
                  rating: 4.0,
                ),
                DrawPlayerInfo(
                  id: 'p3',
                  name: 'Rafa',
                  position: PlayerPosition.outside,
                  rating: 4.2,
                ),
                DrawPlayerInfo(
                  id: 'p4',
                  name: 'Caio',
                  position: PlayerPosition.middle,
                  rating: 3.8,
                ),
              ]),
            ),
          ],
        );
        addTearDown(container.dispose);

        final subDraw = container.listen(drawControllerProvider, (_, _) {});
        final subSet = container.listen(settingsProvider, (_, _) {});
        addTearDown(subDraw.close);
        addTearDown(subSet.close);

        await container.read(settingsProvider.notifier).ensureHydrated();
        container
            .read(settingsProvider.notifier)
            .increaseWinsToRest(); // 2 -> 3
        await container.read(drawPlayersProvider.future);
        container.read(drawControllerProvider);

        final created = await container
            .read(drawControllerProvider.notifier)
            .startMatch(MatchRules.pelada21);
        expect(created, isTrue);

        final session = await container
            .read(peladaSessionRepositoryProvider)
            .getActiveSession();
        expect(session, isNotNull);
        final queueState = PeladaSessionRepository.decodeQueue(session!.queue);
        expect(queueState.winsToRest, equals(3));
      },
    );

    testWidgets(
      'DrawScreen exibe preset_turma_default com pointsPerSet de settings e inicia partida',
      (tester) async {
        tester.view.physicalSize = const Size(800, 1600);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final db = memoryDb();
        addTearDown(db.close);
        final container = ProviderContainer(
          overrides: [
            dbOverride(db),
            drawAutoTimersProvider.overrideWithValue(false),
            drawPlayersProvider.overrideWith(
              (_) => Stream.value(const [
                DrawPlayerInfo(
                  id: 'p1',
                  name: 'Bruno',
                  position: PlayerPosition.setter,
                  rating: 4.5,
                ),
                DrawPlayerInfo(
                  id: 'p2',
                  name: 'Gui',
                  position: PlayerPosition.setter,
                  rating: 4.0,
                ),
                DrawPlayerInfo(
                  id: 'p3',
                  name: 'Rafa',
                  position: PlayerPosition.outside,
                  rating: 4.2,
                ),
                DrawPlayerInfo(
                  id: 'p4',
                  name: 'Caio',
                  position: PlayerPosition.middle,
                  rating: 3.8,
                ),
              ]),
            ),
          ],
        );
        addTearDown(container.dispose);

        final subSet = container.listen(settingsProvider, (_, _) {});
        addTearDown(subSet.close);
        await container.read(settingsProvider.notifier).ensureHydrated();
        // 25 -> 23 -> 21 -> 19
        container.read(settingsProvider.notifier).decreasePointsPerSet();
        container.read(settingsProvider.notifier).decreasePointsPerSet();
        container.read(settingsProvider.notifier).decreasePointsPerSet();

        var confirmed = false;
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp(
              locale: testLocale,
              localizationsDelegates: testDelegates,
              supportedLocales: testSupportedLocales,
              theme: buildTheme(VoleiColors.night),
              home: Scaffold(
                body: DrawScreen(onConfirm: () => confirmed = true),
              ),
            ),
          ),
        );
        await settle(tester);

        // Revela os 4 jogadores no sorteio para liberar o botão CONFIRMAR TIMES
        await tester.tap(find.text(ptL10n.drawBtnDrawLive));
        final drawNotifier = container.read(drawControllerProvider.notifier);
        for (var i = 0; i < 4; i++) {
          drawNotifier.stepLiveDraw();
        }
        await tester.pumpAndSettle();

        await tester.tap(find.text(ptL10n.drawConfirmTeams));
        await tester.pumpAndSettle();

        final defaultTile = find.byKey(const Key('preset_turma_default'));
        expect(defaultTile, findsOneWidget);
        expect(
          find.descendant(
            of: defaultTile,
            matching: find.text(ptL10n.matchPresetSummary(1, 19)),
          ),
          findsOneWidget,
        );

        await tester.tap(defaultTile);
        await tester.pumpAndSettle();

        expect(confirmed, isTrue);
        final matches = await MatchRepository(db).getAllMatches();
        expect(matches.length, equals(1));
        final rules = MatchRules.fromJson(
          jsonDecode(matches.first.regras) as Map<String, dynamic>,
        );
        expect(rules.pointsPerSet, equals(19));
        await unmount(tester);
      },
    );
  });
}
