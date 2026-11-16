import 'package:flutter/foundation.dart';

import '../../core/turma/turma.dart';
import '../../data/database/app_database.dart';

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
  final String? note;

  bool get isMeConfirmed => roster.confirmed.contains(currentUserId);
  bool get isMeWaiting => roster.waiting.contains(currentUserId);
  bool get isFull => roster.isFull;

  int get count => roster.confirmed.length;
  int get waitCount => roster.waiting.length;
  int get capacity => roster.capacity;

  double get fillRatio =>
      capacity > 0 ? (count / capacity).clamp(0.0, 1.0) : 0.0;

  String playerName(String id) => playerMap[id]?.nome ?? id;

  bool isPlayerFixed(String id) {
    final player = playerMap[id];
    if (player != null) {
      return !player.convidado;
    }
    return roster.fixedMembers.contains(id);
  }

  String get meLabel {
    if (isMeConfirmed) {
      return 'Vou ✓ (toque p/ sair)';
    } else if (isMeWaiting) {
      return 'Na espera';
    } else if (isFull) {
      return 'Entrar na espera';
    } else {
      return 'Confirmar presença';
    }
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
    String? Function()? note,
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
