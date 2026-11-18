import 'dart:math' as math;

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/turma/turma.dart';
import '../../data/database/app_database.dart';
import '../../data/providers.dart';
import '../../data/repositories/turma_repository.dart';
import '../../data/session.dart';
import '../notifications/notification_mapper.dart';
import '../settings/settings_controller.dart';
import 'turma_state.dart';

/// Notifier para mensagem informativa efêmera após ações na tela.
class TurmaNoteNotifier extends Notifier<TurmaNote?> {
  @override
  TurmaNote? build() => null;

  void setNote(TurmaNote? note) => state = note;
}

final turmaNoteProvider = NotifierProvider<TurmaNoteNotifier, TurmaNote?>(
  TurmaNoteNotifier.new,
);

/// Provider reativo das ocorrências de uma turma.
final turmaOccurrencesProvider =
    StreamProvider.family<List<OccurrenceEntry>, String>((ref, turmaId) {
      return ref.watch(turmaRepositoryProvider).watchOccurrences(turmaId);
    });

/// Provider reativo da lista de presença de uma ocorrência.
final occurrenceAttendanceProvider =
    StreamProvider.family<List<AttendanceEntry>, String>((ref, occurrenceId) {
      return ref
          .watch(attendanceRepositoryProvider)
          .watchAttendance(occurrenceId);
    });

/// Provider reativo que agrega Turma, Ocorrência e Presença a partir do banco Drift.
final turmaProvider = Provider<AsyncValue<TurmaState?>>((ref) {
  final turmaAsync = ref.watch(currentTurmaProvider);
  return turmaAsync.when(
    loading: () => const AsyncValue.loading(),
    error: (e, st) => AsyncValue.error(e, st),
    data: (turma) {
      if (turma == null) {
        return const AsyncValue.data(null);
      }

      final playersAsync = ref.watch(playersProvider);
      final occurrencesAsync = ref.watch(turmaOccurrencesProvider(turma.id));

      if (playersAsync.isLoading || occurrencesAsync.isLoading) {
        return const AsyncValue.loading();
      }
      if (playersAsync.hasError) {
        return AsyncValue.error(playersAsync.error!, playersAsync.stackTrace!);
      }
      if (occurrencesAsync.hasError) {
        return AsyncValue.error(
          occurrencesAsync.error!,
          occurrencesAsync.stackTrace!,
        );
      }

      final players = playersAsync.value ?? [];
      final occurrences = occurrencesAsync.value ?? [];
      final recurrence = TurmaRepository.toRecurrence(turma);
      final now = DateTime.now();

      // Encontra a ocorrência ativa atual
      OccurrenceEntry? currentOccurrence;
      final activeUpcoming = occurrences
          .where(
            (o) =>
                !o.cancelada &&
                o.data.isAfter(now.subtract(const Duration(hours: 4))),
          )
          .toList();

      if (activeUpcoming.isNotEmpty) {
        currentOccurrence = activeUpcoming.first;
      } else if (occurrences.isNotEmpty) {
        final future = occurrences
            .where(
              (o) => o.data.isAfter(now.subtract(const Duration(hours: 4))),
            )
            .toList();
        currentOccurrence = future.isNotEmpty ? future.first : occurrences.last;
      }

      // Se não existir ocorrência no banco, cria pela Recurrence
      if (currentOccurrence == null) {
        final nextDates = nextOccurrences(recurrence, from: now, count: 1);
        if (nextDates.isNotEmpty) {
          final nextDate = nextDates.first;
          final repo = ref.read(turmaRepositoryProvider);
          Future.microtask(() async {
            final occ = OccurrencesCompanion.insert(
              id: DateTime.now().microsecondsSinceEpoch.toString(),
              turmaId: turma.id,
              data: nextDate,
              cancelada: const Value(false),
            );
            await repo.createOccurrence(occ);
          });
        }
        return const AsyncValue.loading();
      }

      final attendanceAsync = ref.watch(
        occurrenceAttendanceProvider(currentOccurrence.id),
      );
      if (attendanceAsync.isLoading) {
        return const AsyncValue.loading();
      }
      if (attendanceAsync.hasError) {
        return AsyncValue.error(
          attendanceAsync.error!,
          attendanceAsync.stackTrace!,
        );
      }

      final attendanceList = attendanceAsync.value ?? [];
      final confirmed = attendanceList
          .where(
            (a) =>
                a.status.toLowerCase() == 'confirmed' ||
                a.status.toLowerCase() == 'confirmado',
          )
          .map((a) => a.playerId)
          .toList();
      final waiting = attendanceList
          .where(
            (a) =>
                a.status.toLowerCase() != 'confirmed' &&
                a.status.toLowerCase() != 'confirmado',
          )
          .map((a) => a.playerId)
          .toList();

      final playerMap = {for (final p in players) p.id: p};

      // O usuário atual é o jogador "Você" cadastrado ou o primeiro jogador até existir login (F2)
      final currentVoce = players
          .where(
            (p) =>
                p.id == 'p_voce' ||
                p.nome.toLowerCase().startsWith('voc') ||
                p.id.toLowerCase().startsWith('voc'),
          )
          .toList();
      final currentUserId = currentVoce.isNotEmpty
          ? currentVoce.first.id
          : (players.isNotEmpty ? players.first.id : 'p_voce');

      final fixedMembers = players
          .where((p) => !p.convidado && p.id != currentUserId)
          .map((p) => p.id)
          .toSet();

      final roster = Roster(
        capacity: turma.capacity,
        confirmed: List.unmodifiable(confirmed),
        waiting: List.unmodifiable(waiting),
        fixedMembers: fixedMembers,
        reserveActive: true,
      );

      final cancelledDates = occurrences
          .where((o) => o.cancelada)
          .map((o) => o.data)
          .toSet();

      final upcomingDates = nextOccurrences(
        recurrence,
        from: DateTime(
          currentOccurrence.data.year,
          currentOccurrence.data.month,
          currentOccurrence.data.day + 1,
        ),
        count: 4,
        cancelled: const {},
      );

      final note = ref.watch(turmaNoteProvider);

      return AsyncValue.data(
        TurmaState(
          turma: turma,
          occurrence: currentOccurrence,
          recurrence: recurrence,
          roster: roster,
          occurrenceDate: currentOccurrence.data,
          upcomingDates: List.unmodifiable(upcomingDates),
          cancelledDates: Set.unmodifiable(cancelledDates),
          currentUserId: currentUserId,
          playerMap: Map.unmodifiable(playerMap),
          totalMembros: players.length,
          note: note,
        ),
      );
    },
  );
});

