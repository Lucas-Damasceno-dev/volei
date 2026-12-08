import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:volei/app/theme.dart';
import 'package:volei/core/match/match.dart';
import 'package:volei/core/match/teams.dart';
import 'package:volei/core/mvp/mvp.dart';
import 'package:volei/data/data.dart';
import 'package:volei/features/drill_editor/drill_model.dart';
import 'package:volei/features/home/home.dart';
import 'package:volei/features/settings/settings.dart';
import 'package:volei/ui/local_notifications.dart';
import 'package:volei/ui/share.dart';

import '../helpers/db.dart';
import '../helpers/l10n.dart';
import '../helpers/screen.dart';

class _NoopFileSharer implements FileSharer {
  const _NoopFileSharer();

  @override
  Future<void> shareFile({
    required dynamic bytes,
    required String fileName,
    required String mimeType,
    String? text,
  }) async {}

  @override
  Future<void> sharePng(
    dynamic bytes, {
    required String fileName,
    String? text,
  }) async {}
}

void main() {
  group('DemoDataSeeder', () {
    late AppDatabase db;
    late DemoDataSeeder seeder;

    setUp(() {
      db = AppDatabase(NativeDatabase.memory());
      seeder = DemoDataSeeder(db);
    });

    tearDown(() async {
      await db.close();
    });

    test('seedDemoData popula turma, 16 jogadores, presenças, 3 partidas com scout e fila ativa', () async {
      final fixedNow = DateTime(2026, 12, 8, 14, 0); // terça-feira
      await seeder.seedDemoData(now: fixedNow);

      // Turma
      final turmas = await TurmaRepository(db).getAllTurmas();
      expect(turmas, hasLength(1));
      final turma = turmas.single;
      expect(turma.nome, equals('Quadra Central'));
      expect(turma.local, equals('Ginásio Municipal · Quadra 2'));
      expect(turma.weekday, equals(DateTime.thursday));
      expect(turma.hour, equals(20));
      expect(turma.minute, equals(0));
      expect(turma.capacity, equals(18));
      expect(turma.openHoursBefore, equals(48));
      expect(turma.fixedPriorityHours, equals(24));

      // Jogadores
      final players = await PlayerRepository(db).getAllPlayers();
      expect(players, hasLength(16));
      final voce = players.firstWhere((p) => p.id == 'p_voce');
      expect(voce.nome, equals('Você'));
      expect(voce.apelido, equals('Lucas'));
      expect(voce.convidado, isFalse);

      final fixedCount = players.where((p) => !p.convidado).length;
      expect(fixedCount, equals(9));
      for (final p in players) {
        expect(p.elo, inInclusiveRange(1180.0, 1460.0));
        expect(p.jogos, greaterThan(0));
        expect(PlayerRepository.parseRatings(p.notas), isNotEmpty);
      }
      expect(
        players.map((p) => p.posicao).toSet(),
        containsAll(['P', 'Pt', 'O', 'C', 'L']),
      );

      // Ocorrência e presenças (14 confirmados + 2 espera)
      final occurrences = await TurmaRepository(db).getOccurrences(turma.id);
      expect(occurrences, hasLength(1));
      final occ = occurrences.single;
      expect(occ.data.weekday, equals(DateTime.thursday));
      expect(occ.data.hour, equals(20));
      expect(occ.data.minute, equals(0));
      expect(occ.data.isAfter(fixedNow), isTrue);

      final attendances = await AttendanceRepository(db).getAttendance(occ.id);
      expect(attendances, hasLength(16));
      final confirmed = attendances
          .where((a) => a.status == 'confirmed')
          .toList();
      final waiting = attendances.where((a) => a.status == 'waiting').toList();
      expect(confirmed, hasLength(14));
      expect(waiting, hasLength(2));
      expect(confirmed.any((a) => a.playerId == 'p_voce'), isTrue);

      // 3 partidas finalizadas nos últimos 10 dias com scout e sets projetados
      final matches = await MatchRepository(db).getAllMatches();
      expect(matches, hasLength(3));
      final eventRepo = MatchEventRepository(db);
      for (final m in matches) {
        expect(m.status, equals(MatchStatus.finished));
        expect(m.createdAt, isNotNull);
        expect(fixedNow.difference(m.createdAt!).inDays, lessThanOrEqualTo(10));

        final teams = MatchTeams.tryParse(m.times);
        expect(teams.homeName, isNotEmpty);
        expect(teams.awayName, isNotEmpty);
        expect(teams.homePlayerIds, isNotEmpty);
        expect(teams.awayPlayerIds, isNotEmpty);

        final rules = MatchRules.fromJson(
          jsonDecode(m.regras) as Map<String, dynamic>,
        );
        final events = await eventRepo.getEvents(m.id);
        expect(events, isNotEmpty);
        final score = projectMatch(events, rules: rules);
        expect(score.sets, isNotEmpty);
        expect(score.winner, isNotNull);

        final touches = events.whereType<RallyWon>().expand((e) => e.touches);
        expect(
          touches.any((t) => t.skill == 'attack' && t.zone != null),
          isTrue,
        );
        expect(touches.any((t) => t.skill == 'block'), isTrue);
        expect(touches.any((t) => t.skill == 'serve'), isTrue);
        expect(electMvp(events), isNotNull);
      }

      // Sessão de fila ativa com 4 times e histórico de 2 jogos na sessão
      final activeSession = await PeladaSessionRepository(db)
          .getActiveSession();
      expect(activeSession, isNotNull);
      expect(activeSession!.status, equals('ativa'));
      final sessionTeams = PeladaSessionRepository.decodeTeams(
        activeSession.teams,
      );
      expect(sessionTeams.map((t) => t.name), [
        'Time Laranja',
        'Time Azul',
        'Time Verde',
        'Time Roxo',
      ]);
      final queue = PeladaSessionRepository.decodeQueue(activeSession.queue);
      expect(queue.playing, equals(['team_laranja', 'team_azul']));
      expect(queue.waiting, equals(['team_verde', 'team_roxo']));
      expect(queue.streakOf('team_laranja'), greaterThanOrEqualTo(3));

      final sessionHistoryCount = matches
          .where((m) => m.sessionId == activeSession.id)
          .length;
      expect(sessionHistoryCount, equals(2));

      // Notificações
      final notifications = await db.select(db.appNotifications).get();
      expect(notifications, isNotEmpty);
    });

    test('idempotência: chamar seedDemoData duas vezes não falha nem duplica registros', () async {
      final fixedNow = DateTime(2026, 12, 8, 14, 0);
      await seeder.seedDemoData(now: fixedNow);
      await seeder.seedDemoData(now: fixedNow);

      expect(await TurmaRepository(db).getAllTurmas(), hasLength(1));
      expect(await PlayerRepository(db).getAllPlayers(), hasLength(16));
      expect(await db.select(db.occurrences).get(), hasLength(1));
      expect(await db.select(db.attendance).get(), hasLength(16));
      expect(await MatchRepository(db).getAllMatches(), hasLength(3));
      expect(await db.select(db.matchEvents).get(), isNotEmpty);
      expect(await db.select(db.peladaSessions).get(), hasLength(1));
      expect(await db.select(db.appNotifications).get(), hasLength(2));
    });

    test('clearAllUserData limpa tabelas de usuário preservando drills e preferências', () async {
      await DrillRepository(db).saveDrill(
        const Drill(
          id: 'drill_keep',
          title: 'Manchete em W',
          items: [],
          steps: [],
        ),
      );
      await PreferencesRepository(db).set('theme_pref', 'sun');

      await seeder.seedDemoData(now: DateTime(2026, 12, 8, 14, 0));
      expect(await TurmaRepository(db).getAllTurmas(), hasLength(1));

      await seeder.clearAllUserData();

      expect(await db.select(db.matchEvents).get(), isEmpty);
      expect(await db.select(db.matches).get(), isEmpty);
      expect(await db.select(db.peladaSessions).get(), isEmpty);
      expect(await db.select(db.attendance).get(), isEmpty);
      expect(await db.select(db.occurrences).get(), isEmpty);
      expect(await db.select(db.players).get(), isEmpty);
      expect(await db.select(db.turmas).get(), isEmpty);
      expect(await db.select(db.appNotifications).get(), isEmpty);

      // Preservados
      expect(await DrillRepository(db).getAllDrills(), hasLength(1));
      expect(await PreferencesRepository(db).get('theme_pref'), equals('sun'));
    });
  });

  group('Gatilhos de UI para DemoDataSeeder', () {
    testWidgets(
      'HomeScreen estado vazio: tocar em home_load_demo_button popula app e exibe Home completa',
      (tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final db = await pumpScreen(tester, const HomeScreen());
        try {
          final demoBtn = find.byKey(const Key('home_load_demo_button'));
          expect(demoBtn, findsOneWidget);

          await tester.ensureVisible(demoBtn);
          await settle(tester);

          await tester.tap(demoBtn);
          await tester.pump();
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 200)),
          );
          await settle(tester);
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 100)),
          );
          await settle(tester);

          expect(
            find.text('Dados de demonstração carregados!'),
            findsOneWidget,
          );
          expect(find.text(ptL10n.homeV2Title.toUpperCase()), findsOneWidget);
          expect(
            find.text(ptL10n.homeV2ConfirmedCount(14, 18)),
            findsOneWidget,
          );
          expect(find.text(ptL10n.homeV2HegemonyKicker), findsOneWidget);
          expect(await TurmaRepository(db).getAllTurmas(), hasLength(1));
          expect(await PlayerRepository(db).getAllPlayers(), hasLength(16));
        } finally {
          await unmount(tester);
        }
      },
    );

    testWidgets(
      'SettingsScreen: botões de carregar e limpar demo funcionam com confirmação e preservam preferências',
      (tester) async {
        tester.view.physicalSize = const Size(800, 2400);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final db = memoryDb();
        addTearDown(db.close);
        await PreferencesRepository(db).set('language', 'pt');

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              dbOverride(db),
              localNotifierProvider.overrideWithValue(
                const NoopLocalNotifier(),
              ),
              fileSharerProvider.overrideWithValue(const _NoopFileSharer()),
            ],
            child: MaterialApp(
              locale: testLocale,
              localizationsDelegates: testDelegates,
              supportedLocales: testSupportedLocales,
              theme: buildTheme(VoleiColors.night),
              home: const Scaffold(body: SettingsScreen()),
            ),
          ),
        );
        try {
          await settle(tester);

          final loadBtn = find.byKey(const Key('settings_load_demo_button'));
          final clearBtn = find.byKey(const Key('settings_clear_demo_button'));
          expect(loadBtn, findsOneWidget);
          expect(clearBtn, findsOneWidget);

          // Carrega demo
          await tester.tap(loadBtn);
          await tester.pump();
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 200)),
          );
          await tester.pumpAndSettle();

          expect(
            find.text('Dados de demonstração carregados!'),
            findsOneWidget,
          );
          expect(await TurmaRepository(db).getAllTurmas(), hasLength(1));
          expect(await PlayerRepository(db).getAllPlayers(), hasLength(16));

          // Abre dialog e cancela
          await tester.tap(clearBtn);
          await tester.pumpAndSettle();
          expect(find.byType(AlertDialog), findsOneWidget);
          await tester.tap(find.text('Cancelar'));
          await tester.pumpAndSettle();
          expect(await TurmaRepository(db).getAllTurmas(), hasLength(1));

          // Abre dialog e confirma limpeza
          await tester.tap(clearBtn);
          await tester.pumpAndSettle();
          await tester.tap(find.text('Limpar'));
          await tester.pump();
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 100)),
          );
          await tester.pumpAndSettle();

          expect(find.text('Dados removidos!'), findsOneWidget);
          expect(await TurmaRepository(db).getAllTurmas(), isEmpty);
          expect(await PlayerRepository(db).getAllPlayers(), isEmpty);
          expect(await PreferencesRepository(db).get('language'), equals('pt'));
        } finally {
          await unmount(tester);
        }
      },
    );
  });
}
