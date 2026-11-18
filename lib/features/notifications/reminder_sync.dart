import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';

import '../../core/reminders/reminders.dart';
import '../../data/data.dart';
import '../../ui/local_notifications.dart';
import '../settings/settings_controller.dart';
import '../turma/turma_provider.dart';
import 'notifications_provider.dart';

/// Reagenda os lembretes da próxima pelada sempre que a turma, as
/// ocorrências ou os interruptores de notificação mudam.
///
/// Cada lembrete vira (1) uma notificação do sistema e (2) uma linha no feed
/// com `createdAt` no horário do disparo — oculta até lá.
final reminderSyncProvider = FutureProvider<void>((ref) async {
  final (listOpened, gameReminder) = ref.watch(
    settingsProvider.select((s) => (s.notifTurmaOpened, s.notifGameReminder)),
  );
  final turma = await ref.watch(currentTurmaProvider.future);
  final occurrences = turma == null
      ? const <OccurrenceEntry>[]
      : await ref.watch(turmaOccurrencesProvider(turma.id).future);

  final now = DateTime.now();
  final upcoming =
      occurrences.where((o) => !o.cancelada && o.data.isAfter(now)).toList()
        ..sort((a, b) => a.data.compareTo(b.data));
  final next = upcoming.firstOrNull;

  final plan = turma == null || next == null
      ? const <Reminder>[]
      : planReminders(
          occurrenceId: next.id,
          occurrenceAt: next.data,
          openHoursBefore: turma.openHoursBefore,
          now: now,
          listOpened: listOpened,
          gameReminder: gameReminder,
        );

  final repo = ref.read(notificationRepositoryProvider);
  await repo.deletePending(scheduledKinds, now);
  for (final r in plan) {
    await repo.push(
      id: r.id,
      kind: r.kind,
      at: r.at,
      payload: {'turma': turma!.nome, 'at': next!.data.toIso8601String()},
    );
  }

  final l10n = ref.read(notificationsL10nProvider);
  // Pode rodar antes dos delegates de localização carregarem.
  await initializeDateFormatting(l10n.localeName);
  final day = DateFormat('EEE d/M', l10n.localeName);
  final time = DateFormat.Hm(l10n.localeName);
  await ref.read(localNotifierProvider).replaceScheduled([
    for (final r in plan)
      ScheduledNotice(
        id: r.osId,
        at: r.at,
        title: r.kind == kindListOpened
            ? l10n.notifListOpenedTitle(day.format(next!.data))
            : l10n.notifGameReminderTitle(time.format(next!.data)),
        body: r.kind == kindListOpened
            ? l10n.notifListOpenedBody(turma!.nome)
            : l10n.notifGameReminderBody(turma!.nome),
      ),
  ]);
});
