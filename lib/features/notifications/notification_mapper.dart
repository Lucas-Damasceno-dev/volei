import 'package:flutter/painting.dart';
import 'package:intl/intl.dart';

import '../../app/theme.dart';
import '../../core/reminders/reminders.dart';
import '../../data/data.dart';
import '../../l10n/l10n.dart';
import 'fixtures.dart';

/// Tipos de notificação gerados pelo app (além dos lembretes agendados).
const kindWaitlistPromoted = 'waitlist_promoted';
const kindMatchFinished = 'match_finished';

typedef ColorSel = Color Function(VoleiColors c);

DateTime? _date(Object? raw) =>
    raw is String ? DateTime.tryParse(raw)?.toLocal() : null;

String _str(Map<String, dynamic> p, String key) =>
    (p[key] as Object?)?.toString() ?? '';

NotificationGroup _groupOf(DateTime at, DateTime now) {
  final day = DateTime(at.year, at.month, at.day);
  final today = DateTime(now.year, now.month, now.day);
  final diff = today.difference(day).inDays;
  if (diff <= 0) return NotificationGroup.today;
  if (diff == 1) return NotificationGroup.yesterday;
  if (diff < 7) return NotificationGroup.thisWeek;
  return NotificationGroup.earlier;
}

/// Converte a linha do banco no item exibido; `null` para tipo desconhecido.
NotificationItem? notificationFromRow(
  AppNotificationEntry row,
  AppLocalizations l10n,
  DateTime now,
) {
  final p = NotificationRepository.decodePayload(row.payload);
  final locale = l10n.localeName;
  String shortDate(DateTime? d) =>
      d == null ? '' : DateFormat('EEE d/M', locale).format(d);
  final group = _groupOf(row.createdAt, now);
  final when = group.index <= NotificationGroup.yesterday.index
      ? DateFormat.Hm(locale).format(row.createdAt)
      : DateFormat.E(locale).format(row.createdAt);

  NotificationItem item(
    NotificationCategory category,
    String glyph,
    ColorSel color,
    String title,
    String body,
  ) => NotificationItem(
    id: row.id,
    group: group,
    category: category,
    glyph: glyph,
    colorSelector: color,
    title: title,
    body: body,
    when: when,
    unread: !row.read,
  );

  return switch (row.kind) {
    kindListOpened => item(
      NotificationCategory.turma,
      '!',
      (c) => c.success,
      l10n.notifListOpenedTitle(shortDate(_date(p['at']))),
      l10n.notifListOpenedBody(_str(p, 'turma')),
    ),
    kindGameReminder => item(
      NotificationCategory.turma,
      '△',
      (c) => c.teamA,
      l10n.notifGameReminderTitle(
        _date(p['at']) == null
            ? ''
            : DateFormat.Hm(locale).format(_date(p['at'])!),
      ),
      l10n.notifGameReminderBody(_str(p, 'turma')),
    ),
    kindWaitlistPromoted => item(
      NotificationCategory.turma,
      '↑',
      (c) => c.success,
      l10n.notifWaitlistPromotedTitle(_str(p, 'name')),
      l10n.notifWaitlistPromotedBody(shortDate(_date(p['at']))),
    ),
    kindMatchFinished => item(
      NotificationCategory.jogos,
      '★',
      (c) => c.purple,
      l10n.notifMatchFinishedTitle(
        _str(p, 'home'),
        _str(p, 'score'),
        _str(p, 'away'),
      ),
      _str(p, 'mvp').isEmpty
          ? l10n.notifMatchFinishedBody
          : l10n.notifMatchFinishedMvp(_str(p, 'mvp')),
    ),
    _ => null,
  };
}
