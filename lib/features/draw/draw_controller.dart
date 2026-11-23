import 'dart:async';
import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/draw/draw.dart';
import '../../core/match/match.dart';
import '../../core/queue/pelada_team.dart';
import '../../data/database/app_database.dart';
import '../../data/providers.dart';
import '../../data/repositories/player_repository.dart';
import '../../data/session.dart';
import '../../l10n/l10n.dart';
import '../pelada/pelada.dart';
import '../settings/settings_controller.dart';
import 'draw_state.dart';
import 'team_names.dart';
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
    elo: p.elo.round(),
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

  /// Altera o formato selecionado (6v6, 4v4, 2v2 ou Livre).
  void setFormat(String format) {
    if (format == '6v6') {
      state = state.copyWith(formatMode: '6v6');
      setPlayersPerSide(6);
    } else if (format == '4v4') {
      state = state.copyWith(formatMode: '4v4');
      setPlayersPerSide(4);
    } else if (format == '2v2') {
      state = state.copyWith(formatMode: '2v2');
      setPlayersPerSide(2);
    } else if (format == 'Livre') {
      state = state.copyWith(formatMode: 'Livre');
    }
  }

  /// Incrementa a quantidade de jogadores por lado no modo Livre (máx 9).
  void incrementFreePlayers() {
    if (state.playersPerSide < 9) {
      final next = state.playersPerSide + 1;
      setPlayersPerSide(next);
      state = state.copyWith(formatMode: 'Livre');
    }
  }

  /// Decrementa a quantidade de jogadores por lado no modo Livre (mín 1).
  void decrementFreePlayers() {
    if (state.playersPerSide > 1) {
      final next = state.playersPerSide - 1;
      setPlayersPerSide(next);
      state = state.copyWith(formatMode: 'Livre');
    }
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

    String newFormat = state.formatMode;
    if (count == 6) {
      newFormat = '6v6';
    } else if (count == 4) {
      newFormat = '4v4';
    } else if (count == 2) {
      newFormat = '2v2';
    } else {
      newFormat = 'Livre';
    }

    state = state.copyWith(
      playersPerSide: count,
      formatMode: newFormat,
      liveDrawResult: drawRes,
      liveDrawSequence: seq,
      drawnCount: 0,
      isDrawing: false,
      selectedPlayerAId: null,
      selectedPlayerBId: null,
    );
  }

  /// Seleciona um atleta para troca manual por toque.
  /// Se um atleta do time oposto já estiver selecionado, realiza o swap imediatamente.
  void selectPlayerForSwap(String team, String playerId) {
    if (team == 'A') {
      if (state.selectedPlayerAId == playerId) {
        state = state.copyWith(selectedPlayerAId: null);
        return;
      }
      if (state.selectedPlayerBId != null) {
        final bId = state.selectedPlayerBId!;
        swapPlayers(playerId, bId);
        return;
      }
      state = state.copyWith(selectedPlayerAId: playerId);
    } else if (team == 'B') {
      if (state.selectedPlayerBId == playerId) {
        state = state.copyWith(selectedPlayerBId: null);
        return;
      }
      if (state.selectedPlayerAId != null) {
        final aId = state.selectedPlayerAId!;
        swapPlayers(aId, playerId);
        return;
      }
      state = state.copyWith(selectedPlayerBId: playerId);
    }
  }

  /// Realiza a troca manual de 2 jogadores entre os times A e B.
  void swapPlayers(String playerAId, String playerBId) {
    if (state.mode == DrawMode.liveDraw) {
      final teams = state.liveDrawResult.teams
          .map((t) => List<String>.from(t))
          .toList();
      if (teams.length >= 2) {
        final idxA = teams[0].indexOf(playerAId);
        final idxB = teams[1].indexOf(playerBId);
        if (idxA != -1 && idxB != -1) {
          teams[0][idxA] = playerBId;
          teams[1][idxB] = playerAId;

          final newStrengths = teams.map((t) {
            return t.fold<double>(0.0, (acc, id) {
              final p = state.playerById(id);
              return acc + (p?.rating ?? 0.0);
            });
          }).toList();

          final newResult = DrawResult(
            seed: state.seed,
            teams: teams.map((t) => List<String>.unmodifiable(t)).toList(),
            strengths: newStrengths,
          );

          state = state.copyWith(
            liveDrawResult: newResult,
            liveDrawSequence: DrawState.buildSequence(newResult),
            selectedPlayerAId: null,
            selectedPlayerBId: null,
            manualSwapUsed: true,
          );
          return;
        }
      }
    } else {
      final nextA = List<String>.from(state.draftTeamAPlayerIds);
      final nextB = List<String>.from(state.draftTeamBPlayerIds);
      final idxA = nextA.indexOf(playerAId);
      final idxB = nextB.indexOf(playerBId);
      if (idxA != -1 && idxB != -1) {
        nextA[idxA] = playerBId;
        nextB[idxB] = playerAId;
        state = state.copyWith(
          draftTeamAPlayerIds: List.unmodifiable(nextA),
          draftTeamBPlayerIds: List.unmodifiable(nextB),
          selectedPlayerAId: null,
          selectedPlayerBId: null,
          manualSwapUsed: true,
        );
      }
    }
  }

  /// Aplica a sugestão de troca inteligente anti-hegemonia.
  void applyHegemonySwap() {
    final sugg = state.antiHegemonySuggestion;
    if (sugg == null) return;
    swapPlayers(sugg.a.id, sugg.b.id);
    state = state.copyWith(hegemonyApplied: true);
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

  /// Inicia uma nova pelada (sessão e 1ª partida) a partir da formação atual e do preset de regras.
  /// Retorna false sem criar sessão nem partida caso já exista uma em andamento ou pausada.
  Future<bool> startMatch(MatchRules preset, [AppLocalizations? l10n]) async {
    final loc = l10n ?? lookupAppLocalizations(const Locale('pt'));
    final List<PeladaTeam> teams = [];

    if (state.mode == DrawMode.liveDraw) {
      final drawnTeams = state.liveDrawResult.teams;
      for (var i = 0; i < drawnTeams.length; i++) {
        teams.add(
          PeladaTeam(
            id: 'T${i + 1}',
            name: teamColorName(loc, i),
            playerIds: drawnTeams[i],
          ),
        );
      }
    } else {
      teams.add(
        PeladaTeam(
          id: 'T1',
          name: teamColorName(loc, 0),
          playerIds: state.draftTeamAPlayerIds,
        ),
      );
      teams.add(
        PeladaTeam(
          id: 'T2',
          name: teamColorName(loc, 1),
          playerIds: state.draftTeamBPlayerIds,
        ),
      );
    }

    final winsToRest = ref.read(settingsProvider).winsToRest;
    final peladaController = ref.read(peladaControllerProvider);
    return await peladaController.startPelada(
      teams: teams,
      rules: preset,
      winsToRest: winsToRest,
    );
  }
}

/// Provider global do controller da tela de sorteio/escolha.
final drawControllerProvider = NotifierProvider<DrawNotifier, DrawState>(
  DrawNotifier.new,
);