/// Controlador de ações de escrita para a tela de Turma.
class TurmaController {
  TurmaController(this.ref);
  final Ref ref;

  Future<void> toggleMe() async {
    final state = ref.read(turmaProvider).value;
    if (state == null) return;
    final attRepo = ref.read(attendanceRepositoryProvider);
    final uid = state.currentUserId;
    if (uid.isEmpty) return;

    if (state.isMeConfirmed) {
      final change = withdraw(state.roster, uid);
      await attRepo.removeAttendance(
        occurrenceId: state.occurrence.id,
        playerId: uid,
      );
      final currentAttendances = await attRepo.getAttendance(
        state.occurrence.id,
      );
      final attMap = {for (final a in currentAttendances) a.playerId: a};
      for (final promotedId in change.promoted) {
        final existing = attMap[promotedId];
        if (existing != null) {
          await attRepo.setAttendance(
            AttendanceCompanion(
              id: Value(existing.id),
              occurrenceId: Value(state.occurrence.id),
              playerId: Value(promotedId),
              status: const Value('confirmed'),
              ordem: Value(existing.ordem),
            ),
          );
        }
      }
      await _notifyPromoted(state, change.promoted);
      final promoted = change.promoted.firstOrNull;
      final promotedName = promoted != null ? state.playerName(promoted) : null;
      ref
          .read(turmaNoteProvider.notifier)
          .setNote(TurmaNoteYouLeft(promotedName));
    } else if (state.isMeWaiting) {
      await attRepo.removeAttendance(
        occurrenceId: state.occurrence.id,
        playerId: uid,
      );
      ref
          .read(turmaNoteProvider.notifier)
          .setNote(const TurmaNoteYouLeftWaiting());
    } else {
      final inWait = state.roster.isFull;
      final currentAttendances = await attRepo.getAttendance(
        state.occurrence.id,
      );
      final nextOrder = currentAttendances.isEmpty
          ? 1
          : currentAttendances.map((a) => a.ordem).reduce(math.max) + 1;
      await attRepo.setAttendance(
        AttendanceCompanion.insert(
          id: DateTime.now().microsecondsSinceEpoch.toString(),
          occurrenceId: state.occurrence.id,
          playerId: uid,
          status: inWait ? 'waiting' : 'confirmed',
          ordem: nextOrder,
        ),
      );
      ref
          .read(turmaNoteProvider.notifier)
          .setNote(inWait ? const TurmaNoteYouJoinedWaiting() : null);
    }
  }

