import 'package:flutter_test/flutter_test.dart';
import 'package:volei/core/reminders/reminders.dart';

void main() {
  final game = DateTime(2026, 11, 19, 19, 30);

  List<Reminder> plan(
    DateTime now, {
    bool cancelled = false,
    bool list = true,
    bool remind = true,
  }) => planReminders(
    occurrenceId: 'occ1',
    occurrenceAt: game,
    openHoursBefore: 48,
    now: now,
    cancelled: cancelled,
    listOpened: list,
    gameReminder: remind,
  );

  test('antes da abertura agenda lista e aviso do jogo', () {
    final r = plan(DateTime(2026, 11, 16));
    expect(r.map((e) => e.kind), [kindListOpened, kindGameReminder]);
    expect(r[0].at, DateTime(2026, 11, 17, 19, 30));
    expect(r[1].at, DateTime(2026, 11, 19, 17, 30));
    expect(r[0].id, 'list_opened:occ1');
    expect(r.map((e) => e.osId).toSet().length, 2);
  });

  test('com a lista já aberta só sobra o aviso do jogo', () {
    final r = plan(DateTime(2026, 11, 18));
    expect(r.single.kind, kindGameReminder);
  });

  test('perto do jogo ou cancelada não agenda nada', () {
    expect(plan(DateTime(2026, 11, 19, 18)), isEmpty);
    expect(plan(DateTime(2026, 11, 16), cancelled: true), isEmpty);
  });

  test('respeita os interruptores das configurações', () {
    final now = DateTime(2026, 11, 16);
    expect(plan(now, list: false).single.kind, kindGameReminder);
    expect(plan(now, remind: false).single.kind, kindListOpened);
  });
}
