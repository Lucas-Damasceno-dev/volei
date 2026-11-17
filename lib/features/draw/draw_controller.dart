import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'dart:ui';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/draw/draw.dart';
import '../../core/match/match.dart';
import '../../core/match/teams.dart';
import '../../data/database/app_database.dart';
import '../../data/providers.dart';
import '../../data/repositories/player_repository.dart';
import '../../data/session.dart';
import '../../l10n/l10n.dart';
import '../scout/scout_provider.dart';
import 'draw_state.dart';
import 'fixtures.dart';

PlayerPosition _parsePlayerPosition(String pos) {
  final p = pos.toLowerCase().trim();
  if (p == 'p' || p == 'setter' || p == 'levantador') {
    return PlayerPosition.setter;
  }
  if (p == 'o' || p == 'opposite' || p == 'oposto') {
    return PlayerPosition.opposite;
  }
  if (p == 'c' || p == 'middle' || p == 'central') {
    return PlayerPosition.middle;
  }
  if (p == 'l' || p.replaceAll('í', 'i') == 'libero') {
    return PlayerPosition.libero;
  }
  return PlayerPosition.outside;
}

double _calculatePlayerRating(PlayerEntry p) {
  final ratings = PlayerRepository.parseRatings(p.notas);
  if (ratings.isNotEmpty) {
    final sum = ratings.values.fold(0, (a, b) => a + b);
    return double.parse((sum / ratings.length).toStringAsFixed(1));
  }
  return double.parse(((p.elo / 400).clamp(1.0, 5.0)).toStringAsFixed(1));
}

DrawPlayerInfo _toDrawPlayerInfo(PlayerEntry p) {
  return DrawPlayerInfo(
    id: p.id,
    name: p.apelido.isNotEmpty ? p.apelido : p.nome,
    position: _parsePlayerPosition(p.posicao),
    rating: _calculatePlayerRating(p),
  );
}

/// Provider reativo que carrega os jogadores para o sorteio:
/// - Usa os jogadores confirmados da ocorrência atual
/// - Ou todos de playersProvider se não houver presença
final drawPlayersProvider = StreamProvider<List<DrawPlayerInfo>>((ref) async* {
  final turmaAsync = ref.watch(currentTurmaProvider);
  final playersAsync = ref.watch(playersProvider);

  final players = playersAsync.value ?? [];
  final turma = turmaAsync.value;

  if (turma != null) {
    final occurrences = await ref
        .watch(turmaRepositoryProvider)
        .getOccurrences(turma.id);
    final now = DateTime.now();
    final active = occurrences
        .where(
          (o) =>
              !o.cancelada &&
              o.data.isAfter(now.subtract(const Duration(hours: 4))),
        )
        .toList();
    final currentOcc = active.isNotEmpty
        ? active.first
        : (occurrences.isNotEmpty ? occurrences.first : null);

    if (currentOcc != null) {
      final attendances = await ref
          .watch(attendanceRepositoryProvider)
          .getAttendance(currentOcc.id);
      final confirmedAttendances =
          attendances
              .where(
                (a) =>
                    a.status.toLowerCase() == 'confirmed' ||
                    a.status.toLowerCase() == 'confirmado',
              )
              .toList()
            ..sort((a, b) => a.ordem.compareTo(b.ordem));

      if (confirmedAttendances.isNotEmpty) {
        final playerMap = {for (final p in players) p.id: p};
        final seenPlayerIds = <String>{};
        final confirmedPlayers = <PlayerEntry>[];
        for (final a in confirmedAttendances) {
          if (!seenPlayerIds.add(a.playerId)) continue;
          final p = playerMap[a.playerId];
          if (p != null) confirmedPlayers.add(p);
        }
        if (confirmedPlayers.isNotEmpty) {
          yield confirmedPlayers.map(_toDrawPlayerInfo).toList();
          return;
        }
      }
    }
  }

  yield players.map(_toDrawPlayerInfo).toList();
});

/// Provider que controla se os timers periódicos rodam automaticamente.
final drawAutoTimersProvider = Provider<bool>((ref) => true);

/// Notifier que gerencia o estado da tela de sorteio e escolha de times.
class DrawNotifier extends Notifier<DrawState> {
  Timer? _draftTimer;
  Timer? _drawTimer;

