import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:volei/core/reminders/reminders.dart';
import 'package:volei/data/data.dart';
import 'package:volei/features/notifications/notification_mapper.dart';
import 'package:volei/features/notifications/notifications.dart';
import 'package:volei/features/notifications/reminder_sync.dart';
import 'package:volei/features/settings/settings_controller.dart';
import 'package:volei/ui/local_notifications.dart';

import '../../helpers/db.dart';
import '../../helpers/l10n.dart';
import '../../helpers/screen.dart';

class _FakeNotifier implements LocalNotifier {
  final calls = <List<ScheduledNotice>>[];

  @override
  Future<void> replaceScheduled(List<ScheduledNotice> notices) async =>
      calls.add(notices);
}

Future<void> _seedTurma(AppDatabase db, DateTime game) async {
  final repo = TurmaRepository(db);
  await repo.createTurma(
    TurmasCompanion.insert(
      id: 't1',
      nome: 'Vôlei de Quinta',
      weekday: game.weekday,
      hour: game.hour,
    ),
  );
  await repo.createOccurrence(
    OccurrencesCompanion.insert(
      id: 'occ1',
      turmaId: 't1',
      data: game,
      cancelada: const Value(false),
    ),
  );
}

void main() {
  final ptOverride = notificationsL10nProvider.overrideWithValue(ptL10n);

  group('reminderSyncProvider', () {
    late AppDatabase db;
    late _FakeNotifier fake;
    late ProviderContainer container;

    setUp(() {
      db = memoryDb();
      fake = _FakeNotifier();
      container = ProviderContainer(
        overrides: [
          dbOverride(db),
          ptOverride,
          localNotifierProvider.overrideWithValue(fake),
        ],
      );
      // Riverpod 3 pausa provedores sem ouvinte.
      container.listen(reminderSyncProvider, (_, _) {});
    });

    tearDown(() async {
      container.dispose();
      await db.close();
    });

    test('agenda lista + aviso e grava no feed oculto até o disparo', () async {
      final game = DateTime.now().add(const Duration(days: 5));
      await _seedTurma(db, game);

      await container.read(reminderSyncProvider.future);

      final notices = fake.calls.last;
      expect(notices.map((n) => n.id), [1, 2]);
      expect(notices.first.title, startsWith('Lista de '));
      expect(
        notices.last.body,
        ptL10n.notifGameReminderBody('Vôlei de Quinta'),
      );

      final pending = await db.select(db.appNotifications).get();
      expect(pending.map((r) => r.kind).toSet(), scheduledKinds);
      final delivered = await NotificationRepository(db)
          .watchDelivered(DateTime.now())
          .first;
      expect(delivered, isEmpty);
    });

    test('desligar o lembrete em Configurações reagenda sem ele', () async {
      final game = DateTime.now().add(const Duration(days: 5));
      await _seedTurma(db, game);
      await container.read(reminderSyncProvider.future);

      container.read(settingsProvider.notifier).toggleGameReminder();
      await container.read(reminderSyncProvider.future);

      expect(fake.calls.last.single.id, 1);
      final rows = await db.select(db.appNotifications).get();
      expect(rows.single.kind, kindListOpened);
    });

    test('sem turma não agenda nada', () async {
      await container.read(reminderSyncProvider.future);
      expect(fake.calls.last, isEmpty);
    });
  });

  testScreen('feed do banco: resultado da partida e saída da espera', (
    tester,
  ) async {
    final db = await pumpScreen(
      tester,
      const NotificationsScreen(),
      overrides: [ptOverride],
      seed: (db) async {
        final repo = NotificationRepository(db);
        await repo.push(
          id: 'match_finished:m1',
          kind: kindMatchFinished,
          payload: {
            'home': 'Laranja',
            'away': 'Azul',
            'score': '2–1',
            'mvp': 'Bia',
          },
        );
        await repo.push(
          id: 'waitlist_promoted:occ1:p1',
          kind: kindWaitlistPromoted,
          payload: {
            'name': 'Carlos',
            'at': DateTime(2026, 11, 19, 19, 30).toIso8601String(),
          },
        );
        // Lembrete futuro: não aparece ainda.
        await repo.push(
          id: 'game_reminder:occ9',
          kind: kindGameReminder,
          at: DateTime.now().add(const Duration(days: 1)),
        );
      },
    );
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await settle(tester);

    expect(
      find.text(ptL10n.notifMatchFinishedTitle('Laranja', '2–1', 'Azul')),
      findsOneWidget,
    );
    expect(find.text(ptL10n.notifMatchFinishedMvp('Bia')), findsOneWidget);
    expect(
      find.text(ptL10n.notifWaitlistPromotedTitle('Carlos')),
      findsOneWidget,
    );
    expect(find.text(ptL10n.notificationsUnreadCount(2)), findsOneWidget);

    // Tocar no card persiste a leitura.
    await tester.tap(find.text(ptL10n.notifWaitlistPromotedTitle('Carlos')));
    await settle(tester);
    final row = await tester.runAsync(
      () => (db.select(
        db.appNotifications,
      )..where((t) => t.id.equals('waitlist_promoted:occ1:p1'))).getSingle(),
    );
    expect(row!.read, isTrue);
  });
}
