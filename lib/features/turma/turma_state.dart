import 'package:flutter/foundation.dart';

import '../../core/turma/turma.dart';
import '../../data/database/app_database.dart';
import '../../l10n/l10n.dart';

/// Notificações temporárias da tela de turma, estruturadas para l10n.
sealed class TurmaNote {
  const TurmaNote();
  String localized(AppLocalizations l10n);
}

class TurmaNoteYouLeft extends TurmaNote {
  const TurmaNoteYouLeft([this.promotedName]);
  final String? promotedName;
  @override
  String localized(AppLocalizations l10n) =>
      l10n.turmaNoteYouLeft(promotedName ?? 'none');
}

class TurmaNoteYouLeftWaiting extends TurmaNote {
  const TurmaNoteYouLeftWaiting();
  @override
  String localized(AppLocalizations l10n) => l10n.turmaNoteYouLeftWaiting;
}

class TurmaNoteYouJoinedWaiting extends TurmaNote {
  const TurmaNoteYouJoinedWaiting();
  @override
  String localized(AppLocalizations l10n) => l10n.turmaNoteYouJoinedWaiting;
}

class TurmaNotePlayerDropped extends TurmaNote {
  const TurmaNotePlayerDropped(this.name, [this.promotedName]);
  final String name;
  final String? promotedName;
  @override
  String localized(AppLocalizations l10n) =>
      l10n.turmaNotePlayerDropped(name, promotedName ?? 'none');
}

class TurmaNoteGuestConfirmed extends TurmaNote {
  const TurmaNoteGuestConfirmed(this.guestName);
  final String guestName;
  @override
  String localized(AppLocalizations l10n) =>
      l10n.turmaNoteGuestConfirmed(guestName);
}

class TurmaNoteGuestWaiting extends TurmaNote {
  const TurmaNoteGuestWaiting(this.guestName);
  final String guestName;
  @override
  String localized(AppLocalizations l10n) =>
      l10n.turmaNoteGuestEnteredWaiting(guestName);
}

/// Estado imutável da tela de Turma, derivado do banco Drift.
@immutable
class TurmaState {
  const TurmaState({
    required this.turma,
    required this.occurrence,
    required this.recurrence,
    required this.roster,
    required this.occurrenceDate,
    required this.upcomingDates,
    required this.cancelledDates,
    required this.currentUserId,
    this.playerMap = const {},
    this.totalMembros = 0,
    this.promotedPlayer,
    this.note,
  });

  final TurmaEntry turma;
  final OccurrenceEntry occurrence;
  final Recurrence recurrence;
  final Roster roster;
  final DateTime occurrenceDate;
  final List<DateTime> upcomingDates;
  final Set<DateTime> cancelledDates;
  final String currentUserId;
  final Map<String, PlayerEntry> playerMap;
  final int totalMembros;
  final String? promotedPlayer;
  final TurmaNote? note;

  bool get isMeConfirmed => roster.confirmed.contains(currentUserId);
  bool get isMeWaiting => roster.waiting.contains(currentUserId);
  bool get isFull => roster.isFull;

  int get count => roster.confirmed.length;
  int get waitCount => roster.waiting.length;
  int get capacity => roster.capacity;

  double get fillRatio =>
      capacity > 0 ? (count / capacity).clamp(0.0, 1.0) : 0.0;

  /// Instante de referência (UTC, semana base iniciando em segunda 2024-01-01)
  /// correspondente à abertura da lista (`openHoursBefore` antes do jogo).
  DateTime get listOpensReferenceUtc => DateTime.utc(
    2024,
    1,
    turma.weekday,
    turma.hour,
    turma.minute,
  ).subtract(Duration(hours: turma.openHoursBefore));

  String playerName(String id) => playerMap[id]?.nome ?? id;

  bool isPlayerFixed(String id) {
    final player = playerMap[id];
    if (player != null) {
      return !player.convidado;
    }
    return roster.fixedMembers.contains(id);
  }

  String meLabel(AppLocalizations l10n) {
    if (isMeConfirmed) return l10n.turmaBtnVou;
    if (isMeWaiting) return l10n.turmaBtnInWait;
    if (isFull) return l10n.turmaBtnJoinWait;
    return l10n.turmaBtnConfirmPresence;
  }

  bool isDateCancelled(DateTime date) => cancelledDates.any(
    (c) => c.year == date.year && c.month == date.month && c.day == date.day,
  );

  TurmaState copyWith({
    TurmaEntry? turma,
    OccurrenceEntry? occurrence,
    Recurrence? recurrence,
    Roster? roster,
    DateTime? occurrenceDate,
    List<DateTime>? upcomingDates,
    Set<DateTime>? cancelledDates,
    String? currentUserId,
    Map<String, PlayerEntry>? playerMap,
    int? totalMembros,
    String? Function()? promotedPlayer,
    TurmaNote? Function()? note,
  }) {
    return TurmaState(
      turma: turma ?? this.turma,
      occurrence: occurrence ?? this.occurrence,
      recurrence: recurrence ?? this.recurrence,
      roster: roster ?? this.roster,
      occurrenceDate: occurrenceDate ?? this.occurrenceDate,
      upcomingDates: upcomingDates ?? this.upcomingDates,
      cancelledDates: cancelledDates ?? this.cancelledDates,
      currentUserId: currentUserId ?? this.currentUserId,
      playerMap: playerMap ?? this.playerMap,
      totalMembros: totalMembros ?? this.totalMembros,
      promotedPlayer: promotedPlayer != null
          ? promotedPlayer()
          : this.promotedPlayer,
      note: note != null ? note() : this.note,
    );
  }
}