  @override
  DrawState build() {
    ref.onDispose(_cancelTimers);

    final autoTimers = ref.watch(drawAutoTimersProvider);
    final playersAsync = ref.watch(drawPlayersProvider);
    final players = playersAsync.value ?? [];

    final initial = DrawState.initial(
      initialMode: DrawMode.liveDraw,
      players: players,
    );

    if (autoTimers && initial.mode == DrawMode.captains && !initial.isDone) {
      _startDraftTimer();
    }

    return initial;
  }

  void _cancelTimers() {
    _draftTimer?.cancel();
    _draftTimer = null;
    _drawTimer?.cancel();
    _drawTimer = null;
  }

  /// Alterna entre 'Sorteio ao vivo' e 'Capitães escolhem'.
  void switchMode(DrawMode newMode) {
    if (state.mode == newMode) return;
    _cancelTimers();

    state = state.copyWith(mode: newMode);

    final autoTimers = ref.read(drawAutoTimersProvider);
    if (autoTimers && newMode == DrawMode.captains && !state.isDone) {
      _startDraftTimer();
    }
  }

  /// Reinicia o estado da tela mantendo o modo atual.
  void restart() {
    _cancelTimers();
    final fresh = DrawState.initial(
      initialMode: state.mode,
      seed: state.seed,
      players: state.allPlayers,
      playersPerSide: state.playersPerSide,
    );
    state = fresh;

    final autoTimers = ref.read(drawAutoTimersProvider);
    if (autoTimers && state.mode == DrawMode.captains && !state.isDone) {
      _startDraftTimer();
    }
  }

  /// Gera um novo seed aleatório (ou usa o fornecido) e recalcula o sorteio.
  void newSeed([int? seed]) {
    _drawTimer?.cancel();
    _drawTimer = null;

    final nextSeed =
        seed ??
        ((math.Random().nextInt(0x7FFFFFFF) * 2 + math.Random().nextInt(2)) &
            0xFFFFFFFF);

    final drawRes = drawPeladaTeams(
      state.allPlayers.map((p) => p.toDrawPlayer()).toList(),
      seed: nextSeed,
      playersPerSide: state.playersPerSide,
    );
    final seq = DrawState.buildSequence(drawRes);

    state = state.copyWith(
      seed: nextSeed,
      liveDrawResult: drawRes,
      liveDrawSequence: seq,
      drawnCount: 0,
      isDrawing: false,
    );
  }

  /// Altera o número de jogadores por lado no sorteio e recalcula os times.
  void setPlayersPerSide(int count) {
    if (state.playersPerSide == count) return;
    _drawTimer?.cancel();
    _drawTimer = null;

    final drawRes = drawPeladaTeams(
      state.allPlayers.map((p) => p.toDrawPlayer()).toList(),
      seed: state.seed,
      playersPerSide: count,
    );
    final seq = DrawState.buildSequence(drawRes);

    state = state.copyWith(
      playersPerSide: count,
      liveDrawResult: drawRes,
      liveDrawSequence: seq,
      drawnCount: 0,
      isDrawing: false,
    );
  }

  /// Inicia a revelação animada do sorteio ao vivo.
  void startLiveDraw() {
    _drawTimer?.cancel();
    state = state.copyWith(drawnCount: 0, isDrawing: true);

    final autoTimers = ref.read(drawAutoTimersProvider);
    if (autoTimers) {
      _drawTimer = Timer.periodic(const Duration(milliseconds: 300), (timer) {
        stepLiveDraw();
      });
    }
  }

  /// Executa um passo da revelação animada no sorteio ao vivo.
  void stepLiveDraw() {
    if (state.drawnCount >= state.allPlayers.length) {
      _drawTimer?.cancel();
      _drawTimer = null;
      state = state.copyWith(isDrawing: false);
      return;
    }

    final nextCount = state.drawnCount + 1;
    final done = nextCount >= state.allPlayers.length;
    if (done) {
      _drawTimer?.cancel();
      _drawTimer = null;
    }

    state = state.copyWith(drawnCount: nextCount, isDrawing: !done);
  }

  /// Alterna a opção de usar os levantadores como capitães.
  void toggleSettersCaptains() {
    final next = !state.settersAsCaptains;
    if (state.draftTurn == 0) {
      final setters = state.allPlayers.where((p) => p.isSetter).toList();
      final capA = next && setters.isNotEmpty
          ? setters[0].id
          : (state.allPlayers.isNotEmpty ? state.allPlayers[0].id : '');
      final capB = next && setters.length > 1
          ? setters[1].id
          : (state.allPlayers.length > 1
                ? state.allPlayers[1].id
                : (state.allPlayers.isNotEmpty ? state.allPlayers[0].id : ''));

      state = state.copyWith(
        settersAsCaptains: next,
        draftTeamAPlayerIds: [capA],
        draftTeamBPlayerIds: [capB],
      );
    } else {
      state = state.copyWith(settersAsCaptains: next);
    }
  }

