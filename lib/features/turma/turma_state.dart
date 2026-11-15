import 'package:flutter/foundation.dart';

import '../../core/turma/turma.dart';
import 'fixtures.dart';
import 'strings.dart';

/// Estado imutável da tela de Turma.
@immutable
class TurmaState {
  const TurmaState({
    required this.recurrence,
    required this.roster,
    required this.occurrenceDate,
    required this.upcomingDates,
    required this.cancelledDates,
    this.currentUserId = defaultCurrentUserId,
    this.promotedPlayer,
    this.note,
  });

  /// Cria o estado inicial a partir dos fixtures padrão.
  factory TurmaState.initial({
    Recurrence recurrence = defaultTurmaRecurrence,
    Roster? roster,
    DateTime? occurrenceDate,
    List<DateTime>? upcomingDates,
    Set<DateTime>? cancelledDates,
    String currentUserId = defaultCurrentUserId,
    String? note,
  }) {
    final refDate = occurrenceDate ?? defaultOccurrenceDate;
    final initialCancelled = cancelledDates ?? defaultCancelledDates;

    // Próximas 4 datas geradas via regra pura de core/turma.
    final dates =
        upcomingDates ??
        nextOccurrences(
          recurrence,
          from: DateTime(refDate.year, refDate.month, refDate.day + 1),
          count: 4,
          cancelled: const {},
        );

    return TurmaState(
      recurrence: recurrence,
      roster: roster ?? createInitialRoster(capacity: recurrence.capacity),
      occurrenceDate: refDate,
      upcomingDates: List.unmodifiable(dates),
      cancelledDates: Set.unmodifiable(initialCancelled),
      currentUserId: currentUserId,
      promotedPlayer: null,
      note: note,
    );
  }

  final Recurrence recurrence;
  final Roster roster;
  final DateTime occurrenceDate;
  final List<DateTime> upcomingDates;
  final Set<DateTime> cancelledDates;
  final String currentUserId;
  final String? promotedPlayer;
  final String? note;

  bool get isMeConfirmed => roster.confirmed.contains(currentUserId);
  bool get isMeWaiting => roster.waiting.contains(currentUserId);
  bool get isFull => roster.isFull;

  int get count => roster.confirmed.length;
  int get waitCount => roster.waiting.length;
  int get capacity => roster.capacity;

  double get fillRatio =>
      capacity > 0 ? (count / capacity).clamp(0.0, 1.0) : 0.0;

  String get meLabel {
    if (isMeConfirmed) {
      return TurmaStrings.btnVou;
    } else if (isMeWaiting) {
      return TurmaStrings.btnInWait;
    } else if (isFull) {
      return TurmaStrings.btnJoinWait;
    } else {
      return TurmaStrings.btnConfirmPresence;
    }
  }

  bool isDateCancelled(DateTime date) => cancelledDates.any(
    (c) => c.year == date.year && c.month == date.month && c.day == date.day,
  );

  TurmaState copyWith({
    Recurrence? recurrence,
    Roster? roster,
    DateTime? occurrenceDate,
    List<DateTime>? upcomingDates,
    Set<DateTime>? cancelledDates,
    String? currentUserId,
    String? Function()? promotedPlayer,
    String? Function()? note,
  }) {
    return TurmaState(
      recurrence: recurrence ?? this.recurrence,
      roster: roster ?? this.roster,
      occurrenceDate: occurrenceDate ?? this.occurrenceDate,
      upcomingDates: upcomingDates ?? this.upcomingDates,
      cancelledDates: cancelledDates ?? this.cancelledDates,
      currentUserId: currentUserId ?? this.currentUserId,
      promotedPlayer: promotedPlayer != null
          ? promotedPlayer()
          : this.promotedPlayer,
      note: note != null ? note() : this.note,
    );
  }
}