  /// Registra no feed quem saiu da espera (se ativado em Configurações).
  Future<void> _notifyPromoted(TurmaState state, Iterable<String> ids) async {
    if (!ref.read(settingsProvider).notifWaitlistLeft) return;
    final repo = ref.read(notificationRepositoryProvider);
    for (final id in ids) {
      await repo.push(
        id: '$kindWaitlistPromoted:${state.occurrence.id}:$id',
        kind: kindWaitlistPromoted,
        payload: {
          'name': state.playerName(id),
          'at': state.occurrence.data.toIso8601String(),
        },
      );
    }
  }

  Future<void> dropPlayer(String nameOrId) async {
    final state = ref.read(turmaProvider).value;
    if (state == null) return;
    String playerId = nameOrId;
    for (final entry in state.playerMap.entries) {
      if (entry.value.nome == nameOrId || entry.key == nameOrId) {
        playerId = entry.key;
        break;
      }
    }
    if (playerId == state.currentUserId) {
      await toggleMe();
      return;
    }

    final attRepo = ref.read(attendanceRepositoryProvider);
    final change = withdraw(state.roster, playerId);
    await attRepo.removeAttendance(
      occurrenceId: state.occurrence.id,
      playerId: playerId,
    );

    final currentAttendances = await attRepo.getAttendance(state.occurrence.id);
    final attMap = {for (final a in currentAttendances) a.playerId: a};
    for (final promotedId in change.promoted) {
      final existing = attMap[promotedId];
      if (existing != null) {
        await attRepo.setAttendance(
          AttendanceCompanion(
            id: Value(existing.id),
            occurrenceId: Value(state.occurrence.id),
            playerId: Value(promotedId),
            status: const Value('confirmed'),
            ordem: Value(existing.ordem),
          ),
        );
      }
    }

    await _notifyPromoted(state, change.promoted);

    final droppedName = state.playerName(playerId);
    final promoted = change.promoted.firstOrNull;
    final promotedName = promoted != null ? state.playerName(promoted) : null;
    ref
        .read(turmaNoteProvider.notifier)
        .setNote(TurmaNotePlayerDropped(droppedName, promotedName));
  }

  Future<void> addGuest([String? name]) async {
    final state = ref.read(turmaProvider).value;
    if (state == null) return;
    final playerRepo = ref.read(playerRepositoryProvider);
    final attRepo = ref.read(attendanceRepositoryProvider);
    final guestId = DateTime.now().microsecondsSinceEpoch.toString();
    final guestName = name ?? 'Convidado ${state.roster.confirmed.length + 1}';

    await playerRepo.createPlayer(
      PlayersCompanion.insert(
        id: guestId,
        nome: guestName,
        posicao: 'outside',
        mao: 'destro',
        convidado: const Value(true),
      ),
    );

    final inWait = state.roster.isFull;
    final currentAttendances = await attRepo.getAttendance(state.occurrence.id);
    final nextOrder = currentAttendances.isEmpty
        ? 1
        : currentAttendances.map((a) => a.ordem).reduce(math.max) + 1;

    await attRepo.setAttendance(
      AttendanceCompanion.insert(
        id: '${state.occurrence.id}_$guestId',
        occurrenceId: state.occurrence.id,
        playerId: guestId,
        status: inWait ? 'waiting' : 'confirmed',
        ordem: nextOrder,
      ),
    );

    ref
        .read(turmaNoteProvider.notifier)
        .setNote(
          inWait
              ? TurmaNoteGuestWaiting(guestName)
              : TurmaNoteGuestConfirmed(guestName),
        );
  }

  Future<void> toggleDateCancellation(DateTime date) async {
    final state = ref.read(turmaProvider).value;
    if (state == null) return;
    final turmaRepo = ref.read(turmaRepositoryProvider);
    final occurrences = await turmaRepo.getOccurrences(state.turma.id);
    final existing = occurrences
        .where(
          (o) =>
              o.data.year == date.year &&
              o.data.month == date.month &&
              o.data.day == date.day,
        )
        .firstOrNull;

    if (existing != null) {
      await turmaRepo.setOccurrenceCancelled(existing.id, !existing.cancelada);
    } else {
      await turmaRepo.createOccurrence(
        OccurrencesCompanion.insert(
          id: DateTime.now().microsecondsSinceEpoch.toString(),
          turmaId: state.turma.id,
          data: date,
          cancelada: const Value(true),
        ),
      );
    }
  }

  void reset() {
    ref.read(turmaNoteProvider.notifier).setNote(null);
  }
}

/// Provider do controlador de ações da turma.
final turmaControllerProvider = Provider<TurmaController>((ref) {
  return TurmaController(ref);
});

typedef TurmaNotifier = TurmaController;
final turmaNotifierProvider = turmaControllerProvider;