  /// Avança o timer do draft em 1 segundo.
  void tickDraftTimer() {
    if (state.mode != DrawMode.captains || state.isDone) {
      _draftTimer?.cancel();
      _draftTimer = null;
      return;
    }

    if (state.draftSecondsLeft <= 1) {
      autoPick();
    } else {
      state = state.copyWith(draftSecondsLeft: state.draftSecondsLeft - 1);
    }
  }

  void _startDraftTimer() {
    _draftTimer?.cancel();
    _draftTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      tickDraftTimer();
    });
  }

  /// Escolhe automaticamente o jogador disponível de maior nota.
  void autoPick() {
    final available = List<DrawPlayerInfo>.from(state.availablePlayers);
    if (available.isEmpty) return;

    available.sort((a, b) {
      final cmp = b.rating.compareTo(a.rating);
      if (cmp != 0) return cmp;
      return a.id.compareTo(b.id);
    });

    pickPlayer(available.first.id);
  }

  /// O capitão da vez escolhe um jogador pelo ID.
  void pickPlayer(String playerId) {
    if (state.isDone) return;
    final currentTeam = state.currentDraftTeam;
    if (currentTeam == null) return;

    final available = state.availablePlayers;
    if (!available.any((p) => p.id == playerId)) return;

    final nextA = List<String>.from(state.draftTeamAPlayerIds);
    final nextB = List<String>.from(state.draftTeamBPlayerIds);

    if (currentTeam == 'A') {
      nextA.add(playerId);
    } else {
      nextB.add(playerId);
    }

    final nextTurn = state.draftTurn + 1;
    final isDone = nextTurn >= state.draftOrder.length;

    if (isDone) {
      _draftTimer?.cancel();
      _draftTimer = null;
    }

    state = state.copyWith(
      draftTeamAPlayerIds: List.unmodifiable(nextA),
      draftTeamBPlayerIds: List.unmodifiable(nextB),
      draftTurn: nextTurn,
      draftSecondsLeft: 20,
    );
  }

  /// Inicia uma nova partida no banco a partir da formação atual e do preset de regras.
  /// Retorna false sem criar partida caso já exista uma em andamento ou pausada.
  Future<bool> startMatch(MatchRules preset, [AppLocalizations? l10n]) async {
    final active = ref.read(activeMatchProvider).value;
    if (active != null) {
      return false;
    }

    final matchRepo = ref.read(matchRepositoryProvider);
    final allMatches = await matchRepo.getAllMatches();
    final hasActive = allMatches.any((m) {
      final s = m.status.toLowerCase();
      return s == 'em_andamento' || s == 'pausada';
    });
    if (hasActive) {
      return false;
    }

    final List<String> homePlayerIds;
    final List<String> awayPlayerIds;

    if (state.mode == DrawMode.liveDraw) {
      homePlayerIds = state.liveDrawResult.teams.isNotEmpty
          ? state.liveDrawResult.teams[0]
          : const <String>[];
      awayPlayerIds = state.liveDrawResult.teams.length > 1
          ? state.liveDrawResult.teams[1]
          : const <String>[];
    } else {
      homePlayerIds = state.draftTeamAPlayerIds;
      awayPlayerIds = state.draftTeamBPlayerIds;
    }

    final loc = l10n ?? lookupAppLocalizations(const Locale('pt'));
    final teams = MatchTeams(
      homeName: loc.scoutTeamA,
      awayName: loc.scoutTeamB,
      homePlayerIds: homePlayerIds,
      awayPlayerIds: awayPlayerIds,
    );

    final id = DateTime.now().microsecondsSinceEpoch.toString();
    await matchRepo.createMatch(
      MatchesCompanion.insert(
        id: id,
        regras: jsonEncode(preset.toJson()),
        times: jsonEncode(teams.toJson()),
        status: 'em_andamento',
        createdAt: Value(DateTime.now()),
      ),
    );

    return true;
  }
}

/// Provider global do controller da tela de sorteio/escolha.
final drawControllerProvider = NotifierProvider<DrawNotifier, DrawState>(
  DrawNotifier.new,
);
