import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/draw/draw.dart';
import 'draw_state.dart';
import 'fixtures.dart';

/// Provider que controla se os timers periódicos rodam automaticamente.
/// Em testes de widget sem avanço de tempo fakeAsync, pode ser sobreposto para false.
final drawAutoTimersProvider = Provider<bool>((ref) => true);

/// Notifier que gerencia o estado da tela de sorteio e escolha de times.
class DrawNotifier extends Notifier<DrawState> {
  Timer? _draftTimer;
  Timer? _drawTimer;

  @override
  DrawState build() {
    ref.onDispose(_cancelTimers);

    final autoTimers = ref.watch(drawAutoTimersProvider);
    final initial = DrawState.initial(initialMode: DrawMode.liveDraw);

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

    final drawRes = drawTeams(
      state.allPlayers.map((p) => p.toDrawPlayer()).toList(),
      seed: nextSeed,
      teamCount: 2,
    );

    final seq = <(String team, String playerId)>[];
    final team0 = drawRes.teams[0];
    final team1 = drawRes.teams.length > 1 ? drawRes.teams[1] : <String>[];
    final maxLen = math.max(team0.length, team1.length);
    for (var i = 0; i < maxLen; i++) {
      if (i < team0.length) seq.add(('A', team0[i]));
      if (i < team1.length) seq.add(('B', team1[i]));
    }

    state = state.copyWith(
      seed: nextSeed,
      liveDrawResult: drawRes,
      liveDrawSequence: List.unmodifiable(seq),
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
          : state.allPlayers[0].id;
      final capB = next && setters.length > 1
          ? setters[1].id
          : (state.allPlayers.length > 1
                ? state.allPlayers[1].id
                : state.allPlayers[0].id);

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
}

/// Provider global do controller da tela de sorteio/escolha.
final drawControllerProvider = NotifierProvider<DrawNotifier, DrawState>(
  DrawNotifier.new,
);
